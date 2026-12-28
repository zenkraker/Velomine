using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Rides;
using Environments = Velomine.Server.Features.Rides.Environments;

namespace Velomine.Server.Features.Routes;

/// <summary>What a route's time for one rider was worked out from.</summary>
public static class RouteTimeSources
{
    /// <summary>The rider's own past rides (S5).</summary>
    public const string Rides = "rides";

    /// <summary>The rider's FTP and weight at an easy effort (S1's formula with their numbers).</summary>
    public const string Ftp = "ftp";

    /// <summary>The reference rider: the caller has neither.</summary>
    public const string Reference = "reference";
}

/// <summary>
/// S5: how long a route takes a rider, from how fast they have really ridden. Climbing counts as extra flat distance, so
/// one pace covers flat and hilly rides. Worked out on read and never stored.
/// </summary>
public static class RiderPace
{
    /// <summary>S5: a metre climbed takes as long as this many metres on the flat.</summary>
    public const double FlatMetresPerClimbedMetre = 20;

    /// <summary>S5: fewer rides than this say nothing about a rider's pace.</summary>
    public const int MinRides = 3;

    /// <summary>S5: the pace is the middle one of this many of the newest rides.</summary>
    public const int NewestRides = 20;

    private const double MinRideM = 5000;
    private const int WindowDays = 365;

    /// <summary>The rider's pace in flat metres a second, or null when too few outdoor rides without a motor say it.</summary>
    public static async Task<double?> LoadAsync(VelomineDbContext db, Guid userId, TimeProvider time, CancellationToken ct)
    {
        var from = time.GetUtcNow().AddDays(-WindowDays);
        var rides = await db.Rides.AsNoTracking()
            .Where(r => r.UserId == userId && r.Status == RideStatus.Ready && r.StartTime >= from
                && (r.Environment == null || r.Environment == Environments.Outdoor)
                && (r.Assist == null || r.Assist == Assists.None)
                && r.DistanceM >= MinRideM && r.MovingS > 0 && r.ElevationGainM != null)
            .OrderByDescending(r => r.StartTime)
            .Take(NewestRides)
            .Select(r => new { DistanceM = r.DistanceM!.Value, ClimbingM = r.ElevationGainM!.Value, MovingS = r.MovingS!.Value })
            .ToListAsync(ct);
        return Of([.. rides.Select(r => (r.DistanceM, r.ClimbingM, r.MovingS))]);
    }

    /// <summary>The middle pace of these rides (distance and climbing in metres, moving time in seconds).</summary>
    public static double? Of(IReadOnlyList<(double DistanceM, double ClimbingM, double MovingS)> rides)
    {
        if (rides.Count < MinRides) return null;
        var paces = rides.Select(r => FlatMetres(r.DistanceM, r.ClimbingM) / r.MovingS).Order().ToArray();
        return (paces[(paces.Length - 1) / 2] + paces[paces.Length / 2]) / 2;
    }

    /// <summary>The moving time at this pace, in seconds. Null without the climbing: the line has no elevation.</summary>
    public static double? TimeFor(double distanceM, double? climbingM, double pace) =>
        climbingM is { } climbing ? FlatMetres(distanceM, climbing) / pace : null;

    private static double FlatMetres(double distanceM, double climbingM) => distanceM + FlatMetresPerClimbedMetre * climbingM;
}
