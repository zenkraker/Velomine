using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Routes;

/// <summary>What was measured about a line (docs/training-models.md S1 to S3). It is the same for every rider.</summary>
public sealed record RouteMeasure(
    double DistanceM,
    double? ClimbingM,
    bool HasElevation,
    double? SteepestGradePct,
    double? LongestClimbM,
    bool IsLoop,
    double? EstimatedTimeS,
    double MinLatitude,
    double MaxLatitude,
    double MinLongitude,
    double MaxLongitude,
    float[]? Vector);

/// <summary>
/// Measures a line once: how much of it lies at each gradient, its steepest and longest climbs, whether it is a loop and
/// how long one fixed reference rider needs for it (docs/training-models.md, "Route profile and search", S1 to S3). The
/// same function measures a ride's line, so a ride can be compared with routes; a ride is never stored as a vector.
/// Raising <see cref="Version"/> makes the worker measure every route again.
/// </summary>
public static class RouteProfiler
{
    /// <summary>The version of everything in S1 to S3. Change a formula, a constant or a cap and raise it.</summary>
    public const int Version = 1;

    /// <summary>S1: the reference rider weighs this much, and rides this bike (the road row of Estimated power).</summary>
    public const double ReferenceRiderKg = 75;

    public const double ReferenceBikeKg = 8.5;

    /// <summary>S1: the stand-in FTP in watts per kilogram, used when a rider has none.</summary>
    public const double StandInFtpWattsPerKg = 2.5;

    /// <summary>S1: the effort is 65 % of FTP, the middle of zone 2.</summary>
    public const double EffortFraction = 0.65;

    public const int EffortPercent = 65;

    public const double ReferencePowerW = StandInFtpWattsPerKg * ReferenceRiderKg * EffortFraction;

    private const double Gravity = 9.81;
    private const double AirDensity = 1.225;
    private const double RollingResistance = 0.004;
    private const double DragArea = 0.32;

    /// <summary>S1: the line is cut into steps of this length.</summary>
    private const double StepM = 100;

    /// <summary>S1: a step's grade is the elevation change over this much line centred on it.</summary>
    private const double WindowM = 200;

    private const double MaxGradePct = 25;

    /// <summary>S1: a descent is never faster than this, 50 km/h.</summary>
    private const double MaxSpeedMs = 50 / 3.6;

    /// <summary>S2: a rider is slower than this on a step of the route and it is not easy for them: 6 km/h.</summary>
    public const double EasyFloorMs = 6 / 3.6;

    /// <summary>S2: a steady climb is at least this long, at this grade or more, bridging dips shorter than the gap.</summary>
    private const double ClimbMinM = 500;

    private const double ClimbMinGradePct = 3;
    private const double ClimbBridgeM = 100;

    /// <summary>S2: the start and the end of a loop are this close.</summary>
    private const double LoopM = 300;

    /// <summary>S3: the lower edge of each gradient band after the first, in percent; a grade falls in the band of the edges below it.</summary>
    private static readonly double[] BandEdges = [-6, -2, 2, 4, 6, 8, 10];

    public const int VectorLength = 18;

    /// <summary>
    /// S1: the speed in metres a second at which <paramref name="powerW"/> holds a bike and rider of
    /// <paramref name="massKg"/> on <paramref name="gradePct"/> in still air: F·v = P with a = 0, solved for v. The root
    /// is unique and positive because the force balance is a cubic that starts below zero at v = 0.
    /// </summary>
    public static double SpeedMs(double gradePct, double powerW, double massKg)
    {
        var theta = Math.Atan(gradePct / 100);
        var linear = massKg * Gravity * (RollingResistance * Math.Cos(theta) + Math.Sin(theta));
        var cubic = 0.5 * AirDensity * DragArea;
        double lo = 0, hi = 80;
        for (var i = 0; i < 80; i++)
        {
            var mid = (lo + hi) / 2;
            if (linear * mid + cubic * mid * mid * mid < powerW) lo = mid;
            else hi = mid;
        }

        return (lo + hi) / 2;
    }

    /// <summary>
    /// S2: whether a route whose steepest sustained grade is <paramref name="steepestGradePct"/> is easy for this rider:
    /// at 65 % of their FTP (2.5 W/kg when they have none), with their weight (75 kg when unknown), their speed on every
    /// step is at least 6 km/h. Speed only falls as the grade rises, so the steepest step decides. Null when the route
    /// has no elevation: it is neither easy nor hard.
    /// </summary>
    public static bool? IsEasyFor(double? steepestGradePct, double? ftpW, double? weightKg)
    {
        if (steepestGradePct is not { } steepest) return null;
        var weight = weightKg ?? ReferenceRiderKg;
        var power = EffortFraction * (ftpW ?? StandInFtpWattsPerKg * weight);
        return SpeedMs(steepest, power, weight + ReferenceBikeKg) >= EasyFloorMs;
    }

