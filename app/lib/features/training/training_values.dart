import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/field_row.dart';
import '../../core/widgets/form_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import 'value_units.dart';
import '../plan/plan_pages.dart';
import 'training_state.dart';
import 'training_text.dart';
import 'training_view_model.dart';

/// The metrics a value counts, in the order the card and the sheet list them.
const valueMetrics = ['time', 'distance', 'elevation', 'rides'];

/// How often a value repeats, in the order the card lists them: a week, a month, a year.
const valuePeriods = ['week', 'month', 'year'];

String valuePeriodName(AppLocalizations l10n, String period) =>
    switch (period) {
      'week' => l10n.thisWeek,
      'month' => l10n.thisMonth,
      _ => l10n.thisYear,
    };

/// One line of the card: what it is against, its words, and how far along it is.
typedef _ValueRow = ({
  String key,
  String label,
  String? note,
  String text,
  double progress,
});

/// Your values: each value with its period and how far the rider is on it. In Manual every value is the rider's and
/// *Edit values* changes them; in Auto the weekly ones are read off the plan ("set by your plan") and only the monthly
/// and yearly ones are the rider's. The word is "value", never "target".
class TrainingValuesCard extends ConsumerWidget {
  const TrainingValuesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final state = ref.watch(trainingViewModelProvider);
    final auto = autoTrainingOf(ref) && state.on;
    final rows = <_ValueRow>[
      if (auto) ..._planRows(l10n, units, state),
      for (final period in valuePeriods)
        if (!(auto && period == 'week'))
          for (final metric in valueMetrics)
            for (final value in state.values.where(
              (v) => v.period == period && v.metric == metric,
            ))
              (
                key: '$period-$metric',
                label: valuePeriodName(l10n, period),
                note: auto ? l10n.trainingValueYours : null,
                text: valueProgressText(
                  l10n,
                  units,
                  metric,
                  value.current,
                  value.target,
                ),
                progress: value.target <= 0
                    ? 0.0
                    : (value.current / value.target).clamp(0.0, 1.0),
              ),
    ];
    // A rider with no value yet is asked for the first one with the accent; one with values changes them quietly.
    final edit = rows.isEmpty
        ? FilledButton(
            key: const Key('training-edit-values'),
            onPressed: () => _edit(context, ref, auto),
            child: AppText(l10n.trainingEditValues),
          )
        : FilledButton.tonal(
            key: const Key('training-edit-values'),
            onPressed: () => _edit(context, ref, auto),
            child: AppText(l10n.trainingEditValues),
          );
    return AppCard(
      key: const Key('training-values'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: AppText(
                  l10n.trainingValuesTitle,
                  token: TextToken.cardTitle,
                ),
              ),
              edit,
            ],
          ),
          if (rows.isEmpty)
            AppText(
              l10n.trainingValuesEmpty,
              key: const Key('training-values-empty'),
              token: TextToken.body,
              color: scheme.onSurfaceVariant,
            ),
          for (final row in rows)
            ValueProgressRow(
              key: Key('training-value-${row.key}'),
              label: row.label,
              note: row.note,
              text: row.text,
              progress: row.progress,
            ),
        ],
      ),
    );
  }

  /// The weekly values of a rider on Auto: the hours and the rides the plan asks for this week, against what the
  /// rider has ridden so far.
  List<_ValueRow> _planRows(
    AppLocalizations l10n,
    Units units,
    TrainingState state,
  ) {
    final totals = state.totals;
    final planned = [
      for (final session
          in state.thisWeek?.sessions ?? const <TrainingWeekSession>[])
        if (session.state != 'skipped') session,
    ];
    if (totals == null || planned.isEmpty) return const [];
    final minutes = planned.fold<int>(0, (sum, s) => sum + s.minutes);
    return [
      for (final (metric, current, target) in [
        ('time', totals.movingS, minutes * 60.0),
        ('rides', totals.rides.toDouble(), planned.length.toDouble()),
      ])
        (
          key: 'plan-$metric',
          label: l10n.thisWeek,
          note: l10n.homeWeekByPlan,
          text: valueProgressText(l10n, units, metric, current, target),
          progress: target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0),
        ),
    ];
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, bool auto) async {
    final changes = await showSheet<Map<ValueSlot, double?>>(
      context,
      builder: (_) => _ValuesSheet(auto: auto),
    );
    if (changes == null || changes.isEmpty) return;
    await ref.read(trainingViewModelProvider.notifier).saveValues(changes);
  }
}

