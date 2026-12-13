import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_heading.dart';
import '../../core/widgets/sentence_box.dart';
import '../../l10n/generated/app_localizations.dart';
import 'events_view_model.dart';
import 'goal_card.dart';
import 'goals_state.dart';
import 'goals_view_model.dart';
import 'training_text.dart';

/// Training › Goals: "What do you want to reach?" The goals the rider keeps, each with where it stands, and one sentence
/// field that turns what they write into goals to confirm. At most three, one of each kind.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  final _sentence = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Goals read when the page opens, so it never shows what was true when the app started.
    Future.microtask(() => ref.read(goalsViewModelProvider.notifier).load());
  }

  @override
  void dispose() {
    _sentence.dispose();
    super.dispose();
  }

  Future<void> _editTarget(LongTermGoalResponse goal) async {
    final target = await showGoalTargetSheet(
      context,
      kind: goal.kind,
      initial: goal.targetValue,
      suggestion: goal.suggestedTarget,
    );
    if (target == null) return;
    await ref.read(goalsViewModelProvider.notifier).setTarget(goal.id, target);
  }

  Future<void> _remove(LongTermGoalResponse goal) async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.goalRemoveTitle,
      body: l10n.goalRemoveBody,
      action: l10n.goalRemove,
      key: const Key('goal-remove-confirm'),
    );
    if (!sure) return;
    await ref.read(goalsViewModelProvider.notifier).remove(goal.id);
  }

  Future<void> _editChip(GoalChip chip) async {
    final target = await showGoalTargetSheet(
      context,
      kind: chip.kind,
      initial: chip.target,
    );
    if (target == null) return;
    ref.read(goalsViewModelProvider.notifier).setChipTarget(chip.kind, target);
  }

  Future<void> _confirm() async {
    await ref.read(goalsViewModelProvider.notifier).confirm();
    if (!mounted) return;
    // What was written is now goals: the field starts empty again, unless something could not be saved.
    if (ref.read(goalsViewModelProvider).chips.isEmpty) _sentence.clear();
  }

  String _chipLabel(AppLocalizations l10n, Units units, GoalChip chip) {
    final name = goalKindName(l10n, chip.kind);
    final measure = goalKindMeasure(chip.kind);
    String text(double value) => longTermMeasureText(units, measure, value);
    final target = chip.target;
    if (target == null) return name;
    return chip.goalId != null && chip.currentTarget != null
        ? l10n.goalChipChange(name, text(chip.currentTarget!), text(target))
        : l10n.goalChipTarget(name, text(target));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(goalsViewModelProvider);
    final notifier = ref.read(goalsViewModelProvider.notifier);
    final units = ref.watch(unitsChoiceViewModelProvider);
    listenUserMessages(
      ref,
      context,
      goalsViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    final failure = state.load.failure;
    final firstLoad = state.load.running && state.goals.isEmpty;
    return PageScaffold(
      title: l10n.navGoals,
      parent: l10n.navTraining,
      subtitle: l10n.goalsSubtitle,
      onBack: () => context.canPop() ? context.pop() : context.go('/training'),
      children: [
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            onRetry: notifier.load,
            actionKey: const Key('goals-error'),
          )
        else if (firstLoad)
          const LoadingState.rows(key: Key('goals-loading'))
        else ...[
          SectionHeading(
            title: l10n.goalsYours,
            action: AppText(
              l10n.goalsCount(state.goals.length),
              key: const Key('goals-count'),
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (state.goals.isEmpty)
            EmptyState(
              key: const Key('no-goals'),
              message: l10n.goalsNone,
              icon: Icons.flag_outlined,
            )
          else
            CardGrid(
              columns: 3,
              tabletColumns: 2,
              children: [
                for (final goal in state.goals)
                  GoalCard(
                    goal: goal,
                    units: units,
                    onEditTarget: () => _editTarget(goal),
                    onRemove: () => _remove(goal),
                  ),
              ],
            ),
          SectionHeading(title: l10n.goalsAddTitle),
          AppText(
            state.full
                ? l10n.goalsFull(GoalsState.most)
                : l10n.goalsSlotsLeft(GoalsState.most - state.goals.length),
            key: const Key('goals-slots'),
            token: TextToken.body,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          SentenceBox(
            fieldKey: const Key('goal-sentence'),
            sendKey: const Key('goal-sentence-send'),
            controller: _sentence,
            label: l10n.goalsSentenceLabel,
            hint: l10n.goalsSentenceHint,
            sendTooltip: l10n.goalsSentenceSend,
            reading: state.reading.running,
            onRead: notifier.read,
            chips: [
              for (final chip in state.chips)
                (
                  key: Key('goal-chip-${chip.kind}'),
                  label: _chipLabel(l10n, units, chip),
                  onDeleted: () => notifier.dropChip(chip.kind),
                  onTap: () => _editChip(chip),
                ),
            ],
            conflicts: [
              for (final conflict in state.conflicts)
                (
                  key: Key('goal-conflict-$conflict'),
                  note: l10n.goalsConflict,
                  choices: [
                    (
                      key: const Key('goal-keep-faster'),
                      label: goalKindName(l10n, 'faster'),
                      onPressed: () =>
                          notifier.resolveConflict(conflict, keepGoal: true),
                    ),
                    (
                      key: const Key('goal-keep-less-time'),
                      label: l10n.goalsLessTime,
                      onPressed: () =>
                          notifier.resolveConflict(conflict, keepGoal: false),
                    ),
                  ],
                ),
            ],
            notes: [
              if (state.couldNotUse.isNotEmpty)
                (
                  key: const Key('goal-could-not-use'),
                  text: l10n.goalsCouldNotUse(state.couldNotUse.join(', ')),
                ),
            ],
          ),
          if (state.chips.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const Key('goals-add'),
                onPressed: state.action.running ? null : _confirm,
                icon: const Icon(Icons.add),
                label: AppText(l10n.goalsAddButton),
              ),
            ),
          const GoalsEventLink(),
        ],
      ],
    );
  }
}

/// The way to Events: the event that is a goal and shapes the week, or what Events is for.
class GoalsEventLink extends ConsumerWidget {
  const GoalsEventLink({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final steering = ref
        .watch(eventsViewModelProvider)
        .events
        .where((event) => event.steersPlan && !event.date.isBefore(today))
        .firstOrNull;
    return AppCard(
      key: const Key('goals-events-link'),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: AppText(
              steering == null
                  ? l10n.goalsEventsHelp
                  : l10n.goalsEventShapes(
                      steering.name,
                      dateOnly(steering.date),
                    ),
              token: TextToken.body,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          CardLink(
            l10n.trainingEventsLink,
            key: const Key('goals-events-open'),
            onPressed: () => context.push('/training/events'),
          ),
        ],
      ),
    );
  }
}
