import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The card on a ride's page that asks whether the ride was the session planned for the day before or after, as the
/// server decides it when it first reads the ride (SessionMatch).
void main() {
  late RealServer server;
  late TestAccount rider;
  late TrainingWeekSession session;
  useRealServer((found) => server = found);

  const ftp = 250;
  const weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // A plan on every day, and the first session it plans from today.
  setUp(() async {
    rider = await server.add('rider@example.com');
    final weeks = await server.startTraining(rider, ftp: ftp);
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    session = weeks.weeks
        .expand((w) => w.sessions)
        .firstWhere((s) => !s.localDate.isBefore(today));
  });

  Future<RideResponse> rideLikeTheSession(WidgetTester tester, DateTime day) =>
      tester.given(
        () => server.upload(rider, file: sessionRide(session, day, ftp)),
      );

  Future<void> openRide(WidgetTester tester, RideResponse ride) async {
    tester.view.physicalSize = const Size(1000, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/home/activities');
    await tapAndSettle(tester, find.byKey(Key('ride-${ride.id}')));
  }

  Future<TrainingWeekSession> sessionNow(WidgetTester tester) => tester.given(
    () async => (await TrainingApi(await server.as(rider)).getTrainingWeek())!
        .weeks
        .expand((w) => w.sessions)
        .firstWhere((s) => s.id == session.id),
  );

  String name() =>
      session.englishName[0].toLowerCase() + session.englishName.substring(1);
  String weekday() => weekdays[session.localDate.weekday - 1];
  DateTime dayBefore() => session.localDate.subtract(const Duration(days: 1));

  testWidgets(
    'RideDetail_ShouldAskWhetherItWasTheSession_WhenOneIsPlannedForTheDayAfter',
    (tester) async {
      final ride = await rideLikeTheSession(tester, dayBefore());

      await openRide(tester, ride);

      expect(find.byKey(const Key('training-question')), findsOneWidget);
      expect(
        find.text('Was this your ${weekday()} ${name()}?'),
        findsOneWidget,
      );
      expect(
        find.text('This activity looks like the session planned for tomorrow.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('RideDetail_ShouldTickTheSession_WhenTheRiderSaysYes', (
    tester,
  ) async {
    final ride = await rideLikeTheSession(tester, dayBefore());
    await openRide(tester, ride);

    await tapAndSettle(tester, find.byKey(const Key('training-question-yes')));

    // Read from the ride: the session moves to the ride's day, which on a Monday is in last week.
    final ticked = await tester.given(
      () async =>
          (await RidesApi(await server.as(rider)).getRide(ride.id))!
              .training
              .value!,
    );
    expect(ticked.sessionId, session.id);
    expect(ticked.state, 'done');
    expect(ticked.localDate, dayBefore());
  });

  testWidgets('RideDetail_ShouldLeaveTheSessionOpen_WhenTheRiderSaysNo', (
    tester,
  ) async {
    final ride = await rideLikeTheSession(tester, dayBefore());
    await openRide(tester, ride);

    await tapAndSettle(tester, find.byKey(const Key('training-question-no')));

    final after = await sessionNow(tester);
    expect(after.state, session.state);
    expect(after.rideId, isNull);
    expect(find.byKey(const Key('training-question')), findsNothing);
  });

  testWidgets(
    'RideDetail_ShouldNameTheSessionItWasAndOfferTheWayBack_WhenTheSessionIsDone',
    (tester) async {
      // A ride on the session's own day ticks it straight away.
      final ride = await rideLikeTheSession(tester, session.localDate);
      await openRide(tester, ride);

      expect(
        find.text('This was your ${weekday()} ${name()}.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('training-question-yes')), findsNothing);

      await tapAndSettle(
        tester,
        find.byKey(const Key('training-not-this-session')),
      );

      expect((await sessionNow(tester)).rideId, isNull);
    },
  );

  testWidgets('RideDetail_ShouldShowNoCard_WhenTheRideIsNoSession', (
    tester,
  ) async {
    // Ten minutes without power is nothing like any session of the plan.
    final ride = await tester.given(
      () => server.upload(
        rider,
        file: gpxRide(
          start: DateTime.utc(
            dayBefore().year,
            dayBefore().month,
            dayBefore().day,
            6,
          ),
        ),
      ),
    );

    await openRide(tester, ride);

    expect(find.byKey(const Key('training-question')), findsNothing);
  });

  testWidgets(
    'NotificationsScreen_ShouldAskInTheInbox_WhenARideMightBeASession',
    (tester) async {
      await rideLikeTheSession(tester, dayBefore());

      await startApp(tester, server, as: rider);
      await goTo(tester, '/notifications');

      expect(
        find.text('Was this your ${weekday()} ${name()}?'),
        findsOneWidget,
      );
    },
  );
}
