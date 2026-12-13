import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/stat_card.dart';

/// This year's activities, distance, moving time and climbing above the chart. Under each number a wide window says
/// where the week stands: against the rider's value for the week when there is one, else against their value for the
/// year, else just this week's own figure. A phone shows the four numbers alone, two across.
class TotalsStrip extends ConsumerWidget {
  const TotalsStrip({
    super.key,
    required this.year,
    required this.week,
    required this.goals,
  });

  final PeriodTotals year;

  /// This week's totals; null when they could not be read, and the sentences under the numbers go with it.
  final PeriodTotals? week;
  final List<GoalResponse> goals;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    final label = year.start.year;

    double? value(String metric, String period) => goals
        .where((g) => g.metric == metric && g.period == period)
        .map((g) => g.target)
        .firstOrNull;

    /// One card: the metric the server names it by, the figure in each of the three readings.
    Widget card({
      required Key key,
      required String metric,
      required String name,
      required double yearly,
      required double? weekly,
      required String Function(double) read,
      required String Function(double done, double target) ofWeek,
      required String Function(double done) thisWeek,
    }) {
      final weekValue = value(metric, 'week');
      final yearValue = value(metric, 'year');
      return StatCard(
        key: key,
        title: l10n.totalsYearLabel(name, label),
        value: read(yearly),
        compact: !wide,
        sentence: !wide || weekly == null
            ? null
            : weekValue != null
            ? ofWeek(weekly, weekValue)
            : yearValue != null
            ? l10n.totalsKpiYearValue(read(yearValue))
            : thisWeek(weekly),
      );
    }

    final cards = [
      card(
        key: const Key('totals-year-rides'),
        metric: 'rides',
        name: l10n.statRides,
        yearly: year.rides.toDouble(),
        weekly: week?.rides.toDouble(),
        read: (v) => '${v.round()}',
        ofWeek: (done, target) =>
            l10n.totalsKpiRidesOfWeek(done.round(), target.round()),
        thisWeek: (done) => l10n.totalsKpiRidesThisWeek(done.round()),
      ),
      card(
        key: const Key('totals-year-distance'),
        metric: 'distance',
        name: l10n.statDistance,
        yearly: year.distanceM,
        weekly: week?.distanceM,
        read: (v) => km(units, v),
        ofWeek: (done, target) =>
            l10n.totalsKpiOfWeek(km(units, done), km(units, target)),
        thisWeek: (done) => l10n.totalsKpiThisWeek(km(units, done)),
      ),
      card(
        key: const Key('totals-year-time'),
        metric: 'time',
        name: l10n.statMovingTime,
        yearly: year.movingS,
        weekly: week?.movingS,
        read: duration,
        ofWeek: (done, target) =>
            l10n.totalsKpiOfWeek(duration(done), duration(target)),
        thisWeek: (done) => l10n.totalsKpiThisWeek(duration(done)),
      ),
      card(
        key: const Key('totals-year-climbing'),
        metric: 'elevation',
        name: l10n.statClimbing,
        yearly: year.elevationGainM,
        weekly: week?.elevationGainM,
        read: (v) => elevation(units, v),
        ofWeek: (done, target) => l10n.totalsKpiOfWeek(
          elevation(units, done),
          elevation(units, target),
        ),
        thisWeek: (done) => l10n.totalsKpiThisWeek(elevation(units, done)),
      ),
    ];

    if (wide) return CardGrid(columns: 4, tabletColumns: 2, children: cards);
    return Column(
      spacing: AppSpacing.md,
      children: [
        for (var i = 0; i < cards.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: cards[i]),
                Expanded(child: cards[i + 1]),
              ],
            ),
          ),
      ],
    );
  }
}
