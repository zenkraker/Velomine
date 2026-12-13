import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The week on Training and a session's own page, with the sessions the server planned and the rides it ticked them
/// with.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  const ftp = 250;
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

  DateTime today() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  String day(DateTime date) => date.toIso8601String().substring(0, 10);

  /// The week of the first session from today, after the server has read a ride of it on its day, unless [ride] is
  /// false.
  Future<TrainingWeek> plannedWeek(
    WidgetTester tester, {
    List<String> days = weekdays,
    bool ride = true,
  }) => tester.given(() async {
    final weeks = await server.startTraining(rider, ftp: ftp, days: days);
    final sessions = [
      for (final s in weeks.weeks.expand((w) => w.sessions))
        if (!s.localDate.isBefore(today())) s,
    ];
    final api = await server.as(rider);
    final chosen = sessions.first;
    if (ride) {
      final uploaded = await server.upload(
        rider,
        file: sessionRide(chosen, chosen.localDate, ftp),
      );
      final rides = RidesApi(api);
      await rides.setRideDetails(
        uploaded.id,
        SetRideDetailsRequest(
          title: const Optional.present('Bergamo foothills'),
          version: Optional.present(
            (await rides.getRide(uploaded.id))!.version,
          ),
        ),
      );
    }
    final now = (await TrainingApi(api).getTrainingWeek())!;
    return now.weeks.firstWhere(
      (w) => w.sessions.any((s) => s.id == chosen.id),
    );
  });

  Future<void> openTraining(WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training');
  }

  testWidgets('TrainingScreen_ShouldNameTheRide_WhenARideTicksTheSession', (
    tester,
  ) async {
    final week = await plannedWeek(tester);
    final done = week.sessions.firstWhere((s) => s.state == 'done');

    await openTraining(tester);

    expect(find.byKey(const Key('training-this-week')), findsOneWidget);
    final card = find.byKey(Key('training-day-${day(done.localDate)}'));
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Done · ${done.result.value!.score}'),
      ),
      findsOneWidget,
    );
    // The ridden session shows its ride, its title and the distance the ride has, in place of what it asked.
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('Bergamo foothills · '),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining(' km')),
      findsOneWidget,
    );
  });

  testWidgets(
    'SessionScreen_ShouldShowTheScoreAndPlannedBesideDone_WhenTheSessionIsDone',
    (tester) async {
      final week = await plannedWeek(tester);
      final done = week.sessions.firstWhere((s) => s.state == 'done');
      final result = done.result.value!;

      await openTraining(tester);
      await tapAndSettle(
        tester,
        find.byKey(Key('training-day-${day(done.localDate)}')),
      );

      expect(find.byKey(const Key('session-how-it-went')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('session-score')),
          matching: find.text('${result.score}'),
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          '${result.plannedEffort.round()} planned · '
          '${result.doneEffort!.round()} ridden',
        ),
        findsOneWidget,
      );
      expect(find.text('Open the activity →'), findsOneWidget);
    },
  );

  testWidgets('SessionScreen_ShouldShowNoScore_WhenTheSessionIsStillPlanned', (
    tester,
  ) async {
    final week = await plannedWeek(tester, ride: false);
    final planned = week.sessions.firstWhere(
      (s) => !s.localDate.isBefore(today()),
    );

    await openTraining(tester);
    await tapAndSettle(
      tester,
      find.byKey(Key('training-day-${day(planned.localDate)}')),
    );

    expect(find.byKey(const Key('session-how-it-went')), findsNothing);
    expect(find.byKey(const Key('session-shape')), findsOneWidget);
    expect(find.byKey(const Key('session-effort')), findsOneWidget);
  });
}
