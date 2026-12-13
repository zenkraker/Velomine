import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';

/// The numbers My Condition holds; also the field a typed value was refused in.
enum ConditionField {
  ftp,
  criticalPower,
  wPrime,
  weight,
  birthYear,
  maxHeartRate,
  thresholdHeartRate,
}

/// The dates of the rides behind the numbers.
typedef ConditionRides = ({
  DateTime? ftpStart,
  DateTime? maxHeartRate,
  DateTime? thresholdHeartRate,
  Map<String, DateTime> suggestions,
});

/// Everything on Plan › My Condition: the rider's numbers with where they came from, the suggestions a ride made,
/// and the zones in use.
class MyConditionState {
  const MyConditionState({
    this.profile,
    this.zones,
    this.ftpSuggestion,
    this.hasPowerRides = true,
    this.curve,
    this.heartRateSuggestions = const [],
    this.rides = const (
      ftpStart: null,
      maxHeartRate: null,
      thresholdHeartRate: null,
      suggestions: {},
    ),
    this.problem,
    this.load = const CommandState.idle(),
    this.save = const CommandState.idle(),
    this.heartRate = const CommandState.idle(),
    this.criticalPowerSave = const CommandState.idle(),
    this.zonesSave = const CommandState.idle(),
    this.answer = const CommandState.idle(),
    this.messages = const [],
  });

  final ProfileResponse? profile;

  /// The zones in use, for every set, and the heart-rate model they are read against.
  final ZonesResponse? zones;

  /// The FTP the newest ride suggests, and the heart-rate numbers rides suggest; none open is empty.
  final FtpSuggestionResponse? ftpSuggestion;
  final List<HeartRateSuggestionResponse> heartRateSuggestions;

  /// Whether any ride of the last two years has power. True until read, so the page never claims there is none.
  final bool hasPowerRides;

  /// The power curve over the longest range: the fit, and the critical power and W′ the rider set, if any.
  final PowerCurveResponse? curve;

  /// What the rides behind the numbers say: when the ride a test FTP came from started, the local dates of the
  /// rides a measured maximum and threshold came from, and the local date of each ride a suggestion came from
  /// (by ride id). They are the dates in the line under each field.
  final ConditionRides rides;

  /// The field whose typed value the app refused to send, so the view shows why under it.
  final ConditionField? problem;

  final CommandState<ProfileResponse?> load;
  final CommandState<ProfileResponse?> save;

  /// Setting or clearing one heart-rate number.
  final CommandState<ProfileResponse?> heartRate;

  /// Setting or clearing the rider's own critical power and W′.
  final VoidCommand criticalPowerSave;

  /// Saving or resetting the rider's own zone bounds.
  final CommandState<ZonesResponse?> zonesSave;

  /// Using or dismissing a suggestion.
  final VoidCommand answer;
  final List<UserMessage> messages;

  MyConditionState copyWith({
    ProfileResponse? profile,
    ZonesResponse? zones,
    // Not `?? this`: an answered suggestion has to be able to go away.
    FtpSuggestionResponse? ftpSuggestion,
    bool keepFtpSuggestion = true,
    bool? hasPowerRides,
    PowerCurveResponse? curve,
    List<HeartRateSuggestionResponse>? heartRateSuggestions,
    ConditionRides? rides,
    ConditionField? problem,
    bool clearProblem = false,
    CommandState<ProfileResponse?>? load,
    CommandState<ProfileResponse?>? save,
    CommandState<ProfileResponse?>? heartRate,
    VoidCommand? criticalPowerSave,
    CommandState<ZonesResponse?>? zonesSave,
    VoidCommand? answer,
    List<UserMessage>? messages,
  }) => MyConditionState(
    profile: profile ?? this.profile,
    zones: zones ?? this.zones,
    ftpSuggestion: keepFtpSuggestion
        ? ftpSuggestion ?? this.ftpSuggestion
        : ftpSuggestion,
    hasPowerRides: hasPowerRides ?? this.hasPowerRides,
    curve: curve ?? this.curve,
    heartRateSuggestions: heartRateSuggestions ?? this.heartRateSuggestions,
    rides: rides ?? this.rides,
    problem: clearProblem ? null : problem ?? this.problem,
    load: load ?? this.load,
    save: save ?? this.save,
    heartRate: heartRate ?? this.heartRate,
    criticalPowerSave: criticalPowerSave ?? this.criticalPowerSave,
    zonesSave: zonesSave ?? this.zonesSave,
    answer: answer ?? this.answer,
    messages: messages ?? this.messages,
  );
}
