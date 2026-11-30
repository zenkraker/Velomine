using System.Globalization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Velomine.Server.Data;

namespace Velomine.Server.Features.Routes;

/// <summary>
/// What was measured about a route when it was saved (<see cref="RouteProfiler"/>): the same for every rider, with no
/// rider's time, power or heart rate in it. The ordinary columns serve the exact filters; the 18-number vector
/// (<c>profile_vector</c>, a pgvector column) serves the ranking and is read and written with SQL, because the project
/// maps no vector package. A line with no elevation has no gradient fields and a null vector.
/// </summary>
public sealed class RouteProfile
{
    public Guid RouteId { get; set; }

    /// <summary>The <see cref="RouteProfiler.Version"/> this was measured with; an older one (0 is older than every version) is measured again.</summary>
    public int AnalysisVersion { get; set; }

    public DateTimeOffset AnalysedAt { get; set; }

    public double DistanceM { get; set; }

    public double? ClimbingM { get; set; }

    public bool HasElevation { get; set; }

    public double? SteepestGradePct { get; set; }

    public double? LongestClimbM { get; set; }

    public bool IsLoop { get; set; }

    /// <summary>The moving time of the reference rider at the reference effort, in seconds (S1).</summary>
    public double? EstimatedTimeS { get; set; }

    public double MinLatitude { get; set; }

    public double MaxLatitude { get; set; }

    public double MinLongitude { get; set; }

    public double MaxLongitude { get; set; }
}

public sealed class RouteProfileConfiguration : IEntityTypeConfiguration<RouteProfile>
{
    public void Configure(EntityTypeBuilder<RouteProfile> profile)
    {
        profile.ToTable("route_profiles", "routes", t =>
        {
            t.HasCheckConstraint("ck_route_profiles_version", "analysis_version >= 0");
            t.HasCheckConstraint("ck_route_profiles_distance_m", "distance_m >= 0");
        });
        profile.HasKey(p => p.RouteId);
        // The profile is derived from the route and goes with it; it holds nothing of the rider's.
        profile.HasOne<CyclingRoute>().WithOne().HasForeignKey<RouteProfile>(p => p.RouteId).OnDelete(DeleteBehavior.Cascade);
        profile.HasIndex(p => p.AnalysisVersion);
        profile.HasIndex(p => new { p.MinLatitude, p.MaxLatitude, p.MinLongitude, p.MaxLongitude });
    }
}

public static class RouteProfiles
{
    public static RouteProfile ToProfile(Guid routeId, RouteMeasure measure, DateTimeOffset now) => new()
    {
        RouteId = routeId,
        AnalysisVersion = RouteProfiler.Version,
        AnalysedAt = now,
        DistanceM = measure.DistanceM,
        ClimbingM = measure.ClimbingM,
        HasElevation = measure.HasElevation,
        SteepestGradePct = measure.SteepestGradePct,
        LongestClimbM = measure.LongestClimbM,
        IsLoop = measure.IsLoop,
        EstimatedTimeS = measure.EstimatedTimeS,
        MinLatitude = measure.MinLatitude,
        MaxLatitude = measure.MaxLatitude,
        MinLongitude = measure.MinLongitude,
        MaxLongitude = measure.MaxLongitude,
    };

    public static void Apply(RouteProfile profile, RouteProfile fresh)
    {
        profile.AnalysisVersion = fresh.AnalysisVersion;
        profile.AnalysedAt = fresh.AnalysedAt;
        profile.DistanceM = fresh.DistanceM;
        profile.ClimbingM = fresh.ClimbingM;
        profile.HasElevation = fresh.HasElevation;
        profile.SteepestGradePct = fresh.SteepestGradePct;
        profile.LongestClimbM = fresh.LongestClimbM;
        profile.IsLoop = fresh.IsLoop;
        profile.EstimatedTimeS = fresh.EstimatedTimeS;
        profile.MinLatitude = fresh.MinLatitude;
        profile.MaxLatitude = fresh.MaxLatitude;
        profile.MinLongitude = fresh.MinLongitude;
        profile.MaxLongitude = fresh.MaxLongitude;
    }

    /// <summary>pgvector's text form of a vector: <c>[0.1,0.2]</c>, always with a point for a decimal mark.</summary>
    public static string VectorText(float[] vector) =>
        "[" + string.Join(',', vector.Select(v => v.ToString("R", CultureInfo.InvariantCulture))) + "]";

    /// <summary>Writes the vector of a route's profile; null clears it, which is what a line with no elevation has.</summary>
    public static Task StoreVectorAsync(VelomineDbContext db, Guid routeId, float[]? vector, CancellationToken ct) =>
        db.Database.ExecuteSqlInterpolatedAsync(
            $"UPDATE routes.route_profiles SET profile_vector = {(vector is null ? null : VectorText(vector))}::vector WHERE route_id = {routeId}",
            ct);

    /// <summary>Measures a stored route again and saves the result, whether it had a profile or not.</summary>
    public static async Task MeasureAsync(VelomineDbContext db, CyclingRoute route, TimeProvider time, CancellationToken ct)
    {
        if (route.Line is null) return;
        var points = RouteGeometry.PointsOf(route.Line);
        var measure = RouteProfiler.Measure(points, route.Surface);
        var fresh = ToProfile(route.Id, measure, time.GetUtcNow());
        var existing = await db.RouteProfiles.FirstOrDefaultAsync(p => p.RouteId == route.Id, ct);
        if (existing is null) db.RouteProfiles.Add(fresh);
        else Apply(existing, fresh);
        await db.SaveChangesAsync(ct);
        await StoreVectorAsync(db, route.Id, measure.Vector, ct);
    }
}

/// <summary>
/// Measures the routes that have no profile, or one from an older <see cref="RouteProfiler.Version"/>, in small batches
/// at start and then every ten minutes. It runs only where background work is enabled; a route saved by a request is
/// measured by that request, so this only catches up after a version is raised or a database was migrated.
/// </summary>
public sealed class RouteProfileWorker(
    IServiceScopeFactory scopes,
    TimeProvider time,
    ILogger<RouteProfileWorker> logger) : BackgroundService
{
    private static readonly TimeSpan Interval = TimeSpan.FromMinutes(10);
    private const int BatchSize = 50;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Interval);
        try
        {
            do
            {
                try
                {
                    await RunOnceAsync(stoppingToken);
                }
                catch (Exception ex) when (ex is not OperationCanceledException)
                {
                    logger.LogError(ex, "Measuring routes failed.");
                }
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
        catch (OperationCanceledException)
        {
            // Stopping.
        }
    }

    /// <summary>Measures every route that needs it, a batch at a time; returns how many were measured.</summary>
    public async Task<int> RunOnceAsync(CancellationToken ct)
    {
        var total = 0;
        while (true)
        {
            await using var scope = scopes.CreateAsyncScope();
            var db = scope.ServiceProvider.GetRequiredService<VelomineDbContext>();
            var routes = await db.Routes
                .Where(r => r.Line != null && !db.RouteProfiles.Any(p => p.RouteId == r.Id && p.AnalysisVersion >= RouteProfiler.Version))
                .OrderBy(r => r.Id)
                .Include(r => r.Line)
                .Take(BatchSize)
                .ToListAsync(ct);
            if (routes.Count == 0) break;
            foreach (var route in routes) await RouteProfiles.MeasureAsync(db, route, time, ct);
            total += routes.Count;
            if (routes.Count < BatchSize) break;
        }

        if (total > 0) logger.LogInformation("Measured {Count} routes.", total);
        return total;
    }
}
