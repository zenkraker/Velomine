import '../../core/format.dart';
import '../../core/units.dart';
import '../../l10n/generated/app_localizations.dart';

/// What a value can count, with the factor between what the rider types and the server's SI value. A value is stored in
/// metres, seconds or a count.
double goalFactor(Units units, String metric) => switch (metric) {
  'distance' => distanceFactor(units),
  'elevation' => elevationFactor(units),
  'time' => 3600.0,
  'rides' => 1.0,
  _ => 1.0,
};

String goalMetricName(AppLocalizations l10n, String metric) => switch (metric) {
  'distance' => l10n.goalMetricDistance,
  'elevation' => l10n.goalMetricElevation,
  'time' => l10n.goalMetricTime,
  'rides' => l10n.goalMetricRides,
  _ => metric,
};

String goalUnit(AppLocalizations l10n, Units units, String metric) =>
    switch (metric) {
      'distance' => distanceUnit(units),
      'elevation' => elevationUnit(units),
      'time' => 'h',
      'rides' => l10n.goalUnitRides,
      _ => '',
    };

/// A value (metres, seconds or a count) as the rider reads it.
String goalValue(
  AppLocalizations l10n,
  Units units,
  String metric,
  double value,
) => switch (metric) {
  'distance' => km(units, value),
  'elevation' => elevation(units, value),
  'time' => duration(value),
  'rides' => l10n.goalRideCount(value.round()),
  _ => value.toString(),
};
