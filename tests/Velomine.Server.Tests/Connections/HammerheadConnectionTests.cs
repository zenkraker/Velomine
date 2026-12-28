using System.Net;
using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using Microsoft.AspNetCore.Authentication.OAuth;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Rides;
using static Velomine.Server.Tests.Connections.ConnectionSteps;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests.Connections;

/// <summary>Only what differs from Wahoo; the sign-in, the renewal and the import itself are the same code.</summary>
public sealed class HammerheadConnectionTests(PostgresFixture postgres)
{
    private const string Service = ConnectionServices.Hammerhead;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private readonly FakeHammerhead hammerhead = new();

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Connections:Hammerhead:ClientId", "the-client");
        b.UseSetting("Velomine:Connections:Hammerhead:ClientSecret", "the-secret");
        b.UseSetting("Velomine:Connections:Hammerhead:WebhookToken", "webhook-secret");
        b.ConfigureTestServices(s =>
        {
            s.AddHttpClient<HammerheadClient>().ConfigurePrimaryHttpMessageHandler(() => hammerhead);
            s.Configure<OAuthOptions>(Service, o => o.BackchannelHttpHandler = hammerhead);
        });
    });

    private static byte[] RideOn(int day) => Fit(new FitSession(Start.AddDays(day), 120));

    [Fact]
    public async Task Hammerhead_ShouldBringInEveryPageAndThenOnlyNewRides_WhenTheListIsInNoOrder()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        // 101 activities are two pages of 100. Only the first and the last still have a file.
        hammerhead.Activities.Add(("7.activity.a", RideOn(0)));
        for (var i = 0; i < 99; i++) hammerhead.Activities.Add(($"7.activity.none{i}", null));
        hammerhead.Activities.Add(("7.activity.b", RideOn(1)));

        await ConnectAsync(me.Client, Service);
        await SyncAsync(api);
        Assert.Equal([(RideStatus.Ready, Service, "7.activity.a"), (RideStatus.Ready, Service, "7.activity.b")],
            (await ReadRidesAsync(api, me.Id)).Select(r => (r.Status, r.Source!, r.SourceId!)).OrderBy(r => r.Item3));
        Assert.True(await StatusAsync(me.Client) is { Service: Service, Connected: true, Importing: false, Error: null });

        // The newest is last here: a first page with nothing new does not end the look.
        hammerhead.Activities.Add(("7.activity.c", RideOn(2)));
        await DueAsync(api);
        await SyncAsync(api);
        Assert.Equal(3, (await ReadRidesAsync(api, me.Id)).Count);
    }

    [Fact]
    public async Task Hammerhead_ShouldKeepTheRefreshToken_WhenARenewalSendsNoNewOne()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);

        for (var i = 0; i < 2; i++)
        {
            await DbAsync(api, db => db.ServiceConnections.ExecuteUpdateAsync(s => s.SetProperty(c => c.AccessTokenExpiresAt, DateTimeOffset.UtcNow), Ct));
            await DueAsync(api);
            await SyncAsync(api);
            Assert.Null((await StatusAsync(me.Client)).Error);
        }

        Assert.Equal(3, hammerhead.Issued);
    }

    [Fact]
    public async Task HammerheadWebhook_ShouldMakeTheRiderDue_WhenTheBodyIsSigned()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);
        await SyncAsync(api);
        const string body = """{"activityId":"7.activity.a","userId":"7"}""";
        var mac = HMACSHA256.HashData(Encoding.UTF8.GetBytes("webhook-secret"), Encoding.UTF8.GetBytes(body));
        async Task<HttpStatusCode> Hook(string? signature)
        {
            using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/connections/hammerhead/webhook")
            {
                Content = new StringContent(body, Encoding.UTF8, "application/json"),
            };
            if (signature is not null) request.Headers.Add("X-Hmac-Signature", signature);
            return (await api.CreateClient().SendAsync(request, Ct)).StatusCode;
        }
        Task<bool> Due() => DbAsync(api, db => db.ServiceConnections.AnyAsync(c => c.NextCheckAt <= DateTimeOffset.UtcNow, Ct));

        Assert.Equal(HttpStatusCode.Unauthorized, await Hook(null));
        Assert.Equal(HttpStatusCode.Unauthorized, await Hook(Convert.ToHexStringLower(new byte[32])));
        Assert.False(await Due());

        foreach (var signature in new[] { Convert.ToHexStringLower(mac), Convert.ToBase64String(mac) })
        {
            Assert.Equal(HttpStatusCode.OK, await Hook(signature));
            Assert.True(await Due());
            await SyncAsync(api);
            Assert.False(await Due());
        }
    }

    [Fact]
    public async Task Disconnect_ShouldDeauthorizeAtHammerhead_WhenTheRiderAsks()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);

        Assert.Equal(HttpStatusCode.NoContent, (await me.Client.DeleteAsync("/api/v1/connections/hammerhead", Ct)).StatusCode);

        Assert.True(hammerhead.Deauthorized);
        Assert.False((await StatusAsync(me.Client)).Connected);
    }
}

/// <summary>Hammerhead's side, answering as https://api.hammerhead.io/v1/docs/openapi.yml documents it.</summary>
public sealed class FakeHammerhead : HttpMessageHandler
{
    private string? access;

    public List<(string Id, byte[]? File)> Activities { get; } = [];

    public int Issued { get; private set; }

    public bool Deauthorized { get; private set; }

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        var uri = request.RequestUri!;
        Assert.Equal("api.hammerhead.io", uri.Host);
        if (uri.AbsolutePath.StartsWith("/v1/auth/oauth/", StringComparison.Ordinal))
        {
            var form = HttpUtility.ParseQueryString(await request.Content!.ReadAsStringAsync(ct));
            Assert.Equal(("the-client", "the-secret"), (form["client_id"], form["client_secret"]));
            if (uri.AbsolutePath.EndsWith("/deauthorize", StringComparison.Ordinal))
            {
                Assert.Equal(access, form["token"]);
                Deauthorized = true;
                return new(HttpStatusCode.OK);
            }

            var renewal = form["grant_type"] == "refresh_token";
            if (renewal ? form["refresh_token"] != "refresh" : form["code"] != FakeWahoo.GoodCode) return new(HttpStatusCode.BadRequest);
            access = $"access-{++Issued}";
            return new(HttpStatusCode.OK)
            {
                Content = JsonContent.Create(new
                {
                    token_type = "Bearer",
                    access_token = access,
                    refresh_token = renewal ? null : "refresh",
                    expires_in = 52000,
                    user_id = "7",
                }),
            };
        }

        if (request.Headers.Authorization?.Parameter != access) return new(HttpStatusCode.Unauthorized);
        const string list = "/v1/api/activities";
        if (uri.AbsolutePath == list)
        {
            var query = HttpUtility.ParseQueryString(uri.Query);
            var (page, size) = (int.Parse(query["page"]!), int.Parse(query["perPage"]!));
            return new(HttpStatusCode.OK)
            {
                Content = JsonContent.Create(new
                {
                    totalItems = Activities.Count,
                    totalPages = (Activities.Count + size - 1) / size,
                    perPage = size,
                    currentPage = page,
                    data = Activities.Skip((page - 1) * size).Take(size).Select(a => new { id = a.Id, name = "Ride", createdAt = Start }),
                }),
            };
        }

        var file = Activities.Single(a => $"{list}/{a.Id}/file" == uri.AbsolutePath).File;
        return file is null ? new(HttpStatusCode.NotFound) : new(HttpStatusCode.OK) { Content = new ByteArrayContent(file) };
    }
}
