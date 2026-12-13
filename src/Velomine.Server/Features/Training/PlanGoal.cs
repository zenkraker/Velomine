using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;

namespace Velomine.Server.Features.Training;

/// <summary>Where a number the plan used came from, as the API spells it (docs/training-models.md, G4).</summary>
public static class PlanInputSources
{
    public const string Set = "set";
    public const string Measured = "measured";
    public const string Estimated = "estimated";
    public const string Missing = "missing";
}

/// <summary>One number the plan used and where it came from; the value is null when it is missing.</summary>
public sealed record PlanInput(double? Value, string Source);

/// <summary>What the plan was worked out from. A missing number never blocks the plan: a session leaves out the targets it cannot give.</summary>
public sealed record TrainingPlanUsed(PlanInput Ftp, PlanInput WeightKg, PlanInput ThresholdHeartRate, PlanInput MaxHeartRate);

/// <summary>
/// What a week is built for: the goal it was built with, the kinds of the rider's long-term goals and, when an event
/// steers the plan, which one and how far along its preparation is.
/// </summary>
public sealed record TrainingBuiltFor(
    string Goal,
    string[] GoalKinds,
    Guid? EventId,
    string? EventName,
    DateOnly? EventDate,
    int? EventWeek,
    int? EventWeeks,
    /// <summary>How much of the steering event's preparation is done, as the rider's Events page says it (G3); null without an event or a figure.</summary>
    int? EventShareDonePercent = null);

/// <summary>
/// What steers the plan today: the nearest prepared event (G3), the kinds of the long-term goals and the *Build endurance*
/// target in metres, when there is one.
/// </summary>
public sealed record PlanSteering(TrainingEvent? Event, string[] GoalKinds, double? EnduranceTargetM);

/// <summary>Which goal the plan follows, and what it used (docs/training-models.md, G4). Every rule is Velomine's own.</summary>
public static class PlanGoal
{
    /// <summary>
    /// The plan's goal: the steering event, else the long-term goals (faster, then fitter, then endurance), else the goal
    /// an older app chose, else keep. <paramref name="chosenGoal"/> is null once the choice has been overridden.
    /// </summary>
    public static string Derive(bool eventSteers, IReadOnlyCollection<string> goalKinds, string? chosenGoal) =>
        eventSteers ? TrainingGoals.Event
        : goalKinds.Contains(LongTermGoalKinds.Faster) ? TrainingGoals.Faster
        : goalKinds.Contains(LongTermGoalKinds.Fitter) ? TrainingGoals.Fitter
        : goalKinds.Contains(LongTermGoalKinds.Endurance) ? TrainingGoals.Aerobic
        : chosenGoal ?? TrainingGoals.Keep;

    /// <summary>The prepared events from today on, the nearest first and then the lowest id: the first one steers the plan (G3, G4). The one place that rule is written.</summary>
    public static IQueryable<TrainingEvent> PreparedAhead(VelomineDbContext db, Guid userId, DateOnly today) =>
        db.Events.AsNoTracking()
            .Where(e => e.UserId == userId && e.Prepare && e.Date >= today)
            .OrderBy(e => e.Date).ThenBy(e => e.Id);

    public static async Task<PlanSteering> SteeringAsync(VelomineDbContext db, Guid userId, DateOnly today, CancellationToken ct)
    {
        var steering = await PreparedAhead(db, userId, today).FirstOrDefaultAsync(ct);
        var goals = await db.LongTermGoals.AsNoTracking().Where(g => g.UserId == userId)
            .Select(g => new { g.Kind, g.TargetValue }).ToListAsync(ct);
        return new PlanSteering(
            steering,
            [.. goals.Select(g => g.Kind).OrderBy(k => Array.IndexOf(LongTermGoalKinds.All, k))],
            goals.FirstOrDefault(g => g.Kind == LongTermGoalKinds.Endurance)?.TargetValue);
    }

    /// <summary>The goal the plan would follow today, without touching the plan.</summary>
    public static string DeriveFor(TrainingPlan plan, PlanSteering steering) =>
        Derive(steering.Event is not null, steering.GoalKinds, plan.GoalChosen ? plan.Goal : null);

