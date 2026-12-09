import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/bar_chart.dart';
import '../../core/widgets/figure_grid.dart';
import '../../core/widgets/line_chart.dart';
import '../../core/widgets/range_selector.dart';
import '../../core/widgets/stat_card.dart';

/// Load over a date range: fitness, fatigue and form, the totals behind them and the daily TSS.
class TrainingSummary extends ConsumerWidget {
  const TrainingSummary({
    super.key,
    required this.training,
    required this.days,
    required this.onDays,
  });

  final TrainingResponse training;
  final int days;
  final Future<void> Function(int days) onDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final palette = VelomineColors.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    final latest = training.days.lastOrNull;
    String signed(double value) =>
        value.round() < 0 ? '−${value.round().abs()}' : '${value.round()}';
    final fitnessColor = palette.accentStrong;
    final fatigueColor = palette.series['power']!;
    // One sentence, and only what the chart already shows: the last fitness value against the first.
    final trend = training.days.length < 2
        ? null
        : training.days.last.fitness > training.days.first.fitness
        ? l10n.fitnessTrendRising
        : training.days.last.fitness < training.days.first.fitness
        ? l10n.fitnessTrendFalling
        : null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RangeSelector<int>(
            title: wide ? l10n.fitnessFatigueForm : l10n.fitnessAndForm,
            // The latest day's three numbers: a line under the title on a wide window, three figures on a phone.
            subtitle: wide && latest != null
                ? l10n.fitnessHeadline(
                    signed(latest.fitness),
                    signed(latest.fatigue),
                    signed(latest.form),
                  )
                : null,
            segmentKey: const Key('training-range'),
            segments: [
              ButtonSegment(
                value: 30,
                label: Text(wide ? l10n.range30Days : l10n.range30DaysShort),
              ),
              ButtonSegment(
                value: 90,
                label: Text(wide ? l10n.range90Days : l10n.range90DaysShort),
              ),
              ButtonSegment(
                value: 365,
                label: Text(wide ? l10n.rangeOneYear : l10n.rangeOneYearShort),
              ),
            ],
            selected: days,
            onChanged: onDays,
          ),
          if (!wide && latest != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: FigureGrid(
                columns: 3,
                children: [
                  StatFigure(
                    label: l10n.fitness,
                    value: signed(latest.fitness),
                  ),
                  StatFigure(
                    label: l10n.fatigue,
                    value: signed(latest.fatigue),
                  ),
                  StatFigure(label: l10n.form, value: signed(latest.form)),
                ],
              ),
            ),
          // A caution, not a fault: the week was the same every day, or much heavier than usual.
          if (training.monotonous.orElse(false) ?? false)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: _CautionNote(
                l10n.trainingMonotonous,
                key: const Key('training-monotonous'),
              ),
            ),
          if (training.heavyWeek.orElse(false) ?? false)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: _CautionNote(
                l10n.trainingHeavyWeek,
                key: const Key('training-heavy-week'),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          // The range control above already names the chart; this row says the colours and the dates.
          // One wrap, so a phone puts the dates on their own line instead of running "Form" into
          // "Fatigue".
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _LegendDot(color: fitnessColor, label: l10n.fitness),
              _LegendDot(color: fatigueColor, label: l10n.fatigue),
              _LegendDot(
                color: fitnessColor,
                below: palette.signal,
                label: l10n.form,
              ),
              Text(
                '${monthDay(training.from, locale: locale)} – '
                '${monthDay(training.to, locale: locale)}',
                style: text.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: l10n.fitnessSemantics(
              training.days.isEmpty ? 0 : training.days.last.fitness.round(),
              training.days.isEmpty ? 0 : training.days.last.fatigue.round(),
              training.days.isEmpty ? 0 : training.days.last.form.round(),
            ),
            child: ExcludeSemantics(
              child: FitnessChart(
                paintKey: const Key('fitness-chart'),
                labels: [
                  for (final day in training.days)
                    monthDay(day.date, locale: locale),
                ],
                fitness: [for (final day in training.days) day.fitness],
                fatigue: [for (final day in training.days) day.fatigue],
                form: [for (final day in training.days) day.form],
                // A range with one day or none is said in words, not drawn as bare axes.
                emptyMessage: l10n.dailyLoadEmpty,
              ),
            ),
          ),
          if (trend != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                trend,
                key: const Key('fitness-trend'),
                style: text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

/// The figures under the kit's intensity bars: TSS, TRIMP, activities and distance (four across), or on a phone the
/// kit's two by two grid (TSS, TRIMP, distance and the latest efficiency). The ⓘ opens how the load was counted:
/// TRIMP's method, the heart-rate rides and the hint when TSS could not be counted.
class LoadFigures extends ConsumerWidget {
  const LoadFigures({
    super.key,
    required this.training,
    this.compact = false,
    this.days,
    this.efficiency,
  });

  final TrainingResponse training;

  /// The phone's two by two grid: [days] names the TSS range and [efficiency] is the latest factor.
  final bool compact;
  final int? days;
  final double? efficiency;

  Future<void> _notes(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.loadNotesTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            // TRIMP is Edwards' zone-weighted score; name the method where the number is shown.
            Text(l10n.trimpHelp, key: const Key('training-trimp-note')),
            // Some rides in the range had no power: their effort came from heart rate.
            if ((training.heartRateLoadRides.orElse(0) ?? 0) > 0)
              Text(
                l10n.fitnessHeartRateLoad,
                key: const Key('fitness-heart-rate-note'),
              ),
            if (training.tss == 0 && training.rides > 0)
              Text(
                l10n.trainingLoadHint,
                key: const Key('training-hint'),
                style: text.bodySmall,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final distance = StatFigure(
      label: l10n.statDistance,
      value: km(units, training.distanceM),
      valueKey: const Key('training-distance'),
    );
    final figures = [
      StatFigure(
        label: compact ? l10n.loadTssRange(days ?? 90) : 'TSS',
        value: NumberFormat('#,##0').format(training.tss.round()),
        valueKey: const Key('training-tss'),
      ),
      StatFigure(
        label: l10n.statTrimp,
        value: training.trimp.round().toString(),
        valueKey: const Key('training-trimp'),
      ),
      if (compact) ...[
        distance,
        StatFigure(
          label: l10n.statEfficiencyShort,
          value: efficiency == null ? '–' : decimal(efficiency!, 2),
          valueKey: const Key('training-efficiency'),
        ),
      ] else ...[
        StatFigure(
          label: l10n.statRides,
          value: training.rides.toString(),
          valueKey: const Key('training-rides'),
        ),
        distance,
      ],
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: compact
              ? Column(
                  spacing: AppSpacing.md,
                  children: [
                    for (final row in [figures.take(2), figures.skip(2)])
                      FigureGrid(columns: 2, children: row.toList()),
                  ],
                )
              // Four across when the card is wide enough for "Activities" and "22.0 km"; else two by two.
              : LayoutBuilder(
                  builder: (context, box) => FigureGrid(
                    columns: box.maxWidth >= 420 ? 4 : 2,
                    children: figures,
                  ),
                ),
        ),
        // 48 dp to tap, reachable by keyboard and read as a button.
        IconButton(
          key: const Key('load-notes'),
          tooltip: l10n.loadNotesTitle,
          icon: const Icon(Icons.info_outline),
          onPressed: () => _notes(context),
        ),
      ],
    );
  }
}

/// The daily training load as bars, the latest in the accent colour.
class DailyLoadCard extends StatelessWidget {
  const DailyLoadCard({super.key, required this.training, this.bare = false});

  final TrainingResponse training;

  /// Without its own card and heading, for the phone's combined "Load & intensity" card.
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!bare) Text(l10n.dailyLoad, style: text.titleMedium),
        if (training.days.isNotEmpty)
          Text(
            l10n.dailyLoadPeak(
              training.rides,
              training.days
                  .map((day) => day.tss)
                  .reduce((a, b) => a > b ? a : b)
                  .round(),
            ),
            style: text.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        BarChart(
          paintKey: const Key('tss-chart'),
          values: [for (final day in training.days) day.tss],
          labels: [
            for (final day in training.days) monthDay(day.date, locale: locale),
          ],
          format: (value) => value.round().toString(),
          semanticLabel: l10n.dailyLoadSemantics(training.dayCount),
          emptyMessage: l10n.dailyLoadEmpty,
          currentIndex: training.days.length - 1,
          height: AppProgress.loadChartHeight,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.trainingLoadHelp, style: text.bodySmall),
        if (training.monotony.orElse(null) case final monotony?)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              l10n.trainingStrain(
                NumberFormat('0.00').format(monotony),
                NumberFormat('0').format(training.strain.orElse(0) ?? 0),
              ),
              key: const Key('training-strain'),
              style: text.bodySmall,
            ),
          ),
      ],
    );
    return bare ? body : AppCard(child: body);
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label, this.below});

  final Color color;

  /// The colour of the same series on the other side of the zero line, for bars that change with it.
  final Color? below;
  final String label;

  @override
  Widget build(BuildContext context) {
    final below = this.below;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppChart.legendDotSmall,
          height: AppChart.legendDotSmall,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            // A two-tone series shows both of its colours, top to bottom.
            gradient: below == null
                ? null
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color, below],
                  ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _CautionNote extends StatelessWidget {
  const _CautionNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.tertiary;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.info_outline,
              size: AppLoading.errorIcon,
              color: color,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
