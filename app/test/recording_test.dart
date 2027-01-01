import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/kit_switch.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine/features/recording/recorder_settings.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine/features/recording/recording_screen.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine/core/l10n.dart';
import 'package:velomine/core/widgets/badge.dart';
import 'package:velomine/core/widgets/loading_state.dart';

final testAccountProvider = NotifierProvider<_TestAccount, String?>(
  _TestAccount.new,
);

class _TestAccount extends Notifier<String?> {
  @override
  String? build() => 'id-rider';

  void set(String? value) => state = value;
}

class FakeRecorder implements Recorder {
  FakeRecorder();

  final _events = StreamController<RecorderSnapshot>.broadcast();
  RecorderSnapshot snapshot = const RecorderSnapshot(
    state: 'idle',
    elapsedS: 0,
    movingS: 0,
    distanceM: 0,
  );
  final rides = <LocalRide>[];
  final sensors = <SensorInfo>[];
  bool permission = true;
  int batterySettingsOpened = 0;
  bool sensorPermission = true;
  bool sensorSupport = true;
  SensorInfo? pairedSensor;
  Completer<void>? ridesGate;
  int sensorScans = 0;
  bool? lastAutoPause;
  String? lastRideType;
  bool? lastEbike;
  String? lastAccountId;
  String? lastFollowedRouteId;
  int starts = 0;
  int pauses = 0;
  int resumes = 0;
  int stops = 0;
  final finalized = <String>[];
  final deleted = <String>[];
  int permissionAsks = 0;

  void emit(RecorderSnapshot next) => _emit(next);

  void _emit(RecorderSnapshot next) {
    snapshot = next;
    _events.add(next);
  }

  RecorderSnapshot _copy({
    required String? sensorName,
    required String sensorStatus,
    int? heartRateBpm,
  }) {
    final current = snapshot;
    return RecorderSnapshot(
      state: current.state,
      rideId: current.rideId,
      startedAt: current.startedAt,
      elapsedS: current.elapsedS,
      movingS: current.movingS,
      distanceM: current.distanceM,
      speedMs: current.speedMs,
      accuracyM: current.accuracyM,
      error: current.error,
      autoPaused: current.autoPaused,
      sensorName: sensorName,
      sensorStatus: sensorStatus,
      heartRateBpm: heartRateBpm ?? current.heartRateBpm,
    );
  }

  @override
  bool get sensorsSupported => sensorSupport;

  @override
  Future<bool> requestPermissions() async {
    permissionAsks++;
    return permission;
  }

  @override
  Future<bool> requestSensorPermissions() async => sensorPermission;

  @override
  Future<List<SensorInfo>> scanSensors() async {
    sensorScans++;
    return [...sensors];
  }

  @override
  Future<void> pairSensor(SensorInfo sensor) async {
    pairedSensor = sensor;
    _emit(
      _copy(
        sensorName: sensor.name,
        sensorStatus: 'paired',
        heartRateBpm: null,
      ),
    );
  }

  @override
  Future<void> forgetSensor() async {
    pairedSensor = null;
    _emit(_copy(sensorName: null, sensorStatus: 'none', heartRateBpm: null));
  }

  @override
  Future<void> start({
    bool autoPause = true,
    String rideType = 'road',
    bool ebike = false,
    String? accountId,
    String? followedRouteId,
  }) async {
    starts++;
    lastAutoPause = autoPause;
    lastRideType = rideType;
    lastEbike = ebike;
    lastAccountId = accountId;
    lastFollowedRouteId = followedRouteId;
    _emit(
      RecorderSnapshot(
        state: 'recording',
        rideId: 'ride-live',
        startedAt: DateTime(2026, 11, 6, 9),
        elapsedS: 1,
        movingS: 1,
        distanceM: 12,
        speedMs: 4,
        accuracyM: 5,
      ),
    );
  }

  @override
  Future<void> pause() async {
    pauses++;
    _emit(
      RecorderSnapshot(
        state: 'paused',
        rideId: 'ride-live',
        elapsedS: 10,
        movingS: 8,
        distanceM: 12,
        accuracyM: 5,
      ),
    );
  }

