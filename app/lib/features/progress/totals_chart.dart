import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/widgets/bar_chart.dart';
import '../../l10n/generated/app_localizations.dart';

/// What the totals chart counts: one measure at a time, chosen on the page.
enum TotalsMeasure { distance, time, elevation }

String _periodWord(AppLocalizations l10n, String period) => switch (period) {
  'week' => l10n.periodWordWeek,
  'month' => l10n.periodWordMonth,
  _ => l10n.periodWordYear,
};

/// The short name of a period under its bar: "2 Nov" for a week, "Nov" for a month, "2026" for a year.
String periodLabel(String period, DateTime start) => switch (period) {
  'week' => monthDay(start),
  'month' => monthShort(start),
  _ => yearOnly(start),
};

/// The full name of a period: "2 – 8 Nov 2026", "November 2026", "2026".
String periodTitle(String period, DateTime start, DateTime end) =>
    switch (period) {
      'week' => '${monthDay(start)} – ${dateOnly(end)}',
      'month' => monthYear(start),
      _ => yearOnly(start),
    };

/// The name of a measure as the control offers it.
String totalsMeasureName(AppLocalizations l10n, TotalsMeasure measure) =>
    switch (measure) {
      TotalsMeasure.distance => l10n.statDistance,
      TotalsMeasure.time => l10n.goalMetricTime,
      TotalsMeasure.elevation => l10n.statClimbing,
    };

/// How the chosen measure reads: "69.7 km", "2 h 35 min", "620 m".
String totalsMeasureValue(
  AppLocalizations l10n,
  Units units,
  TotalsMeasure measure,
  PeriodTotals totals,
) => switch (measure) {
  TotalsMeasure.distance => km(units, totals.distanceM),
  TotalsMeasure.time => duration(totals.movingS),
  TotalsMeasure.elevation => elevation(units, totals.elevationGainM),
};

/// A metre, second or climb in the chart's own unit: kilometres and miles, hours, metres and feet.
double _chartUnit(Units units, TotalsMeasure measure, double si) =>
    switch (measure) {
      TotalsMeasure.distance => distanceIn(units, si),
      TotalsMeasure.time => si / 3600,
      TotalsMeasure.elevation => elevationIn(units, si),
    };

/// The period's total in the chart's own unit.
double _measureValue(Units units, TotalsMeasure measure, PeriodTotals totals) =>
    _chartUnit(units, measure, switch (measure) {
      TotalsMeasure.distance => totals.distanceM,
      TotalsMeasure.time => totals.movingS,
      TotalsMeasure.elevation => totals.elevationGainM,
    });

/// What a goal counts, as the server names it, for the measure the chart shows.
String totalsGoalMetric(TotalsMeasure measure) => switch (measure) {
  TotalsMeasure.distance => 'distance',
  TotalsMeasure.time => 'time',
  TotalsMeasure.elevation => 'elevation',
};

/// The rider's value (metres, seconds or a climb) for the measure and the period the chart shows; null when none is set.
double? totalsTarget(
  List<GoalResponse> goals,
  TotalsMeasure measure,
  String period,
) => goals
    .where((g) => g.metric == totalsGoalMetric(measure) && g.period == period)
    .map((g) => g.target)
    .firstOrNull;

/// Today's browser language has no part in it; the chart reads the member's units.
String _measureReading(
  AppLocalizations l10n,
  Units units,
  TotalsMeasure measure,
  double value,
) => switch (measure) {
  TotalsMeasure.distance => km(
    units,
    value * (units == Units.imperial ? metresPerMile : 1000),
  ),
  TotalsMeasure.time => duration(value * 3600),
  TotalsMeasure.elevation => elevation(
    units,
    value / (units == Units.imperial ? metresPerFoot : 1),
  ),
};

/// The dashed line across the bars: the rider's value for the period shown when one is set, otherwise the mean of
/// the periods. [text] names it either way ("Value 150 km", "Average 19.8 km"), in the chart's own unit. Null when
/// there is neither.
({double line, String text})? totalsReference(
  AppLocalizations l10n,
  Units units,
  TotalsMeasure measure,
  List<PeriodTotals> totals,
  double? target,
) {
  if (target != null) {
    final value = _chartUnit(units, measure, target);
    return (
      line: value,
      text: l10n.chartValue(_measureReading(l10n, units, measure, value)),
    );
  }
  if (totals.isEmpty) return null;
  final values = [for (final t in totals) _measureValue(units, measure, t)];
  final mean = values.reduce((a, b) => a + b) / values.length;
  return (
    line: mean,
    text: l10n.chartAverage(_measureReading(l10n, units, measure, mean)),
  );
}

/// The chosen measure per period as bars, oldest on the left, the current period last, the rider's value for the
/// period (or else the mean) as a dashed line.
class TotalsChart extends ConsumerWidget {
  const TotalsChart({
    super.key,
    required this.period,
    required this.totals,
    this.measure = TotalsMeasure.distance,
    this.target,
  });

  final String period;
  final List<PeriodTotals> totals;
  final TotalsMeasure measure;

  /// The rider's value for this measure and period, in metres, seconds or a climb in metres; null when none is set.
  final double? target;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final current = totals.isEmpty ? null : totals.last;
    final values = [for (final t in totals) _measureValue(units, measure, t)];
    final reference = totalsReference(l10n, units, measure, totals, target);
    return BarChart(
      values: values,
      labels: [for (final t in totals) periodLabel(period, t.start)],
      format: (value) => _measureReading(l10n, units, measure, value),
      // The server sends the periods oldest first and the current one last: this chart names it rather
      // than letting the widget assume it.
      currentIndex: totals.isEmpty ? 0 : totals.length - 1,
      // The line says what it is, with its number, where it is read against the bars.
      average: reference?.line,
      averageText: reference?.text,
      semanticLabel: l10n.totalsSemanticsMeasure(
        totalsMeasureName(l10n, measure),
        _periodWord(l10n, period),
        current == null
            ? '–'
            : totalsMeasureValue(l10n, units, measure, current),
      ),
      emptyMessage: l10n.totalsEmpty,
    );
  }
}
