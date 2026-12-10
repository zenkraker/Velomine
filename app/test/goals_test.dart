import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/l10n.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine/core/widgets/goal_gauge.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<AnalyticsApi> analytics() async =>
      AnalyticsApi(await server.as(rider));

  /// Rides of [points] seconds each at 8 m/s, so (points - 1) × 8 m: today from midnight UTC, half an hour apart,
  /// which is this week and this month in the rider's UTC clock with weeks from Monday.
  Future<void> rides(WidgetTester tester, List<int> points) =>
      tester.given(() async {
        final now = DateTime.now().toUtc();
        final midnight = DateTime.utc(now.year, now.month, now.day);
        for (final (i, seconds) in points.indexed) {
          await server.upload(
            rider,
            file: gpxRide(
              start: midnight.add(Duration(minutes: 1 + 30 * i)),
              seconds: seconds,
            ),
            name: 'ride-$i.gpx',
          );
        }
      });

  Future<String> goal(
    WidgetTester tester,
    String period,
    String metric,
    double target,
  ) => tester.given(
    () async => (await (await analytics()).createGoal(
      CreateGoalRequest(period: period, metric: metric, target: target),
    ))!.id,
  );

  Future<List<GoalResponse>> goals(WidgetTester tester) =>
      tester.given(() async => (await (await analytics()).listGoals())!.goals);

  Future<void> event(WidgetTester tester) => tester.given(() async {
    final now = DateTime.now();
    await TrainingApi(await server.as(rider)).addEvent(
      EventRequest(
        name: 'Gran Fondo',
        date: DateTime(now.year, now.month, now.day + 10),
        kind: const Optional.present('sportive'),
        distanceM: const Optional.present(120000),
        elevationGainM: const Optional.present(null),
        notes: const Optional.present(null),
      ),
    );
  });

  /// The Goals destination.
  Future<void> openGoals(
    WidgetTester tester, {
    Size size = const Size(1000, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/goals');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  Future<void> addWeeklyKilometres(WidgetTester tester, String target) async {
    await tapAndSettle(tester, find.byKey(const Key('add-goal')));
    await tester.enterText(find.byKey(const Key('goal-target')), target);
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('goal-save')));
  }

  testWidgets(
    'GoalsScreen_ShouldOfferAGoalWithNoSummary_WhenTheRiderHasNoGoals',
    (tester) async {
      await openGoals(tester);

      expect(
        find.text(
          'No goals yet. Set a target for each week, month or year: distance, '
          'climbing, riding time or number of activities.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('add-goal')), findsOneWidget);
      // No summary when there is nothing to sum up.
      expect(find.byKey(const Key('goals-summary')), findsNothing);

      // The button in the empty state opens the same form as the header's.
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byKey(const Key('no-goals')),
          matching: find.byKey(const Key('add-goal-empty')),
        ),
      );
      expect(find.byKey(const Key('goal-target')), findsOneWidget);
    },
  );

  testWidgets('GoalsScreen_ShouldListGoalsAndNextEvent_WhenBothExist', (
    tester,
  ) async {
    // 5006 × 8 m = 40.048 km of 100 km: 40 %.
    await rides(tester, [5007]);
    final id = await goal(tester, 'week', 'distance', 100000);
    await event(tester);
    await openGoals(tester);

    expect(find.byKey(Key('goal-$id')), findsOneWidget);
    expect(find.text('Weekly distance'), findsOneWidget);
    expect(find.text('40.0 km of 100 km · 40 %'), findsOneWidget);
    expect(find.byKey(const Key('no-goals')), findsNothing);

    await reveal(tester, find.byKey(const Key('next-event')));
    expect(find.textContaining('Gran Fondo'), findsOneWidget);
    expect(find.byKey(const Key('all-events')), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldSaveTheGoalInMetres_WhenTheFormIsSaved', (
    tester,
  ) async {
    await openGoals(tester);

    await addWeeklyKilometres(tester, '100');

    final saved = (await goals(tester)).single;
    expect(
      (saved.period, saved.metric, saved.target),
      ('week', 'distance', 100000.0),
    );
    expect(find.byKey(Key('goal-${saved.id}')), findsOneWidget);
    expect(find.byKey(const Key('no-goals')), findsNothing);
  });

  testWidgets('GoalsScreen_ShouldStoreMilesAsMetres_WhenUnitsAreImperial', (
    tester,
  ) async {
    rider = await tester.given(
      () => server.add('rider@example.com', units: 'imperial'),
    );
    // 40.048 km is 24.88 mi.
    await rides(tester, [5007]);
    await openGoals(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-goal')));
    // The field is labelled in miles: 100 mi is 160934.4 m.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('goal-target')))
          .decoration!
          .suffixText,
      'mi',
    );
    await tester.enterText(find.byKey(const Key('goal-target')), '100');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('goal-save')));

    expect((await goals(tester)).single.target, closeTo(160934.4, 0.1));
    expect(find.text('24.9 mi of 100 mi · 24 %'), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldUpdateAndDeleteGoal_WhenEditingGoal', (
    tester,
  ) async {
    // One hour of riding against a one-hour monthly goal.
    await rides(tester, [3601]);
    final id = await goal(tester, 'month', 'time', 3600);
    await openGoals(tester);
    expect(find.text('Reached'), findsOneWidget);

    // Edit and Delete live in the card's own menu.
    await tapAndSettle(tester, find.byKey(Key('goal-menu-$id')));
    await tapAndSettle(tester, find.byKey(Key('goal-edit-$id')));
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('goal-target')))
          .controller!
          .text,
      '1',
    );
    // Nothing changed yet, so Save is off.
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('goal-save'))).onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('goal-target')), '2');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('goal-save')));
    expect((await goals(tester)).single.target, 7200.0);
    expect(find.text('1 h 00 min of 2 h 00 min · 50 %'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(Key('goal-menu-$id')));
    await tapAndSettle(tester, find.byKey(Key('goal-delete-$id')));
    // Deleting asks first, and the button names what it does.
    await tapAndSettle(tester, find.byKey(const Key('goal-delete-confirm')));
    expect(await goals(tester), isEmpty);
    expect(find.byKey(const Key('no-goals')), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldRejectEmptyTarget_WhenSavingGoal', (
    tester,
  ) async {
    await openGoals(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-goal')));
    // Nothing is changed yet, so Save is off: change the period, then save with no target.
    await tester.tap(find.byKey(const Key('goal-period')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('month').last);
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byKey(const Key('goal-save')));

    expect(find.text('Enter a target above 0.'), findsOneWidget);
    expect(await goals(tester), isEmpty);
  });

  testWidgets('GoalForm_ShouldEnableSaveOnlyWhileChanged_WhenAddingGoal', (
    tester,
  ) async {
    await openGoals(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-goal')));
    FilledButton save() =>
        tester.widget<FilledButton>(find.byKey(const Key('goal-save')));

    expect(save().onPressed, isNull);

    await tester.enterText(find.byKey(const Key('goal-target')), '100');
    await tester.pump();
    expect(save().onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('goal-target')), '');
    await tester.pump();
    expect(save().onPressed, isNull);

    // Choosing another period is a change too, and choosing the first one again is not.
    await tester.tap(find.byKey(const Key('goal-period')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('month').last);
    await tester.pumpAndSettle();
    expect(save().onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('goal-period')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('week').last);
    await tester.pumpAndSettle();
    expect(save().onPressed, isNull);
  });

  testWidgets(
    'GoalGauge_ShouldDrawAFullArcAndNoMore_WhenTheGoalIsReachedAndOver',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: nightTheme(),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: GoalGauge(progress: 1.7)),
        ),
      );
      await tester.pump();

      // Past the target the arc stops at the end instead of wrapping round: the gauge is clamped at
      // its own maximum, and the sentence beside it says by how much the goal is passed.
      final gauge = tester.widget<GaugeChart>(
        find.byKey(const Key('goal-gauge')),
      );
      final ring = gauge.data.rings.single as GaugeProgressRing;
      expect(ring.value, 1.0);
      expect(find.text('170 %'), findsOneWidget);
    },
  );

  testWidgets(
    'GoalCard_ShouldSayWhatIsLeft_WhenRunningAndByHowMuch_WhenReached',
    (tester) async {
      // Five rides of 1499 × 8 m = 59.96 km: 40.04 km short of 100 km, and two activities past three.
      await rides(tester, [1500, 1500, 1500, 1500, 1500]);
      final distance = await goal(tester, 'week', 'distance', 100000);
      final count = await goal(tester, 'week', 'rides', 3);
      await openGoals(tester);

      expect(
        find.descendant(
          of: find.byKey(Key('goal-$distance')),
          matching: find.text('40.0 km to go'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(Key('goal-$count')),
          matching: find.text('Reached by 2 activities'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(Key('goal-reached-$count')), findsOneWidget);
      expect(find.byKey(Key('goal-reached-$distance')), findsNothing);
    },
  );

  testWidgets('GoalsScreen_ShouldOrderRunningGoalsFirst_WhenSomeAreReached', (
    tester,
  ) async {
    await rides(tester, [1500]);
    final reached = await goal(tester, 'week', 'rides', 1);
    final running = await goal(tester, 'week', 'distance', 100000);
    await goal(tester, 'month', 'elevation', 5000);
    // A phone stacks the cards, so their order is their position down the page.
    await openGoals(tester, size: const Size(390, 2400));

    expect(
      tester.getTopLeft(find.byKey(Key('goal-$running'))).dy,
      lessThan(tester.getTopLeft(find.byKey(Key('goal-$reached'))).dy),
    );
    // And the sentence under the title counts them.
    expect(find.text('2 goals running. One reached.'), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final id = await goal(tester, 'week', 'distance', 100000);
    await event(tester);
    await openGoals(tester, size: const Size(390, 2400));

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('goal-$id')), findsOneWidget);
    });
  });
}
