import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/device_time_zone.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/user_message.dart';
import '../progress/events_data.dart';
import '../progress/progress_data.dart';
import '../rides/rides_data.dart';
import 'training_data.dart';
import 'training_goals.dart';
import 'training_setup_state.dart';
import 'training_state.dart';

part 'training_view_model.g.dart';

/// A value of the rider's: how often it repeats (`week`, `month`, `year`) and what it counts.
typedef ValueSlot = ({String period, String metric});

/// The member's Training: the plan and the week for the whole session (the shell reads the plan to light Plan, the
/// profile for its switch, Home for its Today card), and what the Training page shows beside them: goals, events,
/// values, the plan's two questions and the changes it makes. A sign-out rebuilds it empty.
@Riverpod(keepAlive: true)
class TrainingViewModel extends _$TrainingViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;
  int _weekGeneration = 0;
  int _pageGeneration = 0;

  @override
  TrainingState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const TrainingState();
    Future.microtask(load);
    return const TrainingState();
  }

  /// The plan, and then the week it needs: the week endpoint answers 404 while auto training is off.
  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(trainingDataProvider).plan();
    if (!ref.mounted || generation != _loadGeneration) return;
    state = state.copyWith(
      load: state.load.finish(result),
      plan: result.valueOrNull,
    );
    if (result.isOk && state.on) await loadWeek();
  }

  Future<void> loadWeek() async {
    final generation = ++_weekGeneration;
    state = state.copyWith(week: state.week.start());
    final result = await ref.read(trainingDataProvider).week();
    if (!ref.mounted || generation != _weekGeneration) return;
    state = state.copyWith(
      week: state.week.finish(result),
      weeks: result.valueOrNull?.weeks ?? const [],
      used: result.valueOrNull?.used.orElse(null),
    );
    await _loadRides();
  }

  /// What the page shows beside the plan, all at once: a number that did not arrive is left out and the page says so
  /// once, with a retry.
  Future<void> loadPage() async {
    final generation = ++_pageGeneration;
    state = state.copyWith(page: state.page.start());
    final progress = ref.read(progressDataProvider);
    final (goals, events, values, totals) = await (
      ref.read(trainingDataProvider).longTermGoals(),
      ref.read(eventsDataProvider).list(),
      progress.goals(),
      progress.totals('week', 1, null),
    ).wait;
    if (!ref.mounted || generation != _pageGeneration) return;
    final failure = [
      goals,
      events,
      values,
      totals,
    ].map((result) => result.failureOrNull).nonNulls.firstOrNull;
    state = state.copyWith(
      page: state.page.finish(
        failure == null ? const Ok(null) : Failed(failure),
      ),
      longTermGoals: goals.valueOrNull,
      events: events.valueOrNull,
      values: values.valueOrNull?.goals,
      totals: totals.valueOrNull?.totals.lastOrNull,
    );
  }

  /// The ride behind each ridden session, so the week can name it. A ride that did not arrive is just left out.
  Future<void> _loadRides() async {
    final missing = {
      for (final session in state.weeks.expand((week) => week.sessions))
        if (session.rideId case final id? when !state.rides.containsKey(id)) id,
    };
    if (missing.isEmpty) return;
    final data = ref.read(ridesDataProvider);
    final found = await Future.wait([for (final id in missing) data.ride(id)]);
    if (!ref.mounted) return;
    state = state.copyWith(
      rides: {
        ...state.rides,
        for (final ride in found.map((r) => r.valueOrNull).nonNulls)
          ride.id: ride,
      },
    );
  }

  /// "Make today easy" on today's session: the answer is the week as it now stands, so nothing is asked twice.
  Future<void> makeEasy(String sessionId) =>
      _change(() => ref.read(trainingDataProvider).makeEasy(sessionId));

  /// "Restore planned ride", the same day, while nothing has ticked the session.
  Future<void> backToPlan(String sessionId) =>
      _change(() => ref.read(trainingDataProvider).backToPlan(sessionId));

  /// Moves a session to another day left this week.
  Future<void> move(String sessionId, DateTime localDate) =>
      _change(() => ref.read(trainingDataProvider).move(sessionId, localDate));

  /// Skips a session, or the rest of the week after it.
  Future<void> skip(
    String sessionId, {
    String? reason,
    bool restOfWeek = false,
  }) => _change(
    () => ref
        .read(trainingDataProvider)
        .skip(sessionId, reason: reason, restOfWeek: restOfWeek),
  );

  /// One change to a session: the week it answers replaces the one on screen, the "Saved." badge confirms it, and a refusal is said once.
  Future<void> _change(
    Future<Result<TrainingWeeksResponse?>> Function() call,
  ) async {
    if (state.action.running) return;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      mark.hide();
      _fail(failure);
      return;
    }
    if (result.valueOrNull case final changed?) {
      state = state.copyWith(weeks: changed.weeks);
    }
    mark.show();
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );

  // -------------------------------------------------------------------------------------------------------------
  // Auto: from the dialog to the first plan

  /// The rider chose Auto and understood the dialog: the page now asks the plan's two questions.
  void startSetup() => state = state.copyWith(
    settingUp: true,
    form: TrainingSetupForm(
      days: state.plan?.days.toSet() ?? const {},
      hours: state.plan?.hoursPerWeek?.toString() ?? '',
      longRideDay: state.plan?.longRideDay,
    ),
    save: const CommandState.idle(),
  );

  /// Back to Manual, with nothing saved.
  void cancelSetup() => state = state.copyWith(settingUp: false);

  void setHours(String hours) => state = state.copyWith(
    form: state.form.copyWith(hours: hours, clearProblem: true),
  );

  void setBirthYear(String year) => state = state.copyWith(
    form: state.form.copyWith(birthYear: year, clearProblem: true),
  );

  void toggleDay(String day) {
    final days = {...state.form.days};
    if (!days.remove(day)) days.add(day);
    state = state.copyWith(
      form: state.form.copyWith(
        days: days,
        // The long ride cannot stay on a day the rider just turned off.
        clearLongRideDay:
            state.form.longRideDay != null &&
            !days.contains(state.form.longRideDay),
        clearProblem: true,
      ),
    );
  }

  void setLongRideDay(String? day) => state = state.copyWith(
    form: state.form.copyWith(longRideDay: day, clearLongRideDay: day == null),
  );

  /// Saves the two answers and turns Auto on. Returns whether it was saved; a problem stays on the form for the
  /// card to show.
  Future<bool> buildPlan() async {
    if (state.save.running) return false;
    final form = state.form;
    final hours = int.tryParse(form.hours);
    final needsBirthYear = state.plan?.birthYear == null;
    final birthYear = int.tryParse(form.birthYear);
    final problem = form.days.isEmpty
        ? TrainingSetupProblem.days
        : hours == null || hours < 1 || hours > 30
        ? TrainingSetupProblem.hours
        : needsBirthYear &&
              (birthYear == null ||
                  birthYear < 1900 ||
                  birthYear > DateTime.now().year - 10)
        ? TrainingSetupProblem.birthYear
        : null;
    if (problem != null) {
      state = state.copyWith(form: form.copyWith(problem: problem));
      return false;
    }
    final saved = await _save(
      days: form.days,
      hours: hours!,
      longRideDay: form.longRideDay,
      birthYear: needsBirthYear ? birthYear : null,
    );
    if (saved) state = state.copyWith(settingUp: false);
    return saved;
  }

  /// "Change days": the riding days and the long-ride day, with the hours the plan already has.
  Future<bool> changeDays(Set<String> days, String? longRideDay) async {
    final hours = state.plan?.hoursPerWeek;
    if (days.isEmpty || hours == null || state.save.running) return false;
    final saved = await _save(
      days: days,
      hours: hours,
      longRideDay: longRideDay,
    );
    if (!saved && ref.mounted) {
      if (state.save.failure case final failure?) _fail(failure);
    }
    return saved;
  }

  Future<bool> _save({
    required Set<String> days,
    required int hours,
    required String? longRideDay,
    int? birthYear,
  }) async {
    state = state.copyWith(save: state.save.start());
    final plan = state.plan;
    final result = await ref
        .read(trainingDataProvider)
        .save(
          SaveTrainingPlanRequest(
            // The plan follows the rider's goals and event: the server does not need a goal here.
            goal: null,
            maxHeartRate: null,
            days: orderedDays(days),
            hoursPerWeek: hours,
            longRideDay: longRideDay,
            // "I don't know" is on until a number was typed or measured: a typed maximum stays as it is.
            maxHeartRateKnown:
                plan?.maxHeartRateSource != null &&
                plan?.maxHeartRateSource != 'estimate',
            birthYear: birthYear,
            // The browser's own zone, precise; a phone sends its offset and the server maps it.
            timeZone: deviceTimeZone(),
            utcOffsetMinutes: Optional.present(
              DateTime.now().timeZoneOffset.inMinutes,
            ),
          ),
        );
    if (!ref.mounted) return false;
    state = state.copyWith(save: state.save.finish(result));
    if (result case Ok(:final value?)) {
      state = state.copyWith(plan: value);
      if (value.on_) await loadWeek();
      return true;
    }
    return false;
  }

  /// Turns auto training off: today's and later sessions go on the server, the past ones stay.
  Future<bool> turnOff() async {
    if (state.turnOff.running) return false;
    state = state.copyWith(turnOff: state.turnOff.start());
    final result = await ref.read(trainingDataProvider).turnOff();
    if (!ref.mounted) return false;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        plan: value,
        weeks: const [],
        week: const CommandState.idle(),
        turnOff: state.turnOff.finish(result),
        settingUp: false,
      ),
      Failed(:final failure) => state.copyWith(
        turnOff: state.turnOff.finish(result),
        messages: [...state.messages, FailureMessage(_messageId++, failure)],
      ),
    };
    return result.isOk;
  }

  // -------------------------------------------------------------------------------------------------------------
  // The rider's values

  /// Saves what a sheet changed: a number sets or adds the value, null takes it away. The values are read again
  /// afterwards, so the page shows what the server holds. Returns whether every change was saved.
  Future<bool> saveValues(Map<ValueSlot, double?> changes) async {
    if (state.valuesSave.running || changes.isEmpty) return false;
    state = state.copyWith(valuesSave: state.valuesSave.start());
    final progress = ref.read(progressDataProvider);
    Result<void> result = const Ok(null);
    for (final MapEntry(:key, :value) in changes.entries) {
      final existing = state.values
          .where((v) => v.period == key.period && v.metric == key.metric)
          .firstOrNull;
      final Result<Object?> step;
      if (value == null) {
        step = existing == null
            ? const Ok(null)
            : await progress.deleteGoal(existing.id);
      } else if (existing == null) {
        step = await progress.addGoal(
          CreateGoalRequest(
            period: key.period,
            metric: key.metric,
            target: value,
          ),
        );
      } else {
        step = await progress.setTarget(existing.id, value);
      }
      if (step case Failed(:final failure)) {
        result = Failed(failure);
        break;
      }
    }
    if (!ref.mounted) return false;
    final listed = await progress.goals();
    if (!ref.mounted) return false;
    state = state.copyWith(
      valuesSave: state.valuesSave.finish(result),
      values: listed.valueOrNull?.goals,
    );
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );
}