/// One value of a card: what it counts over (a week, a month, a year) with a note beside it, its words, and a bar of how
/// far along it is. The rider's Training page and a coach's view of the athlete draw the same row.
class ValueProgressRow extends StatelessWidget {
  const ValueProgressRow({
    super.key,
    required this.label,
    required this.text,
    required this.progress,
    this.note,
  });

  final String label;
  final String? note;
  final String text;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(child: AppText(label, token: TextToken.bodyStrong)),
            if (note case final note?)
              AppText(
                note,
                token: TextToken.caption,
                color: scheme.onSurfaceVariant,
              ),
          ],
        ),
        AppText(text, token: TextToken.body),
        LinearProgressIndicator(value: progress),
      ],
    );
  }
}

/// The "Your values" sheet: time, distance, climbing and rides for a week, a month and a year (a month and a year only
/// on Auto, where the plan sets the weekly ones). A field left empty is no value. Pops what changed, in SI.
class _ValuesSheet extends ConsumerStatefulWidget {
  const _ValuesSheet({required this.auto});

  final bool auto;

  @override
  ConsumerState<_ValuesSheet> createState() => _ValuesSheetState();
}

class _ValuesSheetState extends ConsumerState<_ValuesSheet> {
  late final Map<ValueSlot, TextEditingController> _fields;
  late final Map<ValueSlot, String> _start;
  final _bad = <ValueSlot>{};

  List<String> get _shown => [
    for (final period in valuePeriods)
      if (!(widget.auto && period == 'week')) period,
  ];

  @override
  void initState() {
    super.initState();
    final units = ref.read(unitsChoiceViewModelProvider);
    final values = ref.read(trainingViewModelProvider).values;
    _fields = {};
    _start = {};
    for (final period in valuePeriods) {
      for (final metric in valueMetrics) {
        final slot = (period: period, metric: metric);
        final found = values
            .where((v) => v.period == period && v.metric == metric)
            .firstOrNull;
        final text = found == null
            ? ''
            : _plain(found.target / goalFactor(units, metric));
        _start[slot] = text;
        _fields[slot] = TextEditingController(text: text)
          ..addListener(() => setState(() {}));
      }
    }
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  static String _plain(double value) =>
      value == value.roundToDouble() ? '${value.toInt()}' : '$value';

  bool get _changed => _fields.entries.any(
    (entry) => entry.value.text.trim() != _start[entry.key],
  );

  void _save() {
    final units = ref.read(unitsChoiceViewModelProvider);
    final changes = <ValueSlot, double?>{};
    final bad = <ValueSlot>{};
    for (final period in _shown) {
      for (final metric in valueMetrics) {
        final slot = (period: period, metric: metric);
        final text = _fields[slot]!.text.trim();
        if (text == _start[slot]) continue;
        if (text.isEmpty) {
          changes[slot] = null;
          continue;
        }
        final typed = double.tryParse(text.replaceAll(',', '.'));
        if (typed == null || typed <= 0) {
          bad.add(slot);
        } else {
          changes[slot] = typed * goalFactor(units, metric);
        }
      }
    }
    setState(
      () => _bad
        ..clear()
        ..addAll(bad),
    );
    if (bad.isEmpty) Navigator.pop(context, changes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final scheme = Theme.of(context).colorScheme;

    Widget field(String period, String metric) {
      final slot = (period: period, metric: metric);
      return AppTextField(
        fieldKey: Key('value-$period-$metric'),
        controller: _fields[slot]!,
        label: metric == 'rides'
            ? l10n.trainingValueRides
            : goalMetricName(l10n, metric),
        suffix: goalUnit(l10n, units, metric),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
        ],
        errorText: _bad.contains(slot) ? l10n.errorValue : null,
      );
    }

    return FormSheet(
      title: l10n.trainingValuesTitle,
      saveKey: const Key('values-save'),
      onSave: _changed ? _save : null,
      children: [
        AppText(
          widget.auto
              ? '${l10n.trainingValuesPlanNote} ${l10n.trainingValuesEmptyHelp}'
              : l10n.trainingValuesEmptyHelp,
          token: TextToken.caption,
          color: scheme.onSurfaceVariant,
        ),
        for (final period in _shown) ...[
          AppText(valuePeriodName(l10n, period), token: TextToken.bodyStrong),
          FieldRow([field(period, 'time'), field(period, 'distance')]),
          FieldRow([field(period, 'elevation'), field(period, 'rides')]),
        ],
      ],
    );
  }
}
