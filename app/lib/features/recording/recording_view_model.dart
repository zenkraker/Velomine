import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/telemetry.dart';
import '../rides/detail/ride_detail_data.dart';
import 'recorder.dart';
import 'recorder_log.dart';
import 'recording_providers.dart';
import 'recording_state.dart';
import 'upload_queue.dart';
import '../../core/timing.dart';

part 'recording_view_model.g.dart';

/// Drives the recording screen. The native service keeps recording when this
/// screen is closed; opening it again reads the live state back.
@Riverpod(keepAlive: true)
class RecordingViewModel extends _$RecordingViewModel {
  String? _accountId;
  bool _started = false;
  bool _uploadsResumed = false;

  /// What the rider chose after a recording that the file does not already say, by local ride id, until the upload
  /// has a server ride to change.
  /// shortcut: kept in memory, so a choice made just before the app is killed is lost, and the ride keeps the type it
  /// was recorded with; upgrade when the recorder can change a finished ride's file.
  final _pending = <String, ActivityDetails>{};

  TelemetryRuntime get _telemetry => ref.read(telemetryRuntimeProvider);

  @override
  RideRecordingState build() {
    final recorder = ref.watch(recorderProvider);
    final queue = ref.watch(uploadQueueProvider);
    final accountId = ref.watch(signedInUserIdProvider);
    if (recorder == null || accountId == null) {
      _accountId = null;
      _started = false;
      _uploadsResumed = false;
      return const RideRecordingState();
    }
    if (accountId != _accountId) {
      // Another member signed in: this one's rides and uploads start from empty.
      _accountId = accountId;
      _started = false;
      _uploadsResumed = false;
    }

    ref.listen(recorderSnapshotViewModelProvider, (_, snapshot) {
      if (!ref.mounted) return;
      final wasLive = state.snapshot.isRecording || state.snapshot.isPaused;
      state = snapshot.error == null
          ? state.copyWith(snapshot: snapshot, clearError: true)
          : state.copyWith(snapshot: snapshot, errorCode: snapshot.error);
      // A stopped service reports idle; read the finished local ride again.
      if (wasLive && snapshot.isIdle) {
        recorderLog('recording: service went idle; refreshing rides');
        unawaited(_refreshRides());
      }
    });

    ref.listen(uploadStatesProvider, (_, next) {
      final uploads = next.value;
      if (uploads == null) return;
      state = state.copyWith(uploads: uploads);
      _applyPending(uploads);
    });

    Future.microtask(_init);
    return RideRecordingState(uploads: queue?.states ?? const {});
  }

  Future<void> _init() async {
    if (_started) return;
    _started = true;
    final store = ref.read(recorderSettingsStoreProvider);
    final autoPause = await store.readAutoPause() ?? true;
    final rideType = await store.readRideType() ?? 'road';
    final ebike = await store.readEbike() ?? false;
    if (!ref.mounted) return;
    state = state.copyWith(
      autoPause: autoPause,
      rideType: rideType,
      ebike: ebike,
    );
    await refresh();
  }

  /// Opens the recorder with [routeId] chosen ("Ride this"). Null leaves the choice as it is; nothing changes while an
  /// activity runs.
  Future<void> attachRoute(String? routeId) async {
    if (state.live) return;
    if (routeId != null) state = state.copyWith(routeId: routeId);
    await loadRoutes();
  }

  /// The routes on offer above Start, read again.
  Future<void> loadRoutes() async {
    if (_accountId == null) return;
    final routes = await ref.read(recorderRoutesProvider)();
    if (!ref.mounted) return;
    state = state.copyWith(routes: routes);
  }

  /// The route the next activity follows; null is a free ride. Ignored while an activity runs.
  void chooseRoute(String? routeId) {
    if (state.live) return;
    state = routeId == null
        ? state.copyWith(clearRoute: true)
        : state.copyWith(routeId: routeId);
  }

  Future<void> refresh() async {
    final recorder = ref.read(recorderProvider);
    final accountId = _accountId;
    if (recorder == null || accountId == null) return;
    state = state.copyWith(loading: true);
    try {
      final snapshot = await recorder.state();
      final rides = await recorder.listRides(accountId: accountId);
      if (!ref.mounted) return;
      state = state.copyWith(
        snapshot: snapshot,
        rides: rides,
        errorCode: snapshot.error,
        clearError: snapshot.error == null,
      );
      final queue = ref.read(uploadQueueProvider);
      if (queue != null && !_uploadsResumed) {
        _uploadsResumed = true;
        unawaited(queue.resume(rides));
      }
    } on RecorderException catch (e) {
      recorderLog('recording: refresh failed ${e.code} ${e.message}');
      _error(e.code);
    } on Object {
      _error('recorder_unreadable');
    } finally {
      state = state.copyWith(loading: false);
    }
  }

