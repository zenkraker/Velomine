import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';

/// One goal the sentence named, as the rider sees it before confirming: [goalId] is set when the goal exists, and then
/// [target] is the one to change it to. Targets are in watts, metres or fitness points.
class GoalChip {
  const GoalChip({
    required this.kind,
    this.goalId,
    this.currentTarget,
    this.target,
  });

  final String kind;
  final String? goalId;
  final double? currentTarget;
  final double? target;

  GoalChip withTarget(double? target) => GoalChip(
    kind: kind,
    goalId: goalId,
    currentTarget: currentTarget,
    target: target,
  );
}

/// The rider's long-term goals, the sentence being read into chips, and the changes in flight.
class GoalsState {
  const GoalsState({
    this.goals = const [],
    this.load = const CommandState.idle(),
    this.reading = const CommandState.idle(),
    this.chips = const [],
    this.conflicts = const [],
    this.couldNotUse = const [],
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  /// The most goals a rider can keep: one of each kind.
  static const most = 3;

  final List<LongTermGoalResponse> goals;
  final CommandState<List<LongTermGoalResponse>> load;
  final CommandState<GoalSentenceResponse?> reading;

  /// What the sentence was read as, for the rider to confirm.
  final List<GoalChip> chips;

  /// The readings that pull apart and the rider has not chosen between: `faster_less_time`.
  final List<String> conflicts;

  /// The wishes nothing can plan for, as the sentence wrote them.
  final List<String> couldNotUse;
  final VoidCommand action;
  final List<UserMessage> messages;

  bool get full => goals.length >= most;

  GoalsState copyWith({
    List<LongTermGoalResponse>? goals,
    CommandState<List<LongTermGoalResponse>>? load,
    CommandState<GoalSentenceResponse?>? reading,
    List<GoalChip>? chips,
    List<String>? conflicts,
    List<String>? couldNotUse,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => GoalsState(
    goals: goals ?? this.goals,
    load: load ?? this.load,
    reading: reading ?? this.reading,
    chips: chips ?? this.chips,
    conflicts: conflicts ?? this.conflicts,
    couldNotUse: couldNotUse ?? this.couldNotUse,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}
