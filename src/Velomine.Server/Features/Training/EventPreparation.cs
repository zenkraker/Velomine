using Microsoft.EntityFrameworkCore;
using Velomine.Server.Data;
using Velomine.Server.Features.Accounts;
using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Rides;

namespace Velomine.Server.Features.Training;

/// <summary>
/// When an event's preparation runs, how far along it is and what time the rider can expect: docs/training-models.md,
/// G3. Every rule is Velomine's own. The pure functions take dates and numbers; <see cref="EventResponses"/> reads them.
/// </summary>
public static class EventPreparation
{
    public const int DefaultWeeks = 12;

    public const int RecentRideDays = 90;

    /// <summary>The first day, the number of weeks and the current week (null before the start and after the event).</summary>
    public sealed record Window(DateOnly Start, int Weeks, int? Week);

    /// <summary>
    /// 12 weeks before the event, or the day it was switched on if that is later. Null when there is nothing to prepare:
    /// the event is on or before the day it was switched on.
    /// </summary>
    public static Window? WindowOf(DateOnly eventDate, DateOnly switchedOn, DateOnly today)
    {
        var full = eventDate.AddDays(-DefaultWeeks * 7);
        var start = full > switchedOn ? full : switchedOn;
        var days = eventDate.DayNumber - start.DayNumber;
        if (days <= 0) return null;
        var weeks = (days + 6) / 7;
        int? week = today < start || today > eventDate
            ? null
            : Math.Min(weeks, (today.DayNumber - start.DayNumber) / 7 + 1);
        return new Window(start, weeks, week);
    }

    /// <summary>
    /// What a Manual rider can aim at (G5): one long ride of 85 % of the expected time rounded down to the hour (at
    /// least an hour), and 1.75 times that in hours, rounded up, a week. Null without an expected time or when it is
    /// too short for a whole hour.
    /// </summary>
    public static (int WeeklyMinutes, int LongRideMinutes)? Aim(double? expectedTimeS)
    {
        if (expectedTimeS is not { } seconds) return null;
        var longRideHours = (int)Math.Floor(seconds * 0.85 / 3600);
        if (longRideHours < 1) return null;
        return ((int)Math.Ceiling(longRideHours * 1.75) * 60, longRideHours * 60);
    }

    /// <summary>A whole percentage, halves up; null when nothing was counted.</summary>
    public static int? Percent(int done, int counted) =>
        counted == 0 ? null : (int)Math.Round(100.0 * done / counted, MidpointRounding.AwayFromZero);

    /// <summary>
    /// The usual moving speed in metres a second: total distance over total moving time of the recent rides that are at
    /// least half the event's distance, else of all the rider's rides; null without rides.
    /// </summary>
    public static double? UsualSpeedMs(
        double eventDistanceM, IEnumerable<(double DistanceM, double MovingS)> recent, (double DistanceM, double MovingS) all)
    {
        var similar = recent.Where(r => r.DistanceM >= eventDistanceM / 2).ToList();
        var (distance, moving) = similar.Count > 0
            ? (similar.Sum(r => r.DistanceM), similar.Sum(r => r.MovingS))
            : all;
        return moving > 0 && distance > 0 ? distance / moving : null;
    }

    /// <summary>Auto: the sessions of the window whose day has passed, or that are done, and how many of them were done or made easy.</summary>
    public static (int Done, int Counted) SessionShare(IEnumerable<(DateOnly Day, string State)> sessions, DateOnly today)
    {
        var counted = sessions.Where(s => s.Day < today || IsDone(s.State)).ToList();
        return (counted.Count(s => IsDone(s.State)), counted.Count);
    }

    private static bool IsDone(string state) => state is TrainingSessionStates.Done or TrainingSessionStates.Easy;

    /// <summary>
    /// Manual: of the 7-day weeks of the window that have ended, how many met every weekly value. The last week ends the
    /// day before the event, so it can be shorter; it is judged against the same values.
    /// </summary>
    public static (int Met, int Ended) WeeksMet(
        Window window, DateOnly eventDate, DateOnly today, IReadOnlyCollection<Goal> weeklyValues, IReadOnlyCollection<RideDay> rides)
    {
        int met = 0, ended = 0;
        for (var i = 0; i < window.Weeks; i++)
        {
            var from = window.Start.AddDays(i * 7);
            var until = from.AddDays(7) < eventDate ? from.AddDays(7) : eventDate;
            if (until > today) break;
            ended++;
            var week = rides.Where(r => r.LocalDate >= from && r.LocalDate < until).ToList();
            if (weeklyValues.All(g => GoalMetrics.Measure(g.Metric, week) >= g.Target)) met++;
        }

        return (met, ended);
    }
}

/// <summary>Builds the events as the API shows them, with their preparation, expected time and whether they steer the plan.</summary>
public static class EventResponses
{
    /// <summary>
    /// A caller that already read what steers the plan and the usual speed hands them in (<paramref name="steering"/>,
    /// <paramref name="usualSpeed"/>), so a request runs those queries once.
    /// </summary>
    public static async Task<EventResponse> OneAsync(
        VelomineDbContext db, Guid userId, MemberClock clock, TimeProvider time, TrainingEvent e, CancellationToken ct,
        PlanSteering? steering = null, Func<double, double?>? usualSpeed = null) =>
        (await ForAsync(db, userId, clock, time, [e], ct, steering, usualSpeed))[0];