  @override
  Future<void> resume() async {
    resumes++;
    _emit(
      RecorderSnapshot(
        state: 'recording',
        rideId: 'ride-live',
        elapsedS: 12,
        movingS: 10,
        distanceM: 12,
        accuracyM: 5,
      ),
    );
  }

  @override
  Future<void> stop() async {
    stops++;
    rides.insert(
      0,
      LocalRide(
        id: 'ride-live',
        startedAt: DateTime(2026, 11, 6, 9),
        endedAt: DateTime(2026, 11, 6, 9, 1),
        state: 'ready',
        distanceM: 500,
        movingS: 60,
        rideType: lastRideType,
        accountId: lastAccountId,
      ),
    );
    _emit(
      const RecorderSnapshot(
        state: 'idle',
        elapsedS: 0,
        movingS: 0,
        distanceM: 0,
      ),
    );
  }

  @override
  Future<RecorderSnapshot> state() async => snapshot;

  @override
  Stream<RecorderSnapshot> get events => _events.stream;

  @override
  Future<List<LocalRide>> listRides({String? accountId}) async {
    // Held open by a test that wants to see the page before the phone has answered.
    if (ridesGate case final gate?) await gate.future;
    final result = <LocalRide>[];
    for (var i = 0; i < rides.length; i++) {
      var ride = rides[i];
      if (accountId != null && ride.accountId == null) {
        ride = LocalRide(
          id: ride.id,
          startedAt: ride.startedAt,
          endedAt: ride.endedAt,
          state: ride.state,
          distanceM: ride.distanceM,
          movingS: ride.movingS,
          rideType: ride.rideType,
          accountId: accountId,
          error: ride.error,
          uploadState: ride.uploadState,
          serverRideId: ride.serverRideId,
          uploadError: ride.uploadError,
          uploadAttempts: ride.uploadAttempts,
          imported: ride.imported,
        );
        rides[i] = ride;
      }
      if (accountId == null || ride.accountId == accountId) result.add(ride);
    }
    return result;
  }

  @override
  Future<Uint8List?> readFit(String id) async => Uint8List.fromList([1, 2, 3]);

  @override
  Future<LocalRide?> finalizeRide(String id) async {
    finalized.add(id);
    final index = rides.indexWhere((r) => r.id == id);
    if (index < 0) return null;
    rides[index] = LocalRide(
      id: id,
      startedAt: rides[index].startedAt,
      endedAt: rides[index].endedAt,
      state: 'ready',
      distanceM: rides[index].distanceM,
      movingS: rides[index].movingS,
      rideType: rides[index].rideType,
      accountId: rides[index].accountId,
    );
    return rides[index];
  }

  @override
  Future<bool> deleteRide(String id) async {
    deleted.add(id);
    rides.removeWhere((r) => r.id == id);
    return true;
  }

  @override
  Future<void> markUploadState(
    String id,
    String state, {
    String? serverRideId,
    String? error,
    int? attempts,
  }) async {}

  @override
  Future<void> scheduleUpload(String serverUrl) async {}

  @override
  Future<void> openBatterySettings() async => batterySettingsOpened++;
}

class MemoryRecorderSettings implements RecorderSettingsStore {
  MemoryRecorderSettings([this.autoPause]);

  bool? autoPause;
  String? rideType;
  bool? ebike;

  /// Most tests are about a rider who has recorded before.
  bool locationAccepted = true;

  @override
  Future<bool> readLocationAccepted() async => locationAccepted;

  @override
  Future<void> writeLocationAccepted() async => locationAccepted = true;

  @override
  Future<bool?> readAutoPause() async => autoPause;

  @override
  Future<void> writeAutoPause(bool value) async => autoPause = value;

  @override
  Future<String?> readRideType() async => rideType;

  @override
  Future<void> writeRideType(String value) async => rideType = value;

  @override
  Future<bool?> readEbike() async => ebike;

