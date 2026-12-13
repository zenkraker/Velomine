using FastEndpoints;
using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Training;

/// <summary>
/// One session of a week with its targets: the day, the recipe as the rider reads it (never the R code alone), the day's
/// minutes, how it is going, and the numbers of each block from <see cref="SessionTargets"/>. A done session also
/// carries what its ride did and the score it earned (<see cref="SessionResult"/>), which is the rider's own.
/// </summary>
public sealed record TrainingWeekSession(
    Guid Id,
    DateOnly LocalDate,
    int Minutes,
    string State,
    string? SkipReason,
    Guid? RideId,
    string Recipe,
    string TechnicalName,
    string EnglishName,
    string ItalianName,
    string EnglishLine,
    string ItalianLine,
    BlockTarget[] Blocks,
    SessionNote[] Notes,
    bool HeartRateEstimated,
    /// <summary>The days it can move to, as the move sheet reads them: empty for a session that cannot move.</summary>
    MoveDay[] Move,
    /// <summary>Why the session was made easy (<see cref="TrainingEasyReasons"/>), or null when it never was.</summary>
    string? EasyReason,
    /// <summary>The day the replaced hard session went to, which the reason's line names; null when it was dropped.</summary>
    DateOnly? EasyMovedTo,
    /// <summary>Whether "make today easy" applies to it: today's session, still planned, a hard day or the long ride.</summary>
    bool CanMakeEasy,
    SessionResult? Result = null,
    /// <summary>The day a moved session was planned on before the rider moved it; null when it never moved.</summary>
    DateOnly? MovedFrom = null,
    /// <summary>About how far: the long ride and the climbing session only, and only when a usual speed can be read (W7).</summary>
    double? AboutDistanceM = null,
    /// <summary>About how much climbing, on the same sessions, from the event's own ratio or the rider's (W7).</summary>
    double? AboutClimbingM = null,
    /// <summary>How hard: watts, else heart rate, else an effort code. The only target a session has beside its minutes (W7).</summary>
    SessionEffort? Effort = null,
    /// <summary>The climbing session ridden on the flat or indoors; null for every other session (W7).</summary>
    FlatAlternative? FlatAlternative = null,
    /// <summary>The ridden session's ride: the member's own title for it; null when the session has no ride or the ride has no title.</summary>
    string? RideName = null,
    /// <summary>The ridden session's ride distance in metres; null for a session with no ride or a ride without distance.</summary>
    double? RideDistanceM = null,
    /// <summary>The ridden session's ride climbing in metres; null for a session with no ride or a ride without climbing.</summary>
    double? RideClimbingM = null);

/// <summary>
/// The session a training notification is about, as the inbox reads it: the app words the sentence from the reason,
/// never from the check-in's own answers, which nobody but the owner ever receives.
/// </summary>
public sealed record TrainingSessionNotice(
    Guid SessionId,
    DateOnly LocalDate,
    int Minutes,
    string Recipe,
    string EnglishName,
    string ItalianName,
    string State,
    string? SkipReason,
    string? EasyReason,
    DateOnly? EasyMovedTo)
{
    public static TrainingSessionNotice Of(TrainingSession session)
    {
        var recipe = Recipes.ByCode(session.Recipe);
        return new(session.Id, session.LocalDate, session.Minutes, recipe.Code, recipe.EnglishName,
            recipe.ItalianName, session.State, session.SkipReason, session.EasyReason, session.EasyMovedTo);
    }
}

/// <summary>
/// One week of the plan: its days, the load they plan, the one line the rider reads about it, and how many sessions the
/// rider has skipped, which is what the skip sheet offers the rest of the week from.
/// </summary>
public sealed record TrainingWeek(
    DateOnly Start,
    DateOnly End,
    double PlannedLoad,
    bool IsLighterWeek,
    TrainingNote? Note,
    TrainingWeekSession[] Sessions,
    int SkipsThisWeek,
    /// <summary>What the week is built for: its goal, the rider's goal kinds and the event that steers it (G4).</summary>
    TrainingBuiltFor? BuiltFor = null);

/// <summary>
/// This week, and on its last day next week as the preview the rider sees that evening. The plan is keyed by the caller,
/// so there is no path to another member's week.
/// </summary>
public sealed record TrainingWeeksResponse(
    TrainingWeek[] Weeks,
    /// <summary>What the plan used: FTP, weight and both heart rates, each with where it came from (G4).</summary>
    TrainingPlanUsed? Used = null);

