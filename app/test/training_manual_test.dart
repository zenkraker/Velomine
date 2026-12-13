import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/features/training/training_screen.dart';
import 'package:velomine/features/training/training_text.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The Training page in Manual, the switch to Auto and its dialog, the plan's two questions, and Auto's own menu.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  const weekdays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  setUp(() async => rider = await server.add('rider@example.com'));

  test('EventAim_ShouldRoundTheLongRideDownAndTheWeekUp_WhenTheEventHasAnExpectedTime', () {
    // 5 h: 0.85 x 5 = 4.25, so one ride over 4 h; 1.75 x 4 = 7 h a week.
    expect(eventAim(18000)?.longRideHours, 4);
    expect(eventAim(18000)?.weeklyHours, 7);
    // 8 h 30: 0.85 x 8.5 = 7.225, so 7 h; 1.75 x 7 = 12.25, so 13 h a week.
    expect(eventAim(30600)?.longRideHours, 7);
    expect(eventAim(30600)?.weeklyHours, 13);
    // Under an hour and 10 minutes there is no whole hour to aim at, and without a time there is nothing to say.
    expect(eventAim(4000), isNull);
    expect(eventAim(null), isNull);
  });

  DateTime today() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  Future<void> openTraining(WidgetTester tester, {double width = 700}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training');
  }

  Finder segment(String label) => find.descendant(
    of: find.byKey(const Key('training-approach')),
    matching: find.text(label),
  );

  Future<TrainingPlanResponse> planOf(WidgetTester tester) async =>
      (await tester.given(
        () async =>
            (await TrainingApi(await server.as(rider)).getTrainingPlan())!,
      ));

  testWidgets('TrainingScreen_ShouldAskForAGoalAndAValue_WhenTheRiderIsNew', (
    tester,
  ) async {
    await openTraining(tester);

    // Manual is the page: the switch, the quiet add-a-goal line, no values yet, and the two settings pages at the foot.
    expect(find.byType(TrainingScreen), findsOneWidget);
    expect(segment('Manual'), findsOneWidget);
    expect(segment('Auto'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('training-approach')),
        matching: find.text('Experimental'),
      ),
      findsOneWidget,
    );
    expect(find.text("Add a goal to see how you're doing"), findsOneWidget);
    expect(find.byKey(const Key('training-values-empty')), findsOneWidget);
    expect(find.text('Edit values'), findsOneWidget);
    expect(find.text('Goals →'), findsWidgets);
    expect(find.text('Events →'), findsWidgets);
    expect(find.text('No goals yet'), findsOneWidget);
    expect(find.text('No events yet'), findsOneWidget);
    expect(find.byKey(const Key('training-today')), findsNothing);
    expect(find.byKey(const Key('training-setup-card')), findsNothing);
    // The words are values, never targets.
    expect(find.textContaining('target'), findsNothing);
  });

  testWidgets(
    'TrainingScreen_ShouldShowAGaugePerGoalAndTheEventTile_WhenTheRiderHasGoalsAndAnEvent',
    (tester) async {
      await tester.given(() async {
        final api = await server.as(rider);
        // 25 minutes at a steady 262 W, so the best 20 minutes is 262 W.
        await server.upload(
          rider,
          file: gpxRide(
            start: DateTime.utc(
              today().year,
              today().month,
              today().day - 2,
              6,
            ),
            seconds: 1500,
            power: (_) => 262,
          ),
        );
        final training = TrainingApi(api);
        await training.addLongTermGoal(
          AddLongTermGoalRequest(
            kind: 'faster',
            target: const Optional.present(300),
          ),
        );
        await training.addLongTermGoal(AddLongTermGoalRequest(kind: 'fitter'));
        await training.addEvent(
          EventRequest(
            name: 'Granfondo Bergamo',
            date: today().add(const Duration(days: 36)),
            prepare: const Optional.present(true),
          ),
        );
        await training.addEvent(
          EventRequest(
            name: 'Hill climb',
            date: today().add(const Duration(days: 60)),
            prepare: const Optional.present(true),
          ),
        );
      });
      await openTraining(tester);

      // A goal with a target is a gauge with its range; one without shows its trend and the way to set a target.
      expect(find.byKey(const Key('training-gauge-faster')), findsOneWidget);
      expect(
        find.byKey(const Key('training-goal-line-faster')),
        findsOneWidget,
      );
      expect(find.textContaining('→ 300 W'), findsOneWidget);
      expect(find.byKey(const Key('training-gauge-fitter')), findsNothing);
      expect(
        find.byKey(const Key('training-set-target-fitter')),
        findsOneWidget,
      );
      // One tile for the events that are goals: the nearest, how far away, and how many more.
      expect(
        find.descendant(
          of: find.byKey(const Key('training-events-tile')),
          matching: find.text('Granfondo Bergamo'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('36 days'), findsWidgets);
      expect(find.text('+1 more'), findsOneWidget);
      expect(find.textContaining('2 active · '), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('training-events-tile')));
      expect(find.text('Events'), findsWidgets);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldOfferTheWeeklyHoursAndSaveThem_WhenTheRiderTapsUse',
    (tester) async {
      await tester.given(() async {
        // An event five hours long: one ride of 85 % of it rounds down to 4 h, and 1.75 times that is 7 h a week.
        await TrainingApi(await server.as(rider)).addEvent(
          EventRequest(
            name: 'Granfondo Bergamo',
            date: today().add(const Duration(days: 36)),
            prepare: const Optional.present(true),
            expectedTimeS: const Optional.present(18000),
          ),
        );
      });
      await openTraining(tester);

      expect(
        find.text(
          'For Granfondo Bergamo, aim for about 7 h a week with one ride over 4 h',
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('training-aim-use')));

      // The suggestion became the rider's own weekly time value, and nothing is left to suggest.
      expect(find.byKey(const Key('training-value-week-time')), findsOneWidget);
      expect(find.byKey(const Key('training-aim')), findsNothing);
      final goals = await tester.given(
        () async => (await AnalyticsApi(await server.as(rider)).listGoals())!,
      );
      expect(
        [for (final g in goals.goals) (g.period, g.metric, g.target)],
        [('week', 'time', 7 * 3600.0)],
      );
    },
  );

  testWidgets('TrainingScreen_ShouldSaveAValue_WhenTheRiderEditsValues', (
    tester,
  ) async {
    await openTraining(tester);

    await tapAndSettle(tester, find.byKey(const Key('training-edit-values')));
    await tester.enterText(find.byKey(const Key('value-week-rides')), '4');
    await tester.enterText(
      find.byKey(const Key('value-year-distance')),
      '5000',
    );
    await tapAndSettle(tester, find.byKey(const Key('values-save')));

    expect(find.byKey(const Key('training-value-week-rides')), findsOneWidget);
    expect(
      find.byKey(const Key('training-value-year-distance')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('training-values-empty')), findsNothing);
    // Four rides a week, none ridden yet: the page says so as its one hint.
    expect(find.byKey(const Key('training-hint')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('training-hint')),
        matching: find.textContaining('0 of 4 rides'),
      ),
      findsOneWidget,
    );
    final goals = await tester.given(
      () async => (await AnalyticsApi(await server.as(rider)).listGoals())!,
    );
    expect(
      {for (final g in goals.goals) '${g.period}-${g.metric}': g.target},
      {'week-rides': 4.0, 'year-distance': 5000000.0},
    );
  });

  testWidgets('TrainingScreen_ShouldExplainTheValue_WhenTheRiderTypesZero', (
    tester,
  ) async {
    await openTraining(tester);

    await tapAndSettle(tester, find.byKey(const Key('training-edit-values')));
    await tester.enterText(find.byKey(const Key('value-week-rides')), '0');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('values-save')));

    expect(
      find.text('Enter a number above 0, or leave it empty.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('values-save')), findsOneWidget);
  });

  testWidgets(
    'TrainingScreen_ShouldOpenTheDialogEveryTimeAndStayManual_WhenTheRiderCancels',
    (tester) async {
      await openTraining(tester);

      for (var i = 0; i < 2; i++) {
        await tapAndSettle(tester, segment('Auto'));
        expect(find.text('Auto training is experimental'), findsOneWidget);
        expect(
          find.textContaining("The efforts it proposes are suggestions"),
          findsOneWidget,
        );
        expect(
          find.textContaining('If you have a heart condition'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('training-understand')), findsOneWidget);
        // Calm: no checkbox.
        expect(find.byType(Checkbox), findsNothing);
        await tapAndSettle(tester, find.text('Cancel'));
        expect(find.byKey(const Key('training-setup-card')), findsNothing);
        expect(find.byKey(const Key('training-hint')), findsNothing);
      }
      expect((await planOf(tester)).on_, isFalse);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldAskTwoThingsAndBuildThePlan_WhenTheRiderUnderstands',
    (tester) async {
      await openTraining(tester);

      await tapAndSettle(tester, segment('Auto'));
      await tapAndSettle(tester, find.byKey(const Key('training-understand')));

      // The page stays: one card with the two questions, nothing saved yet.
      expect(find.byKey(const Key('training-setup-card')), findsOneWidget);
      expect(find.text('Two things for your plan'), findsOneWidget);
      expect((await planOf(tester)).on_, isFalse);

      // Nothing chosen: each question says what is missing, one at a time.
      await tapAndSettle(tester, find.byKey(const Key('training-build')));
      expect(
        find.text('Choose at least one day you can ride.'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('setup-day-monday')));
      await tapAndSettle(tester, find.byKey(const Key('setup-day-wednesday')));
      await tapAndSettle(tester, find.byKey(const Key('setup-day-sunday')));
      await tapAndSettle(tester, find.byKey(const Key('training-build')));
      expect(
        find.text('Enter the hours you can ride in a week: 1 to 30.'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('setup-hours-6')));
      await tapAndSettle(tester, find.byKey(const Key('training-build')));
      // The account has no year of birth, which the plan works from.
      expect(find.text('Enter your year of birth.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('training-birth-year')),
        '1990',
      );
      await tapAndSettle(tester, find.byKey(const Key('training-build')));

      final plan = await planOf(tester);
      expect(plan.on_, isTrue);
      expect(plan.days, unorderedEquals(['monday', 'wednesday', 'sunday']));
      expect(plan.hoursPerWeek, 6);
      // Sunday is the long-ride day the server would pick, and it is the one shown chosen.
      expect(plan.birthYear, 1990);
      expect(find.byKey(const Key('training-setup-card')), findsNothing);
      expect(find.byKey(const Key('training-today')), findsOneWidget);
      expect(find.byKey(const Key('training-this-week')), findsOneWidget);
      expect(find.byKey(const Key('training-used')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldGoBackToManual_WhenTheRiderCancelsTheSetup',
    (tester) async {
      await openTraining(tester);
      await tapAndSettle(tester, segment('Auto'));
      await tapAndSettle(tester, find.byKey(const Key('training-understand')));

      await tapAndSettle(
        tester,
        find.byKey(const Key('training-setup-cancel')),
      );

      expect(find.byKey(const Key('training-setup-card')), findsNothing);
      expect(find.byKey(const Key('training-add-goal')), findsOneWidget);
      expect((await planOf(tester)).on_, isFalse);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldTakeTheTypedHours_WhenTheRiderTypesInsteadOfTapping',
    (tester) async {
      await tester.given(
        () => server.startTraining(rider, days: ['monday', 'friday']),
      );
      await tester.given(
        () async => TrainingApi(await server.as(rider)).turnOffTrainingPlan(),
      );
      await openTraining(tester);
      await tapAndSettle(tester, segment('Auto'));
      await tapAndSettle(tester, find.byKey(const Key('training-understand')));

      // A rider who had a plan finds their days and long-ride day ready; the year of birth is on file, so not asked.
      expect(find.byKey(const Key('training-birth-year')), findsNothing);
      await tester.enterText(find.byKey(const Key('training-hours')), '9');
      await tapAndSettle(tester, find.byKey(const Key('training-build')));

      final plan = await planOf(tester);
      expect((plan.on_, plan.hoursPerWeek), (true, 9));
      expect(plan.days, unorderedEquals(['monday', 'friday']));
    },
  );

  testWidgets('TrainingScreen_ShouldShowAutoWithItsMenu_WhenThePlanIsOn', (
    tester,
  ) async {
    await tester.given(
      () => server.startTraining(
        rider,
        days: [weekdays[today().weekday - 1], weekdays[today().weekday % 7]],
        ftp: 250,
      ),
    );
    await openTraining(tester);

    // Auto is the chosen segment and the weekly values are the plan's, read only.
    expect(find.byKey(const Key('training-today')), findsOneWidget);
    expect(find.byKey(const Key('training-used')), findsOneWidget);
    expect(find.text('set by your plan'), findsWidgets);
    expect(find.byKey(const Key('training-value-plan-time')), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('training-menu')));
    expect(find.byKey(const Key('training-change-days')), findsOneWidget);
    expect(find.byKey(const Key('training-turn-off')), findsOneWidget);
    // The menu closes with the button that opened it.
    await tapAndSettle(tester, find.byKey(const Key('training-menu')));
    await tapAndSettle(tester, find.byKey(const Key('training-edit-values')));
    expect(find.byKey(const Key('value-week-time')), findsNothing);
    expect(find.byKey(const Key('value-month-time')), findsOneWidget);
  });

  testWidgets('TrainingScreen_ShouldChangeTheDays_WhenTheRiderUsesTheMenu', (
    tester,
  ) async {
    await tester.given(
      () => server.startTraining(
        rider,
        days: ['monday', 'wednesday', 'friday'],
        ftp: 250,
      ),
    );
    await openTraining(tester);

    await tapAndSettle(tester, find.byKey(const Key('training-menu')));
    await tapAndSettle(tester, find.byKey(const Key('training-change-days')));
    await tapAndSettle(tester, find.byKey(const Key('setup-day-friday')));
    await tapAndSettle(tester, find.byKey(const Key('setup-day-saturday')));
    await tapAndSettle(
      tester,
      find.byKey(const Key('training-change-days-save')),
    );

    final plan = await planOf(tester);
    expect(plan.days, unorderedEquals(['monday', 'wednesday', 'saturday']));
    // The hours stay as they were.
    expect(plan.hoursPerWeek, 6);
    expect(find.byKey(const Key('training-change-days-save')), findsNothing);
  });

  testWidgets(
    'TrainingScreen_ShouldKeepThePlan_WhenTheRiderDoesNotConfirmSwitchingToManual',
    (tester) async {
      await tester.given(() => server.startTraining(rider, ftp: 250));
      await openTraining(tester);

      await tapAndSettle(tester, segment('Manual'));
      expect(find.text('Switch to manual?'), findsOneWidget);
      expect(
        find.text(
          'Your plan for this week and later goes. Your past sessions stay.',
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Cancel'));

      expect((await planOf(tester)).on_, isTrue);
      expect(find.byKey(const Key('training-today')), findsOneWidget);
    },
  );

  testWidgets('TrainingScreen_ShouldSwitchToManual_WhenTheRiderConfirms', (
    tester,
  ) async {
    await tester.given(() => server.startTraining(rider, ftp: 250));
    await openTraining(tester);

    await tapAndSettle(tester, find.byKey(const Key('training-menu')));
    await tapAndSettle(tester, find.byKey(const Key('training-turn-off')));
    await tapAndSettle(tester, find.byKey(const Key('training-off-confirm')));

    expect((await planOf(tester)).on_, isFalse);
    expect(find.byKey(const Key('training-today')), findsNothing);
    expect(find.byKey(const Key('training-values')), findsOneWidget);
    expect(find.byKey(const Key('training-menu')), findsNothing);
  });

  testWidgets(
    'TrainingScreen_ShouldOpenThePage_WhenTheOldSetupAddressIsFollowed',
    (tester) async {
      await openTraining(tester);

      await goTo(tester, '/training/setup');

      expect(find.byType(TrainingScreen), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await tester.given(() async {
        final training = TrainingApi(await server.as(rider));
        await training.addLongTermGoal(AddLongTermGoalRequest(kind: 'fitter'));
        await training.addEvent(
          EventRequest(
            name: 'Granfondo Bergamo',
            date: today().add(const Duration(days: 36)),
            prepare: const Optional.present(true),
            expectedTimeS: const Optional.present(18000),
          ),
        );
      });
      await openTraining(tester, width: 390);
      const widths = [390.0, 600.0, 820.0, 1300.0];
      await atWidths(tester, widths);

      await tapAndSettle(tester, segment('Auto'));
      await tapAndSettle(tester, find.byKey(const Key('training-understand')));
      await atWidths(tester, widths);
    },
  );
}
