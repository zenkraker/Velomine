using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;

namespace Velomine.Server.Features.Training;

/// <summary>A long-term goal as the API shows it. Values are watts, metres or CTL points, as <see cref="Measure"/> says.</summary>
public sealed record LongTermGoalResponse(
    Guid Id,
    string Kind,
    string Measure,
    double? StartValue,
    double? TargetValue,
    double? CurrentValue,
    /// <summary>(now - start) / (target - start), clamped to 0-100 and rounded; null without a target, a start or a current value.</summary>
    int? Percent,
    /// <summary>A target within reach of the rider's history; null without a current value.</summary>
    double? SuggestedTarget,
    /// <summary>Only for a goal without a target: the current value minus the value 90 days ago; null when either is missing.</summary>
    double? Trend90Days,
    DateTimeOffset CreatedAt);

/// <summary>What a long-term goal reads, how far it has got and what to aim at next (docs/training-models.md, G2).</summary>
public static class LongTermGoalReading
{
    private const int WindowDays = 90;

    /// <summary>The measure's value as of <paramref name="endingOn"/>, null when the rider has no data for it.</summary>
    public static async Task<double?> ValueAsync(
        VelomineDbContext db, Guid userId, MemberClock clock, TimeProvider time, string measure, DateOnly endingOn, CancellationToken ct)
    {
        switch (measure)
        {
            case LongTermGoalKinds.FitnessMeasure:
                var training = await TrainingRange.LoadAsync(db, userId, clock, time, 7, ct, endingOn: endingOn);
                var fitness = training.Days[^1].Fitness;
                return fitness >= 0.05 ? fitness : null;
            case LongTermGoalKinds.Best20MinPowerMeasure:
                var curve = await FitnessQueries.PowerCurveAsync(db, clock, userId, WindowDays, includeBodyMetrics: false, ct, endingOn);
                return curve.Points.FirstOrDefault(p => p.Seconds == 1200)?.Watts;
            case LongTermGoalKinds.LongestRideMeasure:
                var rides = await RideDays.LoadAsync(db, userId, clock, endingOn.AddDays(-(WindowDays - 1)), endingOn.AddDays(1), ct, includeFeel: false);
                var longest = rides.Select(r => r.DistanceM).DefaultIfEmpty(0).Max();
                return longest > 0 ? longest : null;
            default:
                throw new ArgumentOutOfRangeException(nameof(measure), measure, "Not a long-term goal measure.");
        }
    }

    public static int? Percent(double? start, double? target, double? current)
    {
        if (start is not { } s || target is not { } t || current is not { } c || t == s) return null;
        return (int)Math.Round(Math.Clamp((c - s) / (t - s) * 100, 0, 100), MidpointRounding.AwayFromZero);
    }

    public static double? Suggest(string kind, double? current)
    {
        if (current is not { } c) return null;
        return kind switch
        {
            LongTermGoalKinds.Faster => Math.Max(5, RoundTo(c * 1.07, 5)),
            LongTermGoalKinds.Endurance => Math.Max(5_000, RoundTo(c * 1.25, 5_000)),
            _ => Math.Round(c + 10, MidpointRounding.AwayFromZero),
        };
    }

    private static double RoundTo(double value, double step) => Math.Round(value / step, MidpointRounding.AwayFromZero) * step;

    /// <summary>
    /// The goals with how far each has got. A goal without a start value takes the first value it can read, and the owner's
    /// read saves it; <paramref name="save"/> false is for another reader (a coach), which must leave the owner's data
    /// alone: the goals must then be untracked, so the start is only worked with here.
    /// </summary>
    public static async Task<LongTermGoalResponse[]> ForAsync(
        VelomineDbContext db, Guid userId, MemberClock clock, TimeProvider time, IReadOnlyList<LongTermGoal> goals, CancellationToken ct,
        bool save = true)
    {
        var result = new List<LongTermGoalResponse>(goals.Count);
        var filled = false;
        foreach (var g in goals.OrderBy(g => Array.IndexOf(LongTermGoalKinds.All, g.Kind)))
        {
            var current = await ValueAsync(db, userId, clock, time, g.Measure, clock.Today, ct);
            // A goal added without data starts at the first value it can read; the goals must be tracked for this to save.
            if (g.StartValue is null && current is not null)
            {
                g.StartValue = current;
                filled = true;
            }

            double? trend = null;
            if (g.TargetValue is null && current is { } now
                && await ValueAsync(db, userId, clock, time, g.Measure, clock.Today.AddDays(-WindowDays), ct) is { } before)
                trend = now - before;
            result.Add(new LongTermGoalResponse(
                g.Id, g.Kind, g.Measure, g.StartValue, g.TargetValue, current,
                Percent(g.StartValue, g.TargetValue, current), Suggest(g.Kind, current), trend, g.CreatedAt));
        }

        if (filled && save) await db.SaveChangesAsync(ct);
        return [.. result];
    }
}
