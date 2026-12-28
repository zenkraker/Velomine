using Velomine.Server.Features.Analytics;
using Velomine.Server.Features.Training;

namespace Velomine.Server.Features.Demo;

/// <summary>One day of the demo rider's week: the recipe it was planned with and the minutes it gets.</summary>
public sealed record DemoSessionDay(DateOnly LocalDate, string Recipe, int Minutes);

/// <summary>The setup the demo rider's week is written with, and the sessions it starts with.</summary>
public sealed record DemoWeek(int[] Days, int HoursPerWeek, int LongRideDay, DemoSessionDay[] Sessions);

/// <summary>
/// The demo rider's week, worked out from today alone: the days the seed plans, which of them is the long ride and
/// which are hard, and the recipe and the minutes of each session. The week is stored the way the planner stores one —
/// a recipe and the day's minutes — so its block percentages and its effort score come from <see cref="SessionPlan"/>
/// when it is read, never from here.
/// </summary>
public static class DemoTrainingWeek
{
    /// <summary>An hour on each training day.</summary>
    private const int DayMinutes = 60;

    /// <summary>The hours the setup says, whatever the day: six days a week, one of them the long ride.</summary>
    public const int HoursPerWeek = (5 + WeekPlanner.LongRideShares) * DayMinutes / 60;

    public static DemoWeek For(DateOnly today, DayOfWeek firstDayOfWeek, string goal)
    {
        var weekEnd = Periods.StartOf(today, Periods.Week, firstDayOfWeek).AddDays(6);
        // The three days behind today come with it, so the week always has sessions that are over: the rides the script
        // wrote are theirs and the day between them is the one it left out.
        var first = today.AddDays(-3);
        var week = Enumerable.Range(0, weekEnd.DayNumber - first.DayNumber + 1).Select(first.AddDays).ToArray();

        // The long ride is the weekend's, and the rider's own long-ride day when today is the weekend (the planner's rule).
        var longRide = today.DayOfWeek is DayOfWeek.Saturday or DayOfWeek.Sunday ? today : LastWeekendDay(week);
        // One day of the week is a rest day, so a visitor finds a day to move a session to.
        var rest = new[] { today.AddDays(3), today.AddDays(1) }
            .FirstOrDefault(day => day != longRide && day <= weekEnd);
        var days = week.Where(day => day != rest).ToArray();
        // The setup trains every weekday but one: the rest day, or on a Sunday the weekday before
        // the first seeded one.
        var restDay = rest != default ? rest : first.AddDays(-1);

        // The goal's own hard sessions, never two days running and never beside the long ride (W1).
        var preferences = WeekPlanner.QualityPreferences(goal);
        var hard = new List<DateOnly>();
        foreach (var candidate in new[] { today, today.AddDays(-3), today.AddDays(2) })
        {
            if (preferences.Length == 0 || hard.Count >= WeekPlanner.HardDays(HoursPerWeek, goal)) break;
            if (!days.Contains(candidate) || candidate == longRide) continue;
            if (Math.Abs(candidate.DayNumber - longRide.DayNumber) == 1) continue;
            if (hard.Any(day => Math.Abs(day.DayNumber - candidate.DayNumber) == 1)) continue;
            hard.Add(candidate);
        }

        var hardAndLong = hard.Append(longRide).ToArray();
        string RecipeOf(DateOnly day) =>
            day == longRide ? "R03"
            : hard.Contains(day) ? preferences[0]
            : hardAndLong.Any(h => Math.Abs(h.DayNumber - day.DayNumber) == 1) ? "R01"
            : "R02";

        return new DemoWeek(
            [.. Enumerable.Range(0, 7).Where(day => day != (int)restDay.DayOfWeek)],
            HoursPerWeek,
            (int)longRide.DayOfWeek,
            [.. days.Select(day => new DemoSessionDay(day, RecipeOf(day), day == longRide ? DayMinutes * WeekPlanner.LongRideShares : DayMinutes))]);
    }

    /// <summary>The long ride's day for a week that holds no weekend day the rider is free on: the last day it holds.</summary>
    private static DateOnly LastWeekendDay(DateOnly[] week)
    {
        foreach (var weekend in new[] { DayOfWeek.Sunday, DayOfWeek.Saturday })
        {
            var day = week.LastOrDefault(d => d.DayOfWeek == weekend);
            if (day != default) return day;
        }

        return week[^1];
    }
}
