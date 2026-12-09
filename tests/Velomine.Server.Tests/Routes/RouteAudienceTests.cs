using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>
/// Who may see a route (only me, my club, everyone on this server). Every test has a server of its own, because a
/// route shared with everyone is visible to every rider on it and the other route tests count what they see.
/// </summary>
public sealed class RouteAudienceTests(PostgresFixture postgres)
{
    private const string BeforeAudience = "20261128220640_EnableVector";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>Whether each rider can open the route and whether it is in their shared list, in the world's order.</summary>
    private static async Task<(string Who, bool Opens, bool Lists)[]> WhoSeesAsync(RoutesTestKit.World world, Guid routeId)
    {
        var riders = new (string Who, TestMember Member)[]
        {
            ("owner of the route", world.Rider),
            ("coach of the same club", world.Coach),
            ("admin of the same club", world.Owner),
            ("rider of another club", world.OtherRider),
            ("admin of another club", world.OtherOwner),
            ("rider with no club", world.Loner),
        };
        var seen = new List<(string, bool, bool)>();
        foreach (var (who, member) in riders)
        {
            var opens = (await member.Client.GetAsync($"/api/v1/routes/{routeId}", Ct)).StatusCode == HttpStatusCode.OK;
            var listed = (await member.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes.Any(r => r.Id == routeId);
            seen.Add((who, opens, listed));
        }

        return [.. seen];
    }

    [Fact]
    public async Task GetRoute_ShouldBeInvisibleToEveryoneElse_WhenTheRouteIsOnlyMine()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "only_me"));

        var seen = await WhoSeesAsync(world, route.Id);

        // Club admins and coaches get nothing from their role.
        Assert.Equal(
            [("owner of the route", true, false), ("coach of the same club", false, false), ("admin of the same club", false, false),
             ("rider of another club", false, false), ("admin of another club", false, false), ("rider with no club", false, false)],
            seen);
        var mine = (await world.Rider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes/mine", Ct))!.Routes;
        Assert.Equal(route.Id, Assert.Single(mine).Id);
    }

    [Fact]
    public async Task GetRoute_ShouldBeVisibleToTheClubOnly_WhenTheRouteIsSharedWithTheClub()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));

        var seen = await WhoSeesAsync(world, route.Id);

        Assert.Equal(
            [("owner of the route", true, true), ("coach of the same club", true, true), ("admin of the same club", true, true),
             ("rider of another club", false, false), ("admin of another club", false, false), ("rider with no club", false, false)],
            seen);
    }

    [Fact]
    public async Task GetRoute_ShouldBeVisibleToEverySignedInRider_WhenTheRouteIsSharedWithEveryone()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));

        var seen = await WhoSeesAsync(world, route.Id);

        Assert.All(seen, s => Assert.True(s.Opens && s.Lists, $"{s.Who} could not see a route shared with everyone."));
        // Nobody outside the server: an anonymous caller is not let in.
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        // It is in the owner's own list too, and in nobody else's.
        Assert.Empty((await world.Coach.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes/mine", Ct))!.Routes);
    }

    [Fact]
    public async Task GetRoute_ShouldShowTheOwnersDisplayNameAndNoEmailAddress_WhenTheRouteIsShared()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));

        var detail = await world.Loner.Client.GetStringAsync($"/api/v1/routes/{route.Id}", Ct);
        var list = await world.OtherRider.Client.GetStringAsync("/api/v1/routes", Ct);

        Assert.Contains("Rita Rider", detail);
        Assert.Contains("Rita Rider", list);
        Assert.DoesNotContain(world.Rider.Email, detail);
        Assert.DoesNotContain(world.Rider.Email, list);
        Assert.DoesNotContain("@", detail);
        Assert.DoesNotContain("@", list);
    }

    [Fact]
    public async Task SetRouteAudience_ShouldChangeWhoSeesIt_WhenTheOwnerChangesIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "only_me"));

        async Task<RouteSummaryResponse> SetAsync(string audience)
        {
            var response = await world.Rider.Client.PutAsJsonAsync(
                $"/api/v1/routes/{route.Id}/audience", new SetRouteAudienceRequest { Id = route.Id, Audience = audience }, Ct);
            Assert.Equal(HttpStatusCode.OK, response.StatusCode);
            return (await response.Content.ReadFromJsonAsync<RouteSummaryResponse>(Ct))!;
        }

        Assert.Equal("club", (await SetAsync("club")).Audience);
        Assert.Equal(HttpStatusCode.OK, (await world.Coach.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);

        var wide = await SetAsync("everyone");
        Assert.True(wide.IsShared);
        Assert.Equal(HttpStatusCode.OK, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);

        // Withdrawing keeps the route with its owner.
        var withdrawn = await SetAsync("only_me");
        Assert.False(withdrawn.IsShared);
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await world.Coach.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await world.Rider.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Equal(route.Id, Assert.Single((await world.Rider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes/mine", Ct))!.Routes).Id);
    }

    [Fact]
    public async Task SetRouteAudience_ShouldRefuse_WhenTheCallerIsNotTheOwnerOrHasNoClub()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var shared = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));
        var lonersOwn = await CreateRouteAsync(world.Loner.Client, LineRequest(audience: "only_me"));
        static SetRouteAudienceRequest To(Guid id, string audience) => new() { Id = id, Audience = audience };

        // A club admin can see the route, and may not change what its owner decided.
        Assert.Equal(HttpStatusCode.Forbidden, (await world.Owner.Client.PutAsJsonAsync($"/api/v1/routes/{shared.Id}/audience", To(shared.Id, "everyone"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await world.Coach.Client.PutAsJsonAsync($"/api/v1/routes/{shared.Id}/audience", To(shared.Id, "only_me"), Ct)).StatusCode);
        // Another club cannot see it, so it does not exist to them.
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherRider.Client.PutAsJsonAsync($"/api/v1/routes/{shared.Id}/audience", To(shared.Id, "everyone"), Ct)).StatusCode);
        // The club needs a club; an unknown audience is refused.
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Loner.Client.PutAsJsonAsync($"/api/v1/routes/{lonersOwn.Id}/audience", To(lonersOwn.Id, "club"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await world.Rider.Client.PutAsJsonAsync($"/api/v1/routes/{shared.Id}/audience", To(shared.Id, "friends"), Ct)).StatusCode);

        // The loner can share with everyone, which needs no club.
        Assert.Equal(HttpStatusCode.OK, (await world.Loner.Client.PutAsJsonAsync($"/api/v1/routes/{lonersOwn.Id}/audience", To(lonersOwn.Id, "everyone"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{lonersOwn.Id}", Ct)).StatusCode);
        Assert.Equal("club", (await world.Rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{shared.Id}", Ct))!.Audience);
    }

    [Fact]
    public async Task UnshareRoute_ShouldLeaveARouteSharedWithEveryone_WhenTheClubOwnerRemovesIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));

        // A club admin moderates what is shared with their club, not what is shared with everyone.
        Assert.Equal(HttpStatusCode.Forbidden, (await world.Owner.Client.DeleteAsync($"/api/v1/routes/{wide.Id}/share", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{wide.Id}", Ct)).StatusCode);
    }

    [Fact]
    public async Task GetRoute_ShouldNotWriteToTheSharingLog_WhenARiderOpensASharedRoute()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var club = await CreateRouteAsync(world.Rider.Client, LineRequest("For the club", audience: "club"));
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));

        (await world.Coach.Client.GetAsync($"/api/v1/routes/{club.Id}", Ct)).EnsureSuccessStatusCode();
        (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{wide.Id}", Ct)).EnsureSuccessStatusCode();
        (await world.Loner.Client.GetAsync("/api/v1/routes", Ct)).EnsureSuccessStatusCode();

        // A shared route is public to its audience; the log is for a coach's or club's view of a member's own data.
        await using var scope = api.Services.CreateAsyncScope();
        Assert.False(await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().ShareViews.AnyAsync(Ct));
    }

    [Fact]
    public async Task LeaveClub_ShouldKeepTheEveryoneShare_WhenTheOwnerLeavesTheirClub()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var club = await CreateRouteAsync(world.Rider.Client, LineRequest("For the club", audience: "club"));
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));

        (await world.Rider.Client.PostAsync("/api/v1/club/leave", null, Ct)).EnsureSuccessStatusCode();

        Assert.Equal(HttpStatusCode.NotFound, (await world.Coach.Client.GetAsync($"/api/v1/routes/{club.Id}", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await world.Coach.Client.GetAsync($"/api/v1/routes/{wide.Id}", Ct)).StatusCode);
        var mine = (await world.Rider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes/mine", Ct))!.Routes;
        Assert.Equal("only_me", mine.Single(r => r.Id == club.Id).Audience);
        Assert.Equal("everyone", mine.Single(r => r.Id == wide.Id).Audience);
    }

    [Fact]
    public async Task DeleteMyAccount_ShouldRemoveTheSharedRoutesFromOtherRidersViews_WhenTheOwnerIsDeleted()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));
        await CreateRouteAsync(world.Rider.Client, LineRequest("For the club", audience: "club"));
        Assert.Single((await world.OtherRider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes);

        (await world.Rider.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct)).EnsureSuccessStatusCode();

        Assert.Empty((await world.OtherRider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes);
        Assert.Empty((await world.Coach.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes);
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{wide.Id}", Ct)).StatusCode);
    }

    [Fact]
    public async Task AccountExport_ShouldCarryTheAudience_WhenTheMemberHasRoutes()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));

        var link = (await (await world.Rider.Client.PostAsync("/api/v1/accounts/me/export-link", null, Ct)).Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!;
        var zip = new System.IO.Compression.ZipArchive(await (await api.CreateClient().GetAsync(link.Path, Ct)).Content.ReadAsStreamAsync(Ct));
        var json = System.Text.Json.JsonDocument.Parse(await new StreamReader(zip.GetEntry("routes.json")!.Open()).ReadToEndAsync(Ct)).RootElement;

        Assert.Equal("everyone", json[0].GetProperty("audience").GetString());
    }

    [Fact]
    public async Task Routes_ShouldKeepWorkingAsClubRoutes_WhenUpgradingFromTheMigrationBeforeAudiences()
    {
        var connection = await postgres.CreateEmptyDatabaseAsync();
        try
        {
            var options = new DbContextOptionsBuilder<VelomineDbContext>().UseNpgsql(connection).Options;
            await using var db = new VelomineDbContext(options);
            var migrator = db.Database.GetService<IMigrator>();

            // The database as the release before this one left it: one route in a club's library, one kept private.
            await migrator.MigrateAsync(BeforeAudience, Ct);
            var user = new User
            {
                UserName = "audience@test.local",
                Email = "audience@test.local",
                DisplayName = "Audience Rider",
                IsApproved = true,
                CreatedAt = DateTimeOffset.UnixEpoch,
            };
            db.Users.Add(user);
            await db.SaveChangesAsync(Ct);
            // In SQL: the model has columns the old schema does not.
            var club = new { Id = Guid.NewGuid() };
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"INSERT INTO clubs.clubs (id, name, join_code, is_active, is_discoverable, created_at, created_by) VALUES ({club.Id}, 'Old club', 'OLDCLUB1', true, false, now(), {user.Id})",
                Ct);
            var shared = Guid.NewGuid();
            var kept = Guid.NewGuid();
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"INSERT INTO routes.routes (id, user_id, club_id, name, surface, distance_m, created_at) VALUES ({shared}, {user.Id}, {club.Id}, 'Shared', 'road', 5000, now())",
                Ct);
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"INSERT INTO routes.routes (id, user_id, club_id, name, surface, distance_m, created_at) VALUES ({kept}, {user.Id}, NULL, 'Kept', 'road', 5000, now())",
                Ct);

            await migrator.MigrateAsync(cancellationToken: Ct);

            var audiences = await db.Routes.AsNoTracking().ToDictionaryAsync(r => r.Id, r => r.Audience, Ct);
            Assert.Equal("club", audiences[shared]);
            Assert.Equal("only_me", audiences[kept]);
        }
        finally
        {
            await postgres.DropDatabaseAsync(connection);
        }
    }
}
