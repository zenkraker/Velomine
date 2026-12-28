using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Options;

namespace Velomine.Server.Features.Connections;

/// <summary>Wahoo's Cloud API (https://cloud-api.wahooligan.com).</summary>
public sealed class WahooClient(HttpClient http, IOptions<ConnectionsOptions> options) : ServiceClient(http, options.Value.Wahoo)
{
    private const string Base = "https://api.wahooligan.com";
    public const string AuthorizeUrl = Base + "/oauth/authorize";
    public const string TokenUrl = Base + "/oauth/token";

    private sealed record Workouts([property: JsonPropertyName("workouts")] List<Workout> Items);

    private sealed record Workout(long Id, [property: JsonPropertyName("workout_summary")] Summary? Summary);

    private sealed record Summary(WorkoutFile? File);

    private sealed record WorkoutFile(string? Url);

    public override string Service => ConnectionServices.Wahoo;

    public override bool NewestFirst => true;

    protected override string TokenAddress => TokenUrl;

    public override async Task<string> UserIdAsync(string accessToken, JsonElement tokens, CancellationToken ct) =>
        (await GetAsync<JsonElement>(Base + "/v1/user", accessToken, ct)).GetProperty("id").ToString();

    public override async Task<ServicePage> ActivitiesAsync(string accessToken, int page, CancellationToken ct)
    {
        var workouts = (await GetAsync<Workouts>($"{Base}/v1/workouts?page={page}&per_page=30", accessToken, ct)).Items;
        return new(
            [.. workouts.Select(w => new ServiceActivity(w.Id.ToString(CultureInfo.InvariantCulture),
                Uri.TryCreate(w.Summary?.File?.Url, UriKind.Absolute, out var file) && file.Scheme == Uri.UriSchemeHttps ? file : null))],
            workouts.Count == 0);
    }

    public override async Task RevokeAsync(string accessToken, CancellationToken ct)
    {
        using var response = await SendAsync(HttpMethod.Delete, Base + "/v1/permissions", accessToken, ct);
        response.EnsureSuccessStatusCode();
    }

    /// <summary>The file's address carries its own permission, so the rider's token is not sent there.</summary>
    public override Task<HttpResponseMessage> DownloadAsync(string accessToken, Uri file, CancellationToken ct) =>
        Http.GetAsync(file, HttpCompletionOption.ResponseHeadersRead, ct);
}