  Future<void> start() async {
    final recorder = ref.read(recorderProvider);
    final accountId = _accountId;
    if (recorder == null || accountId == null || state.command.running) return;
    state = state.copyWith(command: state.command.start(), clearError: true);
    try {
      final granted = await recorder.requestPermissions();
      if (!granted) {
        _error('permission');
        _recordingFailed('start', 'permission');
        return;
      }
      await recorder.start(
        autoPause: state.autoPause,
        rideType: state.rideType,
        ebike: state.ebike,
        accountId: accountId,
        followedRouteId: state.routeId,
      );
      await _waitForRunning(recorder);
      if (state.snapshot.isIdle) {
        _recordingFailed('start', state.errorCode ?? 'not_started');
      } else {
        _recordingStarted();
      }
    } on RecorderException catch (e) {
      recorderLog('recording: start failed ${e.code} ${e.message}');
      _error(e.code);
      _recordingFailed('start', e.code);
    } on Object {
      _error(null);
      _recordingFailed('start', 'unknown');
    } finally {
      _finishCommand();
    }
  }

  Future<void> setAutoPause(bool value) async {
    state = state.copyWith(autoPause: value);
    await ref.read(recorderSettingsStoreProvider).writeAutoPause(value);
  }

  Future<void> setRideType(String value) async {
    state = state.copyWith(rideType: value);
    await ref.read(recorderSettingsStoreProvider).writeRideType(value);
  }

  Future<void> setEbike(bool value) async {
    state = state.copyWith(ebike: value);
    await ref.read(recorderSettingsStoreProvider).writeEbike(value);
  }

  Future<bool> requestSensorPermissions() async =>
      ref.read(recorderProvider)?.requestSensorPermissions() ?? false;

  Future<List<SensorInfo>> scanSensors() async =>
      ref.read(recorderProvider)?.scanSensors() ?? const [];

  Future<void> pairSensor(SensorInfo sensor) async {
    await _act((recorder) => recorder.pairSensor(sensor));
  }

  Future<void> forgetSensor() async {
    await _act((recorder) => recorder.forgetSensor());
  }

  /// The phone's settings for the app, where the member lets it run unrestricted. The state changes when they
  /// come back, through the recorder's own snapshot.
  Future<void> openBatterySettings() async {
    await _act((recorder) => recorder.openBatterySettings());
  }

  Future<void> pause() async {
    await _act((recorder) => recorder.pause());
  }

  Future<void> resume() async {
    await _act((recorder) => recorder.resume());
  }

  Future<void> stop() async {
    final rideId = state.snapshot.rideId;
    final elapsedS = state.snapshot.elapsedS;
    final movingS = state.snapshot.movingS;
    final rideType = state.rideType;
    final couldRun = !state.command.running;
    final stopped = await _act((recorder) => recorder.stop());
    if (stopped) {
      final attributes = <String, Object>{'ride_type': rideType};
      _telemetry.count('ride_recording_stopped', 1, attributes: attributes);
      if (elapsedS > 0) {
        _telemetry.distribution(
          'ride_recording_duration',
          elapsedS,
          unit: telemetrySeconds,
          attributes: attributes,
        );
      }
      _telemetry.log(
        TelemetryLevel.info,
        'ride recording stopped',
        attributes: attributes,
      );
    } else if (couldRun) {
      _recordingFailed('stop', state.errorCode ?? 'unknown');
    }
    // The route belonged to the activity that just ended; the next start is a new choice.
    state = state.copyWith(clearRoute: true);
    await refresh();
    // The activity waits for the rider to save or discard it: nothing leaves the phone before that.
    if (stopped &&
        rideId != null &&
        state.rides.any((ride) => ride.id == rideId && ride.isReady)) {
      recorderLog('recording: stopped ride $rideId waits for Save activity');
      state = state.copyWith(
        finished: (rideId: rideId, movingS: movingS.round()),
      );
    }
  }

  /// Keeps the activity: what the rider said becomes the choice for the next one, and the ride goes to the server.
  /// Anything the recorded file does not already say is set on the server's ride once it is read.
  Future<void> saveActivity(ActivityDetails details) async {
    final finished = state.finished;
    if (finished == null) return;
    final recorded = detailsOf(state.rideType, state.ebike);
    state = state.copyWith(
      clearFinished: true,
      rideType: rideTypeOf(details),
      ebike: details.ebike,
    );
    final store = ref.read(recorderSettingsStoreProvider);
    await store.writeRideType(rideTypeOf(details));
    await store.writeEbike(details.ebike);
    if (details != recorded) _pending[finished.rideId] = details;
    await ref.read(uploadQueueProvider)?.enqueue(finished.rideId);
  }

  /// Throws the activity away, from the phone too.
  Future<void> discardActivity() async {
    final finished = state.finished;
    if (finished == null) return;
    state = state.copyWith(clearFinished: true);
    await deleteRide(finished.rideId);
  }

  /// Sets the surface, where, e-bike and commute the rider chose on the server's ride, for every upload that is done.
  void _applyPending(Map<String, UploadState> uploads) {
    for (final localId in _pending.keys.toList()) {
      final upload = uploads[localId];
      final serverId = upload?.serverRideId;
      if (upload == null || !upload.isUploaded || serverId == null) continue;
      final details = _pending.remove(localId)!;
      unawaited(
        ref
            .read(rideDetailDataProvider)
            .setType(
              serverId,
              discipline: details.surface,
              assist: details.ebike ? 'ebike' : 'none',
              environment: details.indoor ? 'indoor' : 'outdoor',
              commute: details.commute,
            ),
      );
    }
  }