    public static async Task<EventResponse[]> ForAsync(
        VelomineDbContext db, Guid userId, MemberClock clock, TimeProvider time, IReadOnlyList<TrainingEvent> events, CancellationToken ct,
        PlanSteering? steering = null, Func<double, double?>? usualSpeed = null)
    {
        if (events.Count == 0) return [];
        var today = clock.Today;

        var steersId = steering is not null
            ? steering.Event?.Id
            : await PlanGoal.PreparedAhead(db, userId, today).Select(e => (Guid?)e.Id).FirstOrDefaultAsync(ct);

        var windows = events
            .Where(e => e.Prepare && e.PrepareStartedOn is not null)
            .ToDictionary(e => e.Id, e => EventPreparation.WindowOf(e.Date, e.PrepareStartedOn!.Value, today));
        var started = events.Where(e => windows.GetValueOrDefault(e.Id) is { } w && w.Start <= today).ToList();

        var auto = started.Count > 0 && await db.TrainingPlans.AsNoTracking().AnyAsync(p => p.UserId == userId && p.IsOn, ct);
        var from = started.Count > 0 ? started.Min(e => windows[e.Id]!.Start) : today;
        var sessions = auto
            ? await db.TrainingSessions.AsNoTracking()
                .Where(s => s.UserId == userId && s.LocalDate >= from && s.LocalDate <= today)
                .Select(s => new { s.LocalDate, s.State }).ToListAsync(ct)
            : [];
        var weekly = !auto && started.Count > 0
            ? await db.Goals.AsNoTracking().Where(g => g.UserId == userId && g.Period == Periods.Week).ToListAsync(ct)
            : [];
        var rides = weekly.Count > 0
            ? await RideDays.LoadAsync(db, userId, clock, from, today.AddDays(1), ct, includeFeel: false)
            : [];

        var speeds = usualSpeed ?? await SpeedsAsync(db, userId, time, events, ct);

        return [.. events.Select(e =>
        {
            var window = windows.GetValueOrDefault(e.Id);
            int? percent = null;
            string? source = null;
            if (window is not null && window.Start <= today)
            {
                if (auto)
                {
                    var inWindow = sessions.Where(s => s.LocalDate >= window.Start && s.LocalDate < e.Date)
                        .Select(s => (s.LocalDate, s.State));
                    var (done, counted) = EventPreparation.SessionShare(inWindow, today);
                    percent = EventPreparation.Percent(done, counted);
                    source = "auto";
                }
                else
                {
                    source = "manual";
                    if (weekly.Count > 0)
                    {
                        var (met, ended) = EventPreparation.WeeksMet(window, e.Date, today, weekly, rides);
                        percent = EventPreparation.Percent(met, ended);
                    }
                }
            }

            var expected = e.ExpectedTimeS
                ?? (e.DistanceM is > 0 && speeds(e.DistanceM.Value) is { } speed ? Math.Round(e.DistanceM.Value / speed) : null);
            return new EventResponse(
                e.Id, e.Name, e.Date, e.Kind, e.DistanceM, e.ElevationGainM, e.Notes, e.RideId, e.CreatedAt,
                e.Prepare, e.RouteId, e.LongestClimbM, expected,
                expected is null ? null : e.ExpectedTimeS is null ? "usual_speed" : "typed",
                window?.Start, window?.Weeks, window?.Week, percent, source, e.Id == steersId,
                e.Prepare ? EventPreparation.Aim(expected)?.WeeklyMinutes : null,
                e.Prepare ? EventPreparation.Aim(expected)?.LongRideMinutes : null);
        })];
    }

    /// <summary>The usual speed for an event of a given distance, from one query of recent rides and one of all of them.</summary>
    private static async Task<Func<double, double?>> SpeedsAsync(
        VelomineDbContext db, Guid userId, TimeProvider time, IReadOnlyList<TrainingEvent> events, CancellationToken ct)
    {
        if (!events.Any(e => e.ExpectedTimeS is null && e.DistanceM is > 0)) return _ => null;
        return await UsualSpeedAsync(db, userId, time, ct);
    }

    /// <summary>The usual speed for a distance, from one query of recent rides and one of all of them; sessions use it too (W7).</summary>
    internal static async Task<Func<double, double?>> UsualSpeedAsync(
        VelomineDbContext db, Guid userId, TimeProvider time, CancellationToken ct)
    {
        var cutoff = time.GetUtcNow().AddDays(-EventPreparation.RecentRideDays);
        var ready = db.Rides.AsNoTracking()
            .Where(r => r.UserId == userId && r.Status == RideStatus.Ready && r.DistanceM > 0 && r.MovingS > 0);
        var recent = (await ready.Where(r => r.StartTime >= cutoff).Select(r => new { r.DistanceM, r.MovingS }).ToListAsync(ct))
            .Select(r => (r.DistanceM!.Value, r.MovingS!.Value)).ToList();
        var all = await ready.GroupBy(_ => 1)
            .Select(g => new { Distance = g.Sum(r => r.DistanceM!.Value), Moving = g.Sum(r => r.MovingS!.Value) })
            .FirstOrDefaultAsync(ct);
        var total = all is null ? (0.0, 0.0) : (all.Distance, all.Moving);
        return distance => EventPreparation.UsualSpeedMs(distance, recent, total);
    }
}
