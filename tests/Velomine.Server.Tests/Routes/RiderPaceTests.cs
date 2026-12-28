using System.Net.Http.Json;
using Microsoft.Extensions.DependencyInjection;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>A rider's own time for a route (docs/training-models.md S5).</summary>
public sealed class RiderPaceTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    [Fact]
    public void RiderPace_ShouldCountClimbingAsFlatDistance_WhenItTimesARoute()
    {
        // 20 km with 200 m up is 24 flat km: in 3000, 4000 and 4800 s that is 8, 6 and 5 m/s, and the middle is 6.
        var pace = RiderPace.Of([(20_000, 200, 3000), (20_000, 200, 4000), (20_000, 200, 4800)]);

        Assert.Equal(6, pace!.Value, 6);
        // 30 km with 300 m up is 36 flat km: 6000 s at 6 m/s.
        Assert.Equal(6000, RiderPace.TimeFor(30_000, 300, pace.Value)!.Value, 6);
        Assert.Null(RiderPace.TimeFor(30_000, null, pace.Value));
        Assert.Null(RiderPace.Of([(20_000, 200, 3000), (20_000, 200, 4000)]));
    }

    [Fact]
    public async Task RouteTime_ShouldBeTheRidersOwn_WhenTheyHaveRiddenEnough()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            Ride Past(int daysAgo, double movingS, string environment = Environments.Outdoor, string assist = Assists.None) => new()
            {
                Id = Guid.CreateVersion7(),
                UserId = world.Loner.Id,
                Status = RideStatus.Ready,
                FileSha256 = $"{daysAgo}",
                FileName = "ride.fit",
                DedupKey = $"test:{daysAgo}",
                UploadedAt = DateTimeOffset.UtcNow,
                StartTime = DateTimeOffset.UtcNow.AddDays(-daysAgo),
                DistanceM = 20_000,
                ElevationGainM = 0,
                MovingS = movingS,
                Environment = environment,
                Assist = assist,
            };
            // 5 m/s outdoors; the trainer and the e-bike say nothing about the road.
            db.Rides.AddRange(Past(1, 4000), Past(2, 4000), Past(3, 4000),
                Past(4, 1000, Environments.Indoor), Past(5, 1000, Environments.Indoor), Past(6, 1000, Environments.Indoor),
                Past(7, 1000, assist: "ebike"));
            await db.SaveChangesAsync(Ct);
        }

        var mine = (await world.Loner.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct))!;
        var theirs = (await world.OtherRider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct))!;
        var hit = Assert.Single((await world.Loner.Client.GetFromJsonAsync<RouteSearchResponse>(
            "/api/v1/routes/search?minLatitude=45&maxLatitude=47&minLongitude=10&maxLongitude=12", Ct))!.Routes);

        Assert.Equal((mine.DistanceM + 20 * mine.ClimbingM!.Value) / 5, mine.RiderTimeS!.Value, 3);
        Assert.Equal(RouteTimeSources.Rides, mine.RiderTimeSource);
        Assert.Equal((mine.RiderTimeS, RouteTimeSources.Rides, false), (hit.EstimatedTimeS, hit.EstimateSource, hit.IsReferenceEstimate));
        // Another rider with no rides, FTP or weight has no time of their own, and never sees this one's.
        Assert.Null(theirs.RiderTimeS);
        Assert.Null(theirs.RiderTimeSource);
        Assert.Equal(mine.EstimatedTimeS, theirs.EstimatedTimeS);
    }
}
