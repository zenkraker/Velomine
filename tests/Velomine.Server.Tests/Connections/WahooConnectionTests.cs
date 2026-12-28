using System.Net;
using System.Net.Http.Json;
using System.Web;
using Microsoft.AspNetCore.Authentication.OAuth;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Notifications;
using Velomine.Server.Features.Rides;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Connections;

public sealed class WahooConnectionTests(PostgresFixture postgres)
{
    private const string WebhookToken = "webhook-token";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private readonly FakeWahoo wahoo = new();

    private Task<TestApi> StartAsync(bool webhook = false) => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Connections:Wahoo:ClientId", "the-client");
        b.UseSetting("Velomine:Connections:Wahoo:ClientSecret", "the-secret");
        if (webhook) b.UseSetting("Velomine:Connections:Wahoo:WebhookToken", WebhookToken);
        b.ConfigureTestServices(s =>
        {
            s.AddHttpClient<WahooClient>().ConfigurePrimaryHttpMessageHandler(() => wahoo);
            s.Configure<OAuthOptions>(ConnectionServices.Wahoo, o => o.BackchannelHttpHandler = wahoo);
        });
    });

    private static byte[] RideOn(int day) => Fit(new FitSession(Start.AddDays(day), 120));

    /// <summary>What a browser holds while the rider is on Wahoo's page.</summary>
    private sealed record Approval(string State, string? Cookie);

    private static async Task<Approval> StartApprovalAsync(HttpClient member)
    {
        var start = await member.PostAsync("/api/v1/connections/wahoo/start", null, Ct);
        start.EnsureSuccessStatusCode();
        var url = new Uri((await start.Content.ReadFromJsonAsync<StartConnectionResponse>(Ct))!.Url);
        Assert.Equal("https://api.wahooligan.com/oauth/authorize", url.GetLeftPart(UriPartial.Path));
        var query = HttpUtility.ParseQueryString(url.Query);
        Assert.Equal("http://localhost/api/v1/connections/wahoo/callback", query["redirect_uri"]);
        Assert.Equal("the-client", query["client_id"]);
        Assert.Equal("user_read workouts_read offline_data", query["scope"]);
        Assert.DoesNotContain("the-secret", url.Query);
        return new(query["state"]!, Assert.Single(start.Headers.GetValues("Set-Cookie")).Split(';')[0]);
    }

    /// <summary>Comes back from Wahoo's page and returns the result the Connections page is told.</summary>
    private static async Task<string> ReturnAsync(HttpClient browser, Approval approval, string answer = "code=" + FakeWahoo.GoodCode)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get,
            $"/api/v1/connections/wahoo/callback?{answer}&state={Uri.EscapeDataString(approval.State)}");
        if (approval.Cookie is not null) request.Headers.Add("Cookie", approval.Cookie);
        var back = await browser.SendAsync(request, Ct);
        Assert.Equal(HttpStatusCode.Redirect, back.StatusCode);
        var location = back.Headers.Location!.ToString();
        Assert.StartsWith("/profile/connections?result=", location);
        return location["/profile/connections?result=".Length..];
    }

    private static async Task ConnectAsync(HttpClient member) => Assert.Equal("connected", await ReturnAsync(member, await StartApprovalAsync(member)));

    private static async Task<ConnectionResponse> StatusAsync(HttpClient member) =>
        Assert.Single((await member.GetFromJsonAsync<ConnectionsResponse>("/api/v1/connections", Ct))!.Connections);

    private static Task SyncAsync(TestApi api) => api.Services.GetRequiredService<WahooSync>().RunOnceAsync(Ct);

    private static async Task<T> DbAsync<T>(TestApi api, Func<VelomineDbContext, Task<T>> use)
    {
        await using var scope = api.Services.CreateAsyncScope();
        return await use(scope.ServiceProvider.GetRequiredService<VelomineDbContext>());
    }

    /// <summary>Makes every connection due, as the passing of an hour would.</summary>
    private static Task DueAsync(TestApi api) => DbAsync(api, db => db.ServiceConnections.Where(c => c.NextCheckAt != null)
        .ExecuteUpdateAsync(s => s.SetProperty(c => c.NextCheckAt, DateTimeOffset.UtcNow.AddSeconds(-1)), Ct));

    /// <summary>The member's rides once the reader has finished with all of them.</summary>
    private static async Task<List<Ride>> ReadRidesAsync(TestApi api, Guid userId)
    {
        for (var i = 0; i < 500; i++)
        {
            var rides = await DbAsync(api, db => db.Rides.AsNoTracking().Where(r => r.UserId == userId).ToListAsync(Ct));
            if (rides.All(r => r.Status != RideStatus.Processing)) return rides;
            await Task.Delay(20, Ct);
        }

        throw new TimeoutException("The rides were still processing after 10 seconds.");
    }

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
        Assert.Empty(Directory.GetFiles(Path.Combine(api.FilesPath, "originals"), "*", SearchOption.AllDirectories));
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
}
