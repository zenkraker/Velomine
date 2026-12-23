import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/result.dart';
import 'coach_data.dart';
import 'coach_state.dart';

part 'coach_athlete_view_model.g.dart';

/// One athlete: the shared summary, training load, power curve, wellbeing and rides.
@riverpod
class CoachAthleteViewModel extends _$CoachAthleteViewModel {
  /// How far back the training and power cards look.
  static const _days = 90;

  @override
  CoachAthleteState build(String clubId, String userId) {
    Future.microtask(load);
    return const CoachAthleteState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final data = ref.read(coachDataProvider);

    final summaryResult = await data.athlete(clubId, userId);
    if (!ref.mounted) return;
    if (summaryResult case Failed(:final failure)) {
      state = failure.kind == FailureKind.missing
          ? state.copyWith(
              load: state.load.finish(const Ok(null)),
              notFound: true,
            )
          : state.copyWith(load: state.load.finish(summaryResult));
      return;
    }

    final summary = summaryResult.valueOrNull;
    TrainingResponse? training;
    PowerCurveResponse? powerCurve;
    CoachWellbeingResponse? wellbeing;
    CoachPlanResponse? plan;
    List<RideResponse> rides = const [];

    if (summary != null) {
      if (summary.sharesAnalytics) {
        training = (await data.training(clubId, userId, _days)).valueOrNull;
        powerCurve = (await data.powerCurve(clubId, userId, _days)).valueOrNull;
      }
      if (summary.sharesWellbeing) {
        wellbeing = (await data.wellbeing(clubId, userId)).valueOrNull;
      }
      if (summary.sharesRides) {
        rides =
            (await data.rides(clubId, userId)).valueOrNull?.rides ?? const [];
        // No plan is no card: without the coaches grant, or with auto training off, the endpoint answers 404.
        plan = (await data.plan(clubId, userId)).valueOrNull;
      }
    }
    if (!ref.mounted) return;
    state = CoachAthleteState(
      summary: summary,
      training: training,
      powerCurve: powerCurve,
      wellbeing: wellbeing,
      plan: plan,
      rides: rides,
      load: state.load.finish(summaryResult),
    );
  }
}
