import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<TrainingPlanResponse> plan(WidgetTester tester) => tester.given(
    () async => (await TrainingApi(await server.as(rider)).getTrainingPlan())!,
  );

  /// Scrolls the page until [finder] is on screen.
  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester, {double width = 700}) async {
    tester.view.physicalSize = Size(width, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
  }

  /// The setup form as the switch on Profile opens it.
  Future<void> openSetup(WidgetTester tester) async {
    await start(tester);
    await goTo(tester, '/condition');
    await reveal(tester, find.byKey(const Key('profile-auto-training')));
    await tapAndSettle(tester, find.byKey(const Key('profile-auto-training')));
  }

  Future<void> chooseDays(WidgetTester tester) async {
    for (final day in ['tuesday', 'thursday', 'sunday']) {
      await reveal(tester, find.byKey(Key('training-day-$day')));
      await tester.tap(find.byKey(Key('training-day-$day')));
      await tester.pumpAndSettle();
    }
  }

  Future<void> fillHoursAndYear(WidgetTester tester) async {
    await reveal(tester, find.byKey(const Key('training-hours')));
    await tester.enterText(find.byKey(const Key('training-hours')), '6');
    await tester.enterText(
      find.byKey(const Key('training-birth-year')),
      '1988',
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapStart(WidgetTester tester) async {
    await reveal(tester, find.byKey(const Key('training-start')));
    await tapAndSettle(tester, find.byKey(const Key('training-start')));
  }

  /// A plan already on, saved as the setup would.
  Future<void> planOn(
    WidgetTester tester, {
    String goal = 'fitter',
    List<String> days = const ['tuesday', 'thursday'],
    int hours = 6,
    String? longRideDay,
    int? maxHeartRate,
  }) => tester.given(
    () async => TrainingApi(await server.as(rider)).saveTrainingPlan(
      SaveTrainingPlanRequest(
        goal: goal,
        days: days,
        hoursPerWeek: hours,
        longRideDay: longRideDay,
        maxHeartRateKnown: maxHeartRate != null,
        maxHeartRate: maxHeartRate,
        birthYear: 1988,
        timeZone: 'UTC',
      ),
    ),
  );

  testWidgets(
    'TrainingSetupScreen_ShouldSelectTheSuggestedGoalWithItsReason_WhenTheRiderOpensIt',
    (tester) async {
      // A new account has no riding to go on: the server suggests riding more regularly.
      await openSetup(tester);

      expect(find.text('Set up auto training'), findsOneWidget);
      expect(find.text('Suggested'), findsOneWidget);
      expect(
        find.textContaining('We have not seen enough of your riding yet'),
        findsOneWidget,
      );
      // The suggested goal is the one on the form.
      final group = tester.widget<RadioGroup<String>>(
        find.ancestor(
          of: find.byKey(const Key('training-goal-aerobic')),
          matching: find.byType(RadioGroup<String>),
        ),
      );
      expect(group.groupValue, 'aerobic');
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldOfferAddAnEventAndSave_WhenTheEventGoalIsChosen',
    (tester) async {
      await openSetup(tester);
      await reveal(tester, find.byKey(const Key('training-goal-event')));

      // "Add an event" only shows once the event goal is the chosen one.
      expect(find.byKey(const Key('training-goal-add-event')), findsNothing);
      await tester.tap(find.byKey(const Key('training-goal-event')));
      await tester.pumpAndSettle();
      expect(find.text('Add an event'), findsOneWidget);
      await chooseDays(tester);
      await fillHoursAndYear(tester);
      await tapStart(tester);

      expect((await plan(tester)).goal, 'event');
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldOpenTheEventsPage_WhenAddAnEventIsTapped',
    (tester) async {
      await openSetup(tester);
      await reveal(tester, find.byKey(const Key('training-goal-event')));
      await tester.tap(find.byKey(const Key('training-goal-event')));
      await tester.pumpAndSettle();

      await tapAndSettle(
        tester,
        find.byKey(const Key('training-goal-add-event')),
      );

      expect(find.byKey(const Key('add-event')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldKeepStartDisabled_WhenTheYearOfBirthIsMissing',
    (tester) async {
      await openSetup(tester);
      await chooseDays(tester);

      // Start does nothing while the year of birth is missing: the form is still the one on screen.
      await tapStart(tester);

      expect((await plan(tester)).on_, isFalse);
      expect(find.text('Set up auto training'), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldRefuseADaylessSetup_WhenTheRiderStartsWithoutOne',
    (tester) async {
      await openSetup(tester);
      await fillHoursAndYear(tester);

      await tapStart(tester);

      expect(
        find.text('Choose at least one day you can ride.'),
        findsOneWidget,
      );
      expect((await plan(tester)).on_, isFalse);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldSaveTheSetupAndShowTheDestination_WhenTheRiderStarts',
    (tester) async {
      await openSetup(tester);
      await reveal(tester, find.byKey(const Key('training-goal-fitter')));
      await tester.tap(find.byKey(const Key('training-goal-fitter')));
      await chooseDays(tester);
      await fillHoursAndYear(tester);

      await tapStart(tester);

      final saved = await plan(tester);
      expect(saved.on_, isTrue);
      expect(saved.goal, 'fitter');
      expect(saved.days, unorderedEquals(['tuesday', 'thursday', 'sunday']));
      expect(saved.hoursPerWeek, 6);
      expect(saved.birthYear, 1988);
      // The plan is on, so Training is a destination now (the rail at this width).
      expect(find.byKey(const Key('rail-plan')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldSaveATypedMaximumOfTwoHundredAndTwentyFive_WhenTheRiderTypesIt',
    (tester) async {
      // The account keeps 120-230 (HeartRates.MaxMax), so the setup must accept the same range.
      await openSetup(tester);
      await chooseDays(tester);
      await fillHoursAndYear(tester);
      await tester.tap(find.byKey(const Key('training-heart-unknown')));
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const Key('training-max-heart-rate')));
      await tester.enterText(
        find.byKey(const Key('training-max-heart-rate')),
        '225',
      );
      await tester.pumpAndSettle();

      await tapStart(tester);

      final saved = await plan(tester);
      expect(saved.maxHeartRate, 225);
      expect(saved.maxHeartRateSource, 'manual');
    },
  );

  testWidgets(
    'TrainingScreen_ShouldStayOnTraining_WhenALinkOpensItBeforeThePlanHasLoaded',
    (tester) async {
      await planOn(tester);
      stillSkeletons(tester);
      final gate = server.client.delayNext('/api/v1/training/plan');
      late GoRouter router;
      tester.view.physicalSize = const Size(700, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(
        tester,
        server,
        as: rider,
        onRouter: (created) => router = created,
        wait: false,
      );

      // A deep link opened before the plan answered: the address must not be replaced by /rides.
      router.go('/training');
      await tester.pump();
      gate.complete();
      await settle(tester);

      expect(router.routerDelegate.currentConfiguration.uri.path, '/training');
      expect(find.byKey(const Key('training-goal')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldOpenPrefilled_WhenTheRiderChangesTheSetup',
    (tester) async {
      await planOn(
        tester,
        goal: 'faster',
        days: ['tuesday', 'sunday'],
        hours: 8,
        longRideDay: 'sunday',
        maxHeartRate: 181,
      );
      await start(tester);
      await goTo(tester, '/training');
      await tapAndSettle(tester, find.byKey(const Key('training-menu')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('training-change-setup')),
      );

      final hours = tester.widget<TextField>(
        find.byKey(const Key('training-hours')),
      );
      expect(hours.controller!.text, '8');
      final heart = tester.widget<TextField>(
        find.byKey(const Key('training-max-heart-rate')),
      );
      expect(heart.controller!.text, '181');
      // A day that was saved is on, and one that was not is off.
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('training-day-tuesday')))
            .selected,
        isTrue,
      );
      expect(
        tester
            .widget<FilterChip>(find.byKey(const Key('training-day-monday')))
            .selected,
        isFalse,
      );
    },
  );

  testWidgets(
    'TrainingScreen_ShouldTurnAutoTrainingOff_WhenTheRiderConfirmsIt',
    (tester) async {
      await planOn(tester);
      await start(tester);
      await goTo(tester, '/training');
      await tapAndSettle(tester, find.byKey(const Key('training-menu')));
      await tapAndSettle(tester, find.byKey(const Key('training-turn-off')));

      expect(find.text('Turn off auto training?'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('training-off-confirm')));

      expect((await plan(tester)).on_, isFalse);
      // Training stays, as the landing that leads back to the setup.
      expect(find.byKey(const Key('rail-plan')), findsOneWidget);
      expect(find.byKey(const Key('training-off-card')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldShowTheLandingAndOpenTheSetup_WhenAutoTrainingIsOff',
    (tester) async {
      await start(tester);
      await goTo(tester, '/training');

      expect(find.text('Auto training is off.'), findsOneWidget);
      expect(find.text('Plan your week automatically'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('training-set-up')));
      expect(find.byKey(const Key('training-start')), findsOneWidget);
    },
  );

  testWidgets(
    'HomeShell_ShouldShowTheTrainingDestinationAtEveryWidth_WhenAutoTrainingIsOn',
    (tester) async {
      await planOn(tester);

      for (final (width, key) in [
        (390.0, 'tab-plan'),
        (700.0, 'rail-plan'),
        (1300.0, 'rail-plan'),
      ]) {
        tester.view.physicalSize = Size(width, 2000);
        tester.view.devicePixelRatio = 1;
        await startApp(tester, server, as: rider);
        await goTo(tester, '/training');

        expect(find.byKey(Key(key)), findsOneWidget, reason: 'at $width dp');
      }
      addTearDown(tester.view.reset);
    },
  );

  testWidgets(
    'TrainingSetupScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await start(tester, width: 390);
      await goTo(tester, '/training/setup');

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.text('Set up auto training'), findsOneWidget);
      });
    },
  );
}