/// <summary>
/// The rider's planned week. Owner only: the week is the caller's own plan, and a member with auto training off has no
/// week at all.
/// </summary>
public sealed class GetTrainingWeek(VelomineDbContext db, TimeProvider time)
    : EndpointWithoutRequest<TrainingWeeksResponse>
{
    public override void Configure()
    {
        Get("training/week");
        Description(d => d.Produces<TrainingWeeksResponse>(200).Produces(404).Produces(401), clearDefaults: true);
    }

    public override async Task HandleAsync(CancellationToken ct)
    {
        var userId = User.UserId();
        var plan = await db.TrainingPlans.AsNoTracking().FirstOrDefaultAsync(p => p.UserId == userId, ct);
        if (plan is null || !plan.IsOn)
        {
            await Send.NotFoundAsync(ct);
            return;
        }

        var user = await db.Users.AsNoTracking().FirstAsync(u => u.Id == userId, ct);
        var clock = MemberClock.For(user.TimeZone, user.FirstDayOfWeek, time);
        await Send.OkAsync(await TrainingWeekView.OfAsync(db, user, plan, clock, time, ct), ct);
    }
}

/// <summary>
/// The weeks the app reads, built once for the endpoint that reads them and for every change to a session, so a change
/// answers exactly what the week would answer afterwards and the app never asks twice.
/// </summary>
public static class TrainingWeekView
{
    /// <summary>This week, and on its last day next week as the preview the rider sees that evening.</summary>
    public static async Task<TrainingWeeksResponse> OfAsync(
        VelomineDbContext db, User user, TrainingPlan plan, MemberClock clock, TimeProvider time, CancellationToken ct)
    {
        var weekStart = Periods.StartOf(clock.Today, Periods.Week, clock.FirstDayOfWeek);
        var steering = await PlanGoal.SteeringAsync(db, user.Id, clock.Today, ct);
        var shape = await SessionShape.ReadAsync(db, user, steering, time, ct);
        var weeks = new List<TrainingWeek> { await OfWeekAsync(db, user, plan, clock, time, weekStart, steering, shape, ct) };
        // A preview is what the last day's planning already wrote; the app shows its card that evening.
        if (clock.Today == weekStart.AddDays(6))
            weeks.Add(await OfWeekAsync(db, user, plan, clock, time, weekStart.AddDays(7), steering, shape, ct));
        return new TrainingWeeksResponse([.. weeks], await PlanGoal.UsedAsync(db, user, time, ct));
    }

