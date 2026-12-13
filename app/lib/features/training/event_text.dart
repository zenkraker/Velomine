import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/units.dart';
import '../../l10n/generated/app_localizations.dart';

const eventKindIds = ['race', 'sportive', 'tour', 'other'];

String eventKindName(AppLocalizations l10n, String kind) => switch (kind) {
  'race' => l10n.eventKindRace,
  'sportive' => l10n.eventKindSportive,
  'tour' => l10n.eventKindTour,
  _ => l10n.eventKindOther,
};

/// Whole calendar days from [today] to [date]; zero or less once the day has come. The count every wording starts from.
int daysUntil(DateTime date, DateTime today) =>
    DateUtils.dateOnly(date).difference(DateUtils.dateOnly(today)).inDays;

/// "Today", "in 3 days" or "in 3 weeks": how far away an event is, from its date alone.
String daysAway(AppLocalizations l10n, DateTime date, {DateTime? today}) {
  final days = daysUntil(date, today ?? DateTime.now());
  if (days <= 0) return l10n.eventToday;
  if (days < 7) return l10n.eventInDays(days);
  return l10n.eventInWeeks((days / 7).round());
}

/// "in 36 days", or "today": the days to an event, as the list and Home count them.
String daysToGo(AppLocalizations l10n, DateTime date, DateTime today) {
  final days = daysUntil(date, today);
  return days <= 0 ? l10n.eventToday : l10n.eventDaysToGo(days);
}

/// What an event is, as the list writes it: its date, its kind, how far away it is, and the numbers it has (distance,
/// climbing, longest climb, expected time). A past event says no distance away.
String eventMeta(
  AppLocalizations l10n,
  Units units,
  EventResponse event,
  DateTime today,
) {
  final past = event.date.isBefore(today);
  return [
    dateOnly(event.date),
    eventKindName(l10n, event.kind),
    if (!past) daysToGo(l10n, event.date, today),
    if (distanceClimbLine(units, event.distanceM, event.elevationGainM)
        case final covers when covers.isNotEmpty)
      covers,
    if (event.longestClimbM case final climb? when climb > 0)
      l10n.eventLongestClimb(km(units, climb)),
    if (event.expectedTimeS case final time? when time > 0)
      event.expectedTimeSource == 'typed'
          ? l10n.eventExpectedTime(duration(time))
          : l10n.eventExpectedEstimate(duration(time)),
  ].join(' · ');
}

/// "25 Oct": the day and the month, as the design writes a date inside a line.
String _dayMonth(DateTime date) => '${dayNumber(date)} ${monthShort(date)}';

/// Where a prepared event's preparation stands, in one line: its week while it runs, the day it starts, or the weeks
/// left when it was switched on late. Null for an event that is not prepared for, or one that has happened.
String? preparationLine(
  AppLocalizations l10n,
  EventResponse event,
  DateTime today,
) {
  if (!event.prepare || event.date.isBefore(today)) return null;
  final start = event.preparationStart;
  final weeks = event.preparationWeeks;
  if (start == null || weeks == null) return null;
  if (start.isAfter(today)) return l10n.eventPrepStarts(_dayMonth(start));
  // A window shorter than twelve weeks began the day it was switched on: it counts the weeks left.
  if (weeks < 12 || event.preparationWeek == null) {
    final left = (event.date.difference(today).inDays / 7).ceil();
    return l10n.eventPrepWeeksLeft(left < 1 ? 1 : left);
  }
  return l10n.eventPrepStarted(_dayMonth(start), event.preparationWeek!, weeks);
}

/// The events that have not happened yet, then the ones that have, newest first: the server's order, kept.
({List<EventResponse> upcoming, List<EventResponse> past}) splitEvents(
  List<EventResponse> events,
  DateTime today,
) => (
  upcoming: [
    for (final event in events)
      if (!event.date.isBefore(today)) event,
  ],
  past: [
    for (final event in events)
      if (event.date.isBefore(today)) event,
  ],
);

/// "5 h 15", "5h15", "5:15", "5 h", "5" or "5.5" as seconds; null for anything else. A bare number is hours.
double? parseExpectedTime(String text) {
  final clean = text.trim().toLowerCase().replaceAll(',', '.');
  final clock = RegExp(r'^(\d{1,3})\s*(?:h|:)\s*(\d{1,2})?\s*(?:min)?$');
  if (clock.firstMatch(clean) case final match?) {
    final hours = int.parse(match[1]!);
    final minutes = int.tryParse(match[2] ?? '0')!;
    return minutes > 59 ? null : (hours * 3600 + minutes * 60).toDouble();
  }
  final hours = double.tryParse(clean);
  return hours == null || hours < 0 ? null : hours * 3600;
}
