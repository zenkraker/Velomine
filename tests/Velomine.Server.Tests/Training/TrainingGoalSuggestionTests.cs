using Velomine.Server.Features.Training;

namespace Velomine.Server.Tests.Training;

/// <summary>
/// The goal the setup pre-selects (docs/training-models.md G1): each rule against a hand-worked history, the first
/// match winning. A history states its counts directly, so the expected goal comes from the rule and not from a ride.
/// </summary>
public sealed class TrainingGoalSuggestionTests
{
    private static readonly DateOnly Today = new(2026, 11, 24);

    /// <summary>An established rider with power: the starting point each test spoils in one way.</summary>
    private static TrainingHistory Established(bool riderSetAnFtp = true) => new(
        Today: Today,
        WeeksOfRides: 52,
        RidesInLast4Weeks: 16,
        MinutesInLast4Weeks: 1200,
        EmptyWeeksInLast4: 0,
        DaysSinceLastRide: 1,
        RidesInLast8Weeks: 32,
        HoursInLast8Weeks: 32,
        ActiveWeeksInLast8: 8,
        RiderSetAnFtp: riderSetAnFtp,
        RidesWithPowerInLast8Weeks: 32,
        NextEventDate: null);

    [Fact]
    public void TrainingGoalSuggestion_ShouldPickTheGoalAndSayWhy_WhenTheHistoryIsKnown()
    {
        (TrainingHistory History, string Goal, string Reason)[] cases =
        [
            // Fewer than four weeks of rides.
            (TrainingHistory.Empty(Today) with { WeeksOfRides = 3 }, TrainingGoals.Aerobic, TrainingGoalReasons.NotEnoughRiding),
            // 140 minutes a week for four weeks, under the WHO floor of 150.
            (Established() with { RidesInLast4Weeks = 12, MinutesInLast4Weeks = 4 * 140 }, TrainingGoals.Aerobic, TrainingGoalReasons.RegularRiding),
            (Established() with { EmptyWeeksInLast4 = 2 }, TrainingGoals.Aerobic, TrainingGoalReasons.RegularRiding),
            // 140 days is twenty weeks. The same rides without the event are the next case.
            (Established() with { NextEventDate = Today.AddDays(140) }, TrainingGoals.Event, TrainingGoalReasons.EventSoon),
            (Established(), TrainingGoals.Faster, TrainingGoalReasons.PowerRides),
            // Power in exactly half of the recent rides is enough.
            (Established() with { RidesWithPowerInLast8Weeks = 16 }, TrainingGoals.Faster, TrainingGoalReasons.PowerRides),
            (Established() with { DaysSinceLastRide = 10 }, TrainingGoals.Fitter, TrainingGoalReasons.AfterBreak),
            (Established(riderSetAnFtp: false), TrainingGoals.Fitter, TrainingGoalReasons.RegularRider),
            // 24 hours over 8 weeks is 3 a week, under the 4 that an established rider needs.
            (Established() with { HoursInLast8Weeks = 24 }, TrainingGoals.Fitter, TrainingGoalReasons.RegularRider),
        ];

        Assert.All(cases, c =>
        {
            var suggestion = TrainingGoalSuggestion.For(c.History);
            Assert.Equal((c.Goal, c.Reason), (suggestion.Goal, suggestion.Reason));
        });
    }
}
