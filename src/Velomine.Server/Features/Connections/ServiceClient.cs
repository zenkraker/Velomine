using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Velomine.Server.Features.Connections;

public sealed record ServiceTokens(
    [property: JsonPropertyName("access_token")] string AccessToken,
    [property: JsonPropertyName("refresh_token")] string? RefreshToken,
    [property: JsonPropertyName("expires_in")] int ExpiresIn);

/// <param name="File">Where its original file is; null when it has none.</param>
public sealed record ServiceActivity(string Id, Uri? File);

/// <param name="Last">There is no page after this one.</param>
public sealed record ServicePage(IReadOnlyList<ServiceActivity> Activities, bool Last);

/// <summary>The service refused the rider's approval: it was withdrawn, or it ran out. Only connecting again helps.</summary>
public sealed class ServiceRefusedException() : Exception("The service no longer accepts this connection.");

/// <summary>The few calls Velomine makes to a connected service: what differs between them is in the class for each.</summary>
public abstract class ServiceClient(HttpClient http, ServiceOptions app)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    /// <summary>One of <see cref="ConnectionServices"/>.</summary>
    public abstract string Service { get; }

    /// <summary>Whether a page of only known activities means that every later page is known too.</summary>
    public virtual bool NewestFirst => false;

    /// <summary>Whether it gives what the rider recorded before connecting.</summary>
    public virtual bool HasHistory => true;

    public ServiceOptions App => app;

    protected HttpClient Http => http;

    protected abstract string TokenAddress { get; }

    /// <summary>The rider's id at the service, which its webhook names them by.</summary>
    /// <param name="tokens">The service's whole answer to the approval.</param>
    public abstract Task<string> UserIdAsync(string accessToken, JsonElement tokens, CancellationToken ct);

    /// <summary>One page of the rider's activities, from page 1.</summary>
    public abstract Task<ServicePage> ActivitiesAsync(string accessToken, int page, CancellationToken ct);

    /// <summary>Withdraws the rider's approval at the service.</summary>
    public abstract Task RevokeAsync(string accessToken, CancellationToken ct);

    /// <summary>The original FIT file.</summary>
    public virtual Task<HttpResponseMessage> DownloadAsync(string accessToken, Uri file, CancellationToken ct) =>
        SendAsync(HttpMethod.Get, file.AbsoluteUri, accessToken, ct);

    public async Task<ServiceTokens> RefreshAsync(string refreshToken, CancellationToken ct)
    {
        // In the body, never the query string: a secret in an address ends up in logs.
        using var response = await http.PostAsync(TokenAddress, new FormUrlEncodedContent(new Dictionary<string, string?>
        {
            ["grant_type"] = "refresh_token",
            ["refresh_token"] = refreshToken,
            ["client_id"] = app.ClientId,
            ["client_secret"] = app.ClientSecret,
        }), ct);
        // Wrong app keys are not about this rider, and must not make every rider connect again.
        if (response.StatusCode == HttpStatusCode.BadRequest
            && !(await response.Content.ReadAsStringAsync(ct)).Contains("invalid_client", StringComparison.Ordinal))
            throw new ServiceRefusedException();
        return await ReadAsync<ServiceTokens>(response, ct);
    }

    protected async Task<T> GetAsync<T>(string address, string accessToken, CancellationToken ct)
    {
        using var response = await SendAsync(HttpMethod.Get, address, accessToken, ct);
        if (response.StatusCode is HttpStatusCode.Unauthorized or HttpStatusCode.Forbidden) throw new ServiceRefusedException();
        return await ReadAsync<T>(response, ct);
    }

    protected async Task<HttpResponseMessage> SendAsync(HttpMethod method, string address, string accessToken, CancellationToken ct)
    {
        using var request = new HttpRequestMessage(method, address);
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        return await http.SendAsync(request, HttpCompletionOption.ResponseHeadersRead, ct);
    }

    private static async Task<T> ReadAsync<T>(HttpResponseMessage response, CancellationToken ct)
    {
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadFromJsonAsync<T>(Json, ct) ?? throw new JsonException("The service sent an empty answer.");
    }
}
