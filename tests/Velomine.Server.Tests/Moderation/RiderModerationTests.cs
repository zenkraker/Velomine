using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Moderation;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Sharing;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Moderation;

/// <summary>Blocking a rider, and reporting one to the server's admins. Each test has a server of its own.</summary>
public sealed class RiderModerationTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private static Task<HttpResponseMessage> BlockAsync(TestMember who, Guid riderId) =>
        who.Client.PutAsync($"/api/v1/riders/{riderId}/block", null, Ct);

    private static Task<HttpResponseMessage> ReportAsync(TestMember who, Guid riderId, string reason = "Rude name") =>
        who.Client.PostAsJsonAsync($"/api/v1/riders/{riderId}/report", new ReportRiderRequest { Id = riderId, Reason = reason }, Ct);

    private static async Task<HttpStatusCode> OpenAsync(TestMember who, string path) =>
        (await who.Client.GetAsync($"/api/v1/{path}", Ct)).StatusCode;

    private static async Task<BlockedRiderResponse[]> BlockedAsync(TestMember who) =>
        (await who.Client.GetFromJsonAsync<BlockedRidersResponse>("/api/v1/riders/blocked", Ct))!.Riders;

    private static async Task<ReportedRiderResponse[]> ReportsAsync(HttpClient admin) =>
        (await admin.GetFromJsonAsync<ReportedRidersResponse>("/api/v1/admin/rider-reports", Ct))!.Riders;

    [Fact]
    public async Task BlockRider_ShouldHideSharedRoutesBothWays_UntilTheBlockIsTakenBack()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var riders = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));
        var loners = await CreateRouteAsync(world.Loner.Client, LineRequest(audience: "everyone"));

        // The two are in no club together: a shared route is how they met.
        Assert.Equal(HttpStatusCode.NoContent, (await BlockAsync(world.Loner, world.Rider.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await BlockAsync(world.Loner, world.Rider.Id)).StatusCode);

        Assert.Equal(HttpStatusCode.NotFound, await OpenAsync(world.Loner, $"routes/{riders.Id}"));
        Assert.Equal(HttpStatusCode.NotFound, await OpenAsync(world.Rider, $"routes/{loners.Id}"));
        Assert.Equal(HttpStatusCode.OK, await OpenAsync(world.Coach, $"routes/{riders.Id}"));
        Assert.Equal(new BlockedRiderResponse(world.Rider.Id, "Rita Rider"), Assert.Single(await BlockedAsync(world.Loner)));
        Assert.Empty(await BlockedAsync(world.Rider));

        // The blocked rider cannot undo it, and the answer does not tell them there is one.
        Assert.Equal(HttpStatusCode.NoContent, (await world.Rider.Client.DeleteAsync($"/api/v1/riders/{world.Loner.Id}/block", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, await OpenAsync(world.Rider, $"routes/{loners.Id}"));

        Assert.Equal(HttpStatusCode.NoContent, (await world.Loner.Client.DeleteAsync($"/api/v1/riders/{world.Rider.Id}/block", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, await OpenAsync(world.Loner, $"routes/{riders.Id}"));
        Assert.Equal(HttpStatusCode.OK, await OpenAsync(world.Rider, $"routes/{loners.Id}"));
    }

    [Fact]
    public async Task BlockRider_ShouldStopTheCoachSeeingSharedData_WhenTheRiderBlocksTheirCoach()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        (await world.Rider.Client.PutAsJsonAsync("/api/v1/sharing",
            new UpdateSharingRequest { Rides = Audiences.Coaches, Analytics = Audiences.Coaches, Routes = "none", Wellbeing = "none" }, Ct)).EnsureSuccessStatusCode();
        var athlete = $"clubs/{world.Club.Id}/athletes/{world.Rider.Id}";
        Assert.Equal(HttpStatusCode.OK, await OpenAsync(world.Coach, athlete));

        (await BlockAsync(world.Rider, world.Coach.Id)).EnsureSuccessStatusCode();

        Assert.Equal(HttpStatusCode.NotFound, await OpenAsync(world.Coach, athlete));
        Assert.DoesNotContain(world.Rider.Id.ToString(), await world.Coach.Client.GetStringAsync($"/api/v1/clubs/{world.Club.Id}/athletes", Ct));
        // The club's owner was not blocked.
        Assert.Equal(HttpStatusCode.OK, await OpenAsync(world.Owner, athlete));
    }

    [Fact]
    public async Task RiderActions_ShouldAnswerNotFound_WhenTheCallerNeverMetTheRider()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);

        foreach (var id in new[] { world.OtherRider.Id, Guid.NewGuid() })
        {
            Assert.Equal(HttpStatusCode.NotFound, (await BlockAsync(world.Rider, id)).StatusCode);
            Assert.Equal(HttpStatusCode.NotFound, (await ReportAsync(world.Rider, id)).StatusCode);
        }

        Assert.Equal(HttpStatusCode.BadRequest, (await BlockAsync(world.Rider, world.Rider.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await ReportAsync(world.Rider, world.Rider.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await ReportAsync(world.Rider, world.Coach.Id, " ")).StatusCode);
    }

    [Fact]
    public async Task ReportRider_ShouldReachOnlyTheServersAdmins_UntilAnAdminClosesIt()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);

        Assert.Equal(HttpStatusCode.NoContent, (await ReportAsync(world.Rider, world.Owner.Id)).StatusCode);
        Assert.Equal(HttpStatusCode.NoContent, (await ReportAsync(world.Rider, world.Owner.Id, "Again")).StatusCode);

        // The club's owner is the one reported here, so a club role must not open the list.
        Assert.Equal(HttpStatusCode.Forbidden, await OpenAsync(world.Owner, "admin/rider-reports"));
        Assert.Equal(HttpStatusCode.Forbidden, (await world.Owner.Client.DeleteAsync($"/api/v1/admin/rider-reports/{world.Owner.Id}", Ct)).StatusCode);
        var admin = await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);
        var reported = Assert.Single(await ReportsAsync(admin));
        Assert.Equal((world.Owner.Id, "Olivia Owner", false), (reported.UserId, reported.DisplayName, reported.IsLockedOut));
        Assert.Equal(["Rude name"], reported.Reasons);
        var notes = (await admin.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!.Notifications;
        Assert.Equal("Olivia Owner", Assert.Single(notes, n => n.Type == NotificationTypes.RiderReported).Subject);

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"/api/v1/admin/rider-reports/{world.Owner.Id}", Ct)).StatusCode);
        Assert.Empty(await ReportsAsync(admin));
    }

    [Fact]
    public async Task DeleteMyAccount_ShouldRemoveBlocksAndReports_AfterTheExportListedThem()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        (await ReportAsync(world.Rider, world.Coach.Id)).EnsureSuccessStatusCode();
        (await BlockAsync(world.Rider, world.Coach.Id)).EnsureSuccessStatusCode();
        var link = (await (await world.Rider.Client.PostAsync("/api/v1/accounts/me/export-link", null, Ct)).Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!;
        var zip = new ZipArchive(await (await api.CreateClient().GetAsync(link.Path, Ct)).Content.ReadAsStreamAsync(Ct));
        async Task<string> Read(string name) => await new StreamReader(zip.GetEntry(name)!.Open()).ReadToEndAsync(Ct);
        Assert.Contains("Rude name", await Read("rider-reports.json"));
        Assert.Contains("Carlo Coach", await Read("blocked-riders.json"));

        (await world.Rider.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct)).EnsureSuccessStatusCode();

        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        Assert.False(await db.RiderBlocks.AnyAsync(Ct));
        Assert.False(await db.RiderReports.AnyAsync(Ct));
    }
}
