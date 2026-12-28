import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Answers [state] and [events]; everything else is unused by the shell and Home.
class _IdleRecorder extends Fake implements Recorder {
  final _events = StreamController<RecorderSnapshot>.broadcast(sync: true);

  @override
  Future<RecorderSnapshot> state() async => const RecorderSnapshot(
    state: 'idle',
    elapsedS: 0,
    movingS: 0,
    distanceM: 0,
  );

  @override
  Stream<RecorderSnapshot> get events => _events.stream;
}

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  const weekdays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  DateTime today() {
    final now = DateTime.now().toUtc();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(390, 2400),
    Recorder? recorder,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider, recorder: recorder);
  }

  /// A ride three days ago at 200 W and one that began two hours ago at 280 W, each of 10 minutes: the later one beats
  /// the earlier at every duration they share, which are 5, 15, 30, 60, 120, 300 and 600 s: 7 bests.
  Future<void> powerRide(WidgetTester tester) => tester.given(() async {
    final now = DateTime.now().toUtc();
    await server.upload(
      rider,
      file: gpxRide(
        start: now.subtract(const Duration(days: 3)),
        seconds: 601,
        power: (_) => 200,
      ),
    );
    await server.upload(
      rider,
      file: gpxRide(
        start: now.subtract(const Duration(hours: 2)),
        seconds: 601,
        power: (_) => 280,
      ),
    );
  });

  double top(WidgetTester tester, String key) =>
      tester.getTopLeft(find.byKey(Key(key))).dy;

  testWidgets('HomeScreen_ShouldOpenFirst_WhenTheRiderSignsIn', (tester) async {
    await start(tester);

    expect(find.byKey(const Key('home-today-empty')), findsOneWidget);
    expect(find.text('Nothing planned for today.'), findsOneWidget);
  });

  testWidgets(
    'HomeScreen_ShouldWelcomeTheRiderAndAskForAGoal_WhenTheAccountIsNew',
    (tester) async {
      await start(tester);

      // Today, then the welcome card, then the goal nudge; nothing that needs rides.
      expect(find.text('Bring in your rides'), findsOneWidget);
      expect(find.byKey(const Key('home-upload-files')), findsOneWidget);
      expect(find.byKey(const Key('home-import-strava')), findsOneWidget);
      expect(find.byKey(const Key('home-record-first')), findsNothing);
      expect(find.byKey(const Key('home-add-goal')), findsOneWidget);
      expect(
        top(tester, 'home-today-empty'),
        lessThan(top(tester, 'home-welcome')),
      );
      expect(
        top(tester, 'home-welcome'),
        lessThan(top(tester, 'home-add-goal')),
      );
      for (final key in [
        'home-latest',
        'home-week',
        'home-goal',
        'home-all-activities',
      ]) {
        expect(find.byKey(Key(key)), findsNothing, reason: key);
      }
      // The web and iOS action is Upload, in the header.
      expect(find.byKey(const Key('upload')), findsOneWidget);
    },
  );

  testWidgets(
    'HomeScreen_ShouldPutRecordInTheWelcomeCard_WhenAnAndroidPhoneHasNoRides',
    (tester) async {
      await start(tester, recorder: _IdleRecorder());

      // First visit on the phone: the one action is in the welcome card, as the design draws it.
      expect(find.byKey(const Key('home-record-first')), findsOneWidget);
      expect(find.byKey(const Key('home-record')), findsNothing);
    },
  );

  testWidgets(
    'HomeScreen_ShouldOfferRecordInTheHeader_WhenAnAndroidPhoneHasRides',
    (tester) async {
      await tester.given(() => server.upload(rider));
      await start(tester, recorder: _IdleRecorder());

      expect(find.byKey(const Key('home-record')), findsOneWidget);
      expect(find.byKey(const Key('upload')), findsNothing);
    },
  );

  testWidgets('HomeScreen_ShouldShowTheRide_WhenTheUploadedFileHasBeenRead', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      pickFile: () async => gpxFile(bytes: gpxRide(seconds: 5401)),
    );
    expect(find.byKey(const Key('home-latest')), findsNothing);

    await tester.tap(find.byKey(const Key('home-upload-files')));

    await waitFor(tester, find.byKey(const Key('home-latest')));
  });

  testWidgets('HomeScreen_ShouldOfferUpload_WhenThePlatformIsIos', (
    tester,
  ) async {
    await tester.given(() => server.upload(rider));
    // iOS has a native recorder object too, but it answers "unsupported": Home offers Upload there.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await start(tester, recorder: _IdleRecorder());
    debugDefaultTargetPlatformOverride = null;

    expect(find.byKey(const Key('home-record')), findsNothing);
    expect(find.byKey(const Key('upload')), findsOneWidget);
  });

  testWidgets(
    'HomeScreen_ShouldShowEachCardInOrder_WhenTheRiderHasGoalsEventsAndRides',
    (tester) async {
      await powerRide(tester);
      final event = await tester.given(() async {
        final api = await server.as(rider);
        await TrainingApi(api)
            .addLongTermGoal(AddLongTermGoalRequest(kind: 'faster'));
        return (await TrainingApi(api).addEvent(
          EventRequest(
            name: 'Gran Fondo',
            date: today().add(const Duration(days: 10)),
          ),
        ))!;
      });
      await start(tester);

      expect(find.byKey(const Key('home-today-empty')), findsOneWidget);
      expect(find.byKey(const Key('home-welcome')), findsNothing);
      expect(find.byKey(const Key('home-goal')), findsOneWidget);
      expect(find.byKey(const Key('home-week')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('home-latest')),
          matching: find.text('7 bests'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('home-readiness')),
          matching: find.text('Check in to see your readiness.'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('home-next-event')),
          matching: find.text(event.name),
        ),
        findsOneWidget,
      );
      // On a phone: Today, Latest activity, goal and week, Readiness, Next event, the foot links.
      final order = [
        'home-today-empty',
        'home-latest',
        'home-goal',
        'home-readiness',
        'home-next-event',
        'home-all-activities',
      ];
      for (final (i, key) in order.indexed.skip(1)) {
        expect(
          top(tester, order[i - 1]),
          lessThan(top(tester, key)),
          reason: key,
        );
      }
      expect(top(tester, 'home-goal'), top(tester, 'home-week'));
    },
  );

  testWidgets('HomeScreen_ShouldShowTodayAndTheCardsInTwoColumns_WhenWide', (
    tester,
  ) async {
    await powerRide(tester);
    await tester.given(
      () async =>
          TrainingApi(await server.as(rider))
              .addLongTermGoal(AddLongTermGoalRequest(kind: 'fitter')),
    );
    await start(tester, size: const Size(1300, 1400));

    final width = tester
        .getSize(find.byKey(const Key('home-today-empty')))
        .width;
    expect(
      tester.getSize(find.byKey(const Key('home-goal'))).width,
      lessThan(width / 1.5),
    );
    expect(top(tester, 'home-goal'), top(tester, 'home-week'));
  });

  testWidgets('HomeScreen_ShouldShowTheReadinessScore_WhenTheRiderChecksIn', (
    tester,
  ) async {
    await powerRide(tester);
    await tester.given(() async {
      final wellbeing = WellbeingApi(await server.as(rider));
      await wellbeing.giveWellbeingConsent(
        WellbeingConsentRequest(accepted: true),
      );
      await wellbeing.saveCheckIn(
        SaveCheckInRequest(
          fatigue: 4,
          soreness: 2,
          mood: 4,
          stress: 2,
          motivation: 5,
        ),
      );
    });
    await start(tester);

    final readiness = await tester.given(
      () async => (await AnalyticsApi(await server.as(rider)).getReadiness())!,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('home-readiness')),
        matching: find.text('${readiness.score}'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'HomeScreen_ShouldListTheSessionTheClubRideAndTheEvent_WhenTodayHasAllThree',
    (tester) async {
      final now = DateTime.now().toUtc();
      final (clubRide, event) = await tester.given(() async {
        await server.startTraining(rider, days: [weekdays[now.weekday - 1]]);
        final olga = await server.add('owner@example.com', name: 'Olga');
        await server.club(olga, members: [rider]);
        final endOfDay = DateTime.utc(now.year, now.month, now.day, 23, 59);
        final ride = (await ClubApi(await server.as(olga)).planClubRide(
          PlanClubRideRequest(
            title: 'Saturday loop',
            startsAt: now.add(const Duration(minutes: 10)).isBefore(endOfDay)
                ? now.add(const Duration(minutes: 10))
                : endOfDay,
            utcOffsetMinutes: 0,
            meetingName: 'Market square',
            latitude: 46,
            longitude: 11,
            pace: 'steady',
          ),
        ))!;
        await ClubApi(await server.as(rider)).joinClubRide(ride.ride.id);
        final event = (await TrainingApi(await server.as(rider))
            .addEvent(EventRequest(name: 'Club hill climb', date: today())))!;
        return (ride.ride.id, event.id);
      });
      await start(tester);

      expect(find.byKey(const Key('home-today-training')), findsOneWidget);
      expect(find.byKey(Key('home-today-club-$clubRide')), findsOneWidget);
      expect(find.byKey(Key('home-today-event-$event')), findsOneWidget);
      expect(find.byKey(const Key('home-today-empty')), findsNothing);
    },
  );

  testWidgets('HomeScreen_ShouldOpenTheSession_WhenTheTrainingCardIsTapped', (
    tester,
  ) async {
    await tester.given(
      () => server.startTraining(
        rider,
        days: [weekdays[DateTime.now().toUtc().weekday - 1]],
      ),
    );
    await start(tester);

    await tapAndSettle(tester, find.byKey(const Key('home-today-training')));

    expect(find.byKey(const Key('session-menu')), findsOneWidget);
  });

  testWidgets(
    'HomeScreen_ShouldBrowseRoutes_WhenNothingIsPlannedAndTheCardIsTapped',
    (tester) async {
      await start(tester, size: const Size(1300, 900));

      await tapAndSettle(tester, find.byKey(const Key('home-today-empty')));

      expect(find.byKey(const Key('add-route')), findsOneWidget);
    },
  );

  testWidgets('HomeSwitcher_ShouldOpenActivities_WhenItsEntryIsTapped', (
    tester,
  ) async {
    await start(tester);
    await tapAndSettle(tester, find.byKey(PageSectionSwitcher.triggerKey));
    expect(find.byKey(const Key('home-tab-home')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('home-tab-activities')));

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(find.byKey(const Key('home-today-empty')), findsNothing);
  });

  for (final (name, old, key) in [
    ('Rides', '/rides', 'upload'),
    ('Next', '/next', 'home-today-empty'),
    ('Progress', '/progress', 'home-today-empty'),
  ]) {
    testWidgets(
      'Router_ShouldLandOnItsNewPage_WhenTheOld${name}AddressIsUsed',
      (tester) async {
        await start(tester);

        await goTo(tester, old);

        expect(find.byKey(Key(key)), findsOneWidget);
      },
    );
  }

  testWidgets('Router_ShouldOpenRoutes_WhenAnOldClubRoutesAddressIsUsed', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/club/routes');

    expect(find.byKey(const Key('add-route')), findsOneWidget);
  });

  testWidgets('HomeScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300', (
    tester,
  ) async {
    await powerRide(tester);
    await tester.given(
      () async =>
          TrainingApi(await server.as(rider))
              .addLongTermGoal(AddLongTermGoalRequest(kind: 'fitter')),
    );
    await start(tester, size: const Size(390, 2400));

    await atWidths(tester, [390, 600, 820, 1300], null, 2400);
  });
}
