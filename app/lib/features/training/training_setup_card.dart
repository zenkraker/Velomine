import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/chip_ground.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/labelled_field.dart';
import '../../core/widgets/section_card.dart';
import '../profile/profile_screen.dart' show weekDayName;
import 'training_goals.dart';
import 'training_setup_state.dart';
import 'training_view_model.dart';

/// The hours the card offers as one tap; anything else is typed.
const _hourChoices = [3, 4, 6, 8];

/// The riding days as chips, and the long-ride day among the chosen ones. [longRideDay] null means "Velomine picks",
/// shown as the day it would pick.
class _DayChips extends StatelessWidget {
  const _DayChips({
    required this.days,
    required this.longRideDay,
    required this.onToggle,
    required this.onLongRide,
    this.problem,
  });

  final Set<String> days;
  final String? longRideDay;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onLongRide;
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = longRideDay ?? defaultLongRideDay(days);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LabelledField(
          label: l10n.trainingRidingDays,
          errorText: problem,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final day in trainingDayIds)
                ChipGround(
                  child: FilterChip(
                    key: Key('setup-day-$day'),
                    label: AppText(trainingDayShort(l10n, day)),
                    selected: days.contains(day),
                    onSelected: (_) => onToggle(day),
                  ),
                ),
            ],
          ),
        ),
        if (days.isNotEmpty)
          LabelledField(
            label: l10n.trainingLongRideDay,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final day in orderedDays(days))
                  ChipGround(
                    child: ChoiceChip(
                      key: Key('setup-long-$day'),
                      label: AppText(weekDayName(l10n, day)),
                      selected: shown == day,
                      onSelected: (_) => onLongRide(day),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Two things for your plan": the hours a week and the riding days, asked on the Training page after the dialog.
/// Build my plan saves them and turns Auto on; Cancel goes back to Manual.
class TrainingSetupCard extends ConsumerStatefulWidget {
  const TrainingSetupCard({super.key});

  @override
  ConsumerState<TrainingSetupCard> createState() => _TrainingSetupCardState();
}

class _TrainingSetupCardState extends ConsumerState<TrainingSetupCard> {
  late final TextEditingController _hours;
  final _birthYear = TextEditingController();

  @override
  void initState() {
    super.initState();
    _hours = TextEditingController(
      text: ref.read(trainingViewModelProvider).form.hours,
    );
    // The field is the view's own; the ViewModel hears every keystroke, because Build my plan validates it.
    _hours.addListener(_hoursChanged);
    _birthYear.addListener(_birthYearChanged);
  }

  void _hoursChanged() =>
      ref.read(trainingViewModelProvider.notifier).setHours(_hours.text);

  void _birthYearChanged() => ref
      .read(trainingViewModelProvider.notifier)
      .setBirthYear(_birthYear.text);

  @override
  void dispose() {
    _hours.removeListener(_hoursChanged);
    _birthYear.removeListener(_birthYearChanged);
    _hours.dispose();
    _birthYear.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(trainingViewModelProvider);
    final notifier = ref.read(trainingViewModelProvider.notifier);
    final form = state.form;
    final saveFailure = state.save.failure;
    return SectionCard(
      key: const Key('training-setup-card'),
      title: l10n.trainingSetupCardTitle,
      description: l10n.trainingSetupCardBody,
      children: [
        LabelledField(
          label: l10n.trainingHoursLabel,
          errorText: form.problem == TrainingSetupProblem.hours
              ? l10n.errorTrainingHours
              : null,
          child: Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final hours in _hourChoices)
                ChipGround(
                  child: ChoiceChip(
                    key: Key('setup-hours-$hours'),
                    label: AppText(l10n.trainingHoursChip(hours)),
                    selected: form.hours == '$hours',
                    onSelected: (_) => _hours.text = '$hours',
                  ),
                ),
            ],
          ),
        ),
        AppTextField(
          fieldKey: const Key('training-hours'),
          controller: _hours,
          label: l10n.trainingHoursType,
          suffix: 'h',
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          maxLength: 2,
        ),
        _DayChips(
          days: form.days,
          longRideDay: form.longRideDay,
          onToggle: notifier.toggleDay,
          onLongRide: notifier.setLongRideDay,
          problem: form.problem == TrainingSetupProblem.days
              ? l10n.errorTrainingDays
              : null,
        ),
        // The plan works from the age: asked only when the account has none.
        if (state.plan?.birthYear == null)
          AppTextField(
            fieldKey: const Key('training-birth-year'),
            controller: _birthYear,
            label: l10n.trainingBirthYear,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 4,
            errorText: form.problem == TrainingSetupProblem.birthYear
                ? l10n.errorTrainingBirthYear
                : null,
          ),
        if (saveFailure != null)
          InlineError(
            failureText(l10n, saveFailure),
            key: const Key('training-setup-error'),
          ),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            TextButton(
              key: const Key('training-setup-cancel'),
              onPressed: state.save.running ? null : notifier.cancelSetup,
              child: AppText(l10n.cancel),
            ),
            FilledButton(
              key: const Key('training-build'),
              onPressed: state.save.running ? null : notifier.buildPlan,
              child: AppText(l10n.trainingBuild),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Change days" from the menu: the riding days and the long-ride day, with the hours the plan already has.
Future<void> showChangeDaysSheet(BuildContext context, WidgetRef ref) =>
    showSheet<void>(context, builder: (_) => const _ChangeDaysSheet());

class _ChangeDaysSheet extends ConsumerStatefulWidget {
  const _ChangeDaysSheet();

  @override
  ConsumerState<_ChangeDaysSheet> createState() => _ChangeDaysSheetState();
}

class _ChangeDaysSheetState extends ConsumerState<_ChangeDaysSheet> {
  late Set<String> _days;
  String? _longRideDay;
  bool _empty = false;

  @override
  void initState() {
    super.initState();
    final plan = ref.read(trainingViewModelProvider).plan;
    _days = {...?plan?.days};
    _longRideDay = plan?.longRideDay;
  }

  Future<void> _save() async {
    if (_days.isEmpty) {
      setState(() => _empty = true);
      return;
    }
    final saved = await ref
        .read(trainingViewModelProvider.notifier)
        .changeDays(_days, _longRideDay);
    if (saved && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final running = ref.watch(
      trainingViewModelProvider.select((s) => s.save.running),
    );
    return FormSheet(
      title: l10n.trainingChangeDays,
      saveKey: const Key('training-change-days-save'),
      onSave: running ? null : _save,
      children: [
        _DayChips(
          days: _days,
          longRideDay: _longRideDay,
          problem: _empty ? l10n.errorTrainingDays : null,
          onToggle: (day) => setState(() {
            _empty = false;
            if (!_days.remove(day)) _days.add(day);
            if (!_days.contains(_longRideDay)) _longRideDay = null;
          }),
          onLongRide: (day) => setState(() => _longRideDay = day),
        ),
      ],
    );
  }
}
