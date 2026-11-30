using System.Globalization;
using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>The map search: the routes the caller may see whose start is in view, with the caller's own estimate.</summary>
public sealed class RouteSearchTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>A line of about 1.1 km north from a start, with a gentle hill; <paramref name="climbM"/> is the rise over it.</summary>
    private static CreateRouteRequest LineAt(string name, double latitude, double longitude, string audience, string surface = "road", double climbM = 20, bool elevation = true, int points = 10) => new()
    {
        Name = name,
        Surface = surface,
        Audience = audience,
        Latitude = [.. Enumerable.Range(0, points).Select(i => latitude + i * 0.001)],
        Longitude = [.. Enumerable.Range(0, points).Select(i => longitude + i * 0.0002)],
        Elevation = elevation ? [.. Enumerable.Range(0, points).Select(i => 300.0 + climbM * i / (points - 1))] : null,
    };

    private static string Query(double south = 45.9, double north = 46.1, double west = 10.9, double east = 11.1, string extra = "") =>
        string.Create(CultureInfo.InvariantCulture, $"/api/v1/routes/search?minLatitude={south}&maxLatitude={north}&minLongitude={west}&maxLongitude={east}{extra}");

    private static async Task<RouteSearchResponse> SearchAsync(HttpClient client, string query) =>
        (await client.GetFromJsonAsync<RouteSearchResponse>(query, Ct))!;

    private static async Task<string[]> NamesAsync(HttpClient client, string query) =>
        [.. (await SearchAsync(client, query)).Routes.Select(r => r.Name).Order()];

    [Fact]
    public async Task SearchRoutes_ShouldReturnOnlyWhatTheCallerMaySee_WhenRoutesHaveEveryAudience()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineAt("only me", 46.0, 11.0, "only_me"));
        await CreateRouteAsync(world.Rider.Client, LineAt("my club", 46.01, 11.0, "club"));
        await CreateRouteAsync(world.Rider.Client, LineAt("everyone", 46.02, 11.0, "everyone"));
        await CreateRouteAsync(world.OtherRider.Client, LineAt("other club", 46.03, 11.0, "club"));
        await CreateRouteAsync(world.OtherRider.Client, LineAt("other only me", 46.04, 11.0, "only_me"));

        Assert.Equal(["everyone", "my club", "only me"], await NamesAsync(world.Rider.Client, Query()));
        // A club admin and a coach get nothing from their role: not the rider's private route.
        Assert.Equal(["everyone", "my club"], await NamesAsync(world.Coach.Client, Query()));
        Assert.Equal(["everyone", "my club"], await NamesAsync(world.Owner.Client, Query()));
        Assert.Equal(["everyone", "other club", "other only me"], await NamesAsync(world.OtherRider.Client, Query()));
        Assert.Equal(["everyone", "other club"], await NamesAsync(world.OtherOwner.Client, Query()));
        Assert.Equal(["everyone"], await NamesAsync(world.Loner.Client, Query()));
        await using var scope = api.Services.CreateAsyncScope();
        Assert.False(await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().ShareViews.AnyAsync(Ct));
    }

    [Fact]
    public async Task SearchRoutes_ShouldStartTheRouteOutsideThePrivacyZone_WhenItComesFromARide()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        // The ride starts at 46.0, 11.0 and goes north: the first 500 m are inside the zone and never stored.
        await AddZoneAsync(world.Rider.Client, 46.0, 11.0, 500);
        var rideId = await UploadRideAsync(world.Rider.Client);
        await CreateRouteAsync(world.Rider.Client, new CreateRouteRequest { RideId = rideId, Name = "Morning", Surface = "road", Audience = "everyone" });

        var hit = (await SearchAsync(world.Loner.Client, Query())).Routes.Single();

        Assert.True(Velomine.Server.Features.Rides.Geo.Metres(46.0, 11.0, hit.StartLatitude, hit.StartLongitude) > 500, "A pin was drawn inside the privacy zone.");
    }

    [Fact]
    public async Task SearchRoutes_ShouldNotReturnAHiddenRoute_WhenAnAdminHidIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineAt("hidden", 46.0, 11.0, "club"));
        (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).EnsureSuccessStatusCode();

        Assert.Empty(await NamesAsync(world.Coach.Client, Query()));
        // The owner still has it in their own search.
        Assert.Equal(["hidden"], await NamesAsync(world.Rider.Client, Query()));
    }

    [Fact]
    public async Task SearchRoutes_ShouldKeepToTheViewAndRankNearestTheMiddleFirst_WhenTheMapIsPanned()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineAt("far", 46.08, 11.0, "only_me"));
        await CreateRouteAsync(world.Rider.Client, LineAt("middle", 46.0, 11.0, "only_me"));
        await CreateRouteAsync(world.Rider.Client, LineAt("outside", 47.5, 12.5, "only_me"));
        await CreateRouteAsync(world.Rider.Client, LineAt("near", 46.02, 11.0, "only_me"));

        var found = await SearchAsync(world.Rider.Client, Query());

        Assert.Equal(["middle", "near", "far"], found.Routes.Select(r => r.Name));
        Assert.False(found.HasMore);
        Assert.Equal(46.0, found.Routes[0].StartLatitude, 6);
        Assert.Equal(["outside"], await NamesAsync(world.Rider.Client, Query(47.4, 47.6, 12.4, 12.6)));
    }

    [Fact]
    public async Task SearchRoutes_ShouldReturnAtMostFiftyAndSayThereIsMore_WhenMoreRoutesMatch()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        for (var i = 0; i < 52; i++)
            await CreateRouteAsync(world.Rider.Client, LineAt($"route {i:00}", 46.0 + i * 0.001, 11.0, "only_me", points: 4));

        var found = await SearchAsync(world.Rider.Client, Query(south: 46.0, north: 46.052));

        Assert.Equal(SearchRoutes.MaxResults, found.Routes.Length);
        Assert.True(found.HasMore);
        // Best fit first: the ones nearest the middle of the view, which is the 26th route.
        Assert.Equal("route 26", found.Routes[0].Name);
    }

    [Fact]
    public async Task SearchRoutes_ShouldApplyTheExactControls_WhenSurfaceDistanceAndEasyAreAsked()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineAt("flat road", 46.0, 11.0, "only_me", climbM: 5));
        await CreateRouteAsync(world.Rider.Client, LineAt("steep gravel", 46.02, 11.0, "only_me", surface: "gravel", climbM: 200));
        await CreateRouteAsync(world.Rider.Client, LineAt("long road", 46.04, 11.0, "only_me", climbM: 5, points: 30));
        await CreateRouteAsync(world.Rider.Client, LineAt("no elevation", 46.06, 11.0, "only_me", elevation: false));
        var client = world.Rider.Client;

        Assert.Equal(["steep gravel"], await NamesAsync(client, Query(extra: "&surface=gravel")));
        Assert.Equal(["flat road", "no elevation", "steep gravel"], await NamesAsync(client, Query(extra: "&maxDistanceM=2000")));
        Assert.Equal(["long road"], await NamesAsync(client, Query(extra: "&minDistanceM=2000")));
        // Rideable at my easy effort: the steep gravel climb is not, and a line with no elevation is neither easy nor hard.
        Assert.Equal(["flat road", "long road"], await NamesAsync(client, Query(extra: "&easy=true")));
        var all = (await SearchAsync(client, Query())).Routes.ToDictionary(r => r.Name);
        Assert.True(all["flat road"].IsEasy);
        Assert.False(all["steep gravel"].IsEasy);
        Assert.Null(all["no elevation"].IsEasy);
        Assert.Null(all["no elevation"].EstimatedTimeS);
        // A time limit drops the routes whose estimate is longer, and the one with no estimate.
        var flat = all["flat road"].EstimatedTimeS!.Value;
        Assert.Equal(["flat road"], await NamesAsync(client, Query(extra: string.Create(CultureInfo.InvariantCulture, $"&maxTimeS={flat + 1}"))));
    }

    [Fact]
    public async Task SearchRoutes_ShouldLabelTheEstimateAsTheReference_WhenTheRiderHasNoFtpOrWeight()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineAt("flat", 46.0, 11.0, "everyone", climbM: 5));

        var hit = (await SearchAsync(world.Rider.Client, Query())).Routes.Single();

        Assert.True(hit.IsReferenceEstimate);
        Assert.Equal(122, hit.EffortWatts);
        Assert.Equal(route.EstimatedTimeS, hit.EstimatedTimeS);
    }

    [Fact]
    public async Task SearchRoutes_ShouldWorkTheTimeOutFromTheCallersFtpAndWeight_WhenBothAreSet()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineAt("hilly", 46.0, 11.0, "everyone", climbM: 80));
        (await world.OtherRider.Client.PutAsJsonAsync("/api/v1/accounts/me/profile", new UpdateProfileRequest("Nora", 320, 70, 2000, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();

        var reference = (await SearchAsync(world.Loner.Client, Query())).Routes.Single();
        var strong = (await SearchAsync(world.OtherRider.Client, Query())).Routes.Single();

        Assert.True(reference.IsReferenceEstimate);
        Assert.False(strong.IsReferenceEstimate);
        Assert.Equal(208, strong.EffortWatts);
        Assert.True(strong.EstimatedTimeS < reference.EstimatedTimeS);
        // Never stored: the route's own profile is the reference rider's, whoever searched.
        await using var scope = api.Services.CreateAsyncScope();
        var stored = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteProfiles.SingleAsync(Ct);
        Assert.Equal(reference.EstimatedTimeS!.Value, stored.EstimatedTimeS!.Value, 3);
    }

    [Fact]
    public async Task SearchRoutes_ShouldShowTheOwnersNameAndNoEmail_WhenTheRouteIsShared()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineAt("shared", 46.0, 11.0, "everyone"));

        var body = await world.Loner.Client.GetStringAsync(Query(), Ct);

        Assert.Contains("Rita Rider", body);
        Assert.DoesNotContain(world.Rider.Email, body);
    }

    [Fact]
    public async Task SearchRoutes_ShouldRefuse_WhenTheViewIsNotAPlaceOnEarth()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);

        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query(south: 46.1, north: 45.9), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query(north: 95), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.GetAsync(Query(extra: "&surface=moon"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync(Query(), Ct)).StatusCode);
    }

    [Fact]
    public async Task SearchRoutes_ShouldBeRateLimited_WhenARiderSearchesTooOften()
    {
        await using var api = await TestApi.StartAsync(postgres, b =>
        {
            b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
            b.UseSetting("Velomine:RateLimits:RouteSearchesPerMinute", "2");
        });
        var rider = await NewMemberAsync(api);

        Assert.Equal(HttpStatusCode.OK, (await rider.Client.GetAsync(Query(), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await rider.Client.GetAsync(Query(), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.TooManyRequests, (await rider.Client.GetAsync(Query(), Ct)).StatusCode);
        // The budget is the member's own, not the server's.
        var other = await NewMemberAsync(api, "Other");
        Assert.Equal(HttpStatusCode.OK, (await other.Client.GetAsync(Query(), Ct)).StatusCode);
    }
}
