using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Sharing;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Features.Coach;

/// <summary>
/// One planned session as a coach reads it: the day, the session in both languages, how it is going and, for a done
/// session, the minutes the ride took against the minutes planned and the ride's distance and climbing. No targets, no
/// score and no check-in. <paramref name="MadeEasy"/> says the session was made easy after the check-in; the reason
/// behind it comes from the check-in and so only with the wellbeing grant.
/// </summary>
public sealed record CoachPlanSession(
    DateOnly LocalDate,
    string EnglishName,
    string ItalianName,
    int Minutes,
    string State,
    string? SkipReason,
    int? RiddenMinutes,
    bool MadeEasy = false,
    /// <summary>Why the session was made easy (<see cref="TrainingEasyReasons"/>); null when it never was or wellbeing is not shared.</summary>
    string? EasyReason = null,
    /// <summary>The ridden session's ride distance in metres; null for a session with no ride or a ride without distance.</summary>
    double? DistanceM = null,
    /// <summary>The ridden session's ride climbing in metres; null for a session with no ride or a ride without climbing.</summary>
    double? ClimbingM = null);

/// <summary>
/// The rider's week as their coach reads it: the goal, the hours a week and one row per planned day, with the rider's
/// long-term goals and their weekly, monthly and yearly values beside it. With <paramref name="PlanOn"/> false (a Manual
/// rider) there are no sessions, <paramref name="Goal"/> reads "keep", <paramref name="HoursPerWeek"/> is 0 and
/// <paramref name="BuiltFor"/> is null: the goals and values are the answer. The placeholders keep a released app, which
/// reads both as always present, from failing.
/// </summary>
public sealed record CoachPlanResponse(
    string Goal,
    int HoursPerWeek,
    DateOnly Start,
    DateOnly End,
    CoachPlanSession[] Sessions,
    bool PlanOn,
    /// <summary>What the week is built for (G4); null when the plan is off.</summary>
    TrainingBuiltFor? BuiltFor,
    /// <summary>The long-term goals with their percentages, in the order fitter, faster, endurance.</summary>
    LongTermGoalResponse[] LongTermGoals,
    /// <summary>The weekly, monthly and yearly values with what this week, month or year has done.</summary>
    GoalResponse[] Values);

/// <summary>
/// The athlete's goals, values and auto plan for this week, read-only, for a coach the athlete shares rides with. The
/// rides grant must be the coaches audience: a whole-club grant shows it to nobody, and a club role alone gives nothing.
/// The score, the readiness score, notes and any check-in answer are never read here, so this cannot become a second,
/// wider read of the rider's own week. "Ill or injured" and the make-easy reason are health data and need the wellbeing
/// grant; the other skip reasons come with rides. Nothing is written for the rider: a goal without a start value is
/// read as it would start, not saved. No plan, no goal and no value is a 404, like no grant.
/// </summary>
public sealed class GetCoachPlan(VelomineDbContext db, TimeProvider time)
    : Endpoint<CoachAthleteRequest, CoachPlanResponse>
{
    public override void Configure()
    {
        Get("clubs/{clubId}/athletes/{userId}/plan");
        Description(d => d.Produces<CoachPlanResponse>(200).Produces(401).Produces(404), clearDefaults: true);
    }

    public override async Task HandleAsync(CoachAthleteRequest req, CancellationToken ct)
    {
        var viewerId = User.UserId();
        if (!await SharingRules.CanViewAsync(
                db, req.ClubId, viewerId, req.UserId, DataTypes.Rides, ct, Audiences.Coaches))
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var plan = await db.TrainingPlans.AsNoTracking().FirstOrDefaultAsync(p => p.UserId == req.UserId, ct);
        var planOn = plan is { IsOn: true };
        var longTerm = await db.LongTermGoals.AsNoTracking().Where(g => g.UserId == req.UserId).ToListAsync(ct);
        var values = await db.Set<Goal>().AsNoTracking().Where(g => g.UserId == req.UserId).ToListAsync(ct);
        if (!planOn && longTerm.Count == 0 && values.Count == 0)
        {
            // Nothing to show is no card: the same answer as no grant, so the athlete page adds nothing either way.
            await Send.NotFoundAsync(ct);
            return;
        }

        var clock = await MemberClock.ForAsync(db, req.UserId, time, ct);
        var start = Periods.StartOf(clock.Today, Periods.Week, clock.FirstDayOfWeek);
        var end = start.AddDays(6);
        var rows = planOn
            ? await db.TrainingSessions.AsNoTracking()
                .Where(s => s.UserId == req.UserId && s.LocalDate >= start && s.LocalDate <= end)
                .OrderBy(s => s.LocalDate)
                .ToListAsync(ct)
            : [];
        var canWellbeing = await SharingRules.CanViewAsync(
            db, req.ClubId, viewerId, req.UserId, DataTypes.Wellbeing, ct);

        // Planned against done is the time, with the ride's distance and climbing. Training load and the ride's effort
        // score stay off it.
        var rideIds = rows.Where(s => s.RideId is not null).Select(s => s.RideId!.Value).ToList();
        var ridden = await db.Rides.AsNoTracking()
            .Where(r => r.UserId == req.UserId && rideIds.Contains(r.Id))
            .Select(r => new { r.Id, r.MovingS, r.DistanceM, r.ElevationGainM })
            .ToDictionaryAsync(r => r.Id, ct);

        var sessions = rows.Select(s =>
        {
            var recipe = Recipes.ByCode(s.Recipe);
            var reason = s.SkipReason == TrainingSkipReasons.Ill && !canWellbeing ? null : s.SkipReason;
            var ride = s.RideId is { } id && ridden.TryGetValue(id, out var found) ? found : null;
            var minutes = ride?.MovingS is { } seconds ? (int?)Math.Round(seconds / 60.0) : null;
            return new CoachPlanSession(
                s.LocalDate, recipe.EnglishName, recipe.ItalianName, s.Minutes, s.State, reason, minutes,
                s.EasyReason is not null, canWellbeing ? s.EasyReason : null, ride?.DistanceM, ride?.ElevationGainM);
        }).ToArray();

        // Read-only: the goals are untracked and a missing start is not saved into the rider's data.
        var longTermReadings = await LongTermGoalReading.ForAsync(db, req.UserId, clock, time, longTerm, ct, save: false);
        var valueReadings = await GoalProgress.ForAsync(db, req.UserId, clock, values, ct);
        var builtFor = planOn
            ? await PlanGoal.BuiltForAsync(
                db, req.UserId, plan!, await PlanGoal.SteeringAsync(db, req.UserId, clock.Today, ct), clock.Today, clock, time, ct)
            : null;

        await SharingRules.RecordViewAsync(
            db, time, req.UserId, req.ClubId, viewerId, await CoachQueries.ViewerNameAsync(db, viewerId, ct),
            ViewKinds.Plan, ct);
        await Send.OkAsync(
            new CoachPlanResponse(
                planOn ? plan!.Goal : TrainingGoals.Keep, planOn ? plan!.HoursPerWeek : 0, start, end, sessions, planOn,
                builtFor, longTermReadings, valueReadings),
            ct);
    }
}
