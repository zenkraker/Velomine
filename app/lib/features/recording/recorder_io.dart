import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/native/native_api.g.dart';
import 'recorder.dart';
import 'recorder_log.dart';

/// Talks to the Android foreground service. A missing native side is reported as a normal [RecorderException].
class NativeRecorder implements Recorder {
  final _api = RecorderApi();

  @override
  bool get sensorsSupported => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> requestPermissions() async {
    recorderLog('permissions: asking');
    final granted = await _call(_api.requestPermissions);
    recorderLog('permissions: granted=$granted');
    return granted;
  }

  @override
  Future<void> start({
    bool autoPause = true,
    String rideType = 'road',
    bool ebike = false,
    String? accountId,
    String? followedRouteId,
  }) async {
    recorderLog(
      'start: sending autoPause=$autoPause rideType=$rideType ebike=$ebike',
    );
    await _call(
      () => _api.start(
        StartRideMessage(
          autoPause: autoPause,
          rideType: rideType,
          ebike: ebike,
          accountId: accountId,
          followedRouteId: followedRouteId,
        ),
      ),
    );
    recorderLog('start: returned');
  }

  @override
  Future<void> pause() async {
    recorderLog('pause: sending');
    await _call(_api.pause);
    recorderLog('pause: returned');
  }

  @override
  Future<void> resume() async {
    recorderLog('resume: sending');
    await _call(_api.resume);
    recorderLog('resume: returned');
  }

  @override
  Future<void> stop() async {
    recorderLog('stop: sending');
    await _call(_api.stop);
    recorderLog('stop: returned');
  }

  @override
  Future<RecorderSnapshot> state() async {
    final snapshot = _snapshot(await _call(_api.getState));
    recorderLog(
      'state: state=${snapshot.state} ride=${snapshot.rideId} '
      'startedAt=${snapshot.startedAt} elapsed=${snapshot.elapsedS} '
      'moving=${snapshot.movingS} distance=${snapshot.distanceM} '
      'speed=${snapshot.speedMs} accuracy=${snapshot.accuracyM} '
      'autoPaused=${snapshot.autoPaused} error=${snapshot.error}',
    );
    return snapshot;
  }

  /// One broadcast stream for every listener (the title bar and the Record screen). Creating a new
  /// `receiveBroadcastStream` per call would open a second native subscription, and the Android side keeps one sink.
  late final Stream<RecorderSnapshot> _eventStream = recorderEvents().map((
    event,
  ) {
    final snapshot = _snapshot(event);
    recorderLog(
      'event: state=${snapshot.state} ride=${snapshot.rideId} '
      'startedAt=${snapshot.startedAt} elapsed=${snapshot.elapsedS} '
      'moving=${snapshot.movingS} distance=${snapshot.distanceM} '
      'speed=${snapshot.speedMs} accuracy=${snapshot.accuracyM} '
      'autoPaused=${snapshot.autoPaused} error=${snapshot.error}',
    );
    return snapshot;
  });

  @override
  Stream<RecorderSnapshot> get events => _eventStream;

  @override
  Future<bool> requestSensorPermissions() async {
    recorderLog('sensor permissions: asking');
    final granted = await _call(_api.requestSensorPermissions);
    recorderLog('sensor permissions: granted=$granted');
    return granted;
  }

  @override
  Future<List<SensorInfo>> scanSensors() async {
    recorderLog('sensors: scanning');
    final sensors = [
      for (final sensor in await _call(_api.scanSensors))
        SensorInfo(
          address: sensor.address,
          name: sensor.name,
          rssi: sensor.rssi,
        ),
    ];
    recorderLog('sensors: found ${sensors.length}');
    return sensors;
  }

  @override
  Future<void> pairSensor(SensorInfo sensor) async {
    recorderLog('sensors: pairing ${sensor.name}');
    await _call(
      () => _api.pairSensor(
        SensorMessage(address: sensor.address, name: sensor.name),
      ),
    );
  }

