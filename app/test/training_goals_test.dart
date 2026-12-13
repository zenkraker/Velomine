import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/goal_gauge.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Training › Goals: the sentence field, the chips, the goals and what the rider can do to each.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<TrainingApi> training() async => TrainingApi(await server.as(rider));

  Future<List<LongTermGoalResponse>> goals(WidgetTester tester) => tester.given(
    () async => (await (await training()).listLongTermGoals())!.goals,
  );

  Future<void> addGoal(WidgetTester tester, String kind, [double? target]) =>
      tester.given(
        () async => (await training()).addLongTermGoal(
          AddLongTermGoalRequest(kind: kind, target: Optional.present(target)),
        ),
      );

  /// A ride of [seconds] at a steady [watts], two days ago: its best 20 minutes is [watts] when it is 20 minutes or more.
  Future<void> powerRide(
    WidgetTester tester,
    int watts, {
    int seconds = 1500,
  }) => tester.given(() async {
    final now = DateTime.now().toUtc();
    await server.upload(
      rider,
      file: gpxRide(
        start: DateTime.utc(now.year, now.month, now.day - 2, 6),
        seconds: seconds,
        power: (_) => watts,
      ),
    );
  });

  Future<void> open(WidgetTester tester, {double width = 1000}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training/goals');
  }

  Future<void> write(WidgetTester tester, String sentence) async {
    await tester.enterText(find.byKey(const Key('goal-sentence')), sentence);
    await tapAndSettle(tester, find.byKey(const Key('goal-sentence-send')));
  }

  testWidgets(
    'GoalsScreen_ShouldAddTheGoalWithItsTarget_WhenTheRiderConfirmsTheChip',
    (tester) async {
      await open(tester);
      expect(find.byKey(const Key('no-goals')), findsOneWidget);
      expect(find.text('What do you want to reach?'), findsOneWidget);
      expect(
        find.text(
          '3 slots left. Write what you want to reach in your own words.',
        ),
        findsOneWidget,
      );

      await write(tester, 'I want to ride faster, 300 W');

      // The sentence is a chip to confirm; nothing is saved yet.
      expect(find.text('Ride faster · target 300 W'), findsOneWidget);
      expect(await goals(tester), isEmpty);
      expect(
        find.byKey(const Key('goal-conflict-faster_less_time')),
        findsNothing,
      );

      await tapAndSettle(tester, find.byKey(const Key('goals-add')));

      final saved = (await goals(tester)).single;
      expect((saved.kind, saved.targetValue), ('faster', 300));
      expect(find.byKey(const Key('goal-faster')), findsOneWidget);
      expect(find.byKey(const Key('goal-chip-faster')), findsNothing);
      expect(
        find.text(
          '2 slots left. Write what you want to reach in your own words.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'GoalsScreen_ShouldChangeTheTarget_WhenTheSentenceNamesAGoalTheRiderHas',
    (tester) async {
      await addGoal(tester, 'faster', 300);
      await open(tester);

      await write(tester, 'ride faster, 310 W');

      expect(
        find.text('Ride faster · change target 300 W → 310 W'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('goals-add')));

      final saved = await goals(tester);
      expect(saved.length, 1);
      expect(saved.single.targetValue, 310);
    },
  );

  testWidgets(
    'GoalsScreen_ShouldLetTheRiderChangeTheChipTarget_WhenTheChipIsTapped',
    (tester) async {
      await open(tester);
      await write(tester, 'build endurance');
      expect(find.byKey(const Key('goal-chip-endurance')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('goal-chip-endurance')));
      await tester.enterText(find.byKey(const Key('goal-target-field')), '120');
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('goal-target-save')));
      expect(find.text('Build endurance · target 120 km'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('goals-add')));

      // Targets are stored in metres.
      expect((await goals(tester)).single.targetValue, 120000);
    },
  );

  testWidgets(
    'GoalsScreen_ShouldNameTheConflict_WhenTheSentenceHasFasterAndLessTime',
    (tester) async {
      await open(tester);

      await write(tester, 'I want to ride faster but with less time');

      expect(
        find.text('Faster and with less time pull apart.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('goal-chip-faster')), findsOneWidget);

      // Keeping the time drops the goal and the note.
      await tapAndSettle(tester, find.byKey(const Key('goal-keep-less-time')));
      expect(find.byKey(const Key('goal-chip-faster')), findsNothing);
      expect(find.text('Faster and with less time pull apart.'), findsNothing);
      expect(find.byKey(const Key('goals-add')), findsNothing);
    },
  );

  testWidgets(
    'GoalsScreen_ShouldKeepTheGoal_WhenTheRiderChoosesFasterInTheConflict',
    (tester) async {
      await open(tester);
      await write(tester, 'faster but with less time');

      await tapAndSettle(tester, find.byKey(const Key('goal-keep-faster')));

      expect(find.text('Faster and with less time pull apart.'), findsNothing);
      expect(find.byKey(const Key('goal-chip-faster')), findsOneWidget);
    },
  );

  testWidgets(
    'GoalsScreen_ShouldSayWhatItCouldNotUse_WhenTheSentenceAsksForMore',
    (tester) async {
      await open(tester);

      await write(tester, 'get fitter and lose weight');

      expect(find.byKey(const Key('goal-chip-fitter')), findsOneWidget);
      expect(find.text("Couldn't use: lose weight"), findsOneWidget);
      expect(find.text('Faster and with less time pull apart.'), findsNothing);
    },
  );

  testWidgets('GoalsScreen_ShouldSayTheRiderIsFull_WhenThereAreThreeGoals', (
    tester,
  ) async {
    await addGoal(tester, 'fitter');
    await addGoal(tester, 'faster');
    await addGoal(tester, 'endurance');

    await open(tester);

    expect(
      find.text('You have 3 goals. Remove one to add another.'),
      findsOneWidget,
    );
    expect(find.text('3 of 3'), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldAskBeforeRemoving_WhenTheMenuSaysRemove', (
    tester,
  ) async {
    await addGoal(tester, 'fitter');
    await addGoal(tester, 'endurance', 120000);
    await open(tester);

    await tapAndSettle(tester, find.byKey(const Key('goal-menu-fitter')));
    await tapAndSettle(tester, find.byKey(const Key('goal-remove-fitter')));
    // Nothing is gone until it is confirmed.
    expect((await goals(tester)).length, 2);
    await tapAndSettle(tester, find.byKey(const Key('goal-remove-confirm')));

    expect((await goals(tester)).map((g) => g.kind), ['endurance']);
    expect(find.byKey(const Key('goal-fitter')), findsNothing);
    expect(find.byKey(const Key('goal-endurance')), findsOneWidget);
  });

  testWidgets(
    'GoalCard_ShouldShowStartNowTargetAndWhatIsLeft_WhenTheGoalHasATarget',
    (tester) async {
      // 25 minutes at 262 W: the best 20 minutes is 262 W, which is also where the goal starts.
      await powerRide(tester, 262);
      await addGoal(tester, 'faster', 300);
      await open(tester);

      expect(find.text('Best 20 min · started at 262 W'), findsOneWidget);
      expect(find.byKey(const Key('goal-gauge-faster')), findsOneWidget);
      expect(find.text('262 W'), findsOneWidget);
      expect(find.text('Target 300 W'), findsOneWidget);
      // 300 − 262 = 38 W to go.
      expect(find.text('38 W to go'), findsOneWidget);
      expect(find.byType(GoalGauge), findsOneWidget);
    },
  );

  testWidgets('GoalCard_ShouldOfferTheSuggestedTarget_WhenTheGoalHasNoTarget', (
    tester,
  ) async {
    await powerRide(tester, 262);
    await addGoal(tester, 'faster');
    await open(tester);

    // 262 × 1.07 = 280.3, rounded to the nearest 5 W: 280.
    expect(
      find.text('Your best 20 min is 262 W. Aim for 280 W?'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('goal-gauge-faster')), findsNothing);

    await tapAndSettle(tester, find.byKey(const Key('goal-edit-faster')));
    expect(find.text('280'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('goal-target-field')), '285');
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('goal-target-save')));

    expect((await goals(tester)).single.targetValue, 285);
    expect(find.text('Target 285 W'), findsOneWidget);
  });

  testWidgets('GoalCard_ShouldShowNoPercentage_WhenRideFasterHasNoPowerMeter', (
    tester,
  ) async {
    await addGoal(tester, 'faster', 300);
    await open(tester);

    expect(find.byKey(const Key('goal-gauge-faster')), findsNothing);
    expect(find.byType(GoalGauge), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    expect(
      find.text(
        "Measuring speed needs a power meter. Until then, Fitness shows how you're improving →",
      ),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.byKey(const Key('goal-needs-power-meter')));
    expect(find.text('Fitness'), findsWidgets);
  });

  testWidgets(
    'GoalsScreen_ShouldLinkToEventsAndNameThePreparedEvent_WhenOneShapesThePlan',
    (tester) async {
      await tester.given(() async {
        final now = DateTime.now();
        await (await training()).addEvent(
          EventRequest(
            name: 'Granfondo Bergamo',
            date: DateTime(now.year, now.month, now.day + 40),
            prepare: const Optional.present(true),
          ),
        );
      });
      await open(tester);

      expect(find.textContaining('Granfondo Bergamo ('), findsOneWidget);
      expect(find.textContaining('shapes your weekly plan'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('goals-events-open')));
      expect(find.byKey(const Key('add-event')), findsOneWidget);
    },
  );

  testWidgets('GoalsScreen_ShouldUseItalianNames_WhenTheAccountIsItalian', (
    tester,
  ) async {
    rider = await tester.given(
      () => server.add('italiano@example.com', language: 'it'),
    );
    await addGoal(tester, 'fitter');
    await addGoal(tester, 'faster');
    await addGoal(tester, 'endurance');

    await open(tester);

    expect(find.text('Essere più in forma'), findsOneWidget);
    expect(find.text('Andare più forte'), findsOneWidget);
    expect(find.text('Più resistenza'), findsOneWidget);
    expect(find.text('Cosa vuoi raggiungere?'), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldRedirectTheOldAddress_WhenOpenedByGoals', (
    tester,
  ) async {
    await startApp(tester, server, as: rider);

    await goTo(tester, '/goals');

    expect(find.byKey(const Key('goal-sentence')), findsOneWidget);
  });

  testWidgets('GoalsScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await powerRide(tester, 262);
    await addGoal(tester, 'faster', 300);
    await addGoal(tester, 'fitter');
    await open(tester, width: 390);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('goal-faster')), findsOneWidget);
    });
  });
}
