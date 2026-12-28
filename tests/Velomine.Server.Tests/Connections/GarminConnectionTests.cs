using System.Net;
using System.Net.Http.Json;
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

/// <summary>Only what differs from Wahoo: Garmin has no list, it announces each file to the webhook.</summary>
public sealed class GarminConnectionTests(PostgresFixture postgres)
{
    private const string Service = ConnectionServices.Garmin;
    private const string FileBase = "https://apis.garmin.com/wellness-api/rest/activityFile?id=";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private readonly FakeGarmin garmin = new();

    private Task<TestApi> StartAsync() => TestApi.StartAsync(postgres, b =>
    {
        b.UseSetting("Velomine:Connections:Garmin:ClientId", "the-client");
        b.UseSetting("Velomine:Connections:Garmin:ClientSecret", "the-secret");
        b.UseSetting("Velomine:Connections:Garmin:WebhookToken", "webhook-secret");
        b.ConfigureTestServices(s =>
        {
            s.AddHttpClient<GarminClient>().ConfigurePrimaryHttpMessageHandler(() => garmin);
            s.Configure<OAuthOptions>(Service, o => o.BackchannelHttpHandler = garmin);
        });
    });

    private static async Task<HttpStatusCode> TellAsync(TestApi api, object message, string token = "webhook-secret") =>
        (await api.CreateClient().PostAsJsonAsync($"/api/v1/connections/garmin/webhook/{token}", message, Ct)).StatusCode;

    private static object Files(params (long Activity, string Type, string Url)[] files) => new
    {
        activityFiles = files.Select(f => new { userId = "rider-7", summaryId = $"{f.Activity}-file", activityId = f.Activity, fileType = f.Type, callbackURL = f.Url }),
    };

    private static Task<List<ConnectionActivity>> KeptAsync(TestApi api) =>
        DbAsync(api, db => db.ConnectionActivities.AsNoTracking().OrderBy(a => a.ExternalId).ToListAsync(Ct));

    [Fact]
    public async Task Garmin_ShouldBringInEachFileOnce_WhenItAnnouncesThem()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);
        // Nothing from before is coming, so the page does not say so.
        Assert.False((await StatusAsync(me.Client)).Importing);
        await SyncAsync(api);
        garmin.Files["1"] = Fit(new FitSession(Start, 120));
        garmin.Files["2"] = Fit(new FitSession(Start.AddDays(1), 120));

        // The second has expired. A file that is not FIT, and an address that is not Garmin's, are not kept.
        Assert.Equal(HttpStatusCode.OK, await TellAsync(api, Files(
            (1, "FIT", FileBase + "1"), (9, "FIT", FileBase + "gone"), (2, "FIT", FileBase + "2"),
            (3, "TCX", FileBase + "3"), (4, "FIT", "https://apis.garmin.com.example.org/wellness-api/rest/activityFile?id=4"))));
        var waiting = await KeptAsync(api);
        Assert.Equal(["1", "2", "9"], waiting.Select(a => a.ExternalId));
        Assert.All(waiting, a => Assert.DoesNotContain("garmin", a.FileUrl!));

        await SyncAsync(api);
        Assert.Equal([(RideStatus.Ready, Service, "1"), (RideStatus.Ready, Service, "2")],
            (await ReadRidesAsync(api, me.Id)).Select(r => (r.Status, r.Source!, r.SourceId!)).OrderBy(r => r.Item3));
        Assert.Equal([("1", null), ("2", null)], (await KeptAsync(api)).Select(a => (a.ExternalId, a.FileUrl)));

        // Garmin repeats itself.
        await TellAsync(api, Files((1, "FIT", FileBase + "1")));
        await SyncAsync(api);
        Assert.Equal(2, (await ReadRidesAsync(api, me.Id)).Count);
        Assert.Null((await StatusAsync(me.Client)).Error);
    }

    [Fact]
    public async Task Garmin_ShouldKeepTheFileForLater_WhenItIsBusy()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);
        garmin.Files["1"] = Fit(new FitSession(Start, 120));
        await TellAsync(api, Files((1, "FIT", FileBase + "1")));

        garmin.Busy = true;
        await SyncAsync(api);
        Assert.Equal(ConnectionErrors.Unavailable, (await StatusAsync(me.Client)).Error);

        garmin.Busy = false;
        await DueAsync(api);
        await SyncAsync(api);
        Assert.Single(await ReadRidesAsync(api, me.Id));
    }

    [Fact]
    public async Task GarminWebhook_ShouldAskGarminWhatIsAllowed_WhenTheRiderChangedIt()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);
        await SyncAsync(api);

        // Late, from before the rider connected again: Garmin still allows it, so nothing ends.
        await TellAsync(api, new { deregistrations = new[] { new { userId = "rider-7" } } });
        await SyncAsync(api);
        Assert.Null((await StatusAsync(me.Client)).Error);

        garmin.Permissions = ["HEALTH_EXPORT"];
        await TellAsync(api, new { userPermissionsChange = new[] { new { userId = "rider-7" } } });
        await SyncAsync(api);
        Assert.Equal(ConnectionErrors.Reconnect, (await StatusAsync(me.Client)).Error);
    }

    [Fact]
    public async Task GarminWebhook_ShouldKeepNothing_WhenTheAddressHasTheWrongSecret()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);

        Assert.Equal(HttpStatusCode.NotFound, await TellAsync(api, Files((1, "FIT", FileBase + "1")), "guess"));

        Assert.Empty(await KeptAsync(api));
    }

    [Fact]
    public async Task Disconnect_ShouldEndTheRegistrationAtGarmin_WhenTheRiderAsks()
    {
        await using var api = await StartAsync();
        var me = await api.NewMemberAsync();
        await ConnectAsync(me.Client, Service);

        Assert.Equal(HttpStatusCode.NoContent, (await me.Client.DeleteAsync("/api/v1/connections/garmin", Ct)).StatusCode);

        Assert.True(garmin.Ended);
        Assert.False((await StatusAsync(me.Client)).Connected);
    }
}