  Future<void> finalizeRide(String id) async {
    final recorder = ref.read(recorderProvider);
    if (recorder == null || state.command.running) return;
    recorderLog('recording: finalize $id');
    state = state.copyWith(command: state.command.start(), clearError: true);
    try {
      final ride = await recorder.finalizeRide(id);
      if (ride != null && ride.isFailed) {
        _error(ride.error);
        _rideFinalized('failed', ride.error);
      } else {
        _rideFinalized(ride?.state ?? 'missing', null);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        rides: await recorder.listRides(accountId: _accountId),
      );
      final queue = ref.read(uploadQueueProvider);
      if (ride?.isReady == true && queue != null) {
        await queue.enqueue(id);
      }
    } on RecorderException catch (e) {
      _error(e.code);
      _rideFinalized('failed', e.code);
    } on Object {
      _error(null);
      _rideFinalized('failed', 'unknown');
    } finally {
      _finishCommand();
    }
  }

  /// Queues a finished local ride for upload.
  Future<void> uploadRide(String id) async =>
      ref.read(uploadQueueProvider)?.enqueue(id);

  /// Tries a rejected upload again.
  Future<void> retryUpload(String id) async =>
      ref.read(uploadQueueProvider)?.retry(id);

  Future<void> deleteRide(String id) async {
    final recorder = ref.read(recorderProvider);
    if (recorder == null || state.command.running) return;
    recorderLog('recording: delete $id');
    state = state.copyWith(command: state.command.start(), clearError: true);
    try {
      if (!await recorder.deleteRide(id)) {
        _error('not_found');
      } else {
        ref.read(uploadQueueProvider)?.forget(id);
      }
      if (!ref.mounted) return;
      state = state.copyWith(
        rides: await recorder.listRides(accountId: _accountId),
      );
    } on RecorderException catch (e) {
      _error(e.code);
    } on Object {
      _error(null);
    } finally {
      _finishCommand();
    }
  }

  Future<bool> _act(Future<void> Function(Recorder recorder) action) async {
    final recorder = ref.read(recorderProvider);
    if (recorder == null || state.command.running) return false;
    state = state.copyWith(command: state.command.start(), clearError: true);
    try {
      await action(recorder);
      final snapshot = await recorder.state();
      if (!ref.mounted) return false;
      state = state.copyWith(snapshot: snapshot);
      return true;
    } on RecorderException catch (e) {
      recorderLog('recording: action failed ${e.code} ${e.message}');
      _error(e.code);
      return false;
    } on Object {
      _error(null);
      return false;
    } finally {
      _finishCommand();
    }
  }

  /// The service starts asynchronously; give it a moment before showing the
  /// screen's recording state.
  Future<void> _waitForRunning(Recorder recorder) async {
    for (var i = 0; i < 8; i++) {
      final snapshot = await recorder.state();
      if (!ref.mounted) return;
      state = state.copyWith(snapshot: snapshot);
      if (!snapshot.isIdle) return;
      await Future<void>.delayed(AppTiming.recorderSettle);
    }
    final snapshot = await recorder.state();
    if (!ref.mounted) return;
    state = state.copyWith(snapshot: snapshot);
    if (snapshot.isIdle) _error(null);
  }

  Future<void> _refreshRides() async {
    final recorder = ref.read(recorderProvider);
    if (recorder == null) return;
    try {
      final rides = await recorder.listRides(accountId: _accountId);
      if (!ref.mounted) return;
      state = state.copyWith(rides: rides);
    } on Object catch (e) {
      recorderLog('recording: rides refresh failed $e');
      // The screen still shows the last list.
    }
  }

  void _finishCommand() {
    if (!ref.mounted) return;
    state = state.copyWith(command: state.command.finish(const Ok<void>(null)));
  }

  void _error(String? code) {
    if (!ref.mounted) return;
    state = state.copyWith(errorCode: code, clearError: code == null);
  }

  void _recordingStarted() {
    final attributes = <String, Object>{
      'ride_type': state.rideType,
      'auto_pause': state.autoPause,
      'ebike': state.ebike,
    };
    _telemetry.count('ride_recording_started', 1, attributes: attributes);
    _telemetry.log(
      TelemetryLevel.info,
      'ride recording started',
      attributes: attributes,
    );
  }

  void _recordingFailed(String stage, String reason) {
    final attributes = <String, Object>{'stage': stage, 'reason': reason};
    _telemetry.count('ride_recording_failed', 1, attributes: attributes);
    _telemetry.log(
      TelemetryLevel.warning,
      'ride recording failed',
      attributes: attributes,
    );
  }

  void _rideFinalized(String result, String? reason) {
    _telemetry.count(
      'ride_finalized',
      1,
      attributes: {'result': result, 'reason': ?reason},
    );
    if (result == 'failed') {
      _telemetry.log(
        TelemetryLevel.warning,
        'ride finalization failed',
        attributes: {'reason': reason ?? 'unknown'},
      );
    }
  }
}
