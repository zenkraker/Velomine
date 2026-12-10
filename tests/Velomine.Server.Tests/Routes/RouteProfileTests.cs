using System.Net.Http.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Velomine.Server.Data;
using Velomine.Server.Features.Routes;
using static Velomine.Server.Tests.Routes.RoutesTestKit;

namespace Velomine.Server.Tests.Routes;

/// <summary>A route is measured once when it is saved, and measured again by the worker when the version is raised.</summary>
public sealed class RouteProfileTests(PostgresFixture postgres)
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private static async Task<string?> VectorOfAsync(TestApi api, Guid routeId)
    {
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        return (await db.Database.SqlQuery<string?>($"SELECT profile_vector::text AS \"Value\" FROM routes.route_profiles WHERE route_id = {routeId}").ToListAsync(Ct)).Single();
    }

    [Fact]
    public async Task CreateRoute_ShouldStoreTheProfile_WhenTheRouteIsSaved()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);

        var route = await CreateRouteAsync(world.Rider.Client, LineRequest("Lake loop", "gravel"));

        await using var scope = api.Services.CreateAsyncScope();
        var profile = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteProfiles.SingleAsync(p => p.RouteId == route.Id, Ct);
        Assert.Equal(RouteProfiler.Version, profile.AnalysisVersion);
        Assert.True(profile.HasElevation);
        Assert.InRange(profile.DistanceM, 1_000, 1_300);
        Assert.NotNull(profile.EstimatedTimeS);
        Assert.NotNull(profile.SteepestGradePct);
        Assert.InRange(profile.MinLatitude, 45.99, 46.0);
        Assert.True(profile.MaxLatitude > 46.008);
        var vector = await VectorOfAsync(api, route.Id);
        Assert.StartsWith("[", vector);
        Assert.Equal(RouteProfiler.VectorLength, vector!.Split(',').Length);
        // Gravel is the second surface of the four.
        Assert.EndsWith(",0,1,0,0]", vector);
    }

    [Fact]
    public async Task GetRoute_ShouldShowTheEstimateWithItsAssumptions_WhenTheRouteIsMeasured()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client, LineRequest(audience: "everyone"));

        var seenByAnother = await world.OtherRider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct);
        var seenByOwner = await world.Rider.Client.GetFromJsonAsync<RouteDetailResponse>($"/api/v1/routes/{route.Id}", Ct);

        // The estimate is one reference rider's, so it is the same for every rider.
        Assert.NotNull(seenByAnother!.EstimatedTimeS);
        Assert.Equal(seenByOwner!.EstimatedTimeS, seenByAnother.EstimatedTimeS);
        Assert.Equal((65, 75), (seenByAnother.EstimateEffortPercent, seenByAnother.EstimateRiderKg));
        Assert.Equal(route.EstimatedTimeS, seenByOwner.EstimatedTimeS);
    }

    // An empty list is what the generated client sends when the elevation is left out.
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task CreateRoute_ShouldStoreNoGradeAndNoVector_WhenTheLineHasNoElevation(bool emptyList)
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var request = LineRequest();
        request.Elevation = emptyList ? [] : null;

        var route = await CreateRouteAsync(world.Rider.Client, request);

        Assert.Null(route.EstimatedTimeS);
        await using var scope = api.Services.CreateAsyncScope();
        var profile = await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteProfiles.SingleAsync(p => p.RouteId == route.Id, Ct);
        Assert.False(profile.HasElevation);
        Assert.Null(profile.SteepestGradePct);
        Assert.Null(profile.LongestClimbM);
        Assert.Null(profile.EstimatedTimeS);
        Assert.Null(await VectorOfAsync(api, route.Id));
    }

    [Fact]
    public async Task CreateRoute_ShouldMeasureOnlyTheRidesLine_WhenTheRouteComesFromARide()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        await AddZoneAsync(world.Rider.Client, 46.0, 11.0, 500);
        var rideId = await UploadRideAsync(world.Rider.Client);

        var route = await CreateRouteAsync(world.Rider.Client, new CreateRouteRequest { RideId = rideId, Name = "Morning", Surface = "road" });

        // The profile is of the line that was stored, with the zone cut out: it holds no time, power or heart rate.
        await using var scope = api.Services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
        var profile = await db.RouteProfiles.SingleAsync(p => p.RouteId == route.Id, Ct);
        Assert.InRange(profile.DistanceM, 4_000, 4_500);
        Assert.True(profile.MinLatitude > 46.003);
        var columns = await db.Database.SqlQuery<string>($"SELECT column_name AS \"Value\" FROM information_schema.columns WHERE table_schema = 'routes' AND table_name = 'route_profiles'").ToListAsync(Ct);
        Assert.DoesNotContain(columns, c => c.Contains("power", StringComparison.Ordinal) || c.Contains("heart", StringComparison.Ordinal) || c.Contains("user", StringComparison.Ordinal));
    }

    [Fact]
    public async Task RouteProfileWorker_ShouldMeasureAgain_WhenTheVersionOnARouteIsOld()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var old = await CreateRouteAsync(world.Rider.Client, LineRequest("Old"));
        var current = await CreateRouteAsync(world.Rider.Client, LineRequest("Current"));
        var unmeasured = await CreateRouteAsync(world.Rider.Client, LineRequest("Unmeasured"));
        await using (var scope = api.Services.CreateAsyncScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            await db.Database.ExecuteSqlInterpolatedAsync($"UPDATE routes.route_profiles SET analysis_version = 0, steepest_grade_pct = 99, profile_vector = NULL WHERE route_id = {old.Id}", Ct);
            await db.Database.ExecuteSqlInterpolatedAsync($"DELETE FROM routes.route_profiles WHERE route_id = {unmeasured.Id}", Ct);
        }

        var worker = api.Services.GetRequiredService<RouteProfileWorker>();
        var measured = await worker.RunOnceAsync(Ct);

        Assert.Equal(2, measured);
        await using var check = api.Services.CreateAsyncScope();
        var profiles = await check.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteProfiles.ToDictionaryAsync(p => p.RouteId, Ct);
        Assert.All(profiles.Values, p => Assert.Equal(RouteProfiler.Version, p.AnalysisVersion));
        Assert.True(profiles[old.Id].SteepestGradePct < 50);
        Assert.NotNull(await VectorOfAsync(api, old.Id));
        Assert.Contains(unmeasured.Id, profiles.Keys);
        Assert.Contains(current.Id, profiles.Keys);
        // Nothing is left to measure.
        Assert.Equal(0, await worker.RunOnceAsync(Ct));
    }

    [Fact]
    public async Task DeleteRoute_ShouldRemoveTheProfile_WhenTheOwnerDeletesTheRoute()
    {
        await using var api = await StartAsync(postgres);
        var world = await NewWorldAsync(api);
        var route = await CreateRouteAsync(world.Rider.Client);

        (await world.Rider.Client.DeleteAsync($"/api/v1/routes/{route.Id}", Ct)).EnsureSuccessStatusCode();

        await using var scope = api.Services.CreateAsyncScope();
        Assert.False(await scope.ServiceProvider.GetRequiredService<VelomineDbContext>().RouteProfiles.AnyAsync(Ct));
    }

    [Theory]
    [InlineData("true", true)]
    [InlineData("false", false)]
    public void AddRoutes_ShouldRunTheWorkerOnlyWhereBackgroundWorkIsEnabled_WhenTheServerStarts(string enabled, bool runs)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["Velomine:Background:Enabled"] = enabled })
            .Build();
        var services = new ServiceCollection().AddRoutes(configuration);

        var hosted = services.Any(d => d.ServiceType == typeof(IHostedService));

        Assert.Equal(runs, hosted);
    }
}