  @override
  Future<void> writeEbike(bool value) async => ebike = value;
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakeRecorder recorder, {
    RecorderSettingsStore? settings,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(1000, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          recorderProvider.overrideWithValue(recorder),
          recorderSettingsStoreProvider.overrideWithValue(
            settings ?? MemoryRecorderSettings(),
          ),
          uploadQueueProvider.overrideWithValue(null),
          // No server here: the routes above Start are the real-server tests' own.
          recorderRoutesProvider.overrideWithValue(() async => const []),
          signedInUserIdProvider.overrideWith(
            (ref) => ref.watch(testAccountProvider),
          ),
        ],
        child: MaterialApp(
          theme: nightTheme(),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecordingScreen(),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  /// Stops the ride that is live and keeps it from the Save activity sheet that opens.
  Future<void> stopAndSave(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('record-stop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-activity')));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'RecordingScreen_ShouldShowTheLoadingState_WhenThePhoneHasNotAnsweredYet',
    (tester) async {
      final recorder = FakeRecorder();
      final gate = recorder.ridesGate = Completer<void>();
      await pump(tester, recorder, settle: false);
      await tester.pump();
      await tester.pump();

      // The rides on the phone are read before the page can say there are none.
      expect(find.byType(LoadingState), findsOneWidget);
      expect(find.byKey(const Key('no-local-rides')), findsNothing);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LoadingState), findsNothing);
      expect(find.byKey(const Key('no-local-rides')), findsOneWidget);
    },
  );

  testWidgets('RecordingScreen_ShouldPutTheRouteRowAboveStart_WhenIdle', (
    tester,
  ) async {
    await pump(tester, FakeRecorder());

    // "Route: None" over Start; the ride's type is asked once it is recorded, not on the card.
    final route = find.byKey(const Key('record-route'));
    expect(route, findsOneWidget);
    expect(
      find.descendant(of: route, matching: find.text('None')),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(route).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('record-start'))).dy),
    );
    expect(find.byKey(const Key('record-type-road')), findsNothing);
  });

  testWidgets('RecordingScreen_ShouldNameTheRideAndSayMoving_WhenRiding', (
    tester,
  ) async {
    final vibrations = recordVibrations(tester);
    final recorder = FakeRecorder();
    await pump(tester, recorder);

    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppText>(find.byKey(const Key('record-name'))).data,
      'Road',
    );
    expect(find.byKey(const Key('record-moving')), findsOneWidget);
    expect(find.text('Moving'), findsOneWidget);
    expect(find.byKey(const Key('record-screen-off')), findsOneWidget);
    expect(vibrations, ['HapticFeedbackType.mediumImpact']);
  });

  testWidgets('RecordingScreen_ShouldStartPauseResumeAndSave_WhenRiding', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    await pump(tester, recorder);

    expect(find.byKey(const Key('record-start')), findsOneWidget);
    expect(find.byKey(const Key('no-local-rides')), findsOneWidget);

    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();

    expect(recorder.starts, 1);
    expect(find.byKey(const Key('record-clock')), findsOneWidget);
    expect(find.text('Recording'), findsOneWidget);

    await tester.tap(find.byKey(const Key('record-pause')));
    await tester.pumpAndSettle();
    expect(recorder.pauses, 1);
    expect(find.text('Paused'), findsOneWidget);

    await tester.tap(find.byKey(const Key('record-resume')));
    await tester.pumpAndSettle();
    expect(recorder.resumes, 1);

    await stopAndSave(tester);

    expect(recorder.stops, 1);
    expect(find.byKey(const Key('local-ride-ride-live')), findsOneWidget);
    expect(find.textContaining('Ready to upload'), findsOneWidget);
  });

  testWidgets('RecordingScreen_ShouldAskForTheActivityDetails_WhenStopped', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    final settings = MemoryRecorderSettings();
    await pump(tester, recorder, settings: settings);
    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('record-stop')));
    await tester.pumpAndSettle();

    // Save activity: how long it was (one second of moving time), then the details, all optional.
    expect(find.byKey(const Key('save-activity-sheet')), findsOneWidget);
    expect(
      tester
          .widget<AppText>(find.byKey(const Key('save-activity-duration')))
          .data,
      '0:01',
    );
    expect(find.text('Activity details'), findsOneWidget);
    expect(find.text('All optional'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('activity-surface')),
        matching: find.text('Gravel'),
      ),
    );
    await tester.tap(find.byKey(const Key('activity-ebike')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-activity')));
    await tester.pumpAndSettle();

    // The sheet is gone, the ride is on the phone, and the next activity starts as this one was.
    expect(find.byKey(const Key('save-activity-sheet')), findsNothing);
    expect(find.byKey(const Key('local-ride-ride-live')), findsOneWidget);
    expect(settings.rideType, 'gravel');
    expect(settings.ebike, isTrue);
    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();
    expect(recorder.lastRideType, 'gravel');
    expect(recorder.lastEbike, isTrue);
  });

  testWidgets(
    'RecordingScreen_ShouldDeleteTheRide_WhenTheActivityIsDiscarded',
    (tester) async {
      final recorder = FakeRecorder();
      await pump(tester, recorder);
      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('record-stop')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('discard-activity')));
      await tester.pumpAndSettle();
      // Throwing a ride away is asked first, and Cancel keeps it.
      expect(recorder.deleted, isEmpty);
      await tester.tap(find.byKey(const Key('confirm-discard-activity')));
      await tester.pumpAndSettle();

      expect(recorder.deleted, ['ride-live']);
      expect(find.byKey(const Key('save-activity-sheet')), findsNothing);
      expect(find.byKey(const Key('local-ride-ride-live')), findsNothing);
    },
  );

  testWidgets('RecordingScreen_ShouldKeepTheRide_WhenTheSheetIsDismissed', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    await pump(tester, recorder);
    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('record-stop')));
    await tester.pumpAndSettle();

    // Back or a swipe is not a discard: the ride stays with what it was recorded as.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('save-activity-sheet')), findsNothing);
    expect(recorder.deleted, isEmpty);
    expect(find.byKey(const Key('local-ride-ride-live')), findsOneWidget);
  });

  testWidgets(
    'RecordingScreen_ShouldShowTheRideAndItsUploadBadge_WhenARideIsOnThePhone',
    (tester) async {
      final recorder = FakeRecorder();
      await pump(tester, recorder);
      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();
      await stopAndSave(tester);

      // One card holds every ride on the phone, and its own title says what the rows are.
      final card = find.byKey(const Key('local-rides'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const Key('local-ride-ride-live')),
        ),
        findsOneWidget,
      );

      // The row's line is the ride, its caption when and how far, and its upload a badge of its own.
      expect(
        find.descendant(of: card, matching: find.text('Road')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.textContaining('0.5 km')),
        findsOneWidget,
      );
      final badge = tester.widget<AppBadge>(
        find.byKey(const Key('local-ride-state-ride-live')),
      );
      expect(badge.label, 'Ready to upload');

      // A phone is the width this row lives at: the title, the badge and the menu share it.
      tester.view.physicalSize = const Size(390, 1400);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'RecordingScreen_ShouldDefaultAutoPauseOnAndRememberOff_WhenToggled',
    (tester) async {
      final recorder = FakeRecorder();
      final settings = MemoryRecorderSettings();
      await pump(tester, recorder, settings: settings);

      // The pause switch sits on the start card, so it is one tap and no sheet.
      final toggle = find.byKey(const Key('auto-pause-switch'));
      expect(toggle, findsOneWidget);
      expect(tester.widget<KitSwitchListTile>(toggle).value, isTrue);

      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect(settings.autoPause, isFalse);

      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();
      expect(recorder.lastAutoPause, isFalse);
    },
  );

  testWidgets('RecordingScreen_ShouldShowMovingTimeAsTheClock_WhenRiding', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    await pump(tester, recorder);
    recorder.emit(
      const RecorderSnapshot(
        state: 'recording',
        rideId: 'ride-live',
        elapsedS: 130,
        movingS: 95,
        distanceM: 830,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppText>(find.byKey(const Key('record-clock'))).data,
      '1:35',
    );
    expect(find.text('2:10'), findsOneWidget);
  });

  testWidgets('RecordingScreen_ShouldShowAutoPause_WhenPaused', (tester) async {
    final recorder = FakeRecorder();
    await pump(tester, recorder);

    recorder.emit(
      const RecorderSnapshot(
        state: 'paused',
        rideId: 'ride-live',
        elapsedS: 10,
        movingS: 8,
        distanceM: 12,
        autoPaused: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Auto-paused'), findsOneWidget);
    expect(find.byKey(const Key('record-resume')), findsOneWidget);
  });

  testWidgets('RecordingScreen_ShouldFinishRide_WhenInterrupted', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    recorder.rides.add(
      LocalRide(
        id: 'ride-1',
        startedAt: DateTime(2026, 11, 5, 8),
        state: 'interrupted',
        distanceM: 1200,
        movingS: 300,
      ),
    );
    await pump(tester, recorder);

    expect(find.textContaining('Interrupted'), findsOneWidget);
    await tester.tap(find.byKey(const Key('finalize-ride-1')));
    await tester.pumpAndSettle();

    expect(recorder.finalized, ['ride-1']);
    expect(find.textContaining('Ready to upload'), findsOneWidget);
  });

  testWidgets(
    'RecordingScreen_ShouldExplainLocationUseBeforeAskingForIt_WhenTheRiderFirstStarts',
    (tester) async {
      final recorder = FakeRecorder();
      final settings = MemoryRecorderSettings()..locationAccepted = false;
      await pump(tester, recorder, settings: settings);

      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('even when the app is closed or not in use'),
        findsOneWidget,
      );
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect((recorder.permissionAsks, recorder.starts), (0, 0));

      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('location-accept')));
      await tester.pumpAndSettle();
      expect((recorder.permissionAsks, recorder.starts), (1, 1));
      expect(settings.locationAccepted, isTrue);
    },
  );

  testWidgets('RecordingScreen_ShouldExplainDenial_WhenLocationDenied', (
    tester,
  ) async {
    final vibrations = recordVibrations(tester);
    final recorder = FakeRecorder()..permission = false;
    await pump(tester, recorder);

    await tester.tap(find.byKey(const Key('record-start')));
    await tester.pumpAndSettle();

    expect(recorder.starts, 0);
    expect(find.byKey(const Key('record-error')), findsOneWidget);
    expect(find.textContaining('Allow precise location'), findsOneWidget);
    expect(vibrations, isEmpty);
  });

  testWidgets(
    'RecordingScreen_ShouldHideAnotherAccountsLocalRides_WhenTheAccountChanges',
    (tester) async {
      final recorder = FakeRecorder()
        ..rides.add(
          LocalRide(
            id: 'alice-ride',
            startedAt: DateTime(2026, 11, 5, 8),
            state: 'ready',
            distanceM: 1200,
            movingS: 300,
            accountId: 'id-rider',
          ),
        )
        ..rides.add(
          LocalRide(
            id: 'bob-ride',
            startedAt: DateTime(2026, 11, 5, 9),
            state: 'ready',
            distanceM: 2200,
            movingS: 400,
            accountId: 'id-other',
          ),
        );
      await pump(tester, recorder);

      expect(find.byKey(const Key('local-ride-alice-ride')), findsOneWidget);
      expect(find.byKey(const Key('local-ride-bob-ride')), findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(RecordingScreen)),
        listen: false,
      );
      container.read(testAccountProvider.notifier).set('id-other');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('local-ride-alice-ride')), findsNothing);
      expect(find.byKey(const Key('local-ride-bob-ride')), findsOneWidget);
    },
  );

  testWidgets('RecordingScreen_ShouldDeleteRide_WhenTapped', (tester) async {
    final recorder = FakeRecorder();
    recorder.rides.add(
      LocalRide(
        id: 'ride-1',
        startedAt: DateTime(2026, 11, 5, 8),
        state: 'ready',
        distanceM: 1200,
        movingS: 300,
      ),
    );
    await pump(tester, recorder);

    expect(find.byKey(const Key('delete-ride-1')), findsNothing);
    await tester.tap(find.byKey(const Key('ride-actions-ride-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete-ride-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-local-ride')));
    await tester.pumpAndSettle();

    expect(recorder.deleted, ['ride-1']);
    expect(find.byKey(const Key('local-ride-ride-1')), findsNothing);
  });

  testWidgets(
    'RecordingScreen_ShouldWarnTheRideIsLostForGood_WhenDeletingARideNotUploaded',
    (tester) async {
      final recorder = FakeRecorder();
      recorder.rides.add(
        LocalRide(
          id: 'ride-1',
          startedAt: DateTime(2026, 11, 5, 8),
          state: 'ready',
          distanceM: 1200,
          movingS: 300,
        ),
      );
      await pump(tester, recorder);

      await tester.tap(find.byKey(const Key('ride-actions-ride-1')));
      await tester.pumpAndSettle();
      final entry = tester.widget<MenuItemButton>(
        find.byKey(const Key('delete-ride-1')),
      );
      final error = Theme.of(
        tester.element(find.byKey(const Key('delete-ride-1'))),
      ).colorScheme.error;
      expect(entry.style?.foregroundColor?.resolve({}), error);

      await tester.tap(find.byKey(const Key('delete-ride-1')));
      await tester.pumpAndSettle();

      expect(find.textContaining('lost for good'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(recorder.deleted, isEmpty);
    },
  );

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'RecordingScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final recorder = FakeRecorder();
        await pump(tester, recorder);
        tester.view.physicalSize = Size(width, 900);

        await tester.tap(find.byKey(const Key('record-start')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('record-stop')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'RecordingScreen_ShouldNotOverflow_WhenRecordingAtNarrowWidthWithLargeText',
    (tester) async {
      final recorder = FakeRecorder();
      await pump(tester, recorder);
      tester.view.physicalSize = const Size(360, 780);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('record-stop')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('RecordingScreen_ShouldListOnlyRecordedRides_WhenOneIsImported', (
    tester,
  ) async {
    final recorder = FakeRecorder()
      ..rides.add(
        LocalRide(
          id: 'recorded-ride',
          startedAt: DateTime(2026, 11, 5, 8),
          state: 'ready',
          distanceM: 1200,
          movingS: 300,
        ),
      )
      ..rides.add(
        LocalRide(
          id: 'imported-ride',
          startedAt: DateTime(2026, 11, 4, 8),
          state: 'ready',
          distanceM: 2200,
          movingS: 400,
          imported: true,
        ),
      );
    await pump(tester, recorder);

    expect(find.byKey(const Key('local-ride-recorded-ride')), findsOneWidget);
    expect(find.byKey(const Key('local-ride-imported-ride')), findsNothing);
    expect(find.byKey(const Key('no-local-rides')), findsNothing);
  });

  testWidgets('RecordingScreen_ShouldShowNoLocalRides_WhenOnlyImportsExist', (
    tester,
  ) async {
    final recorder = FakeRecorder()
      ..rides.add(
        LocalRide(
          id: 'imported-ride',
          startedAt: DateTime(2026, 11, 4, 8),
          state: 'ready',
          distanceM: 2200,
          movingS: 400,
          imported: true,
        ),
      );
    await pump(tester, recorder);

    expect(find.byKey(const Key('no-local-rides')), findsOneWidget);
    expect(find.byKey(const Key('local-ride-imported-ride')), findsNothing);
  });

  testWidgets('SensorPairing_ShouldPairAndKeepStrap_WhenFound', (tester) async {
    final recorder = FakeRecorder()
      ..sensors.add(
        const SensorInfo(
          address: 'AA:BB:CC:DD:EE:FF',
          name: 'Polar H10 1A2B3C',
          rssi: -52,
        ),
      );
    await pump(tester, recorder);

    expect(find.byKey(const Key('pair-sensor')), findsOneWidget);
    await tester.tap(find.byKey(const Key('pair-sensor')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sensor-sheet')), findsOneWidget);
    expect(recorder.sensorScans, 1);
    expect(find.text('Polar H10 1A2B3C'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sensor-AA:BB:CC:DD:EE:FF')));
    await tester.pumpAndSettle();

    expect(recorder.pairedSensor?.name, 'Polar H10 1A2B3C');
    expect(find.byKey(const Key('sensor-sheet')), findsNothing);
    expect(find.byKey(const Key('forget-sensor')), findsOneWidget);
    expect(find.text('Polar H10 1A2B3C'), findsOneWidget);
  });

  testWidgets('SensorPairing_ShouldForgetStrap_WhenTapped', (tester) async {
    final recorder = FakeRecorder()
      ..snapshot = const RecorderSnapshot(
        state: 'idle',
        elapsedS: 0,
        movingS: 0,
        distanceM: 0,
        sensorName: 'Polar H10 1A2B3C',
        sensorStatus: 'paired',
      );
    await pump(tester, recorder);

    await tester.tap(find.byKey(const Key('forget-sensor')));
    await tester.pumpAndSettle();

    expect(recorder.pairedSensor, isNull);
    expect(find.byKey(const Key('pair-sensor')), findsOneWidget);
  });

  testWidgets(
    'RecordingScreen_ShouldOfferTheBatterySetting_WhenTheGpsMayStopWithTheScreenOff',
    (tester) async {
      final recorder = FakeRecorder()
        ..snapshot = const RecorderSnapshot(
          state: 'idle',
          elapsedS: 0,
          movingS: 0,
          distanceM: 0,
          batteryRestricted: true,
        );
      await pump(tester, recorder);

      expect(find.byKey(const Key('battery-hint')), findsOneWidget);
      await tester.tap(find.byKey(const Key('battery-settings')));
      await tester.pumpAndSettle();

      expect(recorder.batterySettingsOpened, 1);
    },
  );

  testWidgets('RecordingScreen_ShouldNotAskAboutTheBattery_WhenUnrestricted', (
    tester,
  ) async {
    await pump(tester, FakeRecorder());

    expect(find.byKey(const Key('battery-hint')), findsNothing);
  });

  testWidgets('SensorPairing_ShouldHideSensorRow_WhenUnsupported', (
    tester,
  ) async {
    final recorder = FakeRecorder()..sensorSupport = false;
    await pump(tester, recorder);

    expect(find.byKey(const Key('pair-sensor')), findsNothing);
    expect(find.text('Heart-rate strap'), findsNothing);
  });

  testWidgets('SensorPairing_ShouldExplainRefusal_WhenNearbyDenied', (
    tester,
  ) async {
    final recorder = FakeRecorder()..sensorPermission = false;
    await pump(tester, recorder);

    await tester.tap(find.byKey(const Key('pair-sensor')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sensor-sheet-error')), findsOneWidget);
    expect(find.textContaining('Allow nearby devices'), findsOneWidget);
    expect(recorder.sensorScans, 0);
  });

  testWidgets('RecordingScreen_ShouldShowHeartRateAndStrap_WhenLive', (
    tester,
  ) async {
    final recorder = FakeRecorder();
    await pump(tester, recorder);

    recorder.emit(
      const RecorderSnapshot(
        state: 'recording',
        rideId: 'ride-live',
        elapsedS: 12,
        movingS: 10,
        distanceM: 80,
        sensorName: 'Polar H10',
        sensorStatus: 'connected',
        heartRateBpm: 148,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppText>(find.byKey(const Key('readout-heartrate'))).data,
      '148 bpm',
    );
    expect(
      tester.widget<AppText>(find.byKey(const Key('sensor-status'))).data,
      'Connected',
    );
  });

  testWidgets(
    'RecordingScreen_ShouldSendTheRememberedRideTypeAndEbike_WhenStarting',
    (tester) async {
      final recorder = FakeRecorder();
      final settings = MemoryRecorderSettings()
        ..rideType = 'gravel'
        ..ebike = true;
      await pump(tester, recorder, settings: settings);

      await tester.tap(find.byKey(const Key('record-start')));
      await tester.pumpAndSettle();

      expect(recorder.lastRideType, 'gravel');
      expect(recorder.lastEbike, isTrue);
    },
  );
}

/// Collects the haptic feedback the screen asks the platform for.
List<String> recordVibrations(WidgetTester tester) {
  final vibrations = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        vibrations.add(call.arguments as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return vibrations;
}
