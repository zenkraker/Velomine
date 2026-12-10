// The calls between the app and its native side (Android, iOS). `just pigeon` writes the Dart, Kotlin and Swift
// code from this file; the generated files are committed and never edited by hand.
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/native/native_api.g.dart',
    dartPackageName: 'velomine',
    kotlinOut:
        'android/app/src/main/kotlin/app/velomine/velomine/NativeApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'app.velomine.velomine'),
    swiftOut: 'ios/Runner/NativeApi.g.swift',
  ),
)
/// The live state of the phone's recorder. Times are Unix epoch milliseconds.
class RecorderStateMessage {
  RecorderStateMessage({
    required this.state,
    required this.elapsedS,
    required this.movingS,
    required this.distanceM,
    required this.autoPaused,
    required this.sensorStatus,
    required this.batteryRestricted,
  });

  /// idle, recording, paused or stopped.
  String state;
  String? rideId;
  int? startedAt;
  double elapsedS;
  double movingS;
  double distanceM;
  double? speedMs;
  double? accuracyM;
  String? error;
  bool autoPaused;
  String? sensorName;

  /// none, paired, connecting, connected, off or denied.
  String sensorStatus;
  int? heartRateBpm;
  String? followedRouteId;
  double? latitude;
  double? longitude;

  /// Android may stop the GPS with the screen off: Velomine is not exempt from battery optimisation.
  bool batteryRestricted;
}

class StartRideMessage {
  StartRideMessage({
    required this.autoPause,
    required this.rideType,
    required this.ebike,
  });

  bool autoPause;
  String rideType;
  bool ebike;
  String? accountId;
  String? followedRouteId;
}

/// A heart-rate strap seen while scanning. The address is Android's and stays on the phone.
class SensorMessage {
  SensorMessage({required this.address, required this.name});

  String address;
  String name;
  int? rssi;
}

/// A ride kept on the phone. Times are Unix epoch milliseconds.
class LocalRideMessage {
  LocalRideMessage({
    required this.id,
    required this.startedAt,
    required this.state,
    required this.distanceM,
    required this.movingS,
    required this.uploadAttempts,
    required this.imported,
  });

  String id;
  int startedAt;
  int? endedAt;

  /// recording, paused, ready, failed or interrupted.
  String state;
  double distanceM;
  double movingS;
  String? rideType;
  String? accountId;
  String? error;
  String? uploadState;
  String? serverRideId;
  String? uploadError;
  int uploadAttempts;

  /// Received from another app, not recorded.
  bool imported;
  String? followedRouteId;
}

class UploadStateMessage {
  UploadStateMessage({required this.id, required this.state});

  String id;
  String state;
  String? serverRideId;
  String? error;
  int? attempts;
}

/// Ride files other apps handed over since the app last asked.
class IncomingBatchMessage {
  IncomingBatchMessage({
    required this.added,
    required this.alreadyHere,
    required this.rejected,
  });

  int added;
  int alreadyHere;
  List<String> rejected;
}

/// The refresh token, in Android Keystore or the iOS Keychain.
@HostApi()
abstract class SecureStorageApi {
  String? readRefreshToken();

  bool writeRefreshToken(String token);

  void clear();
}

/// Android only: files received with Share or Open with.
@HostApi()
abstract class IncomingApi {
  IncomingBatchMessage? take();
}

/// Android tells the app that more files arrived.
@FlutterApi()
abstract class IncomingEventsApi {
  void arrived();
}

/// Android only: the recorder's foreground service and the rides it keeps. A failure is a PlatformException whose
/// code says what went wrong (permission, gps_off, bluetooth_off, busy, …).
@HostApi()
abstract class RecorderApi {
  @async
  bool requestPermissions();

  void start(StartRideMessage options);

  void pause();

  void resume();

  void stop();

  RecorderStateMessage getState();

  @async
  bool requestSensorPermissions();

  @async
  List<SensorMessage> scanSensors();

  void pairSensor(SensorMessage sensor);

  void forgetSensor();

  /// With [accountId], rides without an account are claimed for it first and only that member's are returned.
  @async
  List<LocalRideMessage> listRides(String? accountId);

  @async
  Uint8List? readFit(String id);

  @async
  LocalRideMessage finalizeRide(String id);

  @async
  bool deleteRide(String id);

  void markUploadState(UploadStateMessage upload);

  void scheduleUpload(String serverUrl);

  /// Opens Velomine's page in the system settings, where the member sets the battery use to Unrestricted.
  void openBatterySettings();
}

/// The recorder's state after every sample and change.
@EventChannelApi()
abstract class RecorderEventsApi {
  RecorderStateMessage recorderEvents();
}
