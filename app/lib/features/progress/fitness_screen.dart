import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/heart_rate_note_card.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import 'efficiency_card.dart';
import 'intensity_card.dart';
import 'progress_filter_sheet.dart';
import 'progress_tabs.dart';
import 'progress_view_models.dart';
import 'load_intensity_card.dart';
import 'training_summary.dart';

/// Progress → Fitness answers "Is my fitness going up?": one chart of fitness, fatigue and form, and
/// under it what drives them.
class FitnessScreen extends ConsumerWidget {
  const FitnessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(progressFiltersViewModelProvider);
    final training = ref.watch(trainingViewModelProvider);
    final heartRate = ref.watch(heartRateSuggestionViewModelProvider);
    final failure = training.load.failure;

    return PageScaffold(
      switcher: progressSwitcher(context, '/progress/fitness'),
      title: l10n.fitness,
      parent: l10n.navProgress,
      primaryAction: sportMenu(context, ref, filters.discipline),
      // The sub-pages draw no sport chips, so the filter is the menu's one entry, as on Power and Totals.
      menu: PageMenu(
        buttonKey: const Key('fitness-actions'),
        badge: filters.discipline != null,
        entries: [
          PageMenuEntry(
            key: const Key('fitness-filter'),
            icon: Icons.filter_list,
            label: l10n.progressFilterTitle,
            onSelected: () => showProgressFilterSheet(context),
          ),
        ],
      ),
      children: [
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            onRetry: ref.read(trainingViewModelProvider.notifier).load,
            actionKey: const Key('fitness-error'),
          ),
        // A heart-rate number a ride beat is a question about the numbers below, answered here.
        for (final suggestion in heartRate.suggestions)
          HeartRateNoteCard(
            kind: suggestion.kind,
            bpm: suggestion.bpm,
            currentBpm: suggestion.kind == 'max'
                ? heartRate.profile?.maxHeartRate
                : heartRate.profile?.thresholdHeartRate.orElse(null),
            suggestionId: suggestion.id,
            busy: heartRate.action.running,
            onAccept: ref
                .read(heartRateSuggestionViewModelProvider.notifier)
                .accept,
            onDismiss: ref
                .read(heartRateSuggestionViewModelProvider.notifier)
                .dismiss,
          ),
        // The first load: the page is not blank while the numbers arrive.
        if (training.load.running && training.load.value == null)
          const LoadingState(key: Key('fitness-loading')),
        if (training.load.value case final data?) ...[
          // The chart on its own, then what drives it: daily load beside the intensity split, and the
          // load's totals beside the efficiency, as the mock-up draws them.
          TrainingSummary(
            training: data,
            days: filters.trainingDays,
            onDays: (days) async => ref
                .read(progressFiltersViewModelProvider.notifier)
                .setTrainingDays(days),
          ),
          // The kit's wide page has three equal cards; a phone has one "Load & intensity" card with a switch
          // and the figures under it, so two cards in all.
          if (MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth)
            LoadIntensityCard(
              training: data,
              days: filters.trainingDays,
              efficiency: data.efficiency.isEmpty
                  ? null
                  : data.efficiency.last.efficiencyFactor,
            )
          else
            CardGrid(
              columns: 3,
              tabletColumns: 2,
              children: [
                DailyLoadCard(training: data),
                if (data.intensity case final intensity?)
                  IntensityCard(
                    intensity: intensity,
                    weeks: data.intensityWeeks,
                    title: l10n.intensityLoadTitle(filters.trainingDays),
                    footer: LoadFigures(training: data),
                  )
                else
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [
                        AppText(
                          l10n.intensityLoadTitle(filters.trainingDays),
                          token: TextToken.cardTitle,
                        ),
                        LoadFigures(training: data),
                      ],
                    ),
                  ),
                EfficiencyCard(weeks: data.efficiency),
              ],
            ),
        ],
      ],
    );
  }
}