    /// <summary>
    /// A week as its sessions are stored: the targets are worked out here, never stored, because watts follow the FTP in
    /// use and heart rate the zone model in use.
    /// </summary>
    private static async Task<TrainingWeek> OfWeekAsync(
        VelomineDbContext db, User user, TrainingPlan plan, MemberClock clock, TimeProvider time, DateOnly start,
        PlanSteering steering, ShapeContext shape, CancellationToken ct)
    {
        var end = start.AddDays(6);
        var todayWeekEnd = Periods.StartOf(clock.Today, Periods.Week, clock.FirstDayOfWeek).AddDays(6);
        var rows = await db.TrainingSessions.AsNoTracking()
            .Where(s => s.UserId == user.Id && s.LocalDate >= start && s.LocalDate <= end)
            .OrderBy(s => s.LocalDate)
            .ToListAsync(ct);

        // The ride each ridden session names, in one query for the week.
        var rideIds = rows.Where(s => s.RideId is not null).Select(s => s.RideId!.Value).ToList();
        var ridden = await db.Rides.AsNoTracking()
            .Where(r => r.UserId == user.Id && rideIds.Contains(r.Id))
            .Select(r => new { r.Id, r.Title, r.DistanceM, r.ElevationGainM })
            .ToDictionaryAsync(r => r.Id, ct);

        var (max, threshold) = HeartRates.For(user, time);
        var hasPowerMeter = await db.Rides.AsNoTracking()
            .AnyAsync(r => r.UserId == user.Id && r.AvgPowerW != null, ct);
        // The score of every session a ride did, worked out here and never stored (L8).
        var results = await SessionScore.ForAsync(db, rows, user, time, ct);
        // The days each session can move to, and the days around the week a hard day is kept apart from: the days
        // either side belong to the weeks next to this one.
        var around = await db.TrainingSessions.AsNoTracking()
            .Where(s => s.UserId == user.Id && s.LocalDate >= start.AddDays(-1) && s.LocalDate <= end.AddDays(1))
            .OrderBy(s => s.LocalDate).ThenBy(s => s.Id)
            .ToListAsync(ct);
        // What the week has already spent, which the planner counts in the week's load and a move is judged by.
        var planned = rows.Sum(s => SessionPlan.PlannedScore(s.Recipe, s.Minutes));
        var spent = await SpentLoadAsync(db, user, clock, rows, start, end, ct);

        var sessions = rows.Select(s =>
        {
            var recipe = Recipes.ByCode(s.Recipe);
            var targets = SessionTargets.For(recipe, s.Minutes, user.FtpW, threshold, hasPowerMeter);
            // The recipe the day really got: a day shorter than the recipe's least length is R02 (SessionPlan.For).
            var (distance, climbing) = SessionShape.CarriesDistance(targets.Recipe.Code)
                ? SessionShape.About(s.Minutes, shape.SpeedMs, shape.ClimbingRatio, shape.EnduranceTargetM)
                : (null, null);
            // The move sheet offers the days left this week; next week's preview is not moved from here, and a session
            // already ridden, skipped or missed stays put.
            var movable = s.LocalDate >= clock.Today && s.LocalDate <= todayWeekEnd
                && s.State is TrainingSessionStates.Planned or TrainingSessionStates.Moved;
            var ride = s.RideId is { } rideId && ridden.TryGetValue(rideId, out var found) ? found : null;
            return new TrainingWeekSession(
                s.Id, s.LocalDate, s.Minutes, s.State, s.SkipReason, s.RideId,
                recipe.Code, recipe.TechnicalName, recipe.EnglishName, recipe.ItalianName,
                recipe.EnglishLine, recipe.ItalianLine,
                targets.Blocks, targets.Notes, targets.HeartRateEstimated,
                movable ? SessionAdaptation.Days(around, s, clock, spent) : [],
                s.EasyReason,
                s.EasyMovedTo,
                s.LocalDate == clock.Today && s.State == TrainingSessionStates.Planned
                    && SessionAdaptation.IsReplacedByEasy(s.Recipe),
                results.GetValueOrDefault(s.Id),
                s.State == TrainingSessionStates.Moved ? s.MovedFrom : null,
                distance,
                climbing,
                SessionShape.Effort(targets.Blocks, shape.HasHeartRate),
                SessionShape.Flat(targets.Recipe.Code, s.Minutes, user.FtpW, threshold?.Bpm, shape.HasHeartRate),
                ride?.Title, ride?.DistanceM, ride?.ElevationGainM);
        }).ToArray();

        // The planner records the weeks it made lighter, so the week says so whether it was planned today or a week ago.
        var lighter = rows.Count > 0 && plan.LighterWeeks.Contains(start);
        // The gentle block has no record of its own: every day from today on is one of the base recipes. The days before
        // today are not read, so a break that began mid-week still shows the line for the rest of the week.
        var gentle = rows.Any(s => s.LocalDate >= clock.Today)
            && rows.All(s => s.LocalDate < clock.Today || WeekPlanner.BaseRecipes.Contains(s.Recipe));
        return new TrainingWeek(
            start,
            end,
            Math.Round(planned + spent, 1),
            lighter,
            lighter ? TrainingNotes.EasyWeek : gentle ? TrainingNotes.MorePersonal : null,
            sessions,
            rows.Count(s => s.State == TrainingSessionStates.Skipped),
            // This week reads the preparation week of today; the preview of next week, the week that starts on its first day.
            await PlanGoal.BuiltForAsync(
                db, user.Id, plan, steering, start > clock.Today ? start : clock.Today, clock, time, ct));
    }

    /// <summary>
    /// What the week has already spent: a ride on a day it has no session for is load the week carries, as the planner
    /// counts it, so the load the rider reads, the load the planner budgets against and the week a move is judged by are
    /// the same number.
    /// </summary>
    internal static async Task<double> SpentLoadAsync(
        VelomineDbContext db, User user, MemberClock clock, IEnumerable<TrainingSession> rows, DateOnly start,
        DateOnly end, CancellationToken ct)
    {
        var stored = rows.Select(s => s.LocalDate).ToHashSet();
        var rides = await RideDays.LoadAsync(db, user.Id, clock, start, end.AddDays(1), ct, ftpW: user.FtpW);
        return rides
            .Where(ride => ride.LocalDate <= clock.Today && !stored.Contains(ride.LocalDate))
            .Sum(ride => ride.Load);
    }
}
