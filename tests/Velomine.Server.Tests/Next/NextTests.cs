using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Next;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Routes;
using Velomine.Server.Features.Training;
using Velomine.Server.Tests.Routes;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Next;

/// <summary>
/// Next and what it is made of: today's session, the club activities the rider joined, the routes they chose with
/// "Ride this", and the followed route an activity keeps when it is started from a route. Every part is the rider's own,
/// and a club never learns of a rider's activity through any of it.
/// </summary>
public sealed class NextTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>A Tuesday at midday UTC, so "today" is known, and a member whose zone is UTC gets the same day.</summary>
    private static readonly DateTimeOffset Now = new(2026, 11, 24, 12, 0, 0, TimeSpan.Zero);

    private static readonly DateOnly Today = DateOnly.FromDateTime(Now.UtcDateTime);

    /// <param name="fixedClock">False for a test whose link must still be valid on the real clock, such as an export link.</param>
    private Task<TestApi> StartAsync(bool fixedClock = true) => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        if (fixedClock) b.ConfigureTestServices(s => s.AddSingleton<TimeProvider>(new FixedTime(Now)));
    });

    private static async Task<TestMember> NewUtcMemberAsync(TestApi api, string name = "Test Rider")
    {
        var member = await api.NewMemberAsync(name);
        (await member.Client.PutAsJsonAsync("/api/v1/accounts/me/profile",
            new UpdateProfileRequest(name, null, null, null, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();
        return member;
    }

    private static async Task<NextResponse> NextAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<NextResponse>("/api/v1/next", Ct))!;

    private static async Task<AdminClubResponse> ClubWithOwnerAsync(TestApi api, TestMember owner) =>
        await RoutesTestKit.CreateClubAsync(api, owner);

    /// <summary>A club activity today at two in the afternoon UTC, which is inside the rider's day.</summary>
    private static async Task<Guid> PlanClubActivityAsync(TestMember owner, Guid? routeId = null, DateTimeOffset? startsAt = null)
    {
        var response = await owner.Client.PostAsJsonAsync("/api/v1/club/rides", new PlanClubRideRequest
        {
            Title = "Saturday loop",
            StartsAt = startsAt ?? Now.AddHours(2),
            UtcOffsetMinutes = 0,
            MeetingName = "Market square",
            Latitude = 46.0,
            Longitude = 11.0,
            Pace = "steady",
            RouteId = routeId,
        }, Ct);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<ClubRideDetailResponse>(Ct))!.Ride.Id;
    }

    private static async Task<Guid> UploadFollowingAsync(HttpClient client, Guid? routeId)
    {
        using var form = new MultipartFormDataContent { { new ByteArrayContent(Fit(new FitSession(Now.UtcDateTime.AddHours(-1), 600))), "file", "ride.fit" } };
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/rides/uploads") { Content = form };
        if (routeId is { } id) request.Headers.Add("Followed-Route", id.ToString());
        var accepted = await client.SendAsync(request, Ct);
        accepted.EnsureSuccessStatusCode();
        var rideId = (await accepted.Content.ReadFromJsonAsync<UploadRideResponse>(Ct))!.RideId;
        await TestApi.WaitForReadAsync(client, rideId);
        return rideId;
    }

    private static async Task<Velomine.Server.Features.Rides.Ride> RideAsync(TestApi api, Guid id)
    {
        await using var scope = api.Services.CreateAsyncScope();
        return await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Rides.AsNoTracking().FirstAsync(r => r.Id == id, Ct);
    }

    [Fact]
    public async Task Next_ShouldListTodaysTrainingSession_WhenAutoTrainingIsOn()
    {
        await using var api = await StartAsync();
        var member = await NewUtcMemberAsync(api);
        (await member.Client.PutAsJsonAsync("/api/v1/training/plan",
            new SaveTrainingPlanRequest(TrainingGoals.Fitter, ["tuesday", "thursday", "sunday"], 6, null, true, 180, 1988, "UTC"), Ct))
            .EnsureSuccessStatusCode();
        var session = Recipes.All[0];
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            var user = await db.Users.FirstAsync(u => u.Email == member.Email, Ct);
            // Saving planned the week, today (a Tuesday) included: today's session is the test's own.
            await db.TrainingSessions.Where(s => s.UserId == user.Id && s.LocalDate == Today).ExecuteDeleteAsync(Ct);
            db.TrainingSessions.Add(new TrainingSession
            {
                Id = Guid.NewGuid(),
                UserId = user.Id,
                LocalDate = Today,
                Recipe = session.Code,
                Minutes = 62,
                BlockPercents = [100],
            });
            await db.SaveChangesAsync(Ct);
        }

        var next = await NextAsync(member.Client);

        Assert.Equal(Today, next.Day);
        Assert.NotNull(next.Training);
        Assert.Equal(62, next.Training.Minutes);
        Assert.Equal(session.EnglishName, next.Training.EnglishName);
    }

    [Fact]
    public async Task Next_ShouldListNoTrainingSession_WhenThereIsNoPlan()
    {
        await using var api = await StartAsync();
        var member = await NewUtcMemberAsync(api);

        var next = await NextAsync(member.Client);

        Assert.Null(next.Training);
        Assert.Empty(next.ClubActivities);
        Assert.Empty(next.Routes);
    }

    [Fact]
    public async Task Next_ShouldListTheClubActivityTheRiderJoined_WhenItIsToday()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var activity = await PlanClubActivityAsync(owner);
        (await rider.Client.PostAsync($"/api/v1/club/rides/{activity}/participation", null, Ct)).EnsureSuccessStatusCode();

        var next = await NextAsync(rider.Client);

        var item = Assert.Single(next.ClubActivities);
        Assert.Equal(activity, item.Id);
        Assert.Equal("Market square", item.MeetingName);
        Assert.Null(item.RouteId);
    }

    [Fact]
    public async Task Next_ShouldNotListAClubActivity_WhenItIsNotTodayOrTheRiderDidNotJoin()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var tomorrow = await PlanClubActivityAsync(owner, startsAt: Now.AddDays(1));
        (await rider.Client.PostAsync($"/api/v1/club/rides/{tomorrow}/participation", null, Ct)).EnsureSuccessStatusCode();
        await PlanClubActivityAsync(owner);

        var next = await NextAsync(rider.Client);

        Assert.Empty(next.ClubActivities);
    }

    [Fact]
    public async Task Next_ShouldListNoClubActivityOfAnotherClub_WhenTheRiderIsInAnotherClub()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var otherOwner = await NewUtcMemberAsync(api, "Otto Other");
        var otherClub = await ClubWithOwnerAsync(api, otherOwner);
        var outsider = await RoutesTestKit.NewClubMemberAsync(api, otherClub, "Nora Neighbour");
        var activity = await PlanClubActivityAsync(owner);
        (await owner.Client.PostAsync($"/api/v1/club/rides/{activity}/participation", null, Ct)).EnsureSuccessStatusCode();

        var next = await NextAsync(outsider.Client);

        Assert.Empty(next.ClubActivities);
    }

    [Fact]
    public async Task Next_ShouldNotShowAClubActivityThatAMemberJoined_ToTheClubOwner()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var activity = await PlanClubActivityAsync(owner);
        (await rider.Client.PostAsync($"/api/v1/club/rides/{activity}/participation", null, Ct)).EnsureSuccessStatusCode();

        // The owner's own Next holds only the owner's sign-ups: the rider's are never the club's to read.
        Assert.Empty((await NextAsync(owner.Client)).ClubActivities);
    }

    [Fact]
    public async Task PickRoute_ShouldListTheRouteOnNext_WhenTheRiderChoosesRideThis()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));

        Assert.Equal(HttpStatusCode.NoContent, (await rider.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await rider.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct)).StatusCode);

        var item = Assert.Single((await NextAsync(rider.Client)).Routes);
        Assert.Equal(route.Id, item.Id);
        Assert.Equal("Ridge road", item.Name);
    }

    [Fact]
    public async Task PickRoute_ShouldBeInvisible_ToTheClubRoutesOwnerAndOtherClubs()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var shared = await RoutesTestKit.CreateRouteAsync(owner.Client, RoutesTestKit.LineRequest("Lake loop", audience: "club"));
        Assert.Equal(HttpStatusCode.NoContent, (await rider.Client.PutAsync($"/api/v1/routes/{shared.Id}/next", null, Ct)).StatusCode);

        Assert.Single((await NextAsync(rider.Client)).Routes);
        Assert.Empty((await NextAsync(owner.Client)).Routes);
        var otherOwner = await NewUtcMemberAsync(api, "Otto Other");
        await ClubWithOwnerAsync(api, otherOwner);
        Assert.Empty((await NextAsync(otherOwner.Client)).Routes);
    }

    [Fact]
    public async Task PickRoute_ShouldAnswerNotFound_WhenTheRiderMayNotSeeTheRoute()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var private_ = await RoutesTestKit.CreateRouteAsync(owner.Client, RoutesTestKit.LineRequest("Private", audience: "only_me"));
        var stranger = await NewUtcMemberAsync(api, "Sam Stranger");

        Assert.Equal(HttpStatusCode.NotFound, (await stranger.Client.PutAsync($"/api/v1/routes/{private_.Id}/next", null, Ct)).StatusCode);
        Assert.Empty((await NextAsync(stranger.Client)).Routes);
    }

    private static async Task<Guid> AddEventAsync(HttpClient client, DateOnly date, Guid? routeId)
    {
        var response = await client.PostAsJsonAsync("/api/v1/training/events",
            new { Name = "Granfondo", Date = date.ToString("yyyy-MM-dd"), Kind = "sportive", RouteId = routeId }, Ct);
        response.EnsureSuccessStatusCode();
        return (await response.Content.ReadFromJsonAsync<EventResponse>(Ct))!.Id;
    }

    [Fact]
    public async Task Next_ShouldListTheEventWithItsRoute_OnTheEventsOwnDayOnly()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", "gravel", audience: "only_me"));
        var today = await AddEventAsync(rider.Client, Today, route.Id);
        await AddEventAsync(rider.Client, Today.AddDays(1), route.Id);
        await AddEventAsync(rider.Client, Today.AddDays(-1), route.Id);

        var item = Assert.Single((await NextAsync(rider.Client)).Events);

        Assert.Equal(today, item.Id);
        Assert.Equal("Granfondo", item.Name);
        Assert.Equal("sportive", item.Kind);
        Assert.NotNull(item.Route);
        Assert.Equal(route.Id, item.Route.Id);
        Assert.Equal("Ridge road", item.Route.Name);
        Assert.Equal("gravel", item.Route.Surface);
        Assert.Equal(route.DistanceM, item.Route.DistanceM);
    }

    [Fact]
    public async Task Next_ShouldListTheEventWithoutRoute_WhenTheRouteIsNoLongerVisibleToTheRider()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var route = await RoutesTestKit.CreateRouteAsync(owner.Client, RoutesTestKit.LineRequest("Lake loop", audience: "club"));
        var eventId = await AddEventAsync(rider.Client, Today, route.Id);
        Assert.NotNull(Assert.Single((await NextAsync(rider.Client)).Events).Route);

        (await owner.Client.PutAsJsonAsync($"/api/v1/routes/{route.Id}/audience",
            new SetRouteAudienceRequest { Id = route.Id, Audience = "only_me" }, Ct)).EnsureSuccessStatusCode();

        var item = Assert.Single((await NextAsync(rider.Client)).Events);
        Assert.Equal(eventId, item.Id);
        Assert.Null(item.Route);
    }

    [Fact]
    public async Task UnpickRoute_ShouldTakeTheRouteOffNext_WhenTheRiderRemovesIt()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));
        await rider.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct);

        Assert.Equal(HttpStatusCode.NoContent, (await rider.Client.DeleteAsync($"/api/v1/routes/{route.Id}/next", Ct)).StatusCode);

        Assert.Empty((await NextAsync(rider.Client)).Routes);
        Assert.NotNull(await rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct));
    }

    [Fact]
    public async Task DeleteRoute_ShouldRemoveItFromNext_WhenTheRouteIsDeleted()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));
        await rider.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct);

        (await rider.Client.DeleteAsync($"/api/v1/routes/{route.Id}", Ct)).EnsureSuccessStatusCode();

        Assert.Empty((await NextAsync(rider.Client)).Routes);
    }

    [Fact]
    public async Task UploadRide_ShouldKeepTheFollowedRoute_WhenTheActivityWasStartedFromIt()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));

        var ride = await UploadFollowingAsync(rider.Client, route.Id);

        Assert.Equal(route.Id, (await RideAsync(api, ride)).FollowedRouteId);
    }

    [Fact]
    public async Task UploadRide_ShouldHaveNoFollowedRoute_WhenTheHeaderIsAbsent()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);

        var ride = await UploadFollowingAsync(rider.Client, null);

        Assert.Null((await RideAsync(api, ride)).FollowedRouteId);
    }

    [Fact]
    public async Task UploadRide_ShouldNotFollowAClubRouteThatIsNotSharedWithTheRider_WhenTheRiderIsOutsideTheClub()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        await ClubWithOwnerAsync(api, owner);
        var club = await RoutesTestKit.CreateRouteAsync(owner.Client, RoutesTestKit.LineRequest("Lake loop", audience: "club"));
        var stranger = await NewUtcMemberAsync(api, "Sam Stranger");

        var ride = await UploadFollowingAsync(stranger.Client, club.Id);

        Assert.Null((await RideAsync(api, ride)).FollowedRouteId);
    }

    [Fact]
    public async Task DeleteRoute_ShouldClearTheFollowedRoute_WhenTheRouteIsDeleted()
    {
        await using var api = await StartAsync();
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));
        var ride = await UploadFollowingAsync(rider.Client, route.Id);

        (await rider.Client.DeleteAsync($"/api/v1/routes/{route.Id}", Ct)).EnsureSuccessStatusCode();

        // The activity stays; only its link to the deleted route is gone.
        Assert.Null((await RideAsync(api, ride)).FollowedRouteId);
    }

    [Fact]
    public async Task AccountExport_ShouldHoldTheFollowedRouteAndTheNextRoutes_WhenTheRiderHasThem()
    {
        await using var api = await StartAsync(fixedClock: false);
        var rider = await NewUtcMemberAsync(api);
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));
        var ride = await UploadFollowingAsync(rider.Client, route.Id);
        await rider.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct);

        var link = (await (await rider.Client.PostAsync("/api/v1/accounts/me/export-link", null, Ct))
            .Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!.Path;
        // The download link is its own sign-in, so it is fetched without the member's session.
        var download = await api.CreateClient().GetAsync(link, Ct);
        Assert.Equal(HttpStatusCode.OK, download.StatusCode);
        using var zip = new ZipArchive(new MemoryStream(await download.Content.ReadAsByteArrayAsync(Ct)), ZipArchiveMode.Read);
        var rides = JsonDocument.Parse(ReadEntry(zip, "rides.json")).RootElement.EnumerateArray().ToList();
        var mine = Assert.Single(rides, r => Field(Field(r, "Ride"), "Id").GetGuid() == ride);
        Assert.Equal(route.Id, Field(mine, "FollowedRouteId").GetGuid());
        var picks = JsonDocument.Parse(ReadEntry(zip, "next-routes.json")).RootElement.EnumerateArray().ToList();
        Assert.Equal(route.Id, Field(Assert.Single(picks), "RouteId").GetGuid());
    }

    /// <summary>The export writes its own property names; the test does not depend on their casing.</summary>
    private static JsonElement Field(JsonElement element, string name) =>
        element.EnumerateObject().First(p => string.Equals(p.Name, name, StringComparison.OrdinalIgnoreCase)).Value;

    [Fact]
    public async Task ClubRides_ShouldNotShowTheFollowedRoute_WhenAMemberStartedFromIt()
    {
        await using var api = await StartAsync();
        var owner = await NewUtcMemberAsync(api, "Olivia Owner");
        var club = await ClubWithOwnerAsync(api, owner);
        var rider = await RoutesTestKit.NewClubMemberAsync(api, club, "Rita Rider");
        var route = await RoutesTestKit.CreateRouteAsync(rider.Client, RoutesTestKit.LineRequest("Ridge road", audience: "only_me"));
        await UploadFollowingAsync(rider.Client, route.Id);

        // The club's list of rides is what the club reads; the rider's followed route must not reach it.
        foreach (var client in new[] { owner.Client, rider.Client })
        {
            var body = await (await client.GetAsync("/api/v1/club/rides", Ct)).Content.ReadAsStringAsync(Ct);
            Assert.DoesNotContain(route.Id.ToString(), body);
        }
    }

    private static string ReadEntry(ZipArchive zip, string name)
    {
        using var stream = zip.GetEntry(name)!.Open();
        using var reader = new StreamReader(stream, Encoding.UTF8);
        return reader.ReadToEnd();
    }
}