  @override
  Future<void> forgetSensor() async {
    recorderLog('sensors: forgetting the strap');
    await _call(_api.forgetSensor);
  }

  @override
  Future<List<LocalRide>> listRides({String? accountId}) async {
    final rides = [
      for (final ride in await _call(() => _api.listRides(accountId)))
        _localRide(ride),
    ];
    recorderLog('listRides: ${rides.length} ride(s)');
    for (final ride in rides) {
      recorderLog('listRides: ${describeRide(ride)}');
    }
    return rides;
  }

  @override
  Future<Uint8List?> readFit(String id) async {
    recorderLog('readFit: $id');
    final bytes = await _call(() => _api.readFit(id));
    recorderLog('readFit: $id -> ${bytes?.length ?? 0} bytes');
    return bytes;
  }

  @override
  Future<LocalRide?> finalizeRide(String id) async {
    recorderLog('finalizeRide: $id');
    final ride = _localRide(await _call(() => _api.finalizeRide(id)));
    recorderLog('finalizeRide: ${describeRide(ride)}');
    return ride;
  }

  @override
  Future<bool> deleteRide(String id) async {
    recorderLog('deleteRide: $id');
    final deleted = await _call(() => _api.deleteRide(id));
    recorderLog('deleteRide: $id -> $deleted');
    return deleted;
  }

  @override
  Future<void> markUploadState(
    String id,
    String state, {
    String? serverRideId,
    String? error,
    int? attempts,
  }) async {
    recorderLog(
      'markUploadState: $id state=$state server=$serverRideId error=$error',
    );
    await _call(
      () => _api.markUploadState(
        UploadStateMessage(
          id: id,
          state: state,
          serverRideId: serverRideId,
          error: error,
          attempts: attempts,
        ),
      ),
    );
  }

  @override
  Future<void> scheduleUpload(String serverUrl) async {
    recorderLog('scheduleUpload: $serverUrl');
    await _call(() => _api.scheduleUpload(serverUrl));
  }

  @override
  Future<void> openBatterySettings() async {
    recorderLog('openBatterySettings');
    await _call(_api.openBatterySettings);
  }

  /// A native failure becomes a [RecorderException] with the native code. Pigeon answers `channel-error` when there is
  /// no native side (iOS, or a test).
  Future<T> _call<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      if (e.code == 'channel-error') throw _unsupported;
      throw RecorderException(e.code, e.message);
    } on MissingPluginException {
      throw _unsupported;
    }
  }

  static const _unsupported = RecorderException(
    'unsupported',
    'Recording is only available on the phone.',
  );

  static RecorderSnapshot _snapshot(RecorderStateMessage m) => RecorderSnapshot(
    state: m.state,
    rideId: m.rideId,
    startedAt: m.startedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m.startedAt!),
    elapsedS: m.elapsedS,
    movingS: m.movingS,
    distanceM: m.distanceM,
    speedMs: m.speedMs,
    accuracyM: m.accuracyM,
    error: m.error,
    autoPaused: m.autoPaused,
    sensorName: m.sensorName,
    sensorStatus: m.sensorStatus,
    heartRateBpm: m.heartRateBpm,
    followedRouteId: m.followedRouteId,
    latitude: m.latitude,
    longitude: m.longitude,
    batteryRestricted: m.batteryRestricted,
  );

  static LocalRide _localRide(LocalRideMessage m) => LocalRide(
    id: m.id,
    startedAt: DateTime.fromMillisecondsSinceEpoch(m.startedAt),
    endedAt: m.endedAt == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(m.endedAt!),
    state: m.state,
    distanceM: m.distanceM,
    movingS: m.movingS,
    rideType: m.rideType,
    accountId: m.accountId,
    error: m.error,
    uploadState: m.uploadState,
    serverRideId: m.serverRideId,
    uploadError: m.uploadError,
    uploadAttempts: m.uploadAttempts,
    imported: m.imported,
    followedRouteId: m.followedRouteId,
  );
}

Recorder createRecorder() => NativeRecorder();
