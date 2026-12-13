import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../training/event_text.dart';
import '../training/training_kpi.dart';

/// What Home shows: one answer per card, each already read from its own endpoint, and whether a load failed.
/// A card whose number did not arrive is simply left out; [failure] is the first thing that went wrong, for one retry.
class HomeState {
  const HomeState({
    this.canRecord = false,
    this.loading = true,
    this.failure,
    this.next,
    this.goals = const [],
    this.events = const [],
    this.planOn = false,
    this.week,
    this.values = const [],
    this.weeks = const [],
    this.rides,
    this.latest,
    this.bests = 0,
    this.readiness,
  });

  /// True only on the Android phone, the one platform with a recorder: Home's main action is Record there.
  final bool canRecord;

  /// The first load is on its way.
  final bool loading;

  final Failure? failure;

  /// Today: the training session, the club activities the rider joined and the events dated today.
  final NextResponse? next;

  /// The rider's long-term goals, in the server's order.
  final List<LongTermGoalResponse> goals;

  /// Every event, soonest first; the one that steers the plan carries `steersPlan`.
  final List<EventResponse> events;

  /// The member's own auto plan is on and the operator allows it: [week] is this week's plan.
  final bool planOn;
  final TrainingWeek? week;

  /// The rider's own values (the goals of the analytics endpoint) for a week.
  final List<GoalResponse> values;

  /// The last 12 weeks of totals, this week last; the average of the earlier ones stands in for a missing value.
  final List<PeriodTotals> weeks;

  /// The rides on the first page, newest first; null until they have been read. Empty means a first visit.
  final List<RideResponse>? rides;

  /// The newest ride that is ready, and how many records it set.
  final RideResponse? latest;
  final int bests;

  final ReadinessResponse? readiness;

  /// A rider with no ride at all: Home offers ways to bring some in.
  bool get firstVisit => rides != null && rides!.isEmpty;

  /// The event that steers the plan while it is in its preparation, if there is one.
  EventResponse? get steering => steeringEvent(events);

  /// The next event that has not happened yet, or null when there is none.
  EventResponse? nextEvent(DateTime today) =>
      splitEvents(events, today).upcoming.firstOrNull;

  HomeState copyWith({
    bool? loading,
    Failure? failure,
    bool clearFailure = false,
    NextResponse? next,
    List<LongTermGoalResponse>? goals,
    List<EventResponse>? events,
    bool? planOn,
    TrainingWeek? week,
    List<GoalResponse>? values,
    List<PeriodTotals>? weeks,
    List<RideResponse>? rides,
    RideResponse? latest,
    int? bests,
    ReadinessResponse? readiness,
  }) => HomeState(
    canRecord: canRecord,
    loading: loading ?? this.loading,
    failure: clearFailure ? null : (failure ?? this.failure),
    next: next ?? this.next,
    goals: goals ?? this.goals,
    events: events ?? this.events,
    planOn: planOn ?? this.planOn,
    week: week ?? this.week,
    values: values ?? this.values,
    weeks: weeks ?? this.weeks,
    rides: rides ?? this.rides,
    latest: latest ?? this.latest,
    bests: bests ?? this.bests,
    readiness: readiness ?? this.readiness,
  );
}
