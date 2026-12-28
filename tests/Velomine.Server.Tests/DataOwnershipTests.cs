using System.IO.Compression;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Privacy;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Bikes;
using Velomine.Server.Features.Clubs;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Training;
using Velomine.Server.Features.Wellbeing;
using Velomine.Server.Tests.Calendar;
using Velomine.Server.Tests.Routes;
using static Velomine.Server.Tests.Rides.TestRideFiles;
using Member = Velomine.Server.Tests.TestMember;

namespace Velomine.Server.Tests;

/// <summary>Members own their data: they can take all of it out, and delete their account with everything in it.</summary>
public sealed class DataOwnershipTests(PostgresFixture postgres, DexFixture dex)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private async Task<TestApi> StartAsync()
    {
        await dex.EnsureStartedAsync();
        return await TestApi.StartAsync(postgres, b =>
        {
            b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false");
            b.UseSetting("Velomine:Sso:Authority", dex.Authority);
            b.UseSetting("Velomine:Sso:AppClientId", DexFixture.AppClientId);
            b.UseSetting("Velomine:Sso:AllowInsecureHttp", "true");
        });
    }


    private static Task<Member> NewMemberAsync(TestApi api, string name = "Test Rider") => api.NewMemberAsync(name);

    private static Task UploadAsync(HttpClient client, byte[] file, string name = "morning.fit") => TestApi.UploadAndWaitAsync(client, file, name);

    private static async Task PutAsync<T>(HttpClient client, string path, T body) =>
        (await client.PutAsJsonAsync($"/api/v1/{path}", body, Ct)).EnsureSuccessStatusCode();

    private static async Task PostAsync(HttpClient client, string path, object? body = null) =>
        (await client.PostAsJsonAsync($"/api/v1/{path}", body, Ct)).EnsureSuccessStatusCode();

    /// <summary>Uploads a ride that was ridden along a route, and waits until it is read.</summary>
    private static async Task<RideResponse> UploadFollowingAsync(HttpClient client, byte[] file, Guid routeId)
    {
        using var form = new MultipartFormDataContent { { new ByteArrayContent(file), "file", "morning.fit" } };
        using var request = new HttpRequestMessage(HttpMethod.Post, "/api/v1/rides/uploads") { Content = form };
        request.Headers.Add("Followed-Route", routeId.ToString());
        var accepted = await client.SendAsync(request, Ct);
        accepted.EnsureSuccessStatusCode();
        return await TestApi.WaitForReadAsync(client, (await accepted.Content.ReadFromJsonAsync<UploadRideResponse>(Ct))!.RideId);
    }

    /// <summary>A bike with one reminder and one line in its service log.</summary>
    private static async Task AddServicedBikeAsync(HttpClient client)
    {
        var bike = (await (await client.PostAsJsonAsync("/api/v1/bikes",
            new CreateBikeRequest { Name = "Road", Kind = "road", WheelCircumferenceMm = 2105, InitialDistanceM = 0 }, Ct))
            .Content.ReadFromJsonAsync<BikeDetailResponse>(Ct))!.Bike;
        await PostAsync(client, $"bikes/{bike.Id}/reminders",
            new CreateReminderRequest { Name = "Lube the chain", IntervalDistanceM = 300_000, LastDoneOn = new DateOnly(2026, 10, 1) });
        await PostAsync(client, $"bikes/{bike.Id}/service", new CreateServiceEntryRequest { Date = new DateOnly(2026, 10, 5), Title = "New saddle" });
    }

    private static int FileCount(TestApi api)
    {
        var originals = Path.Combine(api.FilesPath, "originals");
        return Directory.Exists(originals) ? Directory.GetFiles(originals, "*", SearchOption.AllDirectories).Length : 0;
    }

    private static async Task<string> LinkAsync(HttpClient member) =>
        (await (await member.PostAsync("/api/v1/accounts/me/export-link", null, Ct)).Content.ReadFromJsonAsync<ExportLinkResponse>(Ct))!.Path;

    private static async Task<Dictionary<string, byte[]>> UnzipAsync(HttpResponseMessage response)
    {
        using var zip = new ZipArchive(await response.Content.ReadAsStreamAsync(Ct), ZipArchiveMode.Read);
        var entries = new Dictionary<string, byte[]>();
        foreach (var entry in zip.Entries)
        {
            using var stream = entry.Open();
            using var memory = new MemoryStream();
            await stream.CopyToAsync(memory, Ct);
            entries[entry.FullName] = memory.ToArray();
        }

        return entries;
    }

    [Fact]
    public async Task DataOwnership_ShouldExportAllAndOnlyMyData_WhenDownloadingTheExport()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api, "Ada");
        var other = await NewMemberAsync(api, "Grace");
        // The account: its numbers, each with a history, and what the rider chose.
        await PutAsync(me.Client, "accounts/me/ftp", new SetFtpRequest(250));
        await PutAsync(me.Client, "accounts/me/profile", new UpdateProfileRequest("Ada", 265, 61.5, 1995, "Europe/Rome", "sunday"));
        await PutAsync(me.Client, "accounts/me/heart-rate/max", new SetHeartRateRequest(190));
        await PutAsync(me.Client, "accounts/me/heart-rate/max", new SetHeartRateRequest(194));
        await PutAsync(me.Client, "accounts/me/critical-power", new SetCriticalPowerRequest(280, 18_000));
        await PutAsync(me.Client, $"accounts/me/zones/{ZoneSets.Power}", new SetZonesRequest([0.60, 0.90, 1.05, 1.20, 1.40, 1.70]));
        await PutAsync(me.Client, "accounts/me/rider-mode", new SetMyRiderModeRequest(RiderModes.WithGoals));
        await PutAsync(other.Client, "accounts/me/ftp", new SetFtpRequest(300));
        await PutAsync(other.Client, "accounts/me/heart-rate/max", new SetHeartRateRequest(200));

        // A route kept for next time, and an event that prepares for it.
        var routeRequest = RoutesTestKit.LineRequest("Ridge road", points: 12, audience: "everyone");
        routeRequest.Elevation = [.. Enumerable.Range(0, 12).Select(i => 300.0 + 6 * i)];
        var route = await RoutesTestKit.CreateRouteAsync(me.Client, routeRequest);
        await RoutesTestKit.CreateRouteAsync(other.Client, RoutesTestKit.LineRequest("Grace's secret", audience: "only_me"));
        (await me.Client.PutAsync($"/api/v1/routes/{route.Id}/next", null, Ct)).EnsureSuccessStatusCode();
        var today = DateOnly.FromDateTime(TimeZoneInfo.ConvertTimeBySystemTimeZoneId(DateTime.UtcNow, "Europe/Rome")); // the rider's own day
        await PostAsync(me.Client, "training/events", new EventRequest
        {
            Name = "Granfondo Bergamo",
            Kind = "sportive",
            Date = today.AddDays(40),
            Prepare = true,
            RouteId = route.Id,
            ExpectedTimeS = 21_600,
        });
        await PostAsync(other.Client, "training/events", new EventRequest { Name = "Grace's race", Kind = "race", Date = today.AddDays(40) });

        // One ride that followed the route, with no power meter, so its watts are estimated from the rider's weight.
        var original = Fit(new FitSession(Start, 600, NoPower: true));
        var ride = await UploadFollowingAsync(me.Client, original, route.Id);
        await UploadAsync(other.Client, Fit(new FitSession(Start.AddHours(6), 120)), "grace-ride.fit");
        await PutAsync(me.Client, $"rides/{ride.Id}/details",
            new SetRideDetailsRequest { Title = "Dawn patrol", Description = "Cold start", Version = ride.Version });
        await PostAsync(me.Client, "wellbeing/consent", new WellbeingConsentRequest(true));
        await PutAsync(me.Client, "wellbeing/check-ins/today",
            new SaveCheckInRequest { Fatigue = 4, Soreness = 2, Mood = 4, Stress = 2, Motivation = 5, Sleep = 1 });
        await PutAsync(me.Client, $"rides/{ride.Id}/feel", new SaveRideFeelRequest { Id = ride.Id, Rpe = 8, Notes = "Hard day" });

        (await me.Client.PutAsJsonAsync(
            "/api/v1/privacy/settings",
            new UpdatePrivacyRequest { TrimStartM = 500, TrimEndM = 0 },
            Ct)).EnsureSuccessStatusCode();
        Ride stored;
        // A member of the last release may still have a switch set: the export keeps the stored value while the column lives.
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            var settings = await db.PrivacySettings.SingleAsync(x => x.UserId == me.Id, Ct);
            settings.HidePower = true;
            await db.SaveChangesAsync(Ct);
            stored = await db.Rides.AsNoTracking().SingleAsync(r => r.UserId == me.Id, Ct);
        }

        await me.Client.PostAsJsonAsync("/api/v1/privacy/zones", new CreatePrivacyZoneRequest
        {
            Name = "Home",
            Latitude = 45.4,
            Longitude = 9.1,
            RadiusM = 500,
        }, Ct);
        var bike = await (await me.Client.PostAsJsonAsync("/api/v1/bikes", new CreateBikeRequest
        {
            Name = "Road",
            Kind = "road",
            ModelYear = 2024,
            BuildSpec = "CF SL 7",
            FrameSize = "M",
            WheelCircumferenceMm = 2105,
            WeightKg = 8.6,
            InitialDistanceM = 1000,
        }, Ct)).Content.ReadFromJsonAsync<BikeDetailResponse>(Ct);
        await me.Client.PostAsJsonAsync($"/api/v1/bikes/{bike!.Bike.Id}/components", new CreateComponentRequest { Type = "chain", InstalledOn = new DateOnly(2026, 10, 1), ExpectedDistanceM = 4_000_000 }, Ct);
        await me.Client.PostAsJsonAsync($"/api/v1/bikes/{bike.Bike.Id}/templates", new SaveBikeAsTemplateRequest { BikeId = bike.Bike.Id, Name = "Race build" }, Ct);
        await PostAsync(me.Client, $"bikes/{bike.Bike.Id}/reminders",
            new CreateReminderRequest { Name = "Lube the chain", IntervalDistanceM = 300_000, LastDoneOn = new DateOnly(2026, 10, 1) });
        await PostAsync(me.Client, $"bikes/{bike.Bike.Id}/service",
            new CreateServiceEntryRequest { Date = new DateOnly(2026, 10, 5), Title = "New saddle", CostAmount = 40, CostCurrency = "EUR" });
        await me.Client.PostAsJsonAsync("/api/v1/analytics/goals", new CreateGoalRequest { Period = "week", Metric = "distance", Target = 100_000 }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = "endurance", Target = 120_000 }, Ct);

        var admin = await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);
        var club = await (await admin.PostAsJsonAsync("/api/v1/admin/clubs",
            new CreateClubRequest { Name = "Test Club", OwnerEmail = me.Email }, Ct)).Content.ReadFromJsonAsync<AdminClubResponse>(Ct);
        var clubRide = await CalendarTestKit.PlanAsync(me.Client, CalendarTestKit.Request(title: "Sunday ride"));
        await PostAsync(me.Client, $"club/rides/{clubRide.Ride.Id}/participation");
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.ShareViews.Add(new ShareView
            {
                Id = Guid.NewGuid(),
                MemberId = me.Id,
                ClubId = club!.Id,
                ViewerId = other.Id,
                ViewerName = "Grace",
                What = ViewKinds.Summary,
                At = DateTimeOffset.UtcNow,
            });
            await db.SaveChangesAsync(Ct);
        }

        // The link is the sign-in: a browser with no session of its own can open it.
        var download = await api.CreateClient().GetAsync(await LinkAsync(me.Client), Ct);

        Assert.Equal(HttpStatusCode.OK, download.StatusCode);
        Assert.Equal("application/zip", download.Content.Headers.ContentType!.MediaType);
        Assert.Matches(@"^velomine-data-\d{4}-\d{2}-\d{2}\.zip$", download.Content.Headers.ContentDisposition!.FileName!.Trim('"'));
        var entries = await UnzipAsync(download);
        Assert.Contains("README.txt", entries.Keys);
        string Text(string name) => Encoding.UTF8.GetString(entries[name]);
        JsonElement Json(string name) => JsonDocument.Parse(Text(name)).RootElement;

        var profile = Json("profile.json");
        Assert.Equal(me.Email, profile.GetProperty("email").GetString());
        Assert.Equal(265, profile.GetProperty("ftpW").GetInt32());
        Assert.Equal("Europe/Rome", profile.GetProperty("timeZone").GetString());
        Assert.Equal("metric", profile.GetProperty("units").GetString());
        Assert.Equal(RiderModes.WithGoals, profile.GetProperty("riderMode").GetString());
        Assert.Equal(280, profile.GetProperty("criticalPowerW").GetInt32());
        Assert.Equal(18_000, profile.GetProperty("wPrimeJ").GetInt32());
        Assert.NotEqual(JsonValueKind.Null, profile.GetProperty("criticalPowerSetAt").ValueKind);
        var bounds = profile.GetProperty("zoneBounds");
        Assert.Equal([0.60, 0.90, 1.05, 1.20, 1.40, 1.70], bounds.GetProperty("power").EnumerateArray().Select(v => v.GetDouble()).ToArray());
        Assert.Equal(JsonValueKind.Null, bounds.GetProperty("heartRateMax").ValueKind);
        Assert.Equal(JsonValueKind.Null, bounds.GetProperty("heartRateThreshold").ValueKind);

        // Oldest first, and only mine.
        var ftps = Json("ftp-history.json").EnumerateArray().ToList();
        Assert.Equal([250, 265], ftps.Select(r => r.GetProperty("watts").GetInt32()));
        Assert.All(ftps, r => Assert.Equal("manual", r.GetProperty("source").GetString()));
        var heartRates = Json("heart-rate-history.json").EnumerateArray().ToList();
        Assert.Equal([190, 194], heartRates.Select(r => r.GetProperty("bpm").GetInt32()));
        Assert.All(heartRates, r => Assert.Equal(HeartRateKinds.Max, r.GetProperty("kind").GetString()));
        Assert.All(heartRates, r => Assert.Equal(HeartRateSources.Manual, r.GetProperty("source").GetString()));

        var bikes = Json("bikes.json");
        Assert.Equal("Road", bikes[0].GetProperty("name").GetString());
        Assert.Equal(2024, bikes[0].GetProperty("modelYear").GetInt32());
        Assert.Equal("CF SL 7", bikes[0].GetProperty("buildSpec").GetString());
        Assert.Equal("M", bikes[0].GetProperty("frameSize").GetString());
        Assert.Equal(8.6, bikes[0].GetProperty("weightKg").GetDouble());
        Assert.Equal("Lube the chain", bikes[0].GetProperty("maintenanceReminders")[0].GetProperty("name").GetString());
        var service = Assert.Single(bikes[0].GetProperty("serviceLog").EnumerateArray());
        Assert.Equal("New saddle", service.GetProperty("title").GetString());
        Assert.Equal("EUR", service.GetProperty("costCurrency").GetString());
        Assert.Equal("chain", bikes[0].GetProperty("components")[0].GetProperty("type").GetString());
        Assert.Equal("distance", Json("goals.json")[0].GetProperty("metric").GetString());
        var longTermGoal = Json("long-term-goals.json")[0];
        Assert.Equal("endurance", longTermGoal.GetProperty("kind").GetString());
        Assert.Equal("longest_ride", longTermGoal.GetProperty("measure").GetString());
        Assert.Equal(120_000, longTermGoal.GetProperty("targetValue").GetDouble());
        Assert.True(Json("notifications.json").GetArrayLength() >= 1);

        var privacy = Json("privacy.json");
        Assert.True(privacy.GetProperty("hidePower").GetBoolean());
        Assert.Equal(500, privacy.GetProperty("trimStartM").GetInt32());
        Assert.Equal("Home", privacy.GetProperty("zones")[0].GetProperty("name").GetString());
        Assert.Equal(0, Json("sharing.json").GetArrayLength());

        var templates = Json("templates.json");
        Assert.Equal("Race build", templates[0].GetProperty("name").GetString());
        Assert.Equal("chain", templates[0].GetProperty("parts")[0].GetProperty("type").GetString());
        var clubs = Json("clubs.json");
        Assert.Equal("Test Club", clubs.GetProperty("memberships")[0].GetProperty("clubName").GetString());
        Assert.Equal("owner", clubs.GetProperty("memberships")[0].GetProperty("role").GetString());
        var views = Json("sharingViews.json");
        Assert.Equal("Grace", views[0].GetProperty("viewerName").GetString());
        Assert.Equal("summary", views[0].GetProperty("what").GetString());

        Assert.Contains("Sunday ride", Text("club-rides.json"));
        Assert.Contains("Hard day", Text("wellbeing.json"));
        Assert.Contains("\"fatigue\": 4", Text("wellbeing.json"));
        Assert.Contains("\"sleep\": 1", Text("wellbeing.json"));

        // The route, with its line as a GPX file, and the places that point at it.
        var myRoute = Assert.Single(Json("routes.json").EnumerateArray());
        Assert.Equal("Ridge road", myRoute.GetProperty("name").GetString());
        Assert.Equal("everyone", myRoute.GetProperty("audience").GetString());
        Assert.False(myRoute.GetProperty("sharedWithClub").GetBoolean());
        var gpx = Assert.Single(entries.Keys, k => k.StartsWith("routes/", StringComparison.Ordinal) && k.EndsWith(".gpx", StringComparison.Ordinal));
        Assert.Contains("<trkpt", Text(gpx));
        Assert.Equal(route.Id, Assert.Single(Json("next-routes.json").EnumerateArray()).GetProperty("routeId").GetGuid());
        var race = Assert.Single(Json("events.json").EnumerateArray());
        Assert.Equal("Granfondo Bergamo", race.GetProperty("name").GetString());
        Assert.Equal("sportive", race.GetProperty("kind").GetString());
        Assert.Equal(today.AddDays(40).ToString("yyyy-MM-dd"), race.GetProperty("date").GetString());
        Assert.True(race.GetProperty("prepare").GetBoolean());
        Assert.Equal(today.ToString("yyyy-MM-dd"), race.GetProperty("prepareStartedOn").GetString());
        Assert.Equal(route.Id, race.GetProperty("routeId").GetGuid());
        Assert.Equal(21_600, race.GetProperty("expectedTimeS").GetDouble());
        Assert.True(race.GetProperty("longestClimbM").GetDouble() > 1_000);

        // One ride, and its original file is in the ZIP byte for byte.
        var rides = Json("rides.json");
        Assert.Equal(1, rides.GetArrayLength());
        Assert.Equal("morning.fit", rides[0].GetProperty("ride").GetProperty("fileName").GetString());
        Assert.Equal("Dawn patrol", rides[0].GetProperty("ride").GetProperty("title").GetString());
        Assert.Equal("Cold start", rides[0].GetProperty("ride").GetProperty("description").GetString());
        Assert.Equal(route.Id, rides[0].GetProperty("followedRouteId").GetGuid());
        Assert.Equal(stored.EstimatedNormalizedPowerW!.Value, rides[0].GetProperty("estimatedNormalizedPowerW").GetInt32());
        Assert.Equal(stored.EstimatedTss!.Value, rides[0].GetProperty("estimatedTss").GetDouble());
        var fileEntry = rides[0].GetProperty("file").GetString()!;
        Assert.StartsWith("files/", fileEntry);
        Assert.Equal(original, entries[fileEntry]);

        // Nothing that is not mine, and nothing secret.
        var everything = string.Join("\n", entries.Where(e => e.Key.EndsWith(".json")).Select(e => Text(e.Key)));
        Assert.DoesNotContain(other.Email, everything);
        Assert.DoesNotContain("grace-ride.fit", everything);
        Assert.DoesNotContain("Grace's", everything);
        Assert.DoesNotContain("passwordHash", everything, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("securityStamp", everything, StringComparison.OrdinalIgnoreCase);
        Assert.Single(entries.Keys, k => k.StartsWith("files/", StringComparison.Ordinal));
    }

    [Fact]
    public async Task DataOwnership_ShouldRejectExportLinks_WhenTheyAreInvalidExpiredOrForged()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        var good = await LinkAsync(me.Client);

        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().PostAsync("/api/v1/accounts/me/export-link", null, Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync("/api/v1/accounts/export/not-a-token", Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync(good[..^3] + "abc", Ct)).StatusCode); // changed

        // A link that has expired.
        var protector = api.Services.GetRequiredService<IDataProtectionProvider>().CreateProtector("velomine.export").ToTimeLimitedDataProtector();
        var expired = protector.Protect(me.Id.ToString("N"), DateTimeOffset.UtcNow.AddMinutes(-1));
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync("/api/v1/accounts/export/" + Uri.EscapeDataString(expired), Ct)).StatusCode);

        // A protected value made for another purpose is not a link.
        var other = api.Services.GetRequiredService<IDataProtectionProvider>().CreateProtector("something.else").ToTimeLimitedDataProtector()
            .Protect(me.Id.ToString("N"), DateTimeOffset.UtcNow.AddMinutes(1));
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.CreateClient().GetAsync("/api/v1/accounts/export/" + Uri.EscapeDataString(other), Ct)).StatusCode);

        Assert.Equal(HttpStatusCode.OK, (await api.CreateClient().GetAsync(good, Ct)).StatusCode);
    }

    [Fact]
    public async Task DataOwnership_ShouldDeleteNothing_WhenTheDeletePasswordIsWrong()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        await UploadAsync(me.Client, Fit(new FitSession(Start, 120)));

        Assert.Equal(HttpStatusCode.Forbidden, (await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest("wrong-password-1", null), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(null, me.Email), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await api.LoginAsync(me.Email, TestApi.MemberPassword)).StatusCode);
        Assert.Equal(1, FileCount(api));
    }

    [Fact]
    public async Task DataOwnership_ShouldRemoveEverythingIOwn_WhenDeletingMyAccount()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        var other = await NewMemberAsync(api);
        await PutAsync(me.Client, "accounts/me/rider-mode", new SetMyRiderModeRequest(RiderModes.Training));
        await PutAsync(me.Client, "accounts/me/ftp", new SetFtpRequest(250));
        await PutAsync(me.Client, "accounts/me/heart-rate/max", new SetHeartRateRequest(180));
        // The first ride suggests a higher FTP and measures the threshold heart rate, so the account points at the ride
        // while the ride points at the account. The second goes over the typed maximum, which suggests a higher one.
        var yesterday = DateTime.UtcNow.Date.AddDays(-1).AddHours(10);
        await UploadAsync(me.Client, Fit(new FitSession(yesterday, 1800, Power: _ => 280, HeartRate: s => (short)(s < 600 ? 150 : 165))));
        await UploadAsync(me.Client, Fit(new FitSession(yesterday.AddHours(3), 600, HeartRate: _ => 200)));
        await UploadAsync(other.Client, Fit(new FitSession(Start.AddHours(6), 120)));
        await AddServicedBikeAsync(me.Client);
        await AddServicedBikeAsync(other.Client);
        await PostAsync(me.Client, "training/events", new EventRequest { Name = "Gran Fondo Pinzolo", Date = new DateOnly(2026, 5, 10) });
        await RoutesTestKit.CreateRouteAsync(me.Client, RoutesTestKit.LineRequest(audience: "only_me"));
        await RoutesTestKit.CreateRouteAsync(other.Client, RoutesTestKit.LineRequest(audience: "only_me"));
        await me.Client.PostAsJsonAsync("/api/v1/analytics/goals", new CreateGoalRequest { Period = "week", Metric = "distance", Target = 1000 }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = "fitter", Target = 40 }, Ct);

        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        // Everything the deletion has to remove is there first: a ride that taught nothing would prove nothing.
        Assert.NotNull((await db.Users.AsNoTracking().SingleAsync(u => u.Id == me.Id, Ct)).ThresholdHeartRateRideId);
        Assert.True(await db.FtpSuggestions.AnyAsync(s => s.UserId == me.Id, Ct));
        Assert.True(await db.HeartRateSuggestions.AnyAsync(s => s.UserId == me.Id, Ct));

        var deleted = await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct);

        Assert.Equal(HttpStatusCode.NoContent, deleted.StatusCode);
        Assert.False(await db.Users.AnyAsync(u => u.Id == me.Id, Ct));
        Assert.False(await db.Rides.AnyAsync(r => r.UserId == me.Id, Ct));
        Assert.False(await db.Set<Bike>().AnyAsync(b => b.UserId == me.Id, Ct));
        Assert.False(await db.Set<Goal>().AnyAsync(g => g.UserId == me.Id, Ct));
        Assert.False(await db.LongTermGoals.AnyAsync(g => g.UserId == me.Id, Ct));
        Assert.False(await db.FtpHistory.AnyAsync(h => h.UserId == me.Id, Ct));
        Assert.False(await db.FtpSuggestions.AnyAsync(s => s.UserId == me.Id, Ct));
        Assert.False(await db.HeartRateHistory.AnyAsync(h => h.UserId == me.Id, Ct));
        Assert.False(await db.HeartRateSuggestions.AnyAsync(s => s.UserId == me.Id, Ct));
        Assert.False(await db.Events.AnyAsync(e => e.UserId == me.Id, Ct));
        // Rows with no member of their own: only the other member's are left.
        Assert.Equal(1, await db.MaintenanceReminders.CountAsync(Ct));
        Assert.Equal(1, await db.ServiceEntries.CountAsync(Ct));
        Assert.Equal(1, await db.RouteLines.CountAsync(Ct));
        Assert.False(await db.Notifications.AnyAsync(n => n.UserId == me.Id, Ct));
        Assert.Equal(1, FileCount(api)); // only the other member's file is left
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.LoginAsync(me.Email, TestApi.MemberPassword)).StatusCode);
        Assert.True(await db.Rides.AnyAsync(r => r.UserId == other.Id, Ct));

        // The same address signs up again: nothing of the deleted account's choice is left on it.
        (await api.RegisterAsync(me.Email, name: "Back Again")).EnsureSuccessStatusCode();
        var again = await api.SignedInClientAsync(me.Email, TestApi.MemberPassword);
        Assert.Null((await again.GetFromJsonAsync<MeResponse>("/api/v1/accounts/me", Ct))!.RiderMode);
    }

    [Fact]
    public async Task DataOwnership_ShouldAskForTheEmail_WhenAnAccountWithoutPasswordDeletesItself()
    {
        await using var api = await StartAsync();
        const string email = DexFixture.VerifiedEmail;
        Guid id;
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var users = scope.ServiceProvider.GetRequiredService<UserManager<User>>();
            var user = new User { UserName = email, Email = email, DisplayName = "SSO Rider", IsApproved = true, CreatedAt = DateTimeOffset.UtcNow };
            Assert.True((await users.CreateAsync(user)).Succeeded); // no password: it signs in through single sign-on
            await users.AddToRoleAsync(user, Roles.Member);
            id = user.Id;
        }

        // The phone's sign-in hands out tokens for such an account (see SsoAppTests); play that part.
        var (idToken, _) = await dex.TokensAsync(email, Ct);
        var exchanged = await api.CreateClient().PostAsJsonAsync(
            "/api/v1/accounts/sso/token", new ExchangeSsoTokenRequest(idToken, null), Ct);
        exchanged.EnsureSuccessStatusCode();
        var token = (await exchanged.Content.ReadFromJsonAsync<JsonElement>(Ct)).GetProperty("accessToken").GetString();
        var client = api.CreateClient();
        client.DefaultRequestHeaders.Authorization = new("Bearer", token);

        Assert.False((await client.GetFromJsonAsync<ProfileResponse>("/api/v1/accounts/me/profile", Ct))!.HasPassword);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(null, "someone@else.test"), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.Forbidden, (await client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(null, null), Ct)).StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(null, "  " + email.ToUpperInvariant() + " "), Ct)).StatusCode);
        await using var check = api.Services.CreateAsyncScope();
        Assert.False(await check.ServiceProvider.GetRequiredService<VelomineDbContext>().Users.AnyAsync(u => u.Id == id, Ct));
    }

    [Fact]
    public async Task DataOwnership_ShouldBlockDeletion_WhenTheCallerIsTheOnlyAdmin()
    {
        await using var api = await StartAsync();
        var admin = await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);
        var successor = await NewMemberAsync(api);

        var blocked = await admin.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.AdminPassword, null), Ct);
        Assert.Equal(HttpStatusCode.Conflict, blocked.StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await api.LoginAsync(TestApi.AdminEmail, TestApi.AdminPassword)).StatusCode);

        await admin.PutAsJsonAsync($"/api/v1/admin/users/{successor.Id}/roles", new Features.Admin.SetUserRolesRequest { Roles = ["admin"] }, Ct);
        var allowed = await admin.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.AdminPassword, null), Ct);
        Assert.Equal(HttpStatusCode.NoContent, allowed.StatusCode);
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task AccountDeletion_ShouldDeleteTheClubToo_WhenItsOwnerIsTheOnlyMember(bool byAdmin)
    {
        await using var api = await StartAsync();
        var owner = await NewMemberAsync(api);
        var club = await TestClubs.CreateAsync(api, owner);
        var otherClub = await TestClubs.CreateAsync(api, await NewMemberAsync(api));
        // A rider who asked to join keeps their account; only the request goes.
        var asking = await NewMemberAsync(api);
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            db.ClubJoinRequests.Add(new ClubJoinRequest { Id = Guid.NewGuid(), ClubId = club.Id, UserId = asking.Id, CreatedAt = DateTimeOffset.UtcNow });
            await db.SaveChangesAsync(Ct);
        }

        var admin = await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);
        var deleted = byAdmin
            ? await admin.DeleteAsync($"/api/v1/admin/users/{owner.Id}", Ct)
            : await owner.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct);

        Assert.Equal(HttpStatusCode.NoContent, deleted.StatusCode);
        await using var check = api.Services.CreateAsyncScope();
        var after = check.ServiceProvider.GetRequiredService<VelomineDbContext>();
        Assert.False(await after.Users.AnyAsync(u => u.Id == owner.Id, Ct));
        Assert.False(await after.Clubs.AnyAsync(c => c.Id == club.Id, Ct));
        Assert.False(await after.ClubJoinRequests.AnyAsync(r => r.UserId == asking.Id, Ct));
        Assert.True(await after.Users.AnyAsync(u => u.Id == asking.Id, Ct));
        Assert.True(await after.Clubs.AnyAsync(c => c.Id == otherClub.Id, Ct));
    }
}