    /// <summary>S2: hard is not easy. Null for a route with no elevation.</summary>
    public static bool? IsHardFor(double? steepestGradePct, double? ftpW, double? weightKg) =>
        !IsEasyFor(steepestGradePct, ftpW, weightKg);

    /// <summary>
    /// What a rider is assumed to ride at: their own FTP and weight when both are known, else the reference rider's, and
    /// then <see cref="Reference"/> says so, so the estimate is never presented as theirs.
    /// </summary>
    public sealed record RiderEffort(double PowerW, double MassKg, bool Reference);

    /// <summary>A rider's effort: 65 % of their FTP at their weight with the road bike, or the reference rider's when either is unknown.</summary>
    public static RiderEffort EffortOf(int? ftpW, double? weightKg) =>
        ftpW is > 0 && weightKg is > 0
            ? new RiderEffort(EffortFraction * ftpW.Value, weightKg.Value + ReferenceBikeKg, false)
            : new RiderEffort(ReferencePowerW, ReferenceRiderKg + ReferenceBikeKg, true);

    /// <summary>
    /// The steepest grade, in percent, that is still easy at this effort: the grade at which the speed falls to the 6 km/h
    /// floor. A route whose steepest sustained grade is at or under it is easy for the rider (S2), which is the same test
    /// as <see cref="IsEasyFor"/> written so a database can apply it to a column.
    /// </summary>
    public static double EasyGradeLimitPct(RiderEffort effort)
    {
        double lo = -MaxGradePct, hi = MaxGradePct;
        for (var i = 0; i < 60; i++)
        {
            var mid = (lo + hi) / 2;
            if (SpeedMs(mid, effort.PowerW, effort.MassKg) >= EasyFloorMs) lo = mid;
            else hi = mid;
        }

        return lo;
    }

    /// <summary>
    /// The moving time of a rider with this effort over a stored line, in seconds, worked out when they search and never
    /// stored (S1 with the rider's own power and mass). Null for a line with no elevation.
    /// </summary>
    public static double? TimeFor(IReadOnlyList<RoutePoint> points, RiderEffort effort)
    {
        var (distance, _) = RouteGeometry.Measure(points);
        if (RouteGeometry.FilledElevation(points) is not { } elevation || distance <= 0) return null;
        var (lengths, grades) = Steps(points, elevation, distance);
        return TimeOf(lengths, grades, effort.PowerW, effort.MassKg);
    }

    /// <summary>S1: Σ step length ÷ step speed, a descent capped at 50 km/h, no stops added.</summary>
    private static double TimeOf(double[] lengths, double[] grades, double powerW, double massKg)
    {
        var timeS = 0.0;
        for (var i = 0; i < lengths.Length; i++)
            timeS += lengths[i] / Math.Min(SpeedMs(grades[i], powerW, massKg), MaxSpeedMs);
        return timeS;
    }

    /// <summary>
    /// S1: the line cut into 100 m steps, each with the grade of the 200 m centred on it, clamped to +-25 %. Returns each
    /// step's length and grade in percent.
    /// </summary>
    private static (double[] Lengths, double[] Grades) Steps(IReadOnlyList<RoutePoint> points, float[] elevation, double distance)
    {
        var along = new double[points.Count];
        for (var i = 1; i < points.Count; i++)
            along[i] = along[i - 1] + Geo.Metres(points[i - 1].Latitude, points[i - 1].Longitude, points[i].Latitude, points[i].Longitude);
        double ElevationAt(double at)
        {
            var upper = Array.BinarySearch(along, at);
            if (upper >= 0) return elevation[Math.Min(upper, elevation.Length - 1)];
            upper = ~upper;
            if (upper <= 0) return elevation[0];
            if (upper >= along.Length) return elevation[^1];
            var span = along[upper] - along[upper - 1];
            var t = span <= 0 ? 0 : (at - along[upper - 1]) / span;
            return elevation[upper - 1] + t * (elevation[upper] - elevation[upper - 1]);
        }

        var steps = (int)Math.Ceiling(distance / StepM);
        var lengths = new double[steps];
        var grades = new double[steps];
        for (var i = 0; i < steps; i++)
        {
            var start = i * StepM;
            var end = Math.Min(start + StepM, distance);
            var centre = (start + end) / 2;
            var from = Math.Max(0, centre - WindowM / 2);
            var to = Math.Min(distance, centre + WindowM / 2);
            lengths[i] = end - start;
            grades[i] = to - from <= 0 ? 0 : Math.Clamp((ElevationAt(to) - ElevationAt(from)) / (to - from) * 100, -MaxGradePct, MaxGradePct);
        }

        return (lengths, grades);
    }

