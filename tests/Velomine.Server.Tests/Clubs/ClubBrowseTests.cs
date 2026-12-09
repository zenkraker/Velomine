using System.Net;
using System.Net.Http.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Notifications.Email;

namespace Velomine.Server.Tests.Clubs;

/// <summary>What a rider without a club sees when browsing clubs, how a club is started with that information, and the open policy.</summary>
public sealed class ClubBrowseTests(PostgresFixture postgres)
{
    private const string BeforeBrowseFields = "20261130192440_AddNextPlan";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
        b.UseSetting("Velomine:Accounts:ClubCreationEnabled", "true");
    });

    /// <summary>A rider starts a club in Milan, found by browsing.</summary>
    private static async Task<(TestMember Owner, Guid Id)> StartClubAsync(
        TestApi api,
        string name,
        string? policy = null,
        string? discipline = null,
        string? homeBase = null,
        bool discoverable = true)
    {
        var owner = await api.NewMemberAsync();
        var response = await owner.Client.PostAsJsonAsync("/api/v1/club", new StartClubRequest
        {
            Name = name,
            Latitude = discoverable ? 45.4642 : null,
            Longitude = discoverable ? 9.19 : null,
            IsDiscoverable = discoverable,
            HomeBase = homeBase,
            PrimaryDiscipline = discipline,
            JoinPolicy = policy,
        }, Ct);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var club = (await response.Content.ReadFromJsonAsync<MyClubResponse>(Ct))!.Club!;
        return (owner, club.Id);
    }

    private static Task<HttpResponseMessage> BrowseAsync(HttpClient client, string? search = null) =>
        client.PostAsJsonAsync(
            "/api/v1/club/nearby",
            new NearbyClubsRequest { Latitude = 45.4642, Longitude = 9.19, RadiusKm = 50, Search = search },
            Ct);

    private static async Task<NearbyClubResponse[]> ListAsync(HttpClient client, string? search = null)
    {
        var response = await BrowseAsync(client, search);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        return (await response.Content.ReadFromJsonAsync<NearbyClubsResponse>(Ct))!.Clubs;
    }

    private static async Task PlanDirectAsync(TestApi api, Guid clubId, DateTimeOffset startsAt, bool cancelled = false)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        db.PlannedRides.Add(new PlannedRide
        {
            Id = Guid.NewGuid(),
            ClubId = clubId,
            Title = "Ride",
            StartsAt = startsAt,
            MeetingName = "Duomo",
            MeetingLatitude = 45.4642,
            MeetingLongitude = 9.19,
            CancelledAt = cancelled ? startsAt : null,
            CreatedAt = startsAt,
            UpdatedAt = startsAt,
        });
        await db.SaveChangesAsync(Ct);
    }

    [Fact]
    public async Task NearbyClubs_ShouldReturnWhatTheClubSays_WhenItWasStartedWithIt()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Navigli Riders", JoinPolicies.Open, "gravel", "  Navigli, Milano ");
        var (_, bare) = await StartClubAsync(api, "Bare Club");
        var now = DateTimeOffset.UtcNow;
        // Four count; a cancelled one, one older than four weeks and one still to come do not.
        for (var week = 0; week < 4; week++) await PlanDirectAsync(api, id, now.AddDays(-3 - 7 * week));
        await PlanDirectAsync(api, id, now.AddDays(-2), cancelled: true);
        await PlanDirectAsync(api, id, now.AddDays(-40));
        await PlanDirectAsync(api, id, now.AddDays(5));
        var rider = await api.NewMemberAsync();

        var clubs = await ListAsync(rider.Client);

        var club = Assert.Single(clubs, c => c.Id == id);
        Assert.Equal("Navigli, Milano", club.HomeBase);
        Assert.Equal("gravel", club.Discipline);
        Assert.Equal(1.0, club.RidesPerWeek);
        Assert.Equal(JoinPolicies.Open, club.JoinPolicy);
        Assert.Equal(1, club.MemberCount);
        var plain = Assert.Single(clubs, c => c.Id == bare);
        Assert.Null(plain.HomeBase);
        Assert.Null(plain.Discipline);
        Assert.Equal(0, plain.RidesPerWeek);
        Assert.Equal(JoinPolicies.Request, plain.JoinPolicy);
    }

    [Fact]
    public async Task NearbyClubs_ShouldNotNameAnyMember_WhenListingClubs()
    {
        await using var api = await StartAsync();
        await StartClubAsync(api, "Quiet Riders");
        var rider = await api.NewMemberAsync();

        var body = await (await BrowseAsync(rider.Client)).Content.ReadAsStringAsync(Ct);

        Assert.DoesNotContain("displayName", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("email", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("joinCode", body, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("latitude", body, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task NearbyClubs_ShouldFilterByNameIgnoringCase_WhenSearching()
    {
        await using var api = await StartAsync();
        var (_, first) = await StartClubAsync(api, "Milano Pedale");
        var (_, second) = await StartClubAsync(api, "MILANO Gravel");
        await StartClubAsync(api, "Torino Pedale");
        var rider = await api.NewMemberAsync();

        var ids = (await ListAsync(rider.Client, " milano ")).Select(c => c.Id).ToArray();

        Assert.Equal(new[] { first, second }.Order(), ids.Order());
        Assert.Equal(3, (await ListAsync(rider.Client, "")).Length);
        Assert.Empty(await ListAsync(rider.Client, "nobody"));
    }

    [Fact]
    public async Task NearbyClubs_ShouldTakeWildcardsLiterally_WhenSearching()
    {
        await using var api = await StartAsync();
        var (_, percent) = await StartClubAsync(api, "Fifty 50% Club");
        var (_, underscore) = await StartClubAsync(api, "Snake_case Riders");
        var (_, plain) = await StartClubAsync(api, "Snakexcase Riders");
        await StartClubAsync(api, @"Back\slash Riders");
        var rider = await api.NewMemberAsync();

        Assert.Equal(percent, Assert.Single(await ListAsync(rider.Client, "%")).Id);
        Assert.Equal(underscore, Assert.Single(await ListAsync(rider.Client, "_")).Id);
        Assert.Equal(underscore, Assert.Single(await ListAsync(rider.Client, "snake_case")).Id);
        Assert.DoesNotContain(await ListAsync(rider.Client, "snake_case"), c => c.Id == plain);
        Assert.Single(await ListAsync(rider.Client, @"\"));
        Assert.Empty(await ListAsync(rider.Client, "%%"));
    }

    [Fact]
    public async Task NearbyClubs_ShouldRefuseALongSearch_WhenItPassesTheLimit()
    {
        await using var api = await StartAsync();
        var rider = await api.NewMemberAsync();

        Assert.Equal(HttpStatusCode.OK, (await BrowseAsync(rider.Client, new string('a', 100))).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await BrowseAsync(rider.Client, new string('a', 101))).StatusCode);
    }

    [Fact]
    public async Task NearbyClubs_ShouldNotListAClubTheRiderMayNotSee_WhenItIsHiddenOrDisabled()
    {
        await using var api = await StartAsync();
        var (_, shown) = await StartClubAsync(api, "Shown Club");
        await StartClubAsync(api, "Hidden Club", discoverable: false);
        var (_, disabled) = await StartClubAsync(api, "Disabled Club");
        await using (var scope = api.Services.CreateAsyncScope())
            await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Clubs
                .Where(c => c.Id == disabled).ExecuteUpdateAsync(s => s.SetProperty(c => c.IsActive, false), Ct);
        var rider = await api.NewMemberAsync();

        var clubs = await ListAsync(rider.Client, "club");

        Assert.Equal(shown, Assert.Single(clubs).Id);
    }

    [Fact]
    public async Task NearbyClubs_ShouldBeRefused_WhenTheRiderIsAlreadyInAClub()
    {
        await using var api = await StartAsync();
        var (owner, _) = await StartClubAsync(api, "Mine");

        Assert.Equal(HttpStatusCode.Conflict, (await BrowseAsync(owner.Client)).StatusCode);
    }

    [Fact]
    public async Task StartClub_ShouldStoreWhatTheClubSays_WhenTheRequestCarriesIt()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Stored Club", JoinPolicies.Code, "track", "Velodromo Vigorelli");

        await using var scope = api.Services.CreateAsyncScope();
        var club = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Clubs.AsNoTracking().SingleAsync(c => c.Id == id, Ct);
        Assert.Equal("track", club.PrimaryDiscipline);
        Assert.Equal("Velodromo Vigorelli", club.HomeBase);
        Assert.Equal(JoinPolicies.Code, club.JoinPolicy);
    }

    [Fact]
    public async Task StartClub_ShouldTakeRequestsAndSayNothingElse_WhenTheRequestOmitsTheNewFields()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Old Phone Club");

        await using var scope = api.Services.CreateAsyncScope();
        var club = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Clubs.AsNoTracking().SingleAsync(c => c.Id == id, Ct);
        Assert.Equal(JoinPolicies.Request, club.JoinPolicy);
        Assert.Null(club.PrimaryDiscipline);
        Assert.Null(club.HomeBase);
    }

    [Theory]
    [InlineData("Sprint", null, null)]
    [InlineData(null, "closed", null)]
    [InlineData(null, null, "very long")]
    public async Task StartClub_ShouldBeRefused_WhenTheNewFieldsAreInvalid(string? discipline, string? policy, string? homeBase)
    {
        await using var api = await StartAsync();
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club", new StartClubRequest
        {
            Name = "Refused Club",
            IsDiscoverable = false,
            PrimaryDiscipline = discipline,
            JoinPolicy = policy,
            HomeBase = homeBase == "very long" ? new string('x', 101) : homeBase,
        }, Ct);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Null((await rider.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club);
    }

    [Fact]
    public async Task JoinOpenClub_ShouldAdmitTheRider_WhenTheClubIsOpen()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Open Club", JoinPolicies.Open);
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var mine = (await response.Content.ReadFromJsonAsync<MyClubResponse>(Ct))!.Club!;
        Assert.Equal(id, mine.Id);
        Assert.Equal(ClubRoles.Member, mine.MyRole);
        Assert.Null(mine.JoinCode);
        var again = await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct);
        Assert.Equal(HttpStatusCode.Conflict, again.StatusCode);
        Assert.Equal("already_in_club", await ClubPlanTests.CodeAsync(again));
        Assert.Contains("already in a club", await again.Content.ReadAsStringAsync(Ct));
    }

    [Theory]
    [InlineData(JoinPolicies.Request, true)]
    [InlineData(JoinPolicies.Code, true)]
    [InlineData(JoinPolicies.Open, false)]
    public async Task JoinOpenClub_ShouldAnswerNotFound_WhenTheClubIsNotOpenToBrowsers(string policy, bool discoverable)
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Closed Club", policy, discoverable: discoverable);
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
        Assert.Null((await rider.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club);
    }

    [Fact]
    public async Task JoinOpenClub_ShouldKeepToThePlan_WhenTheClubIsFull()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Full Open Club", JoinPolicies.Open);
        await using (var scope = api.Services.CreateAsyncScope())
            await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Clubs
                .Where(c => c.Id == id).ExecuteUpdateAsync(s => s.SetProperty(c => c.MemberLimit, 1), Ct);
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct);

        Assert.Equal(HttpStatusCode.Conflict, response.StatusCode);
        Assert.Equal("club_full", await ClubPlanTests.CodeAsync(response));
        Assert.Null((await rider.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club);
    }

    [Fact]
    public async Task JoinOpenClub_ShouldEndTheRidersOpenAsk_WhenTheyJoinAnotherClub()
    {
        await using var api = await StartAsync();
        var (_, asked) = await StartClubAsync(api, "Asked Club");
        var (_, open) = await StartClubAsync(api, "Walk In Club", JoinPolicies.Open);
        var rider = await api.NewMemberAsync();
        (await rider.Client.PostAsJsonAsync("/api/v1/club/join-request", new RequestToJoinRequest { ClubId = asked }, Ct)).EnsureSuccessStatusCode();

        (await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = open }, Ct)).EnsureSuccessStatusCode();

        Assert.Null((await rider.Client.GetFromJsonAsync<MyJoinRequestResponse>("/api/v1/club/join-request", Ct))!.Request);
    }

    [Theory]
    [InlineData(JoinPolicies.Open)]
    [InlineData(JoinPolicies.Code)]
    public async Task RequestToJoin_ShouldAnswerNotFound_WhenTheClubDoesNotTakeRequests(string policy)
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "No Requests", policy);
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club/join-request", new RequestToJoinRequest { ClubId = id }, Ct);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task JoinClub_ShouldAdmitTheRider_WhenTheClubIsCodeOnly()
    {
        await using var api = await StartAsync();
        var (owner, id) = await StartClubAsync(api, "Code Club", JoinPolicies.Code);
        var code = (await owner.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.JoinCode!;
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync("/api/v1/club/join", new JoinClubRequest { Code = code }, Ct);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal(id, (await response.Content.ReadFromJsonAsync<MyClubResponse>(Ct))!.Club!.Id);
    }

    [Fact]
    public async Task ClubTable_ShouldRefuseValuesOutsideTheLists_WhenWrittenStraightToTheDatabase()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Constrained Club");
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();

        await Assert.ThrowsAsync<PostgresException>(() =>
            db.Database.ExecuteSqlAsync($"UPDATE clubs.clubs SET join_policy = 'closed' WHERE id = {id}", Ct));
        await Assert.ThrowsAsync<PostgresException>(() =>
            db.Database.ExecuteSqlAsync($"UPDATE clubs.clubs SET primary_discipline = 'sprint' WHERE id = {id}", Ct));
        await Assert.ThrowsAsync<PostgresException>(() =>
            db.Database.ExecuteSqlAsync($"UPDATE clubs.clubs SET home_base = '   ' WHERE id = {id}", Ct));
        await Assert.ThrowsAsync<PostgresException>(() =>
            db.Database.ExecuteSqlAsync($"UPDATE clubs.clubs SET join_policy = NULL WHERE id = {id}", Ct));
    }

    [Fact]
    public async Task Migration_ShouldKeepEveryClubTakingRequests_WhenUpgradingFromBeforeTheBrowseFields()
    {
        var connection = await postgres.CreateEmptyDatabaseAsync();
        try
        {
            var options = new DbContextOptionsBuilder<VelomineDbContext>().UseNpgsql(connection).Options;
            await using var db = new VelomineDbContext(options);
            var migrator = db.Database.GetService<IMigrator>();

            await migrator.MigrateAsync(BeforeBrowseFields, Ct);
            var owner = new User
            {
                UserName = "old@test.local",
                Email = "old@test.local",
                DisplayName = "Old Owner",
                IsApproved = true,
                CreatedAt = DateTimeOffset.UnixEpoch,
            };
            db.Users.Add(owner);
            await db.SaveChangesAsync(Ct);
            var club = Guid.NewGuid();
            await db.Database.ExecuteSqlAsync($"""
                INSERT INTO clubs.clubs (id, name, join_code, is_active, is_discoverable, latitude, longitude, created_at, created_by)
                VALUES ({club}, 'Old Club', 'OLDCODE1', true, true, 45.0, 9.0, now(), {owner.Id})
                """, Ct);

            await migrator.MigrateAsync(cancellationToken: Ct);

            var row = await db.Clubs.AsNoTracking().SingleAsync(c => c.Id == club, Ct);
            Assert.Equal(JoinPolicies.Request, row.JoinPolicy);
            Assert.Null(row.PrimaryDiscipline);
            Assert.Null(row.HomeBase);
            Assert.True(row.IsDiscoverable);
        }
        finally
        {
            await postgres.DropDatabaseAsync(connection);
        }
    }

    private static Task<HttpResponseMessage> UpdateDetailsAsync(HttpClient client, string policy, string? discipline = null, string? homeBase = null) =>
        client.PutAsJsonAsync(
            "/api/v1/club/details",
            new UpdateClubDetailsRequest { JoinPolicy = policy, PrimaryDiscipline = discipline, HomeBase = homeBase },
            Ct);

    [Fact]
    public async Task UpdateClubDetails_ShouldChangeTheThreeFieldsForEveryMember_WhenTheOwnerSavesThem()
    {
        await using var api = await StartAsync();
        var (owner, id) = await StartClubAsync(api, "Editable Club", JoinPolicies.Request, "road", "Old town");
        var code = (await owner.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.JoinCode!;
        var member = await api.NewMemberAsync();
        (await member.Client.PostAsJsonAsync("/api/v1/club/join", new JoinClubRequest { Code = code }, Ct)).EnsureSuccessStatusCode();

        var response = await UpdateDetailsAsync(owner.Client, JoinPolicies.Open, "mountain", " New town ");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var seen = (await member.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!;
        Assert.Equal(id, seen.Id);
        Assert.Equal("New town", seen.HomeBase);
        Assert.Equal("mountain", seen.PrimaryDiscipline);
        Assert.Equal(JoinPolicies.Open, seen.JoinPolicy);

        var cleared = (await (await UpdateDetailsAsync(owner.Client, JoinPolicies.Code)).Content.ReadFromJsonAsync<MyClubResponse>(Ct))!.Club!;
        Assert.Null(cleared.HomeBase);
        Assert.Null(cleared.PrimaryDiscipline);
        Assert.Equal(JoinPolicies.Code, cleared.JoinPolicy);
    }

    [Fact]
    public async Task UpdateClubDetails_ShouldBeRefused_WhenTheCallerIsNotAnOwnerOrHasNoClub()
    {
        await using var api = await StartAsync();
        var (owner, _) = await StartClubAsync(api, "Owned Club");
        var code = (await owner.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.JoinCode!;
        var rider = await api.NewMemberAsync();
        (await rider.Client.PostAsJsonAsync("/api/v1/club/join", new JoinClubRequest { Code = code }, Ct)).EnsureSuccessStatusCode();
        var nobody = await api.NewMemberAsync();

        Assert.Equal(HttpStatusCode.Forbidden, (await UpdateDetailsAsync(rider.Client, JoinPolicies.Code)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await UpdateDetailsAsync(nobody.Client, JoinPolicies.Code)).StatusCode);
        Assert.Equal(JoinPolicies.Request, (await owner.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.JoinPolicy);
    }

    [Fact]
    public async Task UpdateClubDetails_ShouldOnlyChangeTheCallersClub_WhenAnotherClubExists()
    {
        await using var api = await StartAsync();
        var (first, _) = await StartClubAsync(api, "First Club", JoinPolicies.Request, "road", "First town");
        var (second, _) = await StartClubAsync(api, "Second Club", JoinPolicies.Request, "gravel", "Second town");

        (await UpdateDetailsAsync(second.Client, JoinPolicies.Code, "track", "Elsewhere")).EnsureSuccessStatusCode();

        var untouched = (await first.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!;
        Assert.Equal("First town", untouched.HomeBase);
        Assert.Equal("road", untouched.PrimaryDiscipline);
        Assert.Equal(JoinPolicies.Request, untouched.JoinPolicy);
    }

    [Theory]
    [InlineData("closed", null, null)]
    [InlineData("code", "sprint", null)]
    [InlineData("code", null, "very long")]
    public async Task UpdateClubDetails_ShouldBeRefused_WhenAValueIsInvalid(string policy, string? discipline, string? homeBase)
    {
        await using var api = await StartAsync();
        var (owner, _) = await StartClubAsync(api, "Strict Club");

        var response = await UpdateDetailsAsync(owner.Client, policy, discipline, homeBase == "very long" ? new string('x', 101) : homeBase);

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal(JoinPolicies.Request, (await owner.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.JoinPolicy);
    }

    [Fact]
    public async Task UpdateClubDetails_ShouldLeaveWaitingRequestsAnswerable_WhenThePolicyMovesAwayFromRequest()
    {
        await using var api = await StartAsync();
        var (owner, id) = await StartClubAsync(api, "Moving Policy");
        var asker = await api.NewMemberAsync();
        (await asker.Client.PostAsJsonAsync("/api/v1/club/join-request", new RequestToJoinRequest { ClubId = id }, Ct)).EnsureSuccessStatusCode();

        (await UpdateDetailsAsync(owner.Client, JoinPolicies.Code)).EnsureSuccessStatusCode();

        var waiting = Assert.Single((await owner.Client.GetFromJsonAsync<JoinRequestsResponse>("/api/v1/club/join-requests", Ct))!.Requests);
        Assert.Equal(HttpStatusCode.NoContent, (await owner.Client.PostAsync($"/api/v1/club/join-requests/{waiting.Id}/approve", null, Ct)).StatusCode);
        Assert.Equal(id, (await asker.Client.GetFromJsonAsync<MyClubResponse>("/api/v1/club", Ct))!.Club!.Id);
    }

    [Fact]
    public async Task JoinOpenClub_ShouldNotifyTheOwner_WhenSomeoneJoins()
    {
        await using var api = await StartAsync();
        var (owner, id) = await StartClubAsync(api, "Notified Club", JoinPolicies.Open);
        var rider = await api.NewMemberAsync("Ada Rider");

        (await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct)).EnsureSuccessStatusCode();

        var notes = (await owner.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!;
        Assert.Contains(notes.Notifications, n => n.Type == NotificationTypes.ClubJoinedOpen && n.Subject == "Ada Rider");
        var riderNotes = (await rider.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!;
        Assert.DoesNotContain(riderNotes.Notifications, n => n.Type == NotificationTypes.ClubJoinedOpen);
    }

    [Fact]
    public async Task JoinOpenClub_ShouldNotNotifyAnotherClubsOwner_WhenSomeoneJoins()
    {
        await using var api = await StartAsync();
        var (_, id) = await StartClubAsync(api, "Joined Club", JoinPolicies.Open);
        var (other, _) = await StartClubAsync(api, "Other Club", JoinPolicies.Open);
        var rider = await api.NewMemberAsync();

        (await rider.Client.PostAsJsonAsync("/api/v1/club/join-open", new JoinOpenClubRequest { ClubId = id }, Ct)).EnsureSuccessStatusCode();

        var notes = (await other.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!;
        Assert.DoesNotContain(notes.Notifications, n => n.Type == NotificationTypes.ClubJoinedOpen);
    }

    [Theory]
    [InlineData("en", "Ada joined your club.")]
    [InlineData("it", "Ada è entrato nel tuo club.")]
    public void NotificationText_ShouldSayWhoJoined_WhenAnOpenClubTakesSomeone(string language, string expected)
    {
        using var _ = EmailLanguage.Use(language);

        var sentence = NotificationText.Sentence(new Notification { Type = NotificationTypes.ClubJoinedOpen, Subject = "Ada" });

        Assert.Equal(expected, sentence);
    }

    [Fact]
    public async Task NearbyClubs_ShouldListOnlyThatDiscipline_WhenFilteringByDiscipline()
    {
        await using var api = await StartAsync();
        var (_, gravel) = await StartClubAsync(api, "Gravel Club", discipline: "gravel");
        await StartClubAsync(api, "Road Club", discipline: "road");
        await StartClubAsync(api, "Undecided Club");
        var rider = await api.NewMemberAsync();

        var response = await rider.Client.PostAsJsonAsync(
            "/api/v1/club/nearby",
            new NearbyClubsRequest { Latitude = 45.4642, Longitude = 9.19, RadiusKm = 50, Discipline = "gravel" },
            Ct);

        Assert.Equal(gravel, Assert.Single((await response.Content.ReadFromJsonAsync<NearbyClubsResponse>(Ct))!.Clubs).Id);
        Assert.Equal(3, (await ListAsync(rider.Client)).Length);
        var bad = await rider.Client.PostAsJsonAsync(
            "/api/v1/club/nearby",
            new NearbyClubsRequest { Latitude = 45.4642, Longitude = 9.19, RadiusKm = 50, Discipline = "sprint" },
            Ct);
        Assert.Equal(HttpStatusCode.BadRequest, bad.StatusCode);
    }
}
