import 'dart:typed_data';

/// A heart-rate strap found while pairing. [address] is the phone's identifier for it and stays on the phone.
class SensorInfo {
  const SensorInfo({required this.address, required this.name, this.rssi});

  final String address;
  final String name;
  final int? rssi;
}

/// The live state of the phone's recorder.
class RecorderSnapshot {
  const RecorderSnapshot({
    required this.state,
    this.rideId,
    this.startedAt,
    required this.elapsedS,
    required this.movingS,
    required this.distanceM,
    this.speedMs,
    this.accuracyM,
    this.error,
    this.autoPaused = false,
    this.sensorName,
    this.sensorStatus = 'none',
    this.heartRateBpm,
    this.followedRouteId,
    this.latitude,
    this.longitude,
    this.batteryRestricted = false,
  });

  final String state;
  final String? rideId;
  final DateTime? startedAt;
  final double elapsedS;
  final double movingS;
  final double distanceM;
  final double? speedMs;
  final double? accuracyM;
  final String? error;

  /// The pause was made by the speed monitor, not by the member.
  final bool autoPaused;

  /// The strap this phone remembers, if any.
  final String? sensorName;

  /// "none", "paired", "connecting", "connected", "off" or "denied".
  final String sensorStatus;

  /// The latest reading, only while the strap is connected during a ride.
  final int? heartRateBpm;

  /// The route this activity was started from with "Ride this", or null.
  final String? followedRouteId;

  /// The latest GPS fix of the ride, for the live map; null until the first fix.
  final double? latitude;
  final double? longitude;

  /// The phone may stop the GPS with the screen off: Velomine is not exempt from its battery optimisation.
  final bool batteryRestricted;

  bool get isRecording => state == 'recording';
  bool get isPaused => state == 'paused';
  bool get isIdle => state == 'idle';

  bool get sensorConnected => sensorStatus == 'connected';
}

/// A ride saved on this phone, before or instead of being uploaded.
class LocalRide {
  const LocalRide({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.state,
    required this.distanceM,
    required this.movingS,
    this.rideType,
    this.accountId,
    this.error,
    this.uploadState,
    this.serverRideId,
    this.uploadError,
    this.uploadAttempts = 0,
    this.imported = false,
    this.followedRouteId,
  });

  final String id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String state;

  /// The member who recorded the ride. Null on rides recorded before this was
  /// kept; the recorder claims those for the first signed-in member it sees.
  final String? accountId;
  final double distanceM;
  final double movingS;

  /// The kind of ride the member chose when they started it (`road`, `gravel`, `mountain`, `indoor`,
  /// `commute`), as the recorder wrote it beside the samples.
  final String? rideType;
  final String? error;

  /// The background worker and the Dart queue keep this on the phone.
  final String? uploadState;
  final String? serverRideId;
  final String? uploadError;
  final int uploadAttempts;

  /// Kept from a file another app shared or opened, not recorded on this phone.
  final bool imported;

  /// The route the activity was started from with "Ride this"; sent with its upload, never worked out.
  final String? followedRouteId;

  bool get isUploaded => uploadState == 'uploaded';

  bool get isInterrupted => state == 'interrupted';
  bool get isReady => state == 'ready';
  bool get isFailed => state == 'failed';
  bool get isLive => state == 'recording' || state == 'paused';
}

class RecorderException implements Exception {
  const RecorderException(this.code, [this.message]);

  final String code;
  final String? message;

  @override
  String toString() => message ?? code;
}

/// The phone recorder. Android implements it with a foreground service; the web has no recorder.
abstract interface class Recorder {
  /// Whether this platform can pair Bluetooth sensors (phone only).
  bool get sensorsSupported;

  Future<bool> requestPermissions();

  Future<void> start({
    bool autoPause = true,
    String rideType = 'road',
    bool ebike = false,
    String? accountId,
    String? followedRouteId,
  });

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<RecorderSnapshot> state();

  Stream<RecorderSnapshot> get events;

  /// Asks for the nearby-devices permissions the pairing screen needs.
  Future<bool> requestSensorPermissions();

  /// Scans for a few seconds and returns the heart-rate straps found.
  Future<List<SensorInfo>> scanSensors();

  /// Remembers [sensor] for the next rides. Connecting is left to the recorder service.
  Future<void> pairSensor(SensorInfo sensor);

  Future<void> forgetSensor();

  /// The rides that belong to [accountId]; unclaimed rides are claimed for it.
  /// Null lists every ride without changing anything.
  Future<List<LocalRide>> listRides({String? accountId});

  /// The finished FIT file, or null when the ride has none yet.
  Future<Uint8List?> readFit(String id);

  Future<LocalRide?> finalizeRide(String id);

  Future<bool> deleteRide(String id);

  /// Records where the upload got to, for the background worker and the list.
  Future<void> markUploadState(
    String id,
    String state, {
    String? serverRideId,
    String? error,
    int? attempts,
  });

  /// Asks the platform to upload when the app is not open (WorkManager on Android; no-op elsewhere).
  Future<void> scheduleUpload(String serverUrl);

  /// Opens the app's page in the phone's settings, where the battery use is set to Unrestricted.
  Future<void> openBatterySettings();
}
