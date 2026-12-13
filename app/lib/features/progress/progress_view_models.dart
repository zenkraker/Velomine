import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'progress_data.dart';
import 'progress_state.dart';

part 'progress_view_models.g.dart';

/// The period, discipline and ranges the progress page shows. Kept alive so the
/// choice follows the member between visits.
@Riverpod(keepAlive: true)
class ProgressFiltersViewModel extends _$ProgressFiltersViewModel {
  @override
  ProgressFiltersState build() => const ProgressFiltersState();

  void setPeriod(String value) {
    if (value == state.period) return;
    state = state.copyWith(period: value);
  }

  void setDiscipline(String? value) {
    if (value == state.discipline) return;
    state = state.copyWith(discipline: value, clearDiscipline: value == null);
  }

  void setTrainingDays(int value) {
    if (value == state.trainingDays) return;
    state = state.copyWith(trainingDays: value);
  }

  void setPowerDays(int value) {
    if (value == state.powerDays) return;
    state = state.copyWith(powerDays: value);
  }
}

@Riverpod(keepAlive: true)
class TotalsViewModel extends _$TotalsViewModel {
  int _loadGeneration = 0;

  @override
  TotalsState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const TotalsState();
    ref.watch(
      progressFiltersViewModelProvider.select((f) => (f.period, f.discipline)),
    );
    Future.microtask(load);
    return const TotalsState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = TotalsState(
      load: state.load.start(),
      year: state.year,
      week: state.week,
      goals: state.goals,
    );
    final filters = ref.read(progressFiltersViewModelProvider);
    final data = ref.read(progressDataProvider);
    // The chart, this year and this week above it and the rider's values are read together; only the chart's own
    // answer can fail the page, the rest is left out when it cannot be read.
    final (result, year, week, goals) = await (
      data.totals(
        filters.period,
        periodCounts[filters.period] ?? 12,
        filters.discipline,
      ),
      data.totals('year', 1, filters.discipline),
      data.totals('week', 1, filters.discipline),
      data.goals(),
    ).wait;
    if (!ref.mounted || generation != _loadGeneration) return;
    state = TotalsState(
      load: state.load.finish(result),
      year: year.valueOrNull?.totals.lastOrNull,
      week: week.valueOrNull?.totals.lastOrNull,
      goals: goals.valueOrNull?.goals ?? const [],
    );
  }
}

@Riverpod(keepAlive: true)
class TrainingViewModel extends _$TrainingViewModel {
  /// Eight weeks, the window of the efficiency card.
  static const _efficiencyDays = 56;
  int _loadGeneration = 0;

  @override
  TrainingState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const TrainingState();
    ref.watch(
      progressFiltersViewModelProvider.select(
        (f) => (f.trainingDays, f.discipline),
      ),
    );
    Future.microtask(load);
    return const TrainingState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = TrainingState(
      load: state.load.start(),
      efficiency: state.efficiency,
    );
    final filters = ref.read(progressFiltersViewModelProvider);
    final data = ref.read(progressDataProvider);
    final result = await data.training(
      filters.trainingDays,
      filters.discipline,
    );
    // The efficiency card reads the last eight weeks whatever the range: a shorter range asks for them itself.
    final eightWeeks = filters.trainingDays >= _efficiencyDays
        ? result
        : await data.training(_efficiencyDays, filters.discipline);
    if (!ref.mounted || generation != _loadGeneration) return;
    final window = eightWeeks.valueOrNull;
    state = TrainingState(
      load: state.load.finish(result),
      efficiency: window == null
          ? const []
          : [
              for (final week in window.efficiency)
                // A week starts up to six days before the window and still has rides in it.
                if (!week.weekStart.isBefore(
                  window.to.subtract(const Duration(days: _efficiencyDays + 6)),
                ))
                  week,
            ],
    );
  }
}

