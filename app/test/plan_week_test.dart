import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/training/plan_week.dart';

void main() {
  test('PlanWeek_ShouldCountOnlyThePlansOwnSessions_WhenOneIsSkipped', () {
    // Planned: 60 + 75 minutes (the skipped hour is not asked); 64 minutes ridden of the first; 1 of 2 sessions done.
    final week = PlanWeek.of([
      (minutes: 60, state: 'done', riddenMinutes: 64),
      (minutes: 75, state: 'planned', riddenMinutes: null),
      (minutes: 60, state: 'skipped', riddenMinutes: null),
    ]);

    expect(week.plannedMinutes, 135);
    expect(week.plannedCount, 2);
    expect(week.riddenMinutes, 64);
    expect(week.doneCount, 1);
    expect(week.plannedSeconds, 8100);
    expect(week.riddenSeconds, 3840);
    expect(week.timeFraction, closeTo(64 / 135, 0.0001));
  });

  test('PlanWeek_ShouldCountAnEasySessionAsDone_WhenTheRiderMadeItEasy', () {
    final week = PlanWeek.of([
      (minutes: 45, state: 'easy', riddenMinutes: 30),
      (minutes: 60, state: 'moved', riddenMinutes: null),
    ]);

    expect(week.doneCount, 1);
    expect(week.plannedCount, 2);
    expect(week.riddenMinutes, 30);
  });

  test('PlanWeek_ShouldBeEmpty_WhenEverySessionIsSkipped', () {
    final week = PlanWeek.of([
      (minutes: 60, state: 'skipped', riddenMinutes: null),
    ]);

    expect(week.isEmpty, isTrue);
    expect(week.timeFraction, 0.0);
  });
}
