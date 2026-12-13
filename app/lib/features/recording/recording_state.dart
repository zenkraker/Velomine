import '../../core/command.dart';
import 'recorder.dart';
import 'upload_queue.dart';

/// A route the rider can follow, and why it is on offer: the club activity today, today's event, or a pick.
typedef RecorderRoute = ({
  String id,
  String name,
  RecorderRouteOrigin origin,
  double? distanceM,
  double? climbingM,
});

enum RecorderRouteOrigin { clubActivity, event, picked }

/// What the rider says about an activity once it is recorded; every part is optional and has a default.
typedef ActivityDetails = ({
  String surface,
  bool indoor,
  bool ebike,
  bool commute,
});

/// The ride type the recorder writes into the file for [details]: indoors and commuting win over the surface.
String rideTypeOf(ActivityDetails details) => details.indoor
    ? 'indoor'
    : details.commute
    ? 'commute'
    : details.surface;

/// The details a remembered recorder ride type and e-bike switch stand for.
ActivityDetails detailsOf(String rideType, bool ebike) => (
  surface: rideType == 'gravel' || rideType == 'mountain' ? rideType : 'road',
  indoor: rideType == 'indoor',
  ebike: ebike,
  commute: rideType == 'commute',
);

/// An activity the rider just stopped: it waits on the phone, not uploaded, until they save or discard it.
typedef FinishedActivity = ({String rideId, int movingS});

/// The recording screen: what the phone is doing, the rides saved on it, and
/// the start-card choices.
class RideRecordingState {
  const RideRecordingState({
    this.snapshot = const RecorderSnapshot(
      state: 'idle',
      elapsedS: 0,
      movingS: 0,
      distanceM: 0,
    ),
    this.rides = const [],
    this.uploads = const {},
    this.loading = false,
    this.command = const CommandState.idle(),
    this.autoPause = true,
    this.rideType = 'road',
    this.ebike = false,
    this.errorCode,
    this.routeId,
    this.routes = const [],
    this.finished,
  });

  final RecorderSnapshot snapshot;
  final List<LocalRide> rides;

  /// The rides recorded on this phone. Imports from a shared file upload like
  /// any other ride but are not shown on the Record tab.
  List<LocalRide> get recordedRides => [
    for (final ride in rides)
      if (!ride.imported) ride,
  ];

  /// What the upload queue is doing with each local ride, by local id.
  final Map<String, UploadState> uploads;

  final bool loading;

  /// Start, pause, resume, stop, finalize, delete, pair and forget share one
  /// command, so every button is disabled while one runs.
  final VoidCommand command;

  final bool autoPause;
  final String rideType;
  final bool ebike;

  /// The recorder's last error code, in the same vocabulary as the recorder.
  final String? errorCode;

  /// The route the rider chose above Start, or null for a free ride; it ends with the activity.
  final String? routeId;

  /// The routes on offer: today's club activity and event, then the picks.
  final List<RecorderRoute> routes;

  /// The activity just stopped, while the Save activity sheet is open.
  final FinishedActivity? finished;

  RecorderRoute? get route {
    for (final route in routes) {
      if (route.id == routeId) return route;
    }
    return null;
  }

  bool get live => snapshot.isRecording || snapshot.isPaused;

  RideRecordingState copyWith({
    RecorderSnapshot? snapshot,
    List<LocalRide>? rides,
    Map<String, UploadState>? uploads,
    bool? loading,
    VoidCommand? command,
    bool? autoPause,
    String? rideType,
    bool? ebike,
    String? errorCode,
    bool clearError = false,
    String? routeId,
    bool clearRoute = false,
    List<RecorderRoute>? routes,
    FinishedActivity? finished,
    bool clearFinished = false,
  }) => RideRecordingState(
    routeId: clearRoute ? null : (routeId ?? this.routeId),
    routes: routes ?? this.routes,
    finished: clearFinished ? null : (finished ?? this.finished),
    snapshot: snapshot ?? this.snapshot,
    rides: rides ?? this.rides,
    uploads: uploads ?? this.uploads,
    loading: loading ?? this.loading,
    command: command ?? this.command,
    autoPause: autoPause ?? this.autoPause,
    rideType: rideType ?? this.rideType,
    ebike: ebike ?? this.ebike,
    errorCode: clearError ? null : (errorCode ?? this.errorCode),
  );
}