@Riverpod(keepAlive: true)
class PowerCurveViewModel extends _$PowerCurveViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;
  List<FtpHistoryEntry> _history = const [];
  bool? _anyPower;

  /// The longest range the server reads, for "does any ride have power".
  static const _longestDays = 730;

  @override
  PowerState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const PowerState();
    ref.watch(progressFiltersViewModelProvider.select((f) => f.powerDays));
    Future.microtask(load);
    return PowerState(history: _history, anyPower: _anyPower);
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    // The curve and the history behind its current FTP are read together, so the card never
    // shows a number before it knows where that number came from.
    final data = ref.read(progressDataProvider);
    final days = ref.read(progressFiltersViewModelProvider).powerDays;
    final (result, history, longest) = await (
      data.powerCurve(days),
      data.ftpHistory(),
      // A shorter range is no answer to "is there a power meter": that is read over the longest one.
      days >= _longestDays ? Future.value(null) : data.powerCurve(_longestDays),
    ).wait;
    if (!ref.mounted || generation != _loadGeneration) return;
    _history = history.valueOrNull?.entries ?? const [];
    _anyPower = (longest ?? result).valueOrNull?.hasPower ?? _anyPower;
    // A test FTP is dated by the ride it came from, which is the day of the effort, not the day the
    // number was accepted. A ride that cannot be read simply has no day.
    final newest = _history.firstOrNull;
    final rideId = newest?.rideId;
    final ftpRideDate = newest?.source_ == 'test' && rideId != null
        ? await data.dateLookup(rideId)
        : null;
    if (!ref.mounted || generation != _loadGeneration) return;
    // Built whole rather than copied, so a load without a test FTP clears the day it named before.
    state = PowerState(
      load: state.load.finish(result),
      action: state.action,
      messages: state.messages,
      history: _history,
      ftpRideDate: ftpRideDate,
      anyPower: _anyPower,
    );
  }

  /// Adopts the suggested FTP. Past TSS stays as it was; zones and new load use
  /// the new value. The history records it as adopted from the estimate.
  Future<void> useFtp(int watts) async {
    if (state.action.running) return;
    state = state.copyWith(action: state.action.start());
    final result = await ref
        .read(progressDataProvider)
        .setFtp(watts, source: 'estimate');
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return;
    }
    ref
      ..invalidate(trainingViewModelProvider)
      ..invalidate(readinessViewModelProvider)
      ..invalidateSelf();
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}

@Riverpod(keepAlive: true)
class ReadinessViewModel extends _$ReadinessViewModel {
  int _loadGeneration = 0;

  @override
  ReadinessState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const ReadinessState();
    }
    Future.microtask(load);
    return const ReadinessState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = ReadinessState(load: state.load.start());
    final result = await ref.read(progressDataProvider).readiness();
    if (!ref.mounted || generation != _loadGeneration) return;
    state = ReadinessState(load: state.load.finish(result));
  }
}

@Riverpod(keepAlive: true)
class WellbeingViewModel extends _$WellbeingViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;

  @override
  WellbeingState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const WellbeingState();
    }
    Future.microtask(load);
    return const WellbeingState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final data = ref.read(progressDataProvider);
    final today = await data.wellbeing();
    if (!ref.mounted || generation != _loadGeneration) return;

    CheckInsResponse? history;
    if (today.valueOrNull?.consented == true) {
      history = (await data.checkIns(30)).valueOrNull;
      if (!ref.mounted || generation != _loadGeneration) return;
    }

    state = WellbeingState(
      today: today.valueOrNull,
      checkIns: history,
      load: state.load.finish(today),
      messages: state.messages,
    );
  }

  /// Accepts the wellbeing terms. Health data is not stored before this.
  Future<bool> consent() =>
      _run(() => ref.read(progressDataProvider).giveConsent());

  /// Stops processing and sharing; the member's history stays until they delete it.
  Future<bool> withdrawConsent() =>
      _run(() => ref.read(progressDataProvider).withdrawConsent());

  Future<bool> saveCheckIn(
    int fatigue,
    int soreness,
    int mood,
    int stress,
    int motivation,
    int sleep,
  ) => _run(
    () => ref
        .read(progressDataProvider)
        .saveCheckIn(
          SaveCheckInRequest(
            fatigue: fatigue,
            soreness: soreness,
            mood: mood,
            stress: stress,
            motivation: motivation,
            sleep: Optional.present(sleep),
          ),
        ),
  );

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  Future<bool> _run(Future<Result<Object?>> Function() call) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    await load();
    ref.invalidate(readinessViewModelProvider);
    return true;
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}
