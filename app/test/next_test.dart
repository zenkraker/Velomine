import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine/core/result.dart';
import 'package:velomine/features/rides/next_data.dart';
import 'package:velomine/features/rides/next_view_model.dart';
import 'package:velomine_api/api.dart';

import 'fake_server.dart';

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

/// The Next data without a server: the view model's first load answers no plan.
class _NoPlan extends NextData {
  _NoPlan() : super(NextApi(ApiClient()));

  @override
  Future<Result<NextResponse?>> next() async => const Ok(null);
}

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(390, 900),
    Recorder? recorder,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server.session(useCookies: true),
      overrides: [recorderProvider.overrideWithValue(recorder)],
    );
  }

  test('NextViewModel_ShouldAllowRecording_WhenThePhoneHasARecorder', () {
    final container = ProviderContainer(
      overrides: [
        recorderProvider.overrideWithValue(_IdleRecorder()),
        nextDataProvider.overrideWithValue(_NoPlan()),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(nextViewModelProvider).canRecord, isTrue);
  });

  test('NextViewModel_ShouldNotAllowRecording_WhenThereIsNoRecorder', () {
    final container = ProviderContainer(
      overrides: [
        recorderProvider.overrideWithValue(null),
        nextDataProvider.overrideWithValue(_NoPlan()),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(nextViewModelProvider).canRecord, isFalse);
  });

  test('NextViewModel_ShouldNotAllowRecording_WhenThePlatformIsIos', () {
    // iOS has a native recorder object too, but it answers "unsupported", so Next offers no Start there.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final container = ProviderContainer(
      overrides: [
        recorderProvider.overrideWithValue(_IdleRecorder()),
        nextDataProvider.overrideWithValue(_NoPlan()),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(nextViewModelProvider).canRecord, isFalse);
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
    await tester.tap(find.byKey(PageSectionSwitcher.triggerKey));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('activities-tab-next')), findsOneWidget);

    await tester.tap(find.byKey(const Key('activities-tab-logbook')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(find.byKey(const Key('activities-tab-next')), findsNothing);
  });

  testWidgets('ActivitiesSidebar_ShouldListNextAndTheLogbook_WhenExpanded', (
    tester,
  ) async {
    await start(tester, size: const Size(1300, 1000));
    await goTo(tester, '/next');

    expect(find.byKey(const Key('nav-next')), findsOneWidget);
    expect(find.byKey(const Key('nav-logbook')), findsOneWidget);
    expect(find.byKey(const Key('activities-tab-next')), findsNothing);
  });

  testWidgets(
    'NextScreen_ShouldListTheTrainingAndTheClubActivity_WhenTheServerHasThem',
    (tester) async {
      server.next = {
        'day': '2026-11-24',
        'training': {
          'sessionId': '6f1c0a52-0000-4000-8000-000000000001',
          'englishName': 'Sweet spot',
          'italianName': 'Soglia',
          'minutes': 62,
        },
        'clubActivities': [
          {
            'id': '6f1c0a52-0000-4000-8000-000000000002',
            'title': 'Saturday loop',
            'startsAt': '2026-11-24T14:00:00Z',
            'meetingName': 'Market square',
            'pace': 'steady',
            'routeId': null,
            'routeName': null,
          },
        ],
        'routes': [],
      };
      await start(tester, recorder: _IdleRecorder());
      await goTo(tester, '/next');

      expect(find.byKey(const Key('next-training')), findsOneWidget);
      expect(find.text('Sweet spot'), findsOneWidget);
      expect(find.text('62 min planned for today.'), findsOneWidget);
      expect(
        find.byKey(const Key('next-club-6f1c0a52-0000-4000-8000-000000000002')),
        findsOneWidget,
      );
    },
  );

  testWidgets('NextScreen_ShouldShowNothingPlanned_WhenThereIsNoItemForToday', (
    tester,
  ) async {
    await start(tester, recorder: _IdleRecorder());
    await goTo(tester, '/next');

    expect(find.byKey(const Key('next-empty-day')), findsOneWidget);
    expect(find.byKey(const Key('next-just-ride')), findsOneWidget);
  });

  testWidgets('NextScreen_ShouldNotOfferBrowseRoutes_WhenOnAPhone', (
    tester,
  ) async {
    await start(tester, recorder: _IdleRecorder());
    await goTo(tester, '/next');

    expect(find.byKey(const Key('next-empty-day')), findsOneWidget);
    expect(find.byKey(const Key('next-browse-routes')), findsNothing);
  });

  testWidgets('NextScreen_ShouldOfferBrowseRoutes_WhenNothingIsPlanned', (
    tester,
  ) async {
    await start(tester, size: const Size(1300, 900), recorder: _IdleRecorder());
    await goTo(tester, '/next');
    await tester.tap(find.byKey(const Key('next-browse-routes')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('next-empty-day')), findsNothing);
  });

  testWidgets(
    'NextScreen_ShouldOfferDownloadRouteAndNoStart_WhenThereIsNoRecorder',
    (tester) async {
      const id = '6f1c0a52-0000-4000-8000-000000000003';
      server.next = {
        'day': '2026-11-24',
        'training': null,
        'clubActivities': [],
        'routes': [
          {
            'id': id,
            'name': 'Ridge road',
            'surface': 'gravel',
            'distanceM': 48200.0,
            'climbingM': 610.0,
          },
        ],
      };
      await start(tester);
      await goTo(tester, '/next');

      final card = find.byKey(const Key('next-route-$id'));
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
      const id = '6f1c0a52-0000-4000-8000-000000000004';
      server.next = {
        'day': '2026-11-24',
        'training': null,
        'clubActivities': [],
        'routes': [
          {
            'id': id,
            'name': 'Ridge road',
            'surface': 'gravel',
            'distanceM': 48200.0,
            'climbingM': 610.0,
          },
        ],
      };
      final recorder = _IdleRecorder();
      await start(tester, recorder: recorder);
      await goTo(tester, '/next');

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('next-route-$id')),
          matching: find.text('Start'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('record-start')));
      // The start polls the recorder for a few hundred milliseconds while the fake stays idle.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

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
