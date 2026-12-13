import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/providers.dart';
import '../../core/result.dart';
import '../training/events_data.dart';
import '../progress/progress_data.dart';
import '../recording/recorder.dart';
import '../recording/recording_providers.dart';
import '../rides/next_data.dart';
import '../rides/rides_data.dart';
import '../rides/rides_view_model.dart';
import '../training/training_data.dart';
import 'home_state.dart';

part 'home_view_model.g.dart';

/// Home: what to ride today and how the rider is doing. Every card reads its own endpoint, all at once, and a card
/// whose answer did not arrive is left out; the page keeps one failure to say so and to retry.
@riverpod
class HomeViewModel extends _$HomeViewModel {
  int _generation = 0;

  @override
  HomeState build() {
    final Recorder? recorder = ref.watch(recorderProvider);
    // The recorder is Android-only: iOS has a Recorder object too, but it answers "unsupported".
    final canRecord =
        recorder != null && defaultTargetPlatform == TargetPlatform.android;
    if (ref.watch(signedInUserIdProvider) == null) {
      return HomeState(canRecord: canRecord, loading: false);
    }
    // An activity uploaded from Home is Home's latest one once the server has read it.
    ref.listen(ridesViewModelProvider.select((s) => s.upload.running), (
      was,
      running,
    ) {
      if (was == true && !running) load();
    });
    Future.microtask(load);
    return HomeState(canRecord: canRecord);
  }

  Future<void> load() async {
    final generation = ++_generation;
    state = state.copyWith(loading: true, clearFailure: true);
    final autoEnabled =
        ref.read(sessionProvider).serverInfo?.autoTrainingEnabled ?? false;
    final progress = ref.read(progressDataProvider);
    final training = ref.read(trainingDataProvider);
    final (
      next,
      goals,
      events,
      values,
      totals,
      rides,
      readiness,
      plan,
    ) = await (
      ref.read(nextDataProvider).next(),
      training.longTermGoals(),
      ref.read(eventsDataProvider).list(),
      progress.goals(),
      progress.totals('week', 12, null),
      ref.read(ridesDataProvider).page(),
      progress.readiness(),
      // The operator's switch first: with auto training off on the server there is no plan to ask for.
      autoEnabled
          ? training.plan()
          : Future.value(const Ok<TrainingPlanResponse?>(null)),
    ).wait;
    if (!ref.mounted || generation != _generation) return;

    final planOn = plan.valueOrNull?.on_ ?? false;
    final week = planOn
        ? (await training.week()).valueOrNull?.weeks.firstOrNull
        : null;
    final latest = rides.valueOrNull?.rides
        .where((ride) => ride.status == 'ready')
        .firstOrNull;
    // The records a ride set are on the ride itself, not in the list.
    final detail = latest == null
        ? null
        : (await ref.read(ridesDataProvider).ride(latest.id)).valueOrNull;
    if (!ref.mounted || generation != _generation) return;

    state = state.copyWith(
      loading: false,
      failure: [
        next,
        goals,
        events,
        values,
        totals,
        rides,
        readiness,
        plan,
      ].map((result) => result.failureOrNull).nonNulls.firstOrNull,
      next: next.valueOrNull,
      goals: goals.valueOrNull,
      events: events.valueOrNull,
      planOn: planOn && week != null,
      week: week,
      values: [
        for (final goal in values.valueOrNull?.goals ?? const <GoalResponse>[])
          if (goal.period == 'week') goal,
      ],
      weeks: totals.valueOrNull?.totals,
      rides: rides.valueOrNull?.rides,
      latest: latest,
      bests: detail?.powerRecords.orElse(const [])?.length ?? 0,
      readiness: readiness.valueOrNull,
    );
  }
}
