import 'package:material_ui/material_ui.dart' show DateUtils;

import '../../core/format.dart';

import '../../l10n/generated/app_localizations.dart';
import 'training_text.dart';

/// The days of the week as the API spells them, in the order the chips show them.
const trainingDayIds = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

String trainingGoalName(AppLocalizations l10n, String? goal) => switch (goal) {
  'aerobic' => l10n.goalAerobic,
  'faster' => l10n.goalFaster,
  'event' => l10n.goalEvent,
  'keep' => l10n.goalKeep,
  _ => l10n.goalFitter,
};

/// "Mon", "Tue": a chip's label, in the language on screen.
String trainingDayShort(AppLocalizations l10n, String day) {
  // 2024-01-01 was a Monday, so the index into the week is the offset from it.
  final date = DateTime(2024, 1, 1 + trainingDayIds.indexOf(day));
  return weekdayAbbr(date, locale: l10n.localeName);
}

/// The long-ride day Velomine picks when the rider leaves it to Velomine: the last free weekend day (Sunday,
/// else Saturday), else the last free day. Null without a free day, which the setup refuses anyway.
String? defaultLongRideDay(Iterable<String> days) {
  for (final day in const ['sunday', 'saturday']) {
    if (days.contains(day)) return day;
  }
  final free = trainingDayIds.where(days.contains).toList();
  return free.isEmpty ? null : free.last;
}

/// The days of the plan in the order the setup shows them.
List<String> orderedDays(Iterable<String> days) =>
    trainingDayIds.where(days.contains).toList();

/// The session a ride might be, in the words the mock-up gives: "Was this your Thursday strong and steady?" A session
/// name is lowercase inside the sentence, as every session name reads there.
String trainingQuestion(AppLocalizations l10n, DateTime day, String name) =>
    l10n.trainingQuestionTitle(weekdayLong(l10n, day), lowerFirst(name));

/// The same session once the rider said the ride was it: "This was your Thursday strong and steady."
String trainingLinked(AppLocalizations l10n, DateTime day, String name) =>
    l10n.trainingLinkedTitle(weekdayLong(l10n, day), lowerFirst(name));

/// "This ride looks like the session planned for yesterday", or tomorrow: the question only ever asks about the day
/// before or after.
String trainingQuestionLine(
  AppLocalizations l10n,
  DateTime day,
  DateTime rideDay,
) => DateUtils.isSameDay(day, rideDay.subtract(const Duration(days: 1)))
    ? l10n.trainingQuestionYesterday
    : l10n.trainingQuestionTomorrow;

/// The score's own kind line, from how it went: praise for a session ridden to plan, and never a complaint.
String sessionScoreKind(AppLocalizations l10n, int score) => switch (score) {
  >= 95 => l10n.sessionKindSpotOn,
  >= 85 => l10n.sessionKindOnPlan,
  >= 70 => l10n.sessionKindClose,
  >= 50 => l10n.sessionKindMost,
  _ => l10n.sessionKindAny,
};
