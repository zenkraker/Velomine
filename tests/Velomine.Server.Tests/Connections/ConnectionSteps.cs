using System.Net;
using System.Net.Http.Json;
using System.Web;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Connections;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Tests.Connections;

/// <summary>What a rider, their browser and the clock do in the tests of every connected service.</summary>
public static class ConnectionSteps
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    /// <summary>What a browser holds while the rider is on Wahoo's page.</summary>
    public sealed record Approval(string State, string? Cookie);

    public static async Task<Approval> StartApprovalAsync(HttpClient member, string service = "wahoo")
    {
        var start = await member.PostAsync($"/api/v1/connections/{service}/start", null, Ct);
        start.EnsureSuccessStatusCode();
        var url = new Uri((await start.Content.ReadFromJsonAsync<StartConnectionResponse>(Ct))!.Url);
        var (address, scope) = service switch
        {
            "wahoo" => ("https://api.wahooligan.com/oauth/authorize", "user_read workouts_read offline_data"),
            "hammerhead" => ("https://api.hammerhead.io/v1/auth/oauth/authorize", "activity:read"),
            _ => ("https://connect.garmin.com/oauth2Confirm", ""),
        };
        Assert.Equal(address, url.GetLeftPart(UriPartial.Path));
        var query = HttpUtility.ParseQueryString(url.Query);
        Assert.Equal($"http://localhost/api/v1/connections/{service}/callback", query["redirect_uri"]);
        Assert.Equal("the-client", query["client_id"]);
        Assert.Equal(scope, query["scope"]);
        Assert.DoesNotContain("the-secret", url.Query);
        return new(query["state"]!, Assert.Single(start.Headers.GetValues("Set-Cookie")).Split(';')[0]);
    }

    /// <summary>Comes back from Wahoo's page and returns the result the Connections page is told.</summary>
    public static async Task<string> ReturnAsync(HttpClient browser, Approval approval, string answer = "code=" + FakeWahoo.GoodCode, string service = "wahoo")
    {
        using var request = new HttpRequestMessage(HttpMethod.Get,
            $"/api/v1/connections/{service}/callback?{answer}&state={Uri.EscapeDataString(approval.State)}");
        if (approval.Cookie is not null) request.Headers.Add("Cookie", approval.Cookie);
        var back = await browser.SendAsync(request, Ct);
        Assert.Equal(HttpStatusCode.Redirect, back.StatusCode);
        var location = back.Headers.Location!.ToString();
        Assert.StartsWith("/profile/connections?result=", location);
        return location["/profile/connections?result=".Length..];
    }

    public static async Task ConnectAsync(HttpClient member, string service = "wahoo") =>
        Assert.Equal("connected", await ReturnAsync(member, await StartApprovalAsync(member, service), service: service));

    public static async Task<ConnectionResponse> StatusAsync(HttpClient member) =>
        Assert.Single((await member.GetFromJsonAsync<ConnectionsResponse>("/api/v1/connections", Ct))!.Connections);

    public static Task SyncAsync(TestApi api) => api.Services.GetRequiredService<ConnectionSync>().RunOnceAsync(Ct);

    public static async Task<T> DbAsync<T>(TestApi api, Func<VelomineDbContext, Task<T>> use)
    {
        await using var scope = api.Services.CreateAsyncScope();
        return await use(scope.ServiceProvider.GetRequiredService<VelomineDbContext>());
    }

    /// <summary>Makes every connection due, as the passing of an hour would.</summary>
    public static Task DueAsync(TestApi api) => DbAsync(api, db => db.ServiceConnections.Where(c => c.NextCheckAt != null)
        .ExecuteUpdateAsync(s => s.SetProperty(c => c.NextCheckAt, DateTimeOffset.UtcNow.AddSeconds(-1)), Ct));

    /// <summary>The member's rides once the reader has finished with all of them.</summary>
    public static async Task<List<Ride>> ReadRidesAsync(TestApi api, Guid userId)
    {
        for (var i = 0; i < 500; i++)
        {
            var rides = await DbAsync(api, db => db.Rides.AsNoTracking().Where(r => r.UserId == userId).ToListAsync(Ct));
            if (rides.All(r => r.Status != RideStatus.Processing)) return rides;
            await Task.Delay(20, Ct);
        }

        throw new TimeoutException("The rides were still processing after 10 seconds.");
    }
}
