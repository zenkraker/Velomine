using System.Net;
using System.Net.Http.Json;
using System.Web;

namespace Velomine.Server.Tests.Connections;

/// <summary>
/// Wahoo's side of the connection, answering as https://cloud-api.wahooligan.com documents it. It stands at the network,
/// below the client under test, because there is no Wahoo to run: every request Velomine sends is real.
/// </summary>
public sealed class FakeWahoo : HttpMessageHandler
{
    public const string GoodCode = "good-code";

    private int issued;
    private string? access;
    private string? refresh;

    /// <summary>Newest first, as Wahoo lists them. A null file is a workout with none.</summary>
    public List<(long Id, byte[]? File)> Workouts { get; } = [];

    public List<string> Requests { get; } = [];

    public bool Revoked { get; private set; }

    /// <summary>The rider withdrew the approval on Wahoo's own page.</summary>
    public void WithdrawAtWahoo() => access = refresh = null;

    /// <summary>Answers every list of workouts with this instead.</summary>
    public HttpStatusCode? ListFailure { get; set; }

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct)
    {
        var uri = request.RequestUri!;
        lock (Requests) Requests.Add($"{request.Method} {uri.AbsolutePath}");
        if (uri.Host == "cdn.test")
        {
            Assert.Null(request.Headers.Authorization); // the rider's token never goes to the file host
            return new(HttpStatusCode.OK) { Content = new ByteArrayContent(Workouts.Single(w => $"/{w.Id}.fit" == uri.AbsolutePath).File!) };
        }

        if (uri.AbsolutePath == "/oauth/token")
        {
            Assert.Equal("", uri.Query);
            var form = HttpUtility.ParseQueryString(await request.Content!.ReadAsStringAsync(ct));
            Assert.Equal("the-secret", form["client_secret"]);
            var good = form["grant_type"] == "authorization_code" ? form["code"] == GoodCode : refresh is not null && form["refresh_token"] == refresh;
            if (!good) return new(HttpStatusCode.BadRequest) { Content = JsonContent.Create(new { error = "invalid_grant" }) };
            issued++;
            (access, refresh) = ($"access-{issued}", $"refresh-{issued}");
            return Ok(new { access_token = access, refresh_token = refresh, expires_in = 7200, token_type = "Bearer" });
        }

        if (access is null || request.Headers.Authorization?.Parameter != access) return new(HttpStatusCode.Unauthorized);
        switch (uri.AbsolutePath)
        {
            case "/v1/user":
                return Ok(new { id = 60462, first = "Ada" });
            case "/v1/permissions":
                Revoked = true;
                return Ok(new { success = "Application has been revoked" });
            case "/v1/workouts" when ListFailure is { } failure:
                return new(failure);
            case "/v1/workouts":
                var page = int.Parse(HttpUtility.ParseQueryString(uri.Query)["page"]!);
                return Ok(new
                {
                    workouts = Workouts.Skip((page - 1) * 30).Take(30).Select(w => new
                    {
                        id = w.Id,
                        name = "Cycling",
                        workout_summary = w.File is null ? null : new { file = new { url = $"https://cdn.test/{w.Id}.fit?signature=x" } },
                    }),
                    total = Workouts.Count,
                    page,
                    per_page = 30,
                });
            default:
                return new(HttpStatusCode.NotFound);
        }
    }

    private static HttpResponseMessage Ok(object body) => new(HttpStatusCode.OK) { Content = JsonContent.Create(body) };
}
