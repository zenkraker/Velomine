import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';

/// How many periods the totals show: about a quarter of weeks, a year of
/// months, five years.
const periodCounts = {'week': 12, 'month': 12, 'year': 5};

class ProgressFiltersState {
  const ProgressFiltersState({
    this.period = 'week',
    this.discipline,
    this.trainingDays = 90,
    this.powerDays = 90,
  });

  final String period;
  final String? discipline;
  final int trainingDays;
  final int powerDays;

  ProgressFiltersState copyWith({
    String? period,
    String? discipline,
    bool clearDiscipline = false,
    int? trainingDays,
    int? powerDays,
  }) => ProgressFiltersState(
    period: period ?? this.period,
    discipline: clearDiscipline ? null : (discipline ?? this.discipline),
    trainingDays: trainingDays ?? this.trainingDays,
    powerDays: powerDays ?? this.powerDays,
  );
}

class TotalsState {
  const TotalsState({
    this.load = const CommandState.idle(),
    this.year,
    this.week,
    this.goals = const [],
  });

  final CommandState<TotalsResponse?> load;

  /// This year and this week as the strip above the chart reads them; null until read.
  final PeriodTotals? year;
  final PeriodTotals? week;

  /// The rider's own values (week, month and year targets): the chart's dashed line is the one for the period shown.
  final List<GoalResponse> goals;
}

class TrainingState {
  const TrainingState({
    this.load = const CommandState.idle(),
    this.efficiency = const [],
  });

  final CommandState<TrainingResponse?> load;

  /// The mean efficiency factor of each of the last eight weeks that had steady rides, whatever range the page shows.
  final List<EfficiencyWeek> efficiency;
}

class PowerState {
  const PowerState({
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
    this.history = const [],
    this.ftpRideDate,
    this.anyPower,
  });

  final CommandState<PowerCurveResponse?> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  /// The member's own FTP history, newest first: it says where the current FTP came from. Empty
  /// when the history could not be read, and nothing to say is better than a wrong note.
  final List<FtpHistoryEntry> history;

  /// The day of the ride the current FTP came from, when it came from a ride; null otherwise or
  /// while unread.
  final DateTime? ftpRideDate;

  /// Whether any ride in the longest range the server reads (two years) has power, whatever range the page shows;
  /// null while unread or when it could not be read. "No power meter" rests on this, not on the shown range.
  final bool? anyPower;

  PowerState copyWith({
    CommandState<PowerCurveResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
    List<FtpHistoryEntry>? history,
    DateTime? ftpRideDate,
    bool? anyPower,
  }) => PowerState(
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
    history: history ?? this.history,
    ftpRideDate: ftpRideDate ?? this.ftpRideDate,
    anyPower: anyPower ?? this.anyPower,
  );
}

class ReadinessState {
  const ReadinessState({this.load = const CommandState.idle()});

  final CommandState<ReadinessResponse?> load;
}

class WellbeingState {
  const WellbeingState({
    this.today,
    this.checkIns,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final WellbeingResponse? today;
  final CheckInsResponse? checkIns;
  final CommandState<WellbeingResponse?> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  WellbeingState copyWith({
    WellbeingResponse? today,
    CheckInsResponse? checkIns,
    CommandState<WellbeingResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => WellbeingState(
    today: today ?? this.today,
    checkIns: checkIns ?? this.checkIns,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}
