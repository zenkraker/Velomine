import 'package:velomine_api/api.dart';

import '../../core/format.dart';

/// This week against the plan: the one definition Home, the rider's Training values and a coach's view of the athlete all
/// read, so the same rider and week show the same numbers everywhere.
///
/// What counts is the plan's own sessions, the ones not skipped: the minutes they ask for, and the minutes of the rides
/// that ticked them. A session counts as done when it is done or made easy. A ride the rider took outside the plan is not
/// "against the plan" here; it still counts in the rider's own weekly values, which count every ride. The rule needs only
/// what a coach can see (`riddenMinutes` is the same number in the rider's week and in the coach's plan), so the coach
/// never reads less than the rider.
class PlanWeek {
  const PlanWeek({
    required this.plannedMinutes,
    required this.plannedCount,
    required this.riddenMinutes,
    required this.doneCount,
  });

  factory PlanWeek.of(
    Iterable<({int minutes, String state, int? riddenMinutes})> sessions,
  ) {
    final planned = sessions.where((s) => s.state != 'skipped').toList();
    return PlanWeek(
      plannedMinutes: planned.fold(0, (sum, s) => sum + s.minutes),
      plannedCount: planned.length,
      riddenMinutes: planned.fold(0, (sum, s) => sum + (s.riddenMinutes ?? 0)),
      doneCount: planned
          .where((s) => s.state == 'done' || s.state == 'easy')
          .length,
    );
  }

  /// The rider's own week.
  factory PlanWeek.ofWeek(Iterable<TrainingWeekSession> sessions) =>
      PlanWeek.of([
        for (final s in sessions)
          (
            minutes: s.minutes,
            state: s.state,
            riddenMinutes: s.riddenMinutes.orElse(null),
          ),
      ]);

  /// A coach's view of the athlete's week.
  factory PlanWeek.ofCoach(Iterable<CoachPlanSession> sessions) => PlanWeek.of([
    for (final s in sessions)
      (minutes: s.minutes, state: s.state, riddenMinutes: s.riddenMinutes),
  ]);

  final int plannedMinutes;
  final int plannedCount;
  final int riddenMinutes;
  final int doneCount;

  /// No session left to read the week against.
  bool get isEmpty => plannedCount == 0;

  double get plannedSeconds => plannedMinutes * 60.0;
  double get riddenSeconds => riddenMinutes * 60.0;

  /// How far along the week's time is, from 0 to 1.
  double get timeFraction => fractionOf(riddenMinutes, plannedMinutes);
}
