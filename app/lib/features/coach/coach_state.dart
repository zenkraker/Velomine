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
    this.notFound = false,
    this.load = const CommandState.idle(),
  });

  final CoachAthleteResponse? summary;
  final TrainingResponse? training;
  final PowerCurveResponse? powerCurve;
  final CoachWellbeingResponse? wellbeing;

  /// This week's auto plan, when the athlete shares rides with their coaches and auto training is on.
  final CoachPlanResponse? plan;
  final List<RideResponse> rides;
  final bool notFound;
  final CommandState<CoachAthleteResponse?> load;
  CoachAthleteState copyWith({
    CoachAthleteResponse? summary,
    TrainingResponse? training,
    PowerCurveResponse? powerCurve,
    CoachWellbeingResponse? wellbeing,
    CoachPlanResponse? plan,
    List<RideResponse>? rides,
    bool? notFound,
    CommandState<CoachAthleteResponse?>? load,
  }) => CoachAthleteState(
    summary: summary ?? this.summary,
    training: training ?? this.training,
    powerCurve: powerCurve ?? this.powerCurve,
    wellbeing: wellbeing ?? this.wellbeing,
    plan: plan ?? this.plan,
    rides: rides ?? this.rides,
    notFound: notFound ?? this.notFound,
    load: load ?? this.load,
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
