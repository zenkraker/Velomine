import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Answers [state] and [events]; everything else is unused by the shell and the Next page.
class _IdleRecorder extends Fake implements Recorder {
  final _events = StreamController<RecorderSnapshot>.broadcast(sync: true);

  /// What the last start was given: the ride type and the route it follows.
  int starts = 0;
  String? rideType;
  String? followedRouteId;

  @override
  bool get sensorsSupported => false;

  @override
  Future<bool> requestPermissions() async => true;

  @override
  Future<void> start({
    bool autoPause = true,
    String rideType = 'road',
    bool ebike = false,
    String? accountId,
    String? followedRouteId,
  }) async {
    starts++;
    this.rideType = rideType;
    this.followedRouteId = followedRouteId;
  }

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

  /// Olga's "Ridge road", a gravel route in a club with [rider], which [rider] picks for Next.
  Future<String> pickedRoute(WidgetTester tester) => tester.given(() async {
    final olga = await server.add('owner@example.com', name: 'Olga');
    await server.club(olga, members: [rider]);
    final route = (await RoutesApi(await server.as(olga)).createRoute(
      CreateRouteRequest(
        name: 'Ridge road',
        surface: 'gravel',
        audience: const Optional.present('club'),
        latitude: Optional.present([
          for (var i = 0; i < 20; i++) 46 + i * 0.001,
        ]),
        longitude: Optional.present([for (var i = 0; i < 20; i++) 11.0]),
        elevation: const Optional.present(null),
      ),
    ))!;
    await RoutesApi(await server.as(rider)).pickRoute(route.id);
    return route.id;
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(390, 900),
    Recorder? recorder,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider, recorder: recorder);
  }

  testWidgets('NextScreen_ShouldNotOfferStart_WhenThePlatformIsIos', (
    tester,
  ) async {
    // iOS has a native recorder object too, but it answers "unsupported", so Next offers no Start there.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await start(tester, recorder: _IdleRecorder());
    await goTo(tester, '/next');
    debugDefaultTargetPlatformOverride = null;

    expect(find.byKey(const Key('just-ride')), findsNothing);
  });

  testWidgets('NextScreen_ShouldOfferJustRide_WhenThePhoneHasARecorder', (
    tester,
  ) async {
    await start(tester, recorder: _IdleRecorder());
    await goTo(tester, '/next');

    expect(find.byKey(const Key('just-ride')), findsOneWidget);
    expect(find.byKey(const Key('next-just-ride')), findsOneWidget);
  });

  testWidgets('NextScreen_ShouldNotOfferStart_WhenThereIsNoRecorder', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/next');

    expect(find.byKey(const Key('just-ride')), findsNothing);
    expect(find.byKey(const Key('next-just-ride')), findsOneWidget);
  });

  testWidgets('ActivitiesSwitcher_ShouldOpenTheLogbook_WhenItsEntryIsTapped', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/next');
    await tapAndSettle(tester, find.byKey(PageSectionSwitcher.triggerKey));
    expect(find.byKey(const Key('activities-tab-next')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('activities-tab-logbook')));

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(find.byKey(const Key('activities-tab-next')), findsNothing);
  });

  testWidgets(
    'NextScreen_ShouldListTheTrainingAndTheClubActivity_WhenTheServerHasThem',
    (tester) async {
      // A plan with today as its only riding day, and a club ride later today that the rider joined.
      final now = DateTime.now().toUtc();
      const weekdays = [
        'monday',
        'tuesday',
        'wednesday',
        'thursday',
        'friday',
        'saturday',
        'sunday',
      ];
      final clubRide = await tester.given(() async {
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
        return ride.ride.id;
      });
      await start(tester, recorder: _IdleRecorder());
      await goTo(tester, '/next');

      expect(find.byKey(const Key('next-training')), findsOneWidget);
      expect(find.textContaining('planned for today.'), findsOneWidget);
      expect(find.byKey(Key('next-club-$clubRide')), findsOneWidget);
    },
  );

  testWidgets('NextScreen_ShouldShowNothingPlanned_WhenThereIsNoItemForToday', (
    tester,
  ) async {
    await start(tester, recorder: _IdleRecorder());
    await goTo(tester, '/next');

    expect(find.byKey(const Key('next-empty-day')), findsOneWidget);
    expect(find.byKey(const Key('next-just-ride')), findsOneWidget);
    // Browsing routes is a wide window's offer.
    expect(find.byKey(const Key('next-browse-routes')), findsNothing);
  });

  testWidgets('NextScreen_ShouldOfferBrowseRoutes_WhenNothingIsPlanned', (
    tester,
  ) async {
    await start(tester, size: const Size(1300, 900), recorder: _IdleRecorder());
    await goTo(tester, '/next');
    await tapAndSettle(tester, find.byKey(const Key('next-browse-routes')));

    expect(find.byKey(const Key('next-empty-day')), findsNothing);
  });

  testWidgets(
    'NextScreen_ShouldOfferDownloadRouteAndNoStart_WhenThereIsNoRecorder',
    (tester) async {
      final id = await pickedRoute(tester);
      await start(tester);
      await goTo(tester, '/next');

      final card = find.byKey(Key('next-route-$id'));
      expect(
        find.descendant(of: card, matching: find.text('Download route')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Start')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'NextScreen_ShouldRecordTheRouteAsFollowed_WhenItIsStartedFromNext',
    (tester) async {
      final id = await pickedRoute(tester);
      final recorder = _IdleRecorder();
      await start(tester, recorder: recorder);
      await goTo(tester, '/next');

      await tester.tap(
        find.descendant(
          of: find.byKey(Key('next-route-$id')),
          matching: find.text('Start'),
        ),
      );
      await settle(tester);
      await tester.tap(find.byKey(const Key('record-start')));
      // The start polls the recorder for a few hundred milliseconds while the fake stays idle.
      await tester.pump(const Duration(seconds: 2));
      await settle(tester);

      expect(recorder.starts, 1);
      expect(recorder.followedRouteId, id);
      expect(recorder.rideType, 'gravel');
    },
  );

  testWidgets('Router_ShouldOpenRoutes_WhenAnOldClubRoutesAddressIsUsed', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/club/routes');

    expect(find.byKey(const Key('add-route')), findsOneWidget);
  });
}
