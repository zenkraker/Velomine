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
        var original = Fit(new FitSession(Start, 120));
        await UploadAsync(me.Client, original);
        await UploadAsync(other.Client, Fit(new FitSession(Start.AddHours(6), 120)), "grace-ride.fit");
        await me.Client.PutAsJsonAsync("/api/v1/accounts/me/profile", new UpdateProfileRequest("Ada", 265, 61.5, 1995, "Europe/Rome", "sunday"), Ct);
        (await me.Client.PutAsJsonAsync(
            "/api/v1/privacy/settings",
            new UpdatePrivacyRequest { TrimStartM = 500, TrimEndM = 0 },
            Ct)).EnsureSuccessStatusCode();
        // A member of the last release may still have a switch set: the export keeps the stored value while the column lives.
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            var settings = await db.PrivacySettings.SingleAsync(x => x.UserId == me.Id, Ct);
            settings.HidePower = true;
            await db.SaveChangesAsync(Ct);
        }
        await me.Client.PostAsJsonAsync("/api/v1/privacy/zones", new CreatePrivacyZoneRequest
        {
            Name = "Home",
            Latitude = 45.4,
            Longitude = 9.1,
            RadiusM = 500,
        }, Ct);
        var bike = await (await me.Client.PostAsJsonAsync("/api/v1/bikes", new CreateBikeRequest { Name = "Road", Kind = "road", WheelCircumferenceMm = 2105, InitialDistanceM = 1000 }, Ct)).Content.ReadFromJsonAsync<BikeDetailResponse>(Ct);
        await me.Client.PostAsJsonAsync($"/api/v1/bikes/{bike!.Bike.Id}/components", new CreateComponentRequest { Type = "chain", InstalledOn = new DateOnly(2026, 10, 1), ExpectedDistanceM = 4_000_000 }, Ct);
        await me.Client.PostAsJsonAsync($"/api/v1/bikes/{bike.Bike.Id}/templates", new SaveBikeAsTemplateRequest { BikeId = bike.Bike.Id, Name = "Race build" }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/analytics/goals", new CreateGoalRequest { Period = "week", Metric = "distance", Target = 100_000 }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = "endurance", Target = 120_000 }, Ct);

        var admin = await api.SignedInClientAsync(TestApi.AdminEmail, TestApi.AdminPassword);
        var club = await (await admin.PostAsJsonAsync("/api/v1/admin/clubs",
            new CreateClubRequest { Name = "Test Club", OwnerEmail = me.Email }, Ct)).Content.ReadFromJsonAsync<AdminClubResponse>(Ct);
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

        var profile = JsonDocument.Parse(Text("profile.json")).RootElement;
        Assert.Equal(me.Email, profile.GetProperty("email").GetString());
        Assert.Equal(265, profile.GetProperty("ftpW").GetInt32());
        Assert.Equal("Europe/Rome", profile.GetProperty("timeZone").GetString());
        Assert.Equal("metric", profile.GetProperty("units").GetString());

        var bikes = JsonDocument.Parse(Text("bikes.json")).RootElement;
        Assert.Equal("Road", bikes[0].GetProperty("name").GetString());
        Assert.Equal("chain", bikes[0].GetProperty("components")[0].GetProperty("type").GetString());
        Assert.Equal("distance", JsonDocument.Parse(Text("goals.json")).RootElement[0].GetProperty("metric").GetString());
        var longTermGoal = JsonDocument.Parse(Text("long-term-goals.json")).RootElement[0];
        Assert.Equal("endurance", longTermGoal.GetProperty("kind").GetString());
        Assert.Equal("longest_ride", longTermGoal.GetProperty("measure").GetString());
        Assert.Equal(120_000, longTermGoal.GetProperty("targetValue").GetDouble());
        Assert.True(JsonDocument.Parse(Text("notifications.json")).RootElement.GetArrayLength() >= 1);

        var privacy = JsonDocument.Parse(Text("privacy.json")).RootElement;
        Assert.True(privacy.GetProperty("hidePower").GetBoolean());
        Assert.Equal(500, privacy.GetProperty("trimStartM").GetInt32());
        Assert.Equal("Home", privacy.GetProperty("zones")[0].GetProperty("name").GetString());
        Assert.Equal(0, JsonDocument.Parse(Text("sharing.json")).RootElement.GetArrayLength());

        var templates = JsonDocument.Parse(Text("templates.json")).RootElement;
        Assert.Equal("Race build", templates[0].GetProperty("name").GetString());
        Assert.Equal("chain", templates[0].GetProperty("parts")[0].GetProperty("type").GetString());
        var clubs = JsonDocument.Parse(Text("clubs.json")).RootElement;
        Assert.Equal("Test Club", clubs.GetProperty("memberships")[0].GetProperty("clubName").GetString());
        Assert.Equal("owner", clubs.GetProperty("memberships")[0].GetProperty("role").GetString());
        var views = JsonDocument.Parse(Text("sharingViews.json")).RootElement;
        Assert.Equal("Grace", views[0].GetProperty("viewerName").GetString());
        Assert.Equal("summary", views[0].GetProperty("what").GetString());

        // One ride, and its original file is in the ZIP byte for byte.
        var rides = JsonDocument.Parse(Text("rides.json")).RootElement;
        Assert.Equal(1, rides.GetArrayLength());
        Assert.Equal("morning.fit", rides[0].GetProperty("ride").GetProperty("fileName").GetString());
        var fileEntry = rides[0].GetProperty("file").GetString()!;
        Assert.StartsWith("files/", fileEntry);
        Assert.Equal(original, entries[fileEntry]);

        // Nothing that is not mine, and nothing secret.
        var everything = string.Join("\n", entries.Where(e => e.Key.EndsWith(".json")).Select(e => Text(e.Key)));
        Assert.DoesNotContain(other.Email, everything);
        Assert.DoesNotContain("grace-ride.fit", everything);
        Assert.DoesNotContain("passwordHash", everything, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("securityStamp", everything, StringComparison.OrdinalIgnoreCase);
        Assert.Single(entries.Keys, k => k.StartsWith("files/", StringComparison.Ordinal));
    }

    [Fact]
    public async Task AccountExport_ShouldIncludeTheBikesWeightAndSpec_WhenTheBikeHasThem()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        (await me.Client.PostAsJsonAsync("/api/v1/bikes", new CreateBikeRequest
        {
            Name = "Road",
            Brand = "Canyon",
            Model = "Endurace",
            ModelYear = 2024,
            BuildSpec = "CF SL 7",
            FrameSize = "M",
            Kind = "road",
            WheelCircumferenceMm = 2105,
            WeightKg = 8.6,
            InitialDistanceM = 0,
        }, Ct)).EnsureSuccessStatusCode();

        var download = await api.CreateClient().GetAsync(await LinkAsync(me.Client), Ct);
        var bikes = JsonDocument.Parse(Encoding.UTF8.GetString((await UnzipAsync(download))["bikes.json"])).RootElement;

        Assert.Equal(2024, bikes[0].GetProperty("modelYear").GetInt32());
        Assert.Equal("CF SL 7", bikes[0].GetProperty("buildSpec").GetString());
        Assert.Equal("M", bikes[0].GetProperty("frameSize").GetString());
        Assert.Equal(8.6, bikes[0].GetProperty("weightKg").GetDouble());
    }

    [Fact]
    public async Task AccountExport_ShouldIncludeTheEstimatedPower_WhenARideHasNoSensors()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        // Watts are estimated only when the rider has a weight.
        (await me.Client.PutAsJsonAsync(
            "/api/v1/accounts/me/profile",
            new UpdateProfileRequest("Rider", null, 70, 2000, "UTC", "monday"), Ct)).EnsureSuccessStatusCode();
        var uploaded = await TestApi.UploadAndWaitAsync(me.Client, Fit(new FitSession(Start, 600, NoPower: true)));
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var ride = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>()
                .Rides.AsNoTracking().SingleAsync(r => r.Id == uploaded.Id, Ct);
            Assert.NotNull(ride.EstimatedTss);

            var download = await api.CreateClient().GetAsync(await LinkAsync(me.Client), Ct);
            var rides = JsonDocument.Parse(Encoding.UTF8.GetString((await UnzipAsync(download))["rides.json"])).RootElement;

            Assert.Equal(ride.EstimatedNormalizedPowerW!.Value, rides[0].GetProperty("estimatedNormalizedPowerW").GetInt32());
            Assert.Equal(ride.EstimatedTss!.Value, rides[0].GetProperty("estimatedTss").GetDouble());
        }
    }

    [Fact]
    public async Task AccountExport_ShouldContainRiderMode_WhenMemberChose()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        (await me.Client.PutAsJsonAsync("/api/v1/accounts/me/rider-mode", new SetMyRiderModeRequest(RiderModes.WithGoals), Ct)).EnsureSuccessStatusCode();

        var download = await api.CreateClient().GetAsync(await LinkAsync(me.Client), Ct);

        var entries = await UnzipAsync(download);
        var profile = JsonDocument.Parse(Encoding.UTF8.GetString(entries["profile.json"])).RootElement;
        Assert.Equal(RiderModes.WithGoals, profile.GetProperty("riderMode").GetString());
    }

    [Fact]
    public async Task AccountDeletion_ShouldRemoveRiderMode_WhenAccountIsDeleted()
    {
        await using var api = await StartAsync();
        var me = await NewMemberAsync(api);
        (await me.Client.PutAsJsonAsync("/api/v1/accounts/me/rider-mode", new SetMyRiderModeRequest(RiderModes.Training), Ct)).EnsureSuccessStatusCode();

        (await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct)).EnsureSuccessStatusCode();

        // The same address signs up again: nothing of the deleted account's choice is left on it.
        (await api.RegisterAsync(me.Email, name: "Back Again")).EnsureSuccessStatusCode();
        var again = await api.SignedInClientAsync(me.Email, TestApi.MemberPassword);
        Assert.Null((await again.GetFromJsonAsync<MeResponse>("/api/v1/accounts/me", Ct))!.RiderMode);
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
        await UploadAsync(me.Client, Fit(new FitSession(Start, 120)));
        await UploadAsync(other.Client, Fit(new FitSession(Start.AddHours(6), 120)));
        await me.Client.PostAsJsonAsync("/api/v1/bikes", new CreateBikeRequest { Name = "Road", Kind = "road", WheelCircumferenceMm = 2105, InitialDistanceM = 0 }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/analytics/goals", new CreateGoalRequest { Period = "week", Metric = "distance", Target = 1000 }, Ct);
        await me.Client.PostAsJsonAsync("/api/v1/training/long-term-goals", new { Kind = "fitter", Target = 40 }, Ct);

        var deleted = await me.Client.PostAsJsonAsync("/api/v1/accounts/me/delete", new DeleteMyAccountRequest(TestApi.MemberPassword, null), Ct);

        Assert.Equal(HttpStatusCode.NoContent, deleted.StatusCode);
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        Assert.False(await db.Users.AnyAsync(u => u.Id == me.Id, Ct));
        Assert.False(await db.Rides.AnyAsync(r => r.UserId == me.Id, Ct));
        Assert.False(await db.Set<Bike>().AnyAsync(b => b.UserId == me.Id, Ct));
        Assert.False(await db.Set<Goal>().AnyAsync(g => g.UserId == me.Id, Ct));
        Assert.False(await db.LongTermGoals.AnyAsync(g => g.UserId == me.Id, Ct));
        Assert.False(await db.Notifications.AnyAsync(n => n.UserId == me.Id, Ct));
        Assert.Equal(1, FileCount(api)); // only the other member's file is left
        Assert.Equal(HttpStatusCode.Unauthorized, (await api.LoginAsync(me.Email, TestApi.MemberPassword)).StatusCode);
        Assert.True(await db.Rides.AnyAsync(r => r.UserId == other.Id, Ct));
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
