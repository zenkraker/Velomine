using System.Text.Json;
using Microsoft.Extensions.Options;

namespace Velomine.Server.Features.Connections;

/// <summary>The Hammerhead API, for Karoo bike computers (https://api.hammerhead.io/v1/docs).</summary>
public sealed class HammerheadClient(HttpClient http, IOptions<ConnectionsOptions> options) : ServiceClient(http, options.Value.Hammerhead)
{
    private const string Auth = "https://api.hammerhead.io/v1/auth/oauth";
    private const string Activities = "https://api.hammerhead.io/v1/api/activities";
    public const string AuthorizeUrl = Auth + "/authorize";
    public const string TokenUrl = Auth + "/token";

    private sealed record Page(List<Activity> Data, int CurrentPage, int TotalPages);

    private sealed record Activity(string Id);

    public override string Service => ConnectionServices.Hammerhead;

    protected override string TokenAddress => TokenUrl;

    public override Task<string> UserIdAsync(string accessToken, JsonElement tokens, CancellationToken ct) =>
        Task.FromResult(tokens.GetProperty("user_id").ToString());

    public override async Task<ServicePage> ActivitiesAsync(string accessToken, int page, CancellationToken ct)
    {
        var found = await GetAsync<Page>($"{Activities}?page={page}&perPage=100", accessToken, ct);
        return new(
            [.. found.Data.Select(a => new ServiceActivity(a.Id, new Uri($"{Activities}/{Uri.EscapeDataString(a.Id)}/file")))],
            found.Data.Count == 0 || found.CurrentPage >= found.TotalPages);
    }

    /// <summary>Hammerhead also removes the routes and workouts an app sent there; Velomine sends none.</summary>
    public override async Task RevokeAsync(string accessToken, CancellationToken ct)
    {
        using var response = await Http.PostAsync(Auth + "/deauthorize", new FormUrlEncodedContent(new Dictionary<string, string?>
        {
            ["client_id"] = App.ClientId,
            ["client_secret"] = App.ClientSecret,
            ["token"] = accessToken,
        }), ct);
        response.EnsureSuccessStatusCode();
    }
}
