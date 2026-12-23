import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../rides/detail/ride_series.dart';

class CoachAthletesState {
  const CoachAthletesState({
    this.athletes = const [],
    this.load = const CommandState.idle(),
  });

  final List<CoachAthleteResponse> athletes;
  final CommandState<CoachAthletesResponse?> load;
  CoachAthletesState copyWith({
    List<CoachAthleteResponse>? athletes,
    CommandState<CoachAthletesResponse?>? load,
  }) => CoachAthletesState(
    athletes: athletes ?? this.athletes,
    load: load ?? this.load,
  );
}

class CoachAthleteState {
  const CoachAthleteState({
    this.summary,
    this.training,
    this.powerCurve,
    this.wellbeing,
    this.plan,
    this.rides = const [],
    this.days = 90,
    this.notFound = false,
    this.load = const CommandState.idle(),
    this.range = const CommandState.idle(),
  });

  final CoachAthleteResponse? summary;
  final TrainingResponse? training;
  final PowerCurveResponse? powerCurve;
  final CoachWellbeingResponse? wellbeing;

  /// This week's auto plan, when the athlete shares rides with their coaches and auto training is on.
  final CoachPlanResponse? plan;
  final List<RideResponse> rides;
  final int days;
  final bool notFound;
  final CommandState<CoachAthleteResponse?> load;

  /// Loading a different range for the same athlete.
  final VoidCommand range;
  CoachAthleteState copyWith({
    CoachAthleteResponse? summary,
    bool clearSummary = false,
    TrainingResponse? training,
    bool clearTraining = false,
    PowerCurveResponse? powerCurve,
    bool clearPowerCurve = false,
    CoachWellbeingResponse? wellbeing,
    bool clearWellbeing = false,
    CoachPlanResponse? plan,
    bool clearPlan = false,
    List<RideResponse>? rides,
    int? days,
    bool? notFound,
    CommandState<CoachAthleteResponse?>? load,
    VoidCommand? range,
  }) => CoachAthleteState(
    summary: clearSummary ? null : (summary ?? this.summary),
    training: clearTraining ? null : (training ?? this.training),
    powerCurve: clearPowerCurve ? null : (powerCurve ?? this.powerCurve),
    wellbeing: clearWellbeing ? null : (wellbeing ?? this.wellbeing),
    plan: clearPlan ? null : (plan ?? this.plan),
    rides: rides ?? this.rides,
    days: days ?? this.days,
    notFound: notFound ?? this.notFound,
    load: load ?? this.load,
    range: range ?? this.range,
  );
}

class CoachRideState {
  const CoachRideState({
    this.ride,
    this.laps = const [],
    this.data,
    this.notFound = false,
    this.load = const CommandState.idle(),
  });

  final RideResponse? ride;
  final List<LapResponse> laps;
  final RideSeries? data;
  final bool notFound;
  final CommandState<RideResponse?> load;
  CoachRideState copyWith({
    RideResponse? ride,
    List<LapResponse>? laps,
    RideSeries? data,
    bool? notFound,
    CommandState<RideResponse?>? load,
  }) => CoachRideState(
    ride: ride ?? this.ride,
    laps: laps ?? this.laps,
    data: data ?? this.data,
    notFound: notFound ?? this.notFound,
    load: load ?? this.load,
  );
}
