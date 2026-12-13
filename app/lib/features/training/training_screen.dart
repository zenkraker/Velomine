import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/segmented_control.dart';
import '../plan/plan_pages.dart';
import 'training_auto.dart';
import 'training_hints.dart';
import 'training_kpi.dart';
import 'training_setup_card.dart';
import 'training_text.dart';
import 'training_values.dart';
import 'training_view_model.dart';

/// Training: "How am I doing on my goals, and what do I do this week?" The goals as a strip of gauges, the rider's own
/// values, and then either their hints (Manual) or the week (Auto). The Manual | Auto switch is in the title row;
/// with auto training off on the server the page is Manual only and has no switch.
class TrainingScreen extends ConsumerStatefulWidget {
  const TrainingScreen({super.key});

  @override
  ConsumerState<TrainingScreen> createState() => _TrainingScreenState();
}

class _TrainingScreenState extends ConsumerState<TrainingScreen> {
  @override
  void initState() {
    super.initState();
    // The plan and the week are the session's; what the page shows beside them is read when it opens.
    Future.microtask(
      () => ref.read(trainingViewModelProvider.notifier).loadPage(),
    );
  }

  /// Auto is experimental: the dialog opens every time it is switched on, and only "I understand" goes on to the
  /// plan's two questions. Cancel stays in Manual.
  Future<void> _chooseAuto() async {
    final l10n = context.l10n;
    final understood = await confirmAction(
      context,
      title: l10n.trainingExperimentalTitle,
      body:
          '${l10n.trainingExperimentalOne}\n\n${l10n.trainingExperimentalTwo}',
      action: l10n.trainingUnderstand,
      key: const Key('training-understand'),
    );
    if (!understood || !mounted) return;
    ref.read(trainingViewModelProvider.notifier).startSetup();
  }

  /// Back to Manual: with a plan that is confirmed (it goes, the past stays); before there is one it is only a
  /// change of mind.
  Future<void> _chooseManual() async {
    final l10n = context.l10n;
    final notifier = ref.read(trainingViewModelProvider.notifier);
    if (!ref.read(trainingViewModelProvider).on) {
      notifier.cancelSetup();
      return;
    }
    final sure = await confirmDestructive(
      context,
      title: l10n.trainingSwitchManualTitle,
      body: l10n.autoTrainingOffBody,
      action: l10n.trainingSwitchManual,
      key: const Key('training-off-confirm'),
    );
    if (!sure || !mounted) return;
    await notifier.turnOff();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(trainingViewModelProvider);
    final notifier = ref.read(trainingViewModelProvider.notifier);
    listenUserMessages(
      ref,
      context,
      trainingViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );
    final available = autoTrainingOf(ref);
    final on = available && state.on;
    final auto = on || (available && state.settingUp);
    final failure =
        state.load.failure ?? state.week.failure ?? state.page.failure;
    final firstLoad =
        (state.plan == null && !state.load.failed) ||
        (state.page.result == null && !state.page.failed) ||
        (on && state.weeks.isEmpty && !state.week.failed);

    return PageScaffold(
      title: l10n.navTraining,
      parent: l10n.navPlan,
      switcher: planSwitcher(context, ref, '/training'),
      subtitle: on
          ? builtForLine(l10n, state.thisWeek?.builtFor.orElse(null)) ??
                l10n.trainingSubtitle
          : l10n.trainingSubtitle,
      primaryAction: available
          ? SegmentedControl<bool>(
              buttonKey: const Key('training-approach'),
              selected: auto,
              segments: [
                ButtonSegment(
                  value: false,
                  label: AppText(l10n.trainingApproachManual),
                ),
                ButtonSegment(
                  value: true,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      AppText(l10n.trainingApproachAuto),
                      AppBadge(l10n.trainingExperimental),
                    ],
                  ),
                ),
              ],
              onChanged: (chosen) {
                if (chosen == auto) return;
                chosen ? _chooseAuto() : _chooseManual();
              },
            )
          : null,
      menu: on
          ? PageMenu(
              buttonKey: const Key('training-menu'),
              entries: [
                PageMenuEntry(
                  key: const Key('training-change-days'),
                  label: l10n.trainingChangeDays,
                  icon: Icons.event_repeat_outlined,
                  onSelected: () => showChangeDaysSheet(context, ref),
                ),
                PageMenuEntry(
                  key: const Key('training-turn-off'),
                  label: l10n.trainingSwitchManual,
                  icon: Icons.power_settings_new,
                  destructive: true,
                  onSelected: _chooseManual,
                ),
              ],
            )
          : null,
      children: [
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            onRetry: () {
              notifier.load();
              notifier.loadPage();
            },
            actionKey: const Key('training-error'),
          )
        else if (firstLoad)
          const LoadingState.rows()
        else ...[
          const TrainingKpiStrip(),
          const TrainingValuesCard(),
          if (on) ...const [
            TrainingToday(),
            TrainingSessions(),
            TrainingUsed(),
          ] else if (auto)
            const TrainingSetupCard()
          else
            const TrainingHints(),
          const TrainingFootLinks(),
        ],
      ],
    );
  }
}
