using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>Reporting a shared route, and hiding it from the people it was shared with. Each test has a server of its own.</summary>
public sealed class RouteModerationTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private static Task<HttpResponseMessage> ReportAsync(TestMember who, Guid routeId, string reason = "Wrong place") =>
        who.Client.PostAsJsonAsync($"/api/v1/routes/{routeId}/report", new ReportRouteRequest { Id = routeId, Reason = reason }, Ct);

    private static async Task<ReportedRouteResponse[]> ReportsAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<ReportedRoutesResponse>("/api/v1/routes/reports", Ct))!.Routes;

    private static async Task<HttpClient> ServerAdminAsync(TestApi api) =>
        await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);

    [Fact]
    public async Task ReportRoute_ShouldKeepOneReport_WhenTheSameRiderReportsTwice()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));

        Assert.Equal(HttpStatusCode.NoContent, (await ReportAsync(world.Coach, route.Id, "Wrong place")).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await ReportAsync(world.Coach, route.Id, "Something else")).StatusCode);

        await using var scope = api.Services.CreateAsyncScope();
        var reports = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteReports.ToListAsync(Ct);
        Assert.Equal("Wrong place", Assert.Single(reports).Reason);
    }

    [Fact]
    public async Task ReportRoute_ShouldAnswerNotFound_WhenTheRiderCannotSeeTheRoute()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var club = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));
        var mine = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "only_me"));

        Assert.Equal(HttpStatusCode.NotFound, (await ReportAsync(world.OtherRider, club.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await ReportAsync(world.Loner, club.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await ReportAsync(world.Coach, mine.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await ReportAsync(world.Rider, club.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await ReportAsync(world.Coach, club.Id, " ")).StatusCode);
    }

    [Fact]
    public async Task ReportRoute_ShouldAcceptAReportFromAnyRider_WhenTheRouteIsSharedWithEveryone()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));

        Assert.Equal(HttpStatusCode.NoContent, (await ReportAsync(world.Loner, route.Id)).StatusCode);

        var admin = await ServerAdminAsync(api);
        var reported = Assert.Single(await ReportsAsync(admin));
        Assert.Equal((route.Id, 1, "Wrong place"), (reported.RouteId, reported.ReportCount, reported.Reasons[0]));
    }

    [Fact]
    public async Task ListRouteReports_ShouldShowEachModeratorOnlyTheirOwnScope_WhenRoutesAreReported()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var club = await CreateRouteAsync(world.Rider.Client, LineRequest("For the club", audience: "club"));
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));
        (await ReportAsync(world.Coach, club.Id, "Private road")).EnsureSuccessStatusCode();
        (await ReportAsync(world.Coach, wide.Id, "Spam")).EnsureSuccessStatusCode();
        var admin = await ServerAdminAsync(api);

        var clubAdmin = await ReportsAsync(world.Owner.Client);
        var otherClubAdmin = await ReportsAsync(world.OtherOwner.Client);
        var serverAdmin = await ReportsAsync(admin);

        Assert.Equal(club.Id, Assert.Single(clubAdmin).RouteId);
        Assert.Equal("Private road", clubAdmin[0].Reasons[0]);
        Assert.Empty(otherClubAdmin);
        Assert.Equal(wide.Id, Assert.Single(serverAdmin).RouteId);
        // A coach or an ordinary rider moderates nothing.
        Assert.Empty(await ReportsAsync(world.Coach.Client));
        Assert.Empty(await ReportsAsync(world.Loner.Client));
    }

    [Fact]
    public async Task HideRoute_ShouldHideItFromTheClubOnly_WhenTheClubAdminHidesIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));

        Assert.Equal(HttpStatusCode.NoContent, (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).StatusCode);

        // Absent for everyone but the owner: lists, and by address.
        Assert.Equal(HttpStatusCode.NotFound, (await world.Coach.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Empty((await world.Coach.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes);
        Assert.Equal(HttpStatusCode.NotFound, (await world.Owner.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        // The owner still has it and sees who hid it.
        var own = await world.Rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct);
        Assert.Equal("club", own!.HiddenBy);
        var mine = Assert.Single((await world.Rider.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes/mine", Ct))!.Routes);
        Assert.Equal("club", mine.HiddenBy);
        await using var scope = api.Services.CreateAsyncScope();
        Assert.True(await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Routes.AnyAsync(r => r.Id == route.Id, Ct));
    }

    [Fact]
    public async Task HideRoute_ShouldAnswerNotFound_WhenTheCallerModeratesAnotherScope()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var club = await CreateRouteAsync(world.Rider.Client, LineRequest("For the club", audience: "club"));
        var wide = await CreateRouteAsync(world.Rider.Client, LineRequest("For everyone", audience: "everyone"));
        var only = await CreateRouteAsync(world.Rider.Client, LineRequest("Mine", audience: "only_me"));
        var admin = await ServerAdminAsync(api);

        async Task<HttpStatusCode> HideAsync(HttpClient client, Guid id) => (await client.PostAsync($"/api/v1/routes/{id}/hide", null, Ct)).StatusCode;

        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(world.OtherOwner.Client, club.Id));
        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(world.Coach.Client, club.Id));
        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(world.Owner.Client, wide.Id));
        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(admin, club.Id));
        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(world.Owner.Client, only.Id));
        Assert.Equal(HttpStatusCode.NotFound, await HideAsync(admin, only.Id));
        // Nothing changed.
        Assert.Equal(HttpStatusCode.OK, (await world.Coach.Client.GetAsync($"/api/v1/routes/{club.Id}", Ct)).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, await HideAsync(admin, wide.Id));
        Assert.Equal(HttpStatusCode.NotFound, (await world.Loner.Client.GetAsync($"/api/v1/routes/{wide.Id}", Ct)).StatusCode);
        Assert.DoesNotContain((await world.Loner.Client.GetFromJsonAsync<RouteListResponse>("/api/v1/routes", Ct))!.Routes, r => r.Id == wide.Id);
        var own = await world.Rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{wide.Id}", Ct);
        Assert.Equal("server", own!.HiddenBy);
    }

    [Fact]
    public async Task ShowRoute_ShouldBringItBack_WhenTheModeratorWhoHidItShowsIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));
        var admin = await ServerAdminAsync(api);
        (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).EnsureSuccessStatusCode();

        // Another club's admin and the server's admin cannot undo a club admin's decision.
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherOwner.Client.DeleteAsync($"/api/v1/routes/{route.Id}/hide", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await admin.DeleteAsync($"/api/v1/routes/{route.Id}/hide", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await world.Coach.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        // The hidden route is still in the club admin's reports list, so they can show it.
        Assert.Equal(route.Id, Assert.Single(await ReportsAsync(world.Owner.Client)).RouteId);

        Assert.Equal(HttpStatusCode.NoContent, (await world.Owner.Client.DeleteAsync($"/api/v1/routes/{route.Id}/hide", Ct)).StatusCode);

        Assert.Equal(HttpStatusCode.OK, (await world.Coach.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
        Assert.Null((await world.Rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct))!.HiddenBy);
    }

    [Fact]
    public async Task HideRoute_ShouldNotifyTheOwner_WhenTheRouteIsHiddenAndShownAgain()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest("Lake loop", audience: "club"));

        (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).EnsureSuccessStatusCode();
        (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).EnsureSuccessStatusCode();
        (await world.Owner.Client.DeleteAsync($"/api/v1/routes/{route.Id}/hide", Ct)).EnsureSuccessStatusCode();

        var notes = (await world.Rider.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!.Notifications;
        // Hiding twice is one decision, so one notification.
        Assert.Equal(["route_hidden", "route_shown"], notes.Where(n => n.Type.StartsWith("route_", StringComparison.Ordinal)).Select(n => n.Type).Order());
        Assert.All(notes.Where(n => n.Type.StartsWith("route_", StringComparison.Ordinal)), n => Assert.Equal("Lake loop", n.Subject));
        // Nobody else is told.
        Assert.DoesNotContain((await world.Coach.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!.Notifications, n => n.Type.StartsWith("route_", StringComparison.Ordinal));
    }

    [Fact]
    public async Task SetRouteAudience_ShouldRefuseSharingAgain_WhenAnAdminHidTheRoute()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));
        (await world.Owner.Client.PostAsync($"/api/v1/routes/{route.Id}/hide", null, Ct)).EnsureSuccessStatusCode();

        var wider = await world.Rider.Client.PutAsJsonAsync($"/api/v1/routes/{route.Id}/audience", new SetRouteAudienceRequest { Id = route.Id, Audience = "everyone" }, Ct);
        var withdraw = await world.Rider.Client.PutAsJsonAsync($"/api/v1/routes/{route.Id}/audience", new SetRouteAudienceRequest { Id = route.Id, Audience = "only_me" }, Ct);

        Assert.Equal(HttpStatusCode.Conflict, wider.StatusCode);
        Assert.Equal(HttpStatusCode.OK, withdraw.StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await world.OtherRider.Client.GetAsync($"/api/v1/routes/{route.Id}", Ct)).StatusCode);
    }

    [Fact]
    public async Task DeleteMyAccount_ShouldRemoveTheReportsTheyMade_WhenTheReporterIsDeleted()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "club"));
        (await ReportAsync(world.Coach, route.Id)).EnsureSuccessStatusCode();
        var link = (await (await world.Coach.Client.PostAsync("/api/v1/accounts/me/export-link", null, Ct)).Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!;
        var zip = new System.IO.Compression.ZipArchive(await (await api.CreateClient().GetAsync(link.Path, Ct)).Content.ReadAsStreamAsync(Ct));
        var exported = await new StreamReader(zip.GetEntry("route-reports.json")!.Open()).ReadToEndAsync(Ct);
        Assert.Contains("Wrong place", exported);

        (await world.Coach.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct)).EnsureSuccessStatusCode();

        await using var scope = api.Services.CreateAsyncScope();
        Assert.False(await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteReports.AnyAsync(Ct));
        Assert.Empty(await ReportsAsync(world.Owner.Client));
    }
}