    /// <summary>A ride's line measured the same way, from its streams: positions that are not on Earth are left out.</summary>
    public static RouteMeasure ForRide(IReadOnlyList<double?> latitude, IReadOnlyList<double?> longitude, IReadOnlyList<float?> altitude, string surface = RouteSurfaces.Road)
    {
        var points = new List<RoutePoint>();
        for (var i = 0; i < latitude.Count && i < longitude.Count; i++)
        {
            if (latitude[i] is not { } la || longitude[i] is not { } lo || !RouteGeometry.IsValid(la, lo)) continue;
            points.Add(new RoutePoint(la, lo, i < altitude.Count ? altitude[i] : null));
        }

        return Measure(points, surface);
    }

    /// <summary>Measures a line. A line with no elevation has no gradient fields, no time and no vector: it is unknown, never flat.</summary>
    public static RouteMeasure Measure(IReadOnlyList<RoutePoint> points, string surface)
    {
        var (distance, climbing) = RouteGeometry.Measure(points);
        var minLat = points.Count == 0 ? 0 : points.Min(p => p.Latitude);
        var maxLat = points.Count == 0 ? 0 : points.Max(p => p.Latitude);
        var minLon = points.Count == 0 ? 0 : points.Min(p => p.Longitude);
        var maxLon = points.Count == 0 ? 0 : points.Max(p => p.Longitude);
        var loop = points.Count >= 2
            && Geo.Metres(points[0].Latitude, points[0].Longitude, points[^1].Latitude, points[^1].Longitude) <= LoopM;

        var elevation = RouteGeometry.FilledElevation(points);
        if (elevation is null || distance <= 0)
            return new RouteMeasure(distance, climbing, false, null, null, loop, null, minLat, maxLat, minLon, maxLon, null);

        var (lengths, grades) = Steps(points, elevation, distance);
        var timeS = TimeOf(lengths, grades, ReferencePowerW, ReferenceRiderKg + ReferenceBikeKg);
        var bands = new double[BandEdges.Length + 1];
        for (var i = 0; i < lengths.Length; i++)
            bands[BandEdges.Count(edge => edge < grades[i])] += lengths[i];

        var steepest = grades.Max();
        var longestClimb = LongestSteadyClimb(lengths, grades);

        var km = distance / 1000;
        var vector = new float[VectorLength];
        for (var b = 0; b < bands.Length; b++) vector[b] = Cap(bands[b] / distance);
        vector[8] = Cap(Math.Log(1 + km) / Math.Log(1 + 200));
        vector[9] = Cap((climbing ?? 0) / km / 40);
        vector[10] = Cap(steepest / 20);
        vector[11] = Cap(longestClimb / 1000 / 20);
        vector[12] = Cap(timeS / 3600 / 8);
        vector[13] = loop ? 1 : 0;
        var surfaceAt = Array.IndexOf(RouteSurfaces.All, surface);
        if (surfaceAt >= 0) vector[14 + surfaceAt] = 1;

        return new RouteMeasure(distance, climbing, true, steepest, longestClimb, loop, timeS, minLat, maxLat, minLon, maxLon, vector);
    }

    /// <summary>S2: at least 500 m at 3 % or more, bridging dips shorter than 100 m; the length of the longest.</summary>
    private static double LongestSteadyClimb(double[] lengths, double[] grades)
    {
        double best = 0, current = 0, gap = 0;
        for (var i = 0; i < lengths.Length; i++)
        {
            if (grades[i] >= ClimbMinGradePct)
            {
                // A dip shorter than the bridge is part of the climb; a longer one ends it.
                current = current > 0 && gap < ClimbBridgeM ? current + gap + lengths[i] : lengths[i];
                gap = 0;
                if (current >= ClimbMinM) best = Math.Max(best, current);
            }
            else
            {
                gap += lengths[i];
            }
        }

        return best;
    }

    private static float Cap(double value) => (float)Math.Clamp(value, 0, 1);
}
