using System.Net;
using System.Net.Http.Json;
using Velomine.Server.Features.Accounts;

namespace Velomine.Server.Tests;

public sealed class TelemetryTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private Task<TestApi> StartAsync() =>
        TestApi.StartAsync(postgres, b => b.UseSetting("Velomine:Accounts:RequireAdminApproval", "false"));

    private static async Task<(HttpClient Client, string Email)> NewMemberAsync(TestApi api)
    {
        var email = TestApi.NewEmail();
        (await api.RegisterAsync(email)).EnsureSuccessStatusCode();
        return (await api.SignedInClientAsync(email, TestApi.MemberPassword), email);
    }

    [Fact]
    public async Task Telemetry_ShouldFollowTheChoice_WhenTheMemberOptsInAndOut()
    {
        await using var api = await StartAsync();
        var (client, _) = await NewMemberAsync(api);

        var saved = await client.PutAsJsonAsync(
            "/api/v1/accounts/me/telemetry",
            new SetTelemetryRequest(Crash: true, Usage: false),
            Ct);
        var telemetry = await client.GetFromJsonAsync<TelemetryResponse>("/api/v1/accounts/me/telemetry", Ct);

        Assert.Equal(HttpStatusCode.OK, saved.StatusCode);
        Assert.False(telemetry!.ConsentRequired);
        Assert.True(telemetry.Crash);
        Assert.False(telemetry.Usage);

        (await client.PutAsJsonAsync("/api/v1/accounts/me/telemetry", new SetTelemetryRequest(false, false), Ct))
            .EnsureSuccessStatusCode();

        telemetry = await client.GetFromJsonAsync<TelemetryResponse>("/api/v1/accounts/me/telemetry", Ct);
        var me = await client.GetFromJsonAsync<MeResponse>("/api/v1/accounts/me", Ct);
        Assert.False(telemetry!.ConsentRequired);
        Assert.False(telemetry.Crash);
        Assert.False(telemetry.Usage);
        Assert.False(me!.TelemetryCrash);
        Assert.False(me.TelemetryUsage);
    }

    [Fact]
    public async Task Telemetry_ShouldBeEachMembersOwn_WhenTwoMembersShareTheServer()
    {
        await using var api = await StartAsync();
        var (mine, _) = await NewMemberAsync(api);
        var (theirs, _) = await NewMemberAsync(api);

        (await mine.PutAsJsonAsync("/api/v1/accounts/me/telemetry", new SetTelemetryRequest(true, true), Ct))
            .EnsureSuccessStatusCode();
        var other = await theirs.GetFromJsonAsync<TelemetryResponse>("/api/v1/accounts/me/telemetry", Ct);

        // Theirs is what a member who never chose has: everything off, and still to be asked.
        Assert.True(other!.ConsentRequired);
        Assert.False(other.Crash);
        Assert.False(other.Usage);
        var me = await theirs.GetFromJsonAsync<MeResponse>("/api/v1/accounts/me", Ct);
        Assert.True(me!.TelemetryConsentRequired);
        Assert.False(me.TelemetryCrash);
        Assert.False(me.TelemetryUsage);
    }
}
