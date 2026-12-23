import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';

import 'units.dart';

/// A number in the language the app is showing (set through `Intl.defaultLocale`): "42.3", "42,3".
/// No grouping separators, so a big distance still reads "1200 km" rather than "1,200 km".
///
/// Every number a member reads goes through this: `toStringAsFixed` always writes a dot, which
/// reads wrong in Italian ("69,7 km").
String decimal(double value, int digits) =>
    NumberFormat(digits == 0 ? '0' : '0.${'0' * digits}').format(value);

const _metresPerMile = 1609.344;
const _feetPerMetre = 3.280839895;
const _poundsPerKg = 2.2046226218;

/// 1609.344: the exact definition of a statute mile. Screens that type or check a
/// length in the member's unit convert with it.
const metresPerMile = _metresPerMile;
const metresPerFoot = 1 / _feetPerMetre;

/// 2.2046226218: the exact definition of a pound, for the weight field.
const poundsPerKg = _poundsPerKg;

/// Distances, durations and speeds for display. The server always sends metres, seconds and metres per second.
/// A distance in the member's unit: a number and its unit, for a card that draws them at different sizes.
({String value, String? unit}) distanceParts(Units units, double? metres) {
  if (metres == null) return (value: '–', unit: null);
  final value = distanceIn(units, metres);
  return (
    value: decimal(value, value >= 100 ? 0 : 1),
    unit: distanceUnit(units),
  );
}

/// The metres in one display unit of distance, 1000 for a kilometre and a mile's for an imperial member: what a value
/// the member types is multiplied by to get the server's metres.
double distanceFactor(Units units) =>
    units == Units.imperial ? metresPerMile : 1000;

/// The metres in one display unit of climb: 1 for a metre, a foot's for an imperial member.
double elevationFactor(Units units) =>
    units == Units.imperial ? metresPerFoot : 1;

/// A distance in the display unit: kilometres, or miles for an imperial member.
double distanceIn(Units units, double metres) =>
    units == Units.imperial ? metres / _metresPerMile : metres / 1000;

/// A distance: "42.3 km" or "26.3 mi".
String km(Units units, double? metres) {
  final parts = distanceParts(units, metres);
  return parts.unit == null ? parts.value : '${parts.value} ${parts.unit}';
}

/// A speed: "28.1 km/h" or "17.5 mph".
String kmh(Units units, double? metresPerSecond) {
  if (metresPerSecond == null) return '–';
  return units == Units.imperial
      ? '${decimal(metresPerSecond * 3600 / _metresPerMile, 1)} mph'
      : '${decimal(metresPerSecond * 3.6, 1)} km/h';
}

/// A height or a climb in metres: "620 m" or "2034 ft". [up] adds the arrow of a climb.
String elevation(Units units, double? metres, {bool up = false}) {
  if (metres == null) return '–';
  final value = units == Units.imperial
      ? '${(metres * _feetPerMetre).round()} ft'
      : '${metres.round()} m';
  return up ? '$value ↑' : value;
}

/// A climb in the display unit: metres, or feet for an imperial member.
double elevationIn(Units units, double metres) =>
    units == Units.imperial ? metres * _feetPerMetre : metres;

/// "48.2 km · 620 m": what a route or a ride covers and climbs, leaving out what is missing or zero.
String distanceClimbLine(Units units, double? distanceM, double? climbingM) => [
  if ((distanceM ?? 0) > 0) km(units, distanceM),
  if ((climbingM ?? 0) > 0) elevation(units, climbingM),
].join(' · ');

/// How far along [current] is of [target], from 0 to 1; 0 when there is no target to reach.
double fractionOf(num current, num target) =>
    target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);

/// The symbol a distance is shown in: "km" or "mi". For strings that put the
/// unit after a number the app builds itself.
String distanceUnit(Units units) => units == Units.imperial ? 'mi' : 'km';

/// The symbol a height is shown in: "m" or "ft".
String elevationUnit(Units units) => units == Units.imperial ? 'ft' : 'm';

/// A weight in kilograms: "72.0 kg" or "158.7 lb".
String weight(Units units, double? kg) => kg == null
    ? '–'
    : units == Units.imperial
    ? '${decimal(kg * _poundsPerKg, 1)} lb'
    : '${decimal(kg, 1)} kg';

/// A short length such as a privacy-zone radius or a trim, kept in metres in the
/// database: "500 m", "0.3 mi". Metres stay readable below a kilometre.
String length(Units units, double? metres) {
  if (metres == null) return '–';
  if (units == Units.imperial) {
    final miles = metres / _metresPerMile;
    return miles >= 0.1
        ? '${decimal(miles, 1)} mi'
        : '${(metres * _feetPerMetre).round()} ft';
  }
  return '${metres.round()} m';
}

String duration(double? seconds) {
  if (seconds == null) return '–';
  final minutes = (seconds / 60).round();
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return h > 0 ? '$h h ${m.toString().padLeft(2, '0')} min' : '$m min';
}

