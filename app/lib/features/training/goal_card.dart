import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/goal_gauge.dart';
import '../../core/widgets/page_menu.dart';
import 'training_text.dart';

/// One long-term goal: its name, what it measures and where it started, how far along it is as a gauge, the number now
/// against the target, and what is left. A goal with no target offers the suggested one, which the rider can change.
/// *Ride faster* without a power meter has no number to show: it says so and points to Fitness.
class GoalCard extends ConsumerWidget {
  const GoalCard({
    super.key,
    required this.goal,
    required this.units,
    required this.onEditTarget,
    required this.onRemove,
  });

  final LongTermGoalResponse goal;
  final Units units;
  final VoidCallback onEditTarget;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final kind = goal.kind;
    final measure = goalMeasureName(l10n, goal.measure);
    final start = goal.startValue;
    final current = goal.currentValue;
    final target = goal.targetValue;
    final percent = goal.percent;
    final suggestion = goal.suggestedTarget;
    final reached = current != null && target != null && current >= target;

    String text(double value) =>
        longTermMeasureText(units, goal.measure, value);

    return AppCard(
      key: Key('goal-$kind'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: AppText(
                  goalKindName(l10n, kind),
                  token: TextToken.cardTitle,
                ),
              ),
              PageMenu(
                buttonKey: Key('goal-menu-$kind'),
                entries: [
                  PageMenuEntry(
                    key: Key('goal-remove-$kind'),
                    icon: Icons.delete_outline,
                    label: l10n.goalRemove,
                    destructive: true,
                    onSelected: onRemove,
                  ),
                ],
              ),
            ],
          ),
          AppText(
            start == null ? measure : l10n.goalStartedAt(measure, text(start)),
            key: Key('goal-start-$kind'),
            token: TextToken.caption,
            color: muted,
          ),
          if (current == null) ...[
            if (kind == 'faster')
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CardLink(
                  l10n.goalNeedsPowerMeter,
                  key: const Key('goal-needs-power-meter'),
                  onPressed: () => context.push('/progress/fitness'),
                ),
              )
            else
              AppText(
                l10n.trainingGoalNoData(measure),
                token: TextToken.caption,
                color: muted,
              ),
          ] else ...[
            if (target != null && percent != null)
              GoalGauge(
                gaugeKey: Key('goal-gauge-$kind'),
                progress: percent / 100,
              ),
            AppText(
              text(current),
              key: Key('goal-now-$kind'),
              token: TextToken.stat,
            ),
          ],
          if (target != null)
            AppText(
              l10n.goalTargetIs(text(target)),
              key: Key('goal-target-$kind'),
              token: TextToken.caption,
              color: muted,
            ),
          if (current != null && target != null)
            AppText(
              reached
                  ? l10n.goalReached
                  : l10n.goalLeft(text(target - current)),
              key: Key('goal-left-$kind'),
              token: TextToken.body,
            ),
          // The suggestion is Velomine's own guess at a next step, never a promise: the rider changes it or ignores it.
          if (target == null && current != null && suggestion != null)
            AppText(
              l10n.goalSuggestion(
                lowerFirst(measure),
                text(current),
                text(suggestion),
              ),
              key: Key('goal-suggestion-$kind'),
              token: TextToken.body,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton(
              key: Key('goal-edit-$kind'),
              onPressed: onEditTarget,
              child: AppText(
                target == null ? l10n.goalSetTarget : l10n.goalEditTarget,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for a target: [initial] is where it starts and [suggestion] is what Velomine would aim at, shown as help. Returns
/// the target in the server's unit (watts, metres, fitness points), or null when cancelled.
Future<double?> showGoalTargetSheet(
  BuildContext context, {
  required String kind,
  double? initial,
  double? suggestion,
}) => showSheet<double>(
  context,
  builder: (_) =>
      GoalTargetSheet(kind: kind, initial: initial, suggestion: suggestion),
);

class GoalTargetSheet extends ConsumerStatefulWidget {
  const GoalTargetSheet({
    super.key,
    required this.kind,
    this.initial,
    this.suggestion,
  });

  final String kind;
  final double? initial;
  final double? suggestion;

  @override
  ConsumerState<GoalTargetSheet> createState() => _GoalTargetSheetState();
}

class _GoalTargetSheetState extends ConsumerState<GoalTargetSheet> {
  late final String _measure = goalKindMeasure(widget.kind);
  late final _target = TextEditingController(
    text: _typed(widget.initial ?? widget.suggestion),
  );
  late final _start = _target.text.trim();
  bool _bad = false;

  String _typed(double? value) {
    if (value == null) return '';
    final units = ref.read(unitsChoiceViewModelProvider);
    final shown = value / longTermFactor(units, _measure);
    return shown == shown.roundToDouble()
        ? shown.toInt().toString()
        : shown.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    _target.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _submit() {
    final units = ref.read(unitsChoiceViewModelProvider);
    final value = double.tryParse(_target.text.trim().replaceAll(',', '.'));
    if (value == null || value <= 0) {
      setState(() => _bad = true);
      return;
    }
    Navigator.pop(context, value * longTermFactor(units, _measure));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final suggestion = widget.suggestion;
    return FormSheet(
      title: goalKindName(l10n, widget.kind),
      saveKey: const Key('goal-target-save'),
      // A suggestion is offered as the start, so Save is on from the first moment for a goal with no target.
      onSave:
          _target.text.trim().isEmpty ||
              (widget.initial != null && _target.text.trim() == _start)
          ? null
          : _submit,
      children: [
        AppTextField(
          fieldKey: const Key('goal-target-field'),
          controller: _target,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          label: l10n.goalTarget,
          suffix: longTermUnit(units, _measure),
          helper: suggestion == null
              ? null
              : l10n.goalAimFor(
                  longTermMeasureText(units, _measure, suggestion),
                ),
          errorText: _bad ? l10n.errorGoalTarget : null,
          onDone: (_) => _submit(),
        ),
      ],
    );
  }
}
