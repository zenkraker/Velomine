using System.Text.Json;
using Microsoft.Extensions.Options;

namespace Velomine.Server.Features.Connections;

/// <summary>
/// Garmin Connect's Activity API. It has no list to read: Garmin announces each new activity to
/// <see cref="GarminWebhook"/>, with the address of its file, so what was recorded before connecting never comes.
/// </summary>
public sealed class GarminClient(HttpClient http, IOptions<ConnectionsOptions> options) : ServiceClient(http, options.Value.Garmin)
{
    private const string Rest = "https://apis.garmin.com/wellness-api/rest/";
    public const string AuthorizeUrl = "https://connect.garmin.com/oauth2Confirm";
    public const string TokenUrl = "https://connectapi.garmin.com/di-oauth2-service/oauth/token";

    public override string Service => ConnectionServices.Garmin;

    public override bool HasHistory => false;

    protected override string TokenAddress => TokenUrl;

    /// <summary>The rider's token goes to a file's address, so only Garmin's own is taken from a message.</summary>
    public static bool IsFile(Uri address) => address.AbsoluteUri.StartsWith(Rest, StringComparison.Ordinal);

    public override async Task<string> UserIdAsync(string accessToken, JsonElement tokens, CancellationToken ct) =>
        (await GetAsync<JsonElement>(Rest + "user/id", accessToken, ct)).GetProperty("userId").ToString();

    /// <summary>Nothing to list, but the rider can switch activities off at Garmin and keep the rest, so that is asked.</summary>
    public override async Task<ServicePage> ActivitiesAsync(string accessToken, int page, CancellationToken ct)
    {
        var answer = await GetAsync<JsonElement>(Rest + "user/permissions", accessToken, ct);
        // Documented as a plain list, and seen inside an object.
        var allowed = answer.ValueKind == JsonValueKind.Object ? answer.GetProperty("permissions") : answer;
        if (!allowed.EnumerateArray().Any(p => p.GetString() == "ACTIVITY_EXPORT")) throw new ServiceRefusedException();
        return new([], true);
    }

    public override async Task RevokeAsync(string accessToken, CancellationToken ct)
    {
        using var response = await SendAsync(HttpMethod.Delete, Rest + "user/registration", accessToken, ct);
        response.EnsureSuccessStatusCode();
    }
}
