import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/app_map.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';
import 'recording_test.dart' show FakeRecorder, MemoryRecorderSettings;

/// A recorder whose finished file is a track the server reads.
class _GpxRecorder extends FakeRecorder {
  @override
  Future<Uint8List?> readFit(String id) async => gpxRide();
}

/// The recorder's Route row and its Save activity sheet against the real server; only the phone's recorder is faked.
void main() {
  late RealServer server;
  late TestAccount rider, olga;
  late FakeRecorder recorder;
  useRealServer((found) => server = found);

  setUp(() async {
    rider = await server.add('rider@example.com', name: 'Rider Luca');
    olga = await server.add('owner@example.com', name: 'Olga');
    await server.club(olga, members: [rider]);
    recorder = _GpxRecorder();
  });

  DateTime today() {
    final now = DateTime.now().toUtc();
    return DateTime(now.year, now.month, now.day);
  }

  /// [who]'s route, 20 points north, visible to the club; its id.
  Future<String> route(WidgetTester tester, TestAccount who, String name) =>
      tester.given(
        () async => (await RoutesApi(await server.as(who)).createRoute(
          CreateRouteRequest(
            name: name,
            surface: 'road',
            audience: const Optional.present('club'),
            latitude: Optional.present([
              for (var i = 0; i < 20; i++) 46 + i * 0.001,
            ]),
            longitude: Optional.present([for (var i = 0; i < 20; i++) 11.0]),
            elevation: Optional.present([
              for (var i = 0; i < 20; i++) 300.0 + i * 5,
            ]),
          ),
        ))!.id,
      );

  Future<void> openRecorder(WidgetTester tester, {bool uploads = false}) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      recorder: recorder,
      overrides: [
        recorderSettingsStoreProvider.overrideWithValue(
          MemoryRecorderSettings(),
        ),
        if (!uploads) uploadQueueProvider.overrideWithValue(null),
      ],
    );
    await goTo(tester, '/record');
  }

  /// A day with a club activity on Lake loop, an event on Event loop, a pick of Colline loop and an Other loop the
  /// rider has no reason to ride; the ids in that order.
  Future<(String, String, String, String)> aBusyDay(WidgetTester tester) async {
    final lake = await route(tester, olga, 'Lake loop');
    final eventLoop = await route(tester, rider, 'Event loop');
    final colline = await route(tester, olga, 'Colline loop');
    final other = await route(tester, olga, 'Other loop');
    await tester.given(() async {
      final now = DateTime.now().toUtc();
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
          routeId: Optional.present(lake),
        ),
      ))!;
      await ClubApi(await server.as(rider)).joinClubRide(ride.ride.id);
      await TrainingApi(await server.as(rider)).addEvent(
        EventRequest(
          name: 'Club hill climb',
          date: today(),
          routeId: Optional.present(eventLoop),
        ),
      );
      await RoutesApi(await server.as(rider)).pickRoute(colline);
    });
    return (lake, eventLoop, colline, other);
  }

  testWidgets(
    'RecordingScreen_ShouldOfferTodaysClubRouteTodaysEventRouteAndThePicks_WhenTheRouteRowIsOpened',
    (tester) async {
      final (lake, eventLoop, colline, other) = await aBusyDay(tester);
      await openRecorder(tester);

      await tapAndSettle(tester, find.byKey(const Key('record-route')));

      // None, then why each route is on offer; a route that is none of the three is not.
      expect(find.byKey(const Key('record-route-none')), findsOneWidget);
      expect(find.text('Free ride'), findsOneWidget);
      expect(find.byKey(Key('record-route-$lake')), findsOneWidget);
      expect(find.text("Today's club activity"), findsOneWidget);
      expect(find.byKey(Key('record-route-$eventLoop')), findsOneWidget);
      expect(find.textContaining("Today's event"), findsOneWidget);
      expect(find.byKey(Key('record-route-$colline')), findsOneWidget);
      expect(find.textContaining('Picked ·'), findsOneWidget);
      expect(find.byKey(Key('record-route-$other')), findsNothing);
    },
  );

  testWidgets(
    'RecordingScreen_ShouldDrawTheChosenRouteAndStartWithIt_WhenOneIsChosen',
    (tester) async {
      final (_, _, colline, _) = await aBusyDay(tester);
      await openRecorder(tester);
      expect(find.byType(AppMap), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('record-route')));
      await tapAndSettle(tester, find.byKey(Key('record-route-$colline')));

      // The line is on the map above Start, with the route's name and length under it.
      expect(find.byType(AppMap), findsOneWidget);
      expect(
        tester
            .widget<AppText>(find.byKey(const Key('record-route-badge')))
            .data,
        startsWith('Colline loop · '),
      );

      await tapAndSettle(tester, find.byKey(const Key('record-start')));

      expect(recorder.lastFollowedRouteId, colline);
    },
  );

  testWidgets('RecordingScreen_ShouldStartFree_WhenNoRouteIsChosen', (
    tester,
  ) async {
    await aBusyDay(tester);
    await openRecorder(tester);

    await tapAndSettle(tester, find.byKey(const Key('record-start')));

    expect(recorder.lastFollowedRouteId, isNull);
  });

  testWidgets(
    'RecordingScreen_ShouldSetWhatTheRiderSaid_WhenTheRecordedRideIsRead',
    (tester) async {
      await openRecorder(tester, uploads: true);
      await tapAndSettle(tester, find.byKey(const Key('record-start')));
      await tapAndSettle(tester, find.byKey(const Key('record-stop')));

      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byKey(const Key('activity-surface')),
          matching: find.text('Gravel'),
        ),
      );
      await tapAndSettle(tester, find.byKey(const Key('activity-ebike')));
      await tapAndSettle(tester, find.byKey(const Key('activity-commute')));
      await tapAndSettle(tester, find.byKey(const Key('save-activity')));

      // The ride goes to the server with the sheet's answers, once it has been read: up to a minute while
      // other test stacks load the machine.
      RideResponse? ride;
      await tester.runAsync(() async {
        final api = RidesApi(await server.as(rider));
        for (var i = 0; i < 300 && ride?.discipline != 'gravel'; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 200));
          ride = (await api.listRides())!.rides.firstOrNull;
        }
      });
      expect(ride?.discipline, 'gravel');
      expect(ride?.assist, 'ebike');
      expect(ride?.commute, isTrue);
      expect(ride?.environment, 'outdoor');
    },
  );
}