/// A running clock, for the recorder: "7:05" or "1:02:03".
String stopwatch(double? seconds) {
  if (seconds == null) return '–';
  final total = seconds.round().clamp(0, 359999);
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  final mm = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
}

String dateTime(DateTime? value) =>
    value == null ? '–' : DateFormat.yMMMd().add_Hm().format(value.toLocal());

/// A calendar day, as the server sent it: it is a date, not an instant, so it is not moved to the local zone.
String dateOnly(DateTime? value) =>
    value == null ? '–' : DateFormat.yMMMd().format(value);

/// A moment with its weekday, for a log of when something happened: "Tue, Nov 3 14:10".
String weekdayTime(DateTime? value) =>
    value == null ? '–' : DateFormat.MMMEd().add_Hm().format(value.toLocal());

/// When a ride happened, for its card: "Sun 16 Nov · 08:42", or "16 Nov" on a phone.
String rideDate(DateTime? value, {required bool compact}) {
  if (value == null) return '–';
  final local = value.toLocal();
  return compact
      ? DateFormat('d MMM').format(local)
      : '${DateFormat('EEE d MMM').format(local)} · ${DateFormat.Hm().format(local)}';
}

/// A day of the week with its date, for a card that lists days: "Sun 16 Nov".
String weekdayShort(DateTime? value) =>
    value == null ? '–' : DateFormat('EEE d MMM').format(value);

/// The month alone, for the date block of a ride row: "Nov".
String monthShort(DateTime? value) =>
    value == null ? '–' : DateFormat('MMM').format(value);

/// The day of the month alone, for the date block of a ride row: "16".
String dayNumber(DateTime? value) =>
    value == null ? '–' : DateFormat('d').format(value);

/// The day and month: "2 Nov". [locale] only for a caller that must not follow `Intl.defaultLocale`.
String monthDay(DateTime? value, {String? locale}) =>
    value == null ? '–' : DateFormat.MMMd(locale).format(value);

/// The weekday in full: "Thursday".
String weekdayName(DateTime value, {String? locale}) =>
    DateFormat.EEEE(locale).format(value);

/// The weekday in three letters: "Thu".
String weekdayAbbr(DateTime value, {String? locale}) =>
    DateFormat.E(locale).format(value);

/// The month and year in full: "November 2026".
String monthYear(DateTime value) => DateFormat.yMMMM().format(value);

/// The year alone: "2026".
String yearOnly(DateTime value) => DateFormat.y().format(value);

/// A day in full, with its year: "November 2, 2026".
String dateLong(DateTime value, {String? locale}) =>
    DateFormat.yMMMMd(locale).format(value);

/// A day with its weekday, year and clock time: "Mon, Nov 2, 2026 · 07:30".
String weekdayDateTime(DateTime value, {String? locale}) =>
    '${DateFormat.yMMMEd(locale).format(value)} · ${DateFormat.Hm(locale).format(value)}';

/// Whole calendar days from [from] to [to]. Counted in UTC, because the local day the clocks change has 23 or 25 hours.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// How long ago a moment was, for a row that says when it happened: "now", "40 min ago", "2 h ago",
/// "yesterday", and the date itself beyond that ("2 Nov", with its year once a year has passed). The
/// feature puts its own words in front ("asked", "Last used").
///
/// shortcut: the three relative words are the language's here rather than in `l10n`, which this file cannot
/// reach; move them to the `.arb` files once they are listed there.
String relativeTime(AppLocalizations l10n, DateTime? value, {DateTime? now}) {
  if (value == null) return '–';
  final moment = value.toLocal();
  final current = (now ?? DateTime.now()).toLocal();
  // A moment in the future is a plan, not a memory, and reads better as its date.
  if (moment.isAfter(current)) return _relativeDate(moment, current);
  final elapsed = current.difference(moment);
  if (elapsed.inMinutes < 1) return l10n.relativeNow;
  if (elapsed.inMinutes < 60) return l10n.relativeMinutes(elapsed.inMinutes);
  // The calendar day decides "yesterday", not 24 hours: a moment last night is yesterday morning.
  final days = daysBetween(moment, current);
  if (days == 0) return l10n.relativeHours(elapsed.inHours);
  if (days == 1) return l10n.relativeYesterday;
  return _relativeDate(moment, current);
}

/// A moment older than yesterday: its date, with the year once a year has passed.
String _relativeDate(DateTime moment, DateTime current) =>
    current.year == moment.year
    ? DateFormat.MMMd().format(moment)
    : DateFormat.yMMMd().format(moment);

/// A size on disk: "0 B", "12 KB", "3.4 MB", "1.2 GB".
String bytes(num size) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = size.toDouble();
  var unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  return '${decimal(value, unit == 0 || value >= 100 ? 0 : 1)} ${units[unit]}';
}
