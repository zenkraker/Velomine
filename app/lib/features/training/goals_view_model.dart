import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/command.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'goals_state.dart';
import 'training_data.dart';
import 'training_view_model.dart';

part 'goals_view_model.g.dart';

/// The rider's long-term goals: read when the page opens, the sentence read into chips, and the changes the page makes. A
/// change asks Training to read the plan again, because the goals steer it.
@Riverpod(keepAlive: true)
class GoalsViewModel extends _$GoalsViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;
  int _readGeneration = 0;

  @override
  GoalsState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const GoalsState();
    Future.microtask(load);
    return const GoalsState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(trainingDataProvider).longTermGoals();
    if (!ref.mounted || generation != _loadGeneration) return;
    state = state.copyWith(
      load: state.load.finish(result),
      goals: result.valueOrNull ?? state.goals,
    );
  }

  /// Reads the sentence into chips; an empty sentence clears them.
  Future<void> read(String text) async {
    final sentence = text.trim();
    if (sentence.isEmpty) {
      _clear();
      return;
    }
    final generation = ++_readGeneration;
    state = state.copyWith(reading: state.reading.start());
    final result = await ref
        .read(trainingDataProvider)
        .readGoalSentence(sentence);
    if (!ref.mounted || generation != _readGeneration) return;
    switch (result) {
      case Ok(:final value):
        final reading = value!;
        state = state.copyWith(
          reading: state.reading.finish(result),
          chips: [
            for (final chip in reading.chips)
              GoalChip(
                kind: chip.kind,
                goalId: chip.goalId,
                currentTarget: chip.currentTarget,
                target: chip.newTarget,
              ),
          ],
          conflicts: reading.conflicts,
          couldNotUse: reading.couldNotUse,
        );
      case Failed(:final failure):
        state = state.copyWith(reading: state.reading.finish(result));
        _fail(failure);
    }
  }

  void dropChip(String kind) => state = state.copyWith(
    chips: [
      for (final chip in state.chips)
        if (chip.kind != kind) chip,
    ],
  );

  /// The number the rider typed on a chip, in the server's unit.
  void setChipTarget(String kind, double target) => state = state.copyWith(
    chips: [
      for (final chip in state.chips)
        chip.kind == kind ? chip.withTarget(target) : chip,
    ],
  );

  /// Faster and less time pull apart: keeping the goal drops the note, keeping the time drops the goal as well.
  void resolveConflict(String conflict, {required bool keepGoal}) {
    state = state.copyWith(
      conflicts: [
        for (final c in state.conflicts)
          if (c != conflict) c,
      ],
    );
    if (!keepGoal) dropChip('faster');
  }

  /// Confirms the chips: a new goal is added, an existing one gets its new target. A chip with nothing to change is
  /// skipped.
  Future<void> confirm() async {
    if (state.action.running || state.chips.isEmpty) return;
    state = state.copyWith(action: state.action.start());
    final data = ref.read(trainingDataProvider);
    Result<Object?> result = const Ok(null);
    // A chip that is saved leaves the list, so a retry after a failure never adds it twice.
    for (final chip in [...state.chips]) {
      if (chip.goalId == null) {
        result = await data.addLongTermGoal(chip.kind, chip.target);
      } else if (chip.target != null && chip.target != chip.currentTarget) {
        result = await data.changeLongTermGoal(chip.goalId!, chip.target);
      }
      if (!ref.mounted) return;
      if (result is Failed) break;
      dropChip(chip.kind);
    }
    await _finish(result, clearChips: true);
  }

  /// A new target for a goal that exists: from its Edit target sheet.
  Future<void> setTarget(String id, double target) =>
      _run(() => ref.read(trainingDataProvider).changeLongTermGoal(id, target));

  Future<void> remove(String id) =>
      _run(() => ref.read(trainingDataProvider).removeLongTermGoal(id));

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _clear() {
    _readGeneration++;
    state = state.copyWith(
      reading: const CommandState.idle(),
      chips: const [],
      conflicts: const [],
      couldNotUse: const [],
    );
  }

  Future<void> _run(Future<Result<Object?>> Function() call) async {
    if (state.action.running) return;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    await _finish(result);
  }

  Future<void> _finish(
    Result<Object?> result, {
    bool clearChips = false,
  }) async {
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
    } else if (clearChips) {
      _clear();
    }
    // A goal may have been added before a later one failed: read what the server has.
    await load();
    if (!ref.mounted) return;
    await ref.read(trainingViewModelProvider.notifier).refresh();
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}
