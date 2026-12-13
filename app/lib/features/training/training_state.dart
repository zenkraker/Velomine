import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';
import 'training_setup_state.dart';

/// Training as the page reads it: the plan, the week, what the page shows about the rider's goals, events and values,
/// the plan's two questions while Auto is being set up, and how each load or change went. The shell reads the plan to
/// light Plan, the profile for its switch and Home for its Today card.
class TrainingState {
  const TrainingState({
    this.plan,
    this.weeks = const [],
    this.used,
    this.load = const CommandState.idle(),
    this.week = const CommandState.idle(),
    this.turnOff = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.longTermGoals = const [],
    this.events = const [],
    this.values = const [],
    this.totals,
    this.rides = const {},
    this.page = const CommandState.idle(),
    this.settingUp = false,
    this.form = const TrainingSetupForm(),
    this.save = const CommandState.idle(),
    this.valuesSave = const CommandState.idle(),
    this.messages = const [],
  });

  final TrainingPlanResponse? plan;

  /// This week, and next week as the preview on the week's last day. Empty while Auto is off.
  final List<TrainingWeek> weeks;

  /// What the plan was built from, as the week answered it.
  final TrainingPlanUsed? used;

  final CommandState<TrainingPlanResponse?> load;
  final CommandState<TrainingWeeksResponse?> week;
  final CommandState<TrainingPlanResponse?> turnOff;

  /// The last change to a session: made easy, put back, moved or skipped.
  final CommandState<TrainingWeeksResponse?> action;

  /// The rider's long-term goals, in the server's order.
  final List<LongTermGoalResponse> longTermGoals;

  /// Every event, soonest first; the one that steers the plan carries `steersPlan`.
  final List<EventResponse> events;

  /// The rider's own values: the goals of the analytics endpoint, whatever their period.
  final List<GoalResponse> values;

  /// This week's totals, which the weekly values and the plan's week are read against.
  final PeriodTotals? totals;

  /// The ride of each ridden session, by ride id.
  final Map<String, RideResponse> rides;

  /// Loading what the page shows beside the plan: goals, events, values and this week's totals.
  final CommandState<void> page;

  /// The rider chose Auto and understood: the page asks the plan's two questions before there is a plan.
  final bool settingUp;
  final TrainingSetupForm form;

  /// Building the plan, or changing its days.
  final CommandState<TrainingPlanResponse?> save;

  /// Saving the rider's values.
  final CommandState<void> valuesSave;

  final List<UserMessage> messages;

  /// Whether the rider turned auto training on. An operator's switch is the server's answer, not this one.
  bool get on => plan?.on_ ?? false;

  /// This week, once the server has answered.
  TrainingWeek? get thisWeek => weeks.firstOrNull;

  TrainingState copyWith({
    TrainingPlanResponse? plan,
    List<TrainingWeek>? weeks,
    TrainingPlanUsed? used,
    CommandState<TrainingPlanResponse?>? load,
    CommandState<TrainingWeeksResponse?>? week,
    CommandState<TrainingPlanResponse?>? turnOff,
    CommandState<TrainingWeeksResponse?>? action,
    List<LongTermGoalResponse>? longTermGoals,
    List<EventResponse>? events,
    List<GoalResponse>? values,
    PeriodTotals? totals,
    Map<String, RideResponse>? rides,
    CommandState<void>? page,
    bool? settingUp,
    TrainingSetupForm? form,
    CommandState<TrainingPlanResponse?>? save,
    CommandState<void>? valuesSave,
    List<UserMessage>? messages,
  }) => TrainingState(
    plan: plan ?? this.plan,
    weeks: weeks ?? this.weeks,
    used: used ?? this.used,
    load: load ?? this.load,
    week: week ?? this.week,
    turnOff: turnOff ?? this.turnOff,
    action: action ?? this.action,
    longTermGoals: longTermGoals ?? this.longTermGoals,
    events: events ?? this.events,
    values: values ?? this.values,
    totals: totals ?? this.totals,
    rides: rides ?? this.rides,
    page: page ?? this.page,
    settingUp: settingUp ?? this.settingUp,
    form: form ?? this.form,
    save: save ?? this.save,
    valuesSave: valuesSave ?? this.valuesSave,
    messages: messages ?? this.messages,
  );
}
