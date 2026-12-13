using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Training;

/// <summary>
/// How hard a session asks to be ridden, as the rider's data allows: watts, else heart rate, else an effort code the app
/// turns into words (W7). Never a speed.
/// </summary>
public sealed record SessionEffort(int? WattsLow, int? WattsHigh, int? HeartRateLow, int? HeartRateHigh, string? Words);

/// <summary>
/// A climbing session on the flat or indoors: <see cref="Reps"/> repetitions of <see cref="Minutes"/> minutes at climbing
/// effort, in the same units as <see cref="SessionEffort"/>.
/// </summary>
public sealed record FlatAlternative(
    int Reps, int Minutes, int? WattsLow, int? WattsHigh, int? HeartRateLow, int? HeartRateHigh, string? Words);

/// <summary>What the rider's rides and what steers the plan give a week's sessions their shape: read once for the week.</summary>
public sealed record ShapeContext(
    double? SpeedMs, double? ClimbingRatio, double? EnduranceTargetM, bool HasHeartRate, Func<double, double?> UsualSpeed);

/// <summary>The words of an effort, as codes (docs/training-models.md, W7). The app turns them into the rider's language.</summary>
public static class EffortWords
{
    public const string VeryEasy = "very_easy";
    public const string Easy = "easy";
    public const string Steady = "steady";
    public const string Hard = "hard";
    public const string VeryHard = "very_hard";
}

/// <summary>A session's shape (docs/training-models.md, W7): about how far, how much climbing, how hard. Every rule is Velomine's own.</summary>
public static class SessionShape
{
    public const double DistanceStepM = 5_000;
    public const double ClimbingStepM = 50;
    public const int RecentRideDays = EventPreparation.RecentRideDays;

    /// <summary>Climbing effort as a share of FTP and of the threshold heart rate (H5's zone 3).</summary>
    public const int ClimbingFtpLow = 80, ClimbingFtpHigh = 90, ClimbingHeartRateLow = 90, ClimbingHeartRateHigh = 94;

    public const int FlatReps = 3;
    public const int FlatMaxMinutes = 20;
    /// <summary>The climbing recipe's 15-minute warm-up, 10-minute cool-down and two 5-minute recoveries.</summary>
    public const int FlatFixedMinutes = 35;

    public static bool CarriesDistance(string recipe) => recipe is "R03" or "R16" or "R07";

    public static bool IsClimbing(string recipe) => recipe == "R07";

    /// <summary>
    /// The session's minutes at the usual speed, never above the endurance target, to the nearest 5 km (halves up, at
    /// least 5 km), and the climbing that distance carries at <paramref name="ratio"/> metres a metre, to the nearest 50 m.
    /// Both are null without a speed; the climbing also without a ratio.
    /// </summary>
    public static (double? DistanceM, double? ClimbingM) About(int minutes, double? speedMs, double? ratio, double? capM)
    {
        if (speedMs is not { } speed) return (null, null);
        var distance = minutes * 60 * speed;
        if (capM is { } cap) distance = Math.Min(distance, cap);
        return (
            Math.Max(RoundTo(distance, DistanceStepM), DistanceStepM),
            ratio is { } r ? RoundTo(distance * r, ClimbingStepM) : null);
    }

    /// <summary>
    /// The effort of the session's longest main block (the first on a tie): watts when it has them, else heart rate when
    /// the rider has a heart-rate monitor, else the effort code of its feel band.
    /// </summary>
    public static SessionEffort Effort(BlockTarget[] blocks, bool hasHeartRate)
    {
        var block = blocks.Where(b => b.Role == RecipeRoles.Main).MaxBy(b => b.Minutes) ?? blocks[0];
        if (block.WattsLow is not null) return new(block.WattsLow, block.WattsHigh, null, null, null);
        if (hasHeartRate && block.HeartRateLow is not null) return new(null, null, block.HeartRateLow, block.HeartRateHigh, null);
        return new(null, null, null, null, Words((block.FeelLow + block.FeelHigh) / 2.0));
    }

    public static string Words(double feel) => feel switch
    {
        < 2.5 => EffortWords.VeryEasy,
        < 4.5 => EffortWords.Easy,
        < 6 => EffortWords.Steady,
        < 8 => EffortWords.Hard,
        _ => EffortWords.VeryHard,
    };

    /// <summary>The climbing session ridden where there is no climb; null for any other session.</summary>
    public static FlatAlternative? Flat(string recipe, int minutes, int? ftpW, int? thresholdBpm, bool hasHeartRate)
    {
        if (!IsClimbing(recipe)) return null;
        var each = Math.Clamp((int)Math.Round((minutes - FlatFixedMinutes) / (double)FlatReps, MidpointRounding.AwayFromZero), 1, FlatMaxMinutes);
        if (ftpW is { } ftp)
            return new(FlatReps, each, SessionTargets.Scale(ClimbingFtpLow, ftp), SessionTargets.Scale(ClimbingFtpHigh, ftp), null, null, null);
        if (hasHeartRate && thresholdBpm is { } bpm)
            return new(FlatReps, each, null, null,
                SessionTargets.Scale(ClimbingHeartRateLow, bpm), SessionTargets.Scale(ClimbingHeartRateHigh, bpm), null);
        return new(FlatReps, each, null, null, null, null, EffortWords.Steady);
    }

    /// <summary>
    /// Reads what the shapes need: the usual speed (G3's, so there is no second speed function), the climbing ratio (the
    /// steering event's own, else the rider's over the last 90 days) and whether the rider has a heart-rate monitor.
    /// </summary>
    public static async Task<ShapeContext> ReadAsync(
        VelomineDbContext db, User user, PlanSteering steering, TimeProvider time, CancellationToken ct)
    {
        var eventDistance = steering.Event?.DistanceM ?? 0;
        var usualSpeed = await EventResponses.UsualSpeedAsync(db, user.Id, time, ct);
        var speed = usualSpeed(eventDistance);

        double? ratio = null;
        if (steering.Event is { DistanceM: > 0, ElevationGainM: > 0 } e) ratio = e.ElevationGainM / e.DistanceM;
        else
        {
            var cutoff = time.GetUtcNow().AddDays(-RecentRideDays);
            var recent = await db.Rides.AsNoTracking()
                .Where(r => r.UserId == user.Id && r.Status == RideStatus.Ready && r.DistanceM > 0 && r.ElevationGainM != null && r.StartTime >= cutoff)
                .GroupBy(_ => 1)
                .Select(g => new { Distance = g.Sum(r => r.DistanceM!.Value), Climbing = g.Sum(r => r.ElevationGainM!.Value) })
                .FirstOrDefaultAsync(ct);
            if (recent is { Distance: > 0 }) ratio = recent.Climbing / recent.Distance;
        }

        var strap = user.MaxHeartRateBpm is not null || user.ThresholdHeartRateBpm is not null
            || await db.Rides.AsNoTracking().AnyAsync(r => r.UserId == user.Id && r.AvgHeartRate != null, ct);
        return new ShapeContext(speed, ratio, steering.Event is null ? steering.EnduranceTargetM : null, strap, usualSpeed);
    }

    private static double RoundTo(double value, double step) => Math.Round(value / step, MidpointRounding.AwayFromZero) * step;
}
