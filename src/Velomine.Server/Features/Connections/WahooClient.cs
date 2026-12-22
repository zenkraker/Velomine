using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.Extensions.Options;

namespace Velomine.Server.Features.Connections;

public sealed record WahooTokens(
    [property: JsonPropertyName("access_token")] string AccessToken,
    [property: JsonPropertyName("refresh_token")] string RefreshToken,
    [property: JsonPropertyName("expires_in")] int ExpiresIn);

public sealed record WahooFile(string? Url);

public sealed record WahooSummary(WahooFile? File);

public sealed record WahooWorkout(long Id, [property: JsonPropertyName("workout_summary")] WahooSummary? Summary);

public sealed record WahooWorkouts(List<WahooWorkout> Workouts);

/// <summary>Wahoo refused the rider's approval: it was withdrawn, or it ran out. Only connecting again helps.</summary>
public sealed class WahooRefusedException() : Exception("Wahoo no longer accepts this connection.");

/// <summary>The few calls Velomine makes to Wahoo's Cloud API (https://cloud-api.wahooligan.com).</summary>
public sealed class WahooClient(HttpClient http, IOptions<ConnectionsOptions> options)
{
    private const string Base = "https://api.wahooligan.com";

    // user_read names the rider for the webhook, workouts_read lists the rides, offline_data keeps the approval working
    // (and the webhook coming) while the rider is away.
    private const string Scopes = "user_read workouts_read offline_data";

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    /// <summary>Wahoo's own page, where the rider signs in and approves.</summary>
    public string AuthorizeUrl(string redirectUri, string state) => QueryHelpers.AddQueryString(Base + "/oauth/authorize", new Dictionary<string, string?>
    {
        ["client_id"] = options.Value.Wahoo.ClientId,
        ["redirect_uri"] = redirectUri,
        ["scope"] = Scopes,
        ["response_type"] = "code",
        ["state"] = state,
    });

    public Task<WahooTokens> ExchangeAsync(string code, string redirectUri, CancellationToken ct) =>
        TokenAsync(new() { ["grant_type"] = "authorization_code", ["code"] = code, ["redirect_uri"] = redirectUri }, ct);

    public Task<WahooTokens> RefreshAsync(string refreshToken, CancellationToken ct) =>
        TokenAsync(new() { ["grant_type"] = "refresh_token", ["refresh_token"] = refreshToken }, ct);

    public async Task<string> UserIdAsync(string accessToken, CancellationToken ct) =>
        (await GetAsync<JsonElement>("/v1/user", accessToken, ct)).GetProperty("id").ToString();

    /// <summary>One page of the rider's workouts, newest first; empty past the last.</summary>
    public async Task<List<WahooWorkout>> WorkoutsAsync(string accessToken, int page, CancellationToken ct) =>
        (await GetAsync<WahooWorkouts>($"/v1/workouts?page={page}&per_page=30", accessToken, ct)).Workouts;

    /// <summary>Withdraws the rider's approval at Wahoo.</summary>
    public async Task RevokeAsync(string accessToken, CancellationToken ct)
    {
        using var request = new HttpRequestMessage(HttpMethod.Delete, Base + "/v1/permissions");
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        using var response = await http.SendAsync(request, ct);
        response.EnsureSuccessStatusCode();
    }

    /// <summary>The original FIT file. Its address carries its own permission, so the rider's token is not sent there.</summary>
    public Task<HttpResponseMessage> DownloadAsync(Uri file, CancellationToken ct) =>
        http.GetAsync(file, HttpCompletionOption.ResponseHeadersRead, ct);

    private async Task<T> GetAsync<T>(string path, string accessToken, CancellationToken ct)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, Base + path);
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        using var response = await http.SendAsync(request, ct);
        return await ReadAsync<T>(response, [HttpStatusCode.Unauthorized, HttpStatusCode.Forbidden], ct);
    }

    private async Task<WahooTokens> TokenAsync(Dictionary<string, string> form, CancellationToken ct)
    {
        form["client_id"] = options.Value.Wahoo.ClientId!;
        form["client_secret"] = options.Value.Wahoo.ClientSecret!;
        // In the body, not the query string Wahoo's examples use: a secret in an address ends up in logs.
        using var response = await http.PostAsync(Base + "/oauth/token", new FormUrlEncodedContent(form), ct);
        // Only invalid_grant is about this rider. Wrong app keys answer 401, and must not make every rider connect again.
        if (response.StatusCode == HttpStatusCode.BadRequest
            && (await response.Content.ReadAsStringAsync(ct)).Contains("invalid_grant", StringComparison.Ordinal))
            throw new WahooRefusedException();
        return await ReadAsync<WahooTokens>(response, [], ct);
    }

    private static async Task<T> ReadAsync<T>(HttpResponseMessage response, HttpStatusCode[] refusals, CancellationToken ct)
    {
        if (refusals.Contains(response.StatusCode)) throw new WahooRefusedException();
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadFromJsonAsync<T>(Json, ct) ?? throw new JsonException("Wahoo sent an empty answer.");
    }
}
