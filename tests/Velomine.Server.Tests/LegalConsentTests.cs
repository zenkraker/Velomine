using System.Net;
using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;
using static Velomine.Server.Tests.Rides.TestRideFiles;

namespace Velomine.Server.Tests;

/// <summary>The hosted service's terms and health data consent: asked there only, recorded, enforced and withdrawn.</summary>
public sealed class LegalConsentTests(PostgresFixture postgres)
{
    private const string Terms = "/api/v1/accounts/me/terms";
    private const string Health = "/api/v1/accounts/me/health-consent";
    private const string Profile = "/api/v1/accounts/me/profile";

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private Task<TestApi> StartAsync(bool cloud = true) =>
        TestApi.StartAsync(postgres, b => b.UseSetting("Velomine:Accounts:Cloud", cloud ? "true" : "false"));

    private static Task<HttpResponseMessage> AcceptAsync(HttpClient client, bool health, int version = LegalConsent.TermsVersion, bool accepted = true) =>
        client.PostAsJsonAsync(Terms, new AcceptTermsRequest(version, accepted, health), Ct);

    private static async Task<MeResponse> MeAsync(HttpClient client) =>
        (await client.GetFromJsonAsync<MeResponse>("/api/v1/accounts/me", Ct))!;

    private static async Task AssertNeedsConsentAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.Forbidden, response.StatusCode);
        Assert.Contains(LegalConsent.HealthRequiredCode, await response.Content.ReadAsStringAsync(Ct));
    }

    private static Task<HttpResponseMessage> UploadAsync(HttpClient client, string route) =>
        client.PostAsync(route, new MultipartFormDataContent { { new ByteArrayContent(Fit(new FitSession(Start, 600))), "file", "ride.fit" } }, Ct);

    private static string[] StoredFiles(TestApi api) => Directory.GetFiles(api.FilesPath, "*", SearchOption.AllDirectories);

    [Fact]
    public async Task Terms_ShouldNotBeAsked_WhenTheServerIsSelfHosted()
    {
        await using var api = await StartAsync(cloud: false);
        var client = await api.NewMemberClientAsync();

        var me = await MeAsync(client);
        Assert.Null(me.TermsRequired);
        Assert.Null(me.HealthDataAllowed);
        // Withdrawing deletes rides, so a server that never asks must not offer it.
        Assert.Equal(HttpStatusCode.NotFound, (await client.PutAsJsonAsync(Health, new SetHealthConsentRequest(false), Ct)).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await AcceptAsync(client, health: true)).StatusCode);
        Assert.Equal("ready", (await TestApi.UploadAndWaitAsync(client, Fit(new FitSession(Start, 600)))).Status);
    }

    [Fact]
    public async Task Terms_ShouldBeAskedUntilAccepted_WhenTheServiceIsHosted()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        Assert.True((await MeAsync(member.Client)).TermsRequired);

        // Terms the member was not shown, or did not agree to, are never recorded.
        Assert.Equal(HttpStatusCode.BadRequest, (await AcceptAsync(member.Client, health: false, LegalConsent.TermsVersion - 1)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await AcceptAsync(member.Client, health: false, accepted: false)).StatusCode);
        Assert.True((await MeAsync(member.Client)).TermsRequired);

        (await AcceptAsync(member.Client, health: false)).EnsureSuccessStatusCode();
        var me = await MeAsync(member.Client);
        Assert.False(me.TermsRequired);
        Assert.False(me.HealthDataAllowed);
        await using var scope = api.Services.CreateAsyncScope();
        var user = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().Users.SingleAsync(u => u.Id == member.Id, Ct);
        Assert.Equal(LegalConsent.TermsVersion, user.TermsVersion);
        Assert.NotNull(user.TermsAcceptedAt);
        Assert.Null(user.HealthConsentAt);
    }

    [Fact]
    public async Task HealthData_ShouldBeRefused_WhenTheMemberDidNotAllowIt()
    {
        await using var api = await StartAsync();
        var client = await api.NewMemberClientAsync();
        (await AcceptAsync(client, health: false)).EnsureSuccessStatusCode();

        await AssertNeedsConsentAsync(await UploadAsync(client, "/api/v1/rides/uploads"));
        await AssertNeedsConsentAsync(await UploadAsync(client, "/api/v1/rides/imports"));
        await AssertNeedsConsentAsync(await client.PutAsJsonAsync("/api/v1/accounts/me/ftp", new SetFtpRequest(250), Ct));
        await AssertNeedsConsentAsync(await client.PutAsJsonAsync("/api/v1/accounts/me/heart-rate/max", new SetHeartRateRequest(185), Ct));
        await AssertNeedsConsentAsync(await client.PutAsJsonAsync("/api/v1/accounts/me/critical-power", new { criticalPowerW = 250, wPrimeJ = 20000 }, Ct));
        await AssertNeedsConsentAsync(await client.PutAsJsonAsync(Profile, new UpdateProfileRequest("Rider", null, 70, null, null, "monday"), Ct));
        // The rest of the profile needs no health consent.
        (await client.PutAsJsonAsync(Profile, new UpdateProfileRequest("Rider", null, null, null, null, "monday"), Ct)).EnsureSuccessStatusCode();
        Assert.DoesNotContain(StoredFiles(api), f => !f.Contains("keys"));
    }

    [Fact]
    public async Task WithdrawHealthConsent_ShouldDeleteOnlyThatMembersHealthData_WhenTheyWithdraw()
    {
        await using var api = await StartAsync();
        var member = await api.NewMemberAsync();
        var other = await api.NewMemberAsync();
        (await AcceptAsync(member.Client, health: true)).EnsureSuccessStatusCode();
        (await AcceptAsync(other.Client, health: true)).EnsureSuccessStatusCode();
        (await member.Client.PutAsJsonAsync(Profile, new UpdateProfileRequest("Rider", 250, 70, null, null, "monday", MaxHeartRate: 185), Ct)).EnsureSuccessStatusCode();
        var shared = Fit(new FitSession(Start, 600));
        var own = Fit(new FitSession(Start.AddDays(1), 900));
        await TestApi.UploadAndWaitAsync(member.Client, shared);
        await TestApi.UploadAndWaitAsync(member.Client, own);
        var othersRide = await TestApi.UploadAndWaitAsync(other.Client, shared);

        var response = await member.Client.PutAsJsonAsync(Health, new SetHealthConsentRequest(false), Ct);

        response.EnsureSuccessStatusCode();
        Assert.False((await response.Content.ReadFromJsonAsync<MeResponse>(Ct))!.HealthDataAllowed);
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        Assert.Equal([othersRide.Id], await db.Rides.Select(r => r.Id).ToListAsync(Ct));
        Assert.False(await db.FtpHistory.AnyAsync(h => h.UserId == member.Id, Ct));
        Assert.False(await db.HeartRateHistory.AnyAsync(h => h.UserId == member.Id, Ct));
        var user = await db.Users.SingleAsync(u => u.Id == member.Id, Ct);
        Assert.Null(user.FtpW);
        Assert.Null(user.WeightKg);
        Assert.Null(user.MaxHeartRateBpm);
        // The file both uploaded stays for the other member; the member's own is gone from the disk.
        Assert.Single(StoredFiles(api), f => !f.Contains("keys"));
        await AssertNeedsConsentAsync(await UploadAsync(member.Client, "/api/v1/rides/uploads"));

        // Allowing it again is as easy as withdrawing it.
        (await member.Client.PutAsJsonAsync(Health, new SetHealthConsentRequest(true), Ct)).EnsureSuccessStatusCode();
        Assert.Equal("ready", (await TestApi.UploadAndWaitAsync(member.Client, own)).Status);
    }
}
