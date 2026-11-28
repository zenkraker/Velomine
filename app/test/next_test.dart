import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine/features/rides/next_view_model.dart';

import 'fake_server.dart';

/// Answers [state] and [events]; everything else is unused by the shell and the Next page.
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
      overrides: [recorderProvider.overrideWithValue(_IdleRecorder())],
    );
    addTearDown(container.dispose);

    expect(container.read(nextViewModelProvider).canRecord, isTrue);
  });

  test('NextViewModel_ShouldNotAllowRecording_WhenThereIsNoRecorder', () {
    final container = ProviderContainer(
      overrides: [recorderProvider.overrideWithValue(null)],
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
    expect(find.byKey(const Key('next-phone-only')), findsNothing);
  });

  testWidgets('NextScreen_ShouldNotOfferStart_WhenThereIsNoRecorder', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/next');

    expect(find.byKey(const Key('just-ride')), findsNothing);
    expect(find.byKey(const Key('next-phone-only')), findsOneWidget);
  });

  testWidgets('ActivitiesTabs_ShouldOpenTheLogbook_WhenItsChipIsTapped', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/next');
    expect(find.byKey(const Key('activities-tab-next')), findsOneWidget);

    await tester.tap(find.byKey(const Key('activities-tab-logbook')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(find.byKey(const Key('activities-tab-next')), findsOneWidget);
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

  testWidgets('Router_ShouldOpenRoutes_WhenAnOldClubRoutesAddressIsUsed', (
    tester,
  ) async {
    await start(tester);
    await goTo(tester, '/club/routes');

    expect(find.byKey(const Key('add-route')), findsOneWidget);
  });
}
