import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../l10n/generated/app_localizations.dart';
import 'training_kpi.dart';
import 'training_state.dart';
import 'training_text.dart';
import 'training_view_model.dart';

/// What a Manual rider is told, one kind hint at a time: how the week's rides are going, else how far the longest ride
/// is from its goal; and, for the event that steers the plan, one tap to the hours it needs.
class TrainingHints extends ConsumerWidget {
  const TrainingHints({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final state = ref.watch(trainingViewModelProvider);
    final hint = _hint(l10n, units, state, today);
    final aim = _aim(state, today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (hint != null)
          AppCard(
            key: const Key('training-hint'),
            child: AppText(
              hint,
              token: TextToken.body,
              color: scheme.onSurface,
            ),
          ),
        if (aim != null)
          AppCard(
            key: const Key('training-aim'),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(
                  child: AppText(
                    l10n.trainingAim(
                      aim.event.name,
                      aim.hours.weeklyHours,
                      aim.hours.longRideHours,
                    ),
                    token: TextToken.body,
                  ),
                ),
                FilledButton.tonal(
                  key: const Key('training-aim-use'),
                  onPressed: () =>
                      ref.read(trainingViewModelProvider.notifier).saveValues({
                        (period: 'week', metric: 'time'):
                            aim.hours.weeklyHours * 3600.0,
                      }),
                  child: AppText(l10n.trainingAimUse),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// The week's rides against the rider's weekly rides value, else the longest ride against its goal.
  String? _hint(
    AppLocalizations l10n,
    Units units,
    TrainingState state,
    DateTime today,
  ) {
    final rides = state.values
        .where((v) => v.period == 'week' && v.metric == 'rides')
        .firstOrNull;
    final totals = state.totals;
    if (rides != null && totals != null) {
      final done = totals.rides;
      final target = rides.target.round();
      if (done >= target) return l10n.trainingHintRidesDone(done, target);
      final left = DateUtils.dateOnly(totals.end).difference(today).inDays;
      return l10n.trainingHintRides(
        done,
        target,
        l10n.trainingDaysLeft(left < 0 ? 0 : left),
      );
    }
    final longest = state.longTermGoals
        .where((goal) => goal.measure == 'longest_ride')
        .firstOrNull;
    if (longest
        case LongTermGoalResponse(
          currentValue: final now?,
          targetValue: final target?,
        )
        when now < target) {
      return l10n.trainingHintLongest(
        longTermMeasureText(units, longest.measure, now),
        longTermMeasureText(units, longest.measure, target),
      );
    }
    return null;
  }

  /// The event that steers the plan, with the hours it asks for, unless the rider already has a weekly time value
  /// that high.
  ({EventResponse event, ({int longRideHours, int weeklyHours}) hours})? _aim(
    TrainingState state,
    DateTime today,
  ) {
    final event = goalEvents(
      state.events,
      today,
    ).where((event) => event.steersPlan).firstOrNull;
    // The server works the aim out (G5); a whole number of hours, sent in minutes.
    final weeklyMinutes = event?.aimWeeklyMinutes.orElse(null);
    final longRideMinutes = event?.aimLongRideMinutes.orElse(null);
    if (event == null || weeklyMinutes == null || longRideMinutes == null) {
      return null;
    }
    final hours = (
      longRideHours: longRideMinutes ~/ 60,
      weeklyHours: weeklyMinutes ~/ 60,
    );
    final weekly = state.values
        .where((v) => v.period == 'week' && v.metric == 'time')
        .firstOrNull;
    if (weekly != null && weekly.target >= hours.weeklyHours * 3600) {
      return null;
    }
    return (event: event, hours: hours);
  }
}