    /// <summary>
    /// What steers the plan changed (a long-term goal added, changed or removed, an event added, changed or deleted): when
    /// the plan is on and the derived goal is no longer the one it was built for, the week is written again from today
    /// exactly as saving the setup writes it. The sessions follow the goal alone, so an edit that leaves the goal as it
    /// was (a note, a rename, another prepared event steering) rebuilds nothing; the event's own numbers are read when
    /// the week is shown. Call it after the change is saved; the change itself stays saved if the rebuild fails or loses
    /// a race to the sweep.
    /// </summary>
    public static async Task ReplanIfChangedAsync(
        VelomineDbContext db, IOptions<TrainingOptions> options, TimeProvider time, Guid userId, CancellationToken ct)
    {
        if (!options.Value.AutoEnabled) return;
        var plan = await db.TrainingPlans.FirstOrDefaultAsync(p => p.UserId == userId && p.IsOn, ct);
        if (plan is null) return;
        var user = await db.Users.FirstAsync(u => u.Id == userId, ct);
        var clock = MemberClock.For(user.TimeZone, user.FirstDayOfWeek, time);
        if (DeriveFor(plan, await SteeringAsync(db, userId, clock.Today, ct)) == plan.Goal) return;
        try
        {
            await WeekPlanning.PlanAsync(db, user, plan, clock, time, ct);
        }
        catch (DbUpdateException ex) when (ex is DbUpdateConcurrencyException
            || ex.InnerException is Npgsql.PostgresException { SqlState: Npgsql.PostgresErrorCodes.UniqueViolation })
        {
            // The sweep or a save wrote the week at the same moment: that week stands, and it derives the same goal.
            db.ChangeTracker.Clear();
        }
    }

    /// <summary>
    /// Derives the goal and stores it on the plan: the coach view and the export read it, and the week is built from it.
    /// A goal an older app chose stands until an event or a long-term goal overrides it, for good.
    /// </summary>
    public static async Task ApplyAsync(VelomineDbContext db, TrainingPlan plan, DateOnly today, CancellationToken ct)
    {
        var steering = await SteeringAsync(db, plan.UserId, today, ct);
        var derivedFromData = steering.Event is not null || steering.GoalKinds.Length > 0;
        var goal = DeriveFor(plan, steering);
        if (derivedFromData) plan.GoalChosen = false;
        if (plan.Goal != goal || plan.GoalSetOn is null)
        {
            plan.Goal = goal;
            plan.GoalSetOn = today;
        }
    }

    public static async Task<TrainingBuiltFor> BuiltForAsync(
        VelomineDbContext db, Guid userId, TrainingPlan plan, PlanSteering steering, DateOnly dayInWeek,
        MemberClock clock, TimeProvider time, CancellationToken ct, Func<double, double?>? usualSpeed = null)
    {
        var window = steering.Event is { PrepareStartedOn: { } started } e
            ? EventPreparation.WindowOf(e.Date, started, dayInWeek)
            : null;
        // The share is the one the rider's Events page shows for that event, so the coach reads the same number.
        var share = steering.Event is null
            ? null
            : (await EventResponses.OneAsync(db, userId, clock, time, steering.Event, ct, steering, usualSpeed)).ShareDonePercent;
        return new TrainingBuiltFor(
            plan.Goal, steering.GoalKinds, steering.Event?.Id, steering.Event?.Name, steering.Event?.Date,
            window?.Week, window?.Weeks, share);
    }

    public static async Task<TrainingPlanUsed> UsedAsync(VelomineDbContext db, User user, TimeProvider time, CancellationToken ct)
    {
        var ftpSource = (await GetProfile.NewestFtpAsync(db, user, ct))?.Source;
        var (max, threshold) = HeartRates.For(user, time);
        return new TrainingPlanUsed(
            new PlanInput(user.FtpW, user.FtpW is null ? PlanInputSources.Missing : ftpSource switch
            {
                FtpSources.Test => PlanInputSources.Measured,
                FtpSources.Estimate => PlanInputSources.Estimated,
                _ => PlanInputSources.Set,
            }),
            new PlanInput(user.WeightKg, user.WeightKg is null ? PlanInputSources.Missing : PlanInputSources.Set),
            HeartRateInput(threshold),
            HeartRateInput(max));
    }

    private static PlanInput HeartRateInput(HeartRate? heartRate) => heartRate?.Bpm is not { } bpm
        ? new PlanInput(null, PlanInputSources.Missing)
        : new PlanInput(bpm, heartRate.Source switch
        {
            HeartRateSources.Measured => PlanInputSources.Measured,
            FtpSources.Estimate => PlanInputSources.Estimated,
            _ => PlanInputSources.Set,
        });
}