/// <summary>Garmin's side, answering as its OAuth 2.0 and Activity API guides describe it.</summary>
public sealed class FakeGarmin : HttpMessageHandler
{
    public Dictionary<string, byte[]> Files { get; } = [];

    public string[] Permissions { get; set; } = ["ACTIVITY_EXPORT"];

    public bool Busy { get; set; }

    public bool Ended { get; private set; }

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        var uri = request.RequestUri!;
        if (uri.AbsoluteUri == GarminClient.TokenUrl)
        {
            var form = HttpUtility.ParseQueryString(await request.Content!.ReadAsStringAsync(ct));
            Assert.Equal(("the-client", "the-secret"), (form["client_id"], form["client_secret"]));
            if (form["code"] != FakeWahoo.GoodCode || string.IsNullOrEmpty(form["code_verifier"])) return new(HttpStatusCode.BadRequest);
            return Answer(new { access_token = "access", refresh_token = "refresh", expires_in = 86400, token_type = "bearer" });
        }

        Assert.Equal("apis.garmin.com", uri.Host);
        if (request.Headers.Authorization?.Parameter != "access") return new(HttpStatusCode.Unauthorized);
        switch (request.Method.Method, uri.AbsolutePath)
        {
            case ("GET", "/wellness-api/rest/user/id"):
                return Answer(new { userId = "rider-7" });
            case ("GET", "/wellness-api/rest/user/permissions"):
                return Answer(Permissions);
            case ("DELETE", "/wellness-api/rest/user/registration"):
                Ended = true;
                return new(HttpStatusCode.NoContent);
            case ("GET", "/wellness-api/rest/activityFile"):
                if (Busy) return new(HttpStatusCode.ServiceUnavailable);
                return Files.TryGetValue(HttpUtility.ParseQueryString(uri.Query)["id"]!, out var file)
                    ? new(HttpStatusCode.OK) { Content = new ByteArrayContent(file) }
                    : new(HttpStatusCode.Gone);
            default:
                return new(HttpStatusCode.NotFound);
        }
    }

    private static HttpResponseMessage Answer<T>(T body) => new(HttpStatusCode.OK) { Content = JsonContent.Create(body) };
}
