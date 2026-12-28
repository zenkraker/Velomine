using System.Net;
using System.Net.Http.Json;
using System.Web;
using Microsoft.AspNetCore.Authentication.OAuth;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Rides;
using static Velomine.Server.Tests.Connections.ConnectionSteps;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Connections;

public sealed class WahooConnectionTests(PostgresFixture postgres)
{
    private const string WebhookToken = "webhook-token";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private readonly FakeWahoo wahoo = new();

    private Task<TestApi> StartAsync(bool webhook = false, bool cloud = false) => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Connections:Wahoo:ClientId", "the-client");
        b.UseSetting("Velomine:Connections:Wahoo:ClientSecret", "the-secret");
        if (cloud) b.UseSetting("Velomine:Accounts:Cloud", "true");
        if (webhook) b.UseSetting("Velomine:Connections:Wahoo:WebhookToken", WebhookToken);
        b.ConfigureTestServices(s =>
        {
            s.AddHttpClient<WahooClient>().ConfigurePrimaryHttpMessageHandler(() => wahoo);
            s.Configure<OAuthOptions>(ConnectionServices.Wahoo, o => o.BackchannelHttpHandler = wahoo);
        });
    });

    private static byte[] RideOn(int day) => Fit(new FitSession(Start.AddDays(day), 120));

    [Fact]
    public async Task Connections_ShouldOfferNothing_WhenTheOperatorSetNoAppKeys()
    {
        await using var api = await TestApi.StartAsync(postgres);
        var member = await api.NewMemberClientAsync();

        Assert.Empty((await member.GetFromJsonAsync<ConnectionsResponse>("/api/v1/connections", Ct))!.Connections);
        Assert.Equal(HttpStatusCode.NotFound, (await member.PostAsync("/api/v1/connections/wahoo/start", null, Ct)).StatusCode);
    }

    [Fact]
    public async Task Connection_ShouldBringInTheWholeHistoryQuietly_WhenTheRiderApproves()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        // 32 workouts are two pages of 30: 31 without a file, and the oldest, on the second page, a ride.
        for (var id = 32; id > 1; id--) wahoo.Workouts.Add((id, null));
        wahoo.Workouts.Add((1, RideOn(0)));

        Assert.False((await StatusAsync(me.Client)).Connected);
        await ConnectAsync(me.Client);
        Assert.True((await StatusAsync(me.Client)).Importing);
        await SyncAsync(api);

        var ride = Assert.Single(await ReadRidesAsync(api, me.Id));
        Assert.Equal((RideStatus.Ready, "wahoo", "1"), (ride.Status, ride.Source, ride.SourceId));
        var status = await StatusAsync(me.Client);
        Assert.True(status is { Connected: true, Importing: false, Error: null, LastSyncAt: not null });
        Assert.DoesNotContain((await me.Client.GetFromJsonAsync<ListNotificationsResponse>("/api/v1/notifications", Ct))!.Notifications,
            n => n.Type.StartsWith("ride", StringComparison.Ordinal));

        // What the database holds is not the token.
        var stored = await DbAsync(api, db => db.ServiceConnections.AsNoTracking().SingleAsync(Ct));
        Assert.DoesNotContain("access-", stored.AccessToken);
        Assert.DoesNotContain("refresh-", stored.RefreshToken);
    }

    [Fact]
    public async Task Sync_ShouldTakeEachRideOnce_WhenTheRiderDeletedOneAndRodeAgain()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        wahoo.Workouts.Add((1, RideOn(0)));
        await ConnectAsync(me.Client);
        await SyncAsync(api);
        var first = Assert.Single(await ReadRidesAsync(api, me.Id));
        (await me.Client.DeleteAsync($"/api/v1/rides/{first.Id}", Ct)).EnsureSuccessStatusCode();

        wahoo.Workouts.Insert(0, (2, RideOn(1)));
        await SyncAsync(api); // not due yet
        Assert.Empty(await ReadRidesAsync(api, me.Id));
        await DueAsync(api);
        await SyncAsync(api);

        Assert.Equal("2", Assert.Single(await ReadRidesAsync(api, me.Id)).SourceId);
    }

    [Fact]
    public async Task Sync_ShouldLeaveNothingBehind_WhenTheWorkoutIsARun()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        wahoo.Workouts.Add((1, Bytes(Tcx("Running", 60))));
        await ConnectAsync(me.Client);

        await SyncAsync(api);

        Assert.Empty(await ReadRidesAsync(api, me.Id));
        // The file goes just after the ride does.
        string[] Files() => Directory.GetFiles(Path.Combine(api.FilesPath, "originals"), "*", SearchOption.AllDirectories);
        for (var i = 0; i < 500 && Files().Length > 0; i++) await Task.Delay(20, Ct);
        Assert.Empty(Files());
    }

    [Fact]
    public async Task Callback_ShouldConnectNobody_WhenItIsNotTheRiderWhoPressedConnect()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        var other = await api.NewMemberAsync();
        var approval = await StartApprovalAsync(me.Client);

        // Someone else signed in to the same browser, nobody signed in, and another browser.
        Assert.Equal("failed", await ReturnAsync(other.Client, approval));
        Assert.Equal("failed", await ReturnAsync(api.CreateClient(), approval));
        Assert.Equal("failed", await ReturnAsync(me.Client, approval with { Cookie = null }));
        Assert.Equal("failed", await ReturnAsync(me.Client, approval with { State = "made-up" }));
        Assert.Equal("denied", await ReturnAsync(me.Client, approval, "error=access_denied"));
        Assert.Equal("failed", await ReturnAsync(me.Client, approval, "code=wrong"));

        Assert.False((await StatusAsync(me.Client)).Connected);
        Assert.False((await StatusAsync(other.Client)).Connected);
    }

    [Fact]
    public async Task Sync_ShouldRenewTheTokenOrAskToReconnect_WhenItHasExpired()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client);
        Task Expire() => DbAsync(api, db => db.ServiceConnections.ExecuteUpdateAsync(
            s => s.SetProperty(c => c.AccessTokenExpiresAt, DateTimeOffset.UtcNow), Ct));

        await Expire();
        wahoo.Workouts.Add((1, RideOn(0)));
        await SyncAsync(api);
        Assert.Single(await ReadRidesAsync(api, me.Id));

        wahoo.WithdrawAtWahoo();
        await Expire();
        await DueAsync(api);
        await SyncAsync(api);
        Assert.Equal(ConnectionErrors.Reconnect, (await StatusAsync(me.Client)).Error);
        Assert.Null(await DbAsync(api, db => db.ServiceConnections.Select(c => c.NextCheckAt).SingleAsync(Ct)));

        // Approving again repairs the same connection, and the ride already here is not taken twice.
        await ConnectAsync(me.Client);
        await SyncAsync(api);
        Assert.Null((await StatusAsync(me.Client)).Error);
        Assert.Single(await ReadRidesAsync(api, me.Id));
    }

    [Fact]
    public async Task Sync_ShouldSayItIsUnavailableAndTryAgain_WhenWahooRefusesForNow()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client);
        wahoo.ListFailure = HttpStatusCode.TooManyRequests;

        await SyncAsync(api);

        var status = await StatusAsync(me.Client);
        Assert.Equal(ConnectionErrors.Unavailable, status.Error);
        Assert.Null(status.LastSyncAt);
        Assert.True(await DbAsync(api, db => db.ServiceConnections.AnyAsync(c => c.NextCheckAt > DateTimeOffset.UtcNow && !c.HistoryDone, Ct)));
    }

    [Fact]
    public async Task Webhook_ShouldMakeTheRiderDue_WhenTheTokenIsWahoos()
    {
        await using var api = await StartAsync(webhook: true);
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client);
        await SyncAsync(api);
        wahoo.Workouts.Add((1, RideOn(0)));
        Task<HttpResponseMessage> Hook(string token) => api.CreateClient().PostAsJsonAsync("/api/v1/connections/wahoo/webhook",
            new { event_type = "workout_summary", webhook_token = token, user = new { id = 60462 }, workout_summary = new { id = 7 } }, Ct);

        Assert.Equal(HttpStatusCode.Unauthorized, (await Hook("guess")).StatusCode);
        await SyncAsync(api);
        Assert.Empty(await ReadRidesAsync(api, me.Id));

        Assert.Equal(HttpStatusCode.OK, (await Hook(WebhookToken)).StatusCode);
        await SyncAsync(api);
        Assert.Single(await ReadRidesAsync(api, me.Id));
    }

    [Fact]
    public async Task Disconnect_ShouldRevokeAndForgetTheTokensButKeepTheRides_WhenTheRiderAsks()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        wahoo.Workouts.Add((1, RideOn(0)));
        await ConnectAsync(me.Client);
        await SyncAsync(api);
        await ReadRidesAsync(api, me.Id);

        Assert.Equal(HttpStatusCode.NoContent, (await me.Client.DeleteAsync("/api/v1/connections/wahoo", Ct)).StatusCode);

        Assert.True(wahoo.Revoked);
        Assert.False((await StatusAsync(me.Client)).Connected);
        Assert.False(await DbAsync(api, db => db.ConnectionActivities.AnyAsync(Ct)));
        Assert.Single(await ReadRidesAsync(api, me.Id));
        Assert.Equal(HttpStatusCode.NotFound, (await me.Client.DeleteAsync("/api/v1/connections/wahoo", Ct)).StatusCode);
    }

    [Fact]
    public async Task AccountDeletion_ShouldRevokeAtWahoo_WhenTheMemberIsConnected()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client);

        (await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new { password = TestApi.MemberPassword }, Ct)).EnsureSuccessStatusCode();

        Assert.True(wahoo.Revoked);
        Assert.False(await DbAsync(api, db => db.ServiceConnections.AnyAsync(Ct)));
    }

    [Fact]
    public async Task Connection_ShouldNeedTheHealthDataConsent_WhenTheServiceIsHosted()
    {
        await using var api = await StartAsync(cloud: true);
        var me = await api.NewMemberAsync();
        wahoo.Workouts.Add((1, RideOn(0)));
        Assert.Equal(HttpStatusCode.Forbidden, (await me.Client.PostAsync("/api/v1/connections/wahoo/start", null, Ct)).StatusCode);

        await SetHealthConsentAsync(me.Client, true);
        await ConnectAsync(me.Client);

        // The wording changed: nothing comes in until the rider has said yes to the new one.
        await SetConsentVersionAsync(api, me.Id, LegalConsent.HealthVersion - 1);
        await SyncAsync(api);
        Assert.Empty(await ReadRidesAsync(api, me.Id));
        await SetConsentVersionAsync(api, me.Id, LegalConsent.HealthVersion);
        await SyncAsync(api);
        Assert.Single(await ReadRidesAsync(api, me.Id));

        await SetHealthConsentAsync(me.Client, false);
        Assert.True(wahoo.Revoked);
        Assert.False((await StatusAsync(me.Client)).Connected);
        Assert.Empty(await ReadRidesAsync(api, me.Id));
    }

    private static async Task SetHealthConsentAsync(HttpClient member, bool allowed) =>
        (await member.PutAsJsonAsync("/api/v1/accounts/me/health-consent", new SetHealthConsentRequest(allowed), Ct)).EnsureSuccessStatusCode();

    private static Task SetConsentVersionAsync(TestApi api, Guid userId, int version) => DbAsync(api, db => db.Users
        .Where(u => u.Id == userId).ExecuteUpdateAsync(s => s.SetProperty(u => u.HealthConsentVersion, version), Ct));
}
