import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/theme.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/card_grid.dart';
import '../../l10n/generated/app_localizations.dart';
import '../training/plan_week.dart';
import '../training/session_day_card.dart';
import '../training/training_kpi.dart';
import '../training/training_text.dart';
import '../training/training_values.dart';

/// An athlete's goals and the event they prepare for, as the tiles their Training page draws, read-only. Nothing when
/// they have neither. The preparation is the share of the event's preparation done, as the athlete reads it.
class CoachKpiStrip extends ConsumerWidget {
  const CoachKpiStrip({super.key, required this.plan});

  final CoachPlanResponse plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final built = plan.builtFor;
    final date = built?.eventDate;
    final name = built?.eventName;
    if (plan.longTermGoals.isEmpty && (name == null || date == null)) {
      return const SizedBox.shrink();
    }
    // The share the athlete's own Events page shows; nothing when the server has no figure yet.
    final percent = built?.eventShareDonePercent.orElse(null);
    return CardGrid(
      key: const Key('coach-kpi'),
      columns: 3,
      tabletColumns: 3,
      children: [
        for (final goal in plan.longTermGoals)
          GoalKpiTile(goal: goal, units: units),
        if (name != null && date != null)
          EventKpiTile(
            name: name,
            percent: percent,
            trailing: eventDays(l10n, date, today),
            line: eventLine(
              l10n,
              percent,
              '${dayNumber(date)} ${monthShort(date)} ${date.year}',
            ),
          ),
      ],
    );
  }
}

/// The athlete's values, with the week's by their plan when they are on Auto. Nothing when they have none.
class CoachValuesCard extends ConsumerWidget {
  const CoachValuesCard({super.key, required this.plan});

  final CoachPlanResponse plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final week = PlanWeek.ofCoach(plan.sessions);
    final byPlan = plan.planOn && !week.isEmpty;
    final rows = <Widget>[
      if (byPlan) _weekByPlan(l10n, units, week),
      for (final period in valuePeriods)
        if (!(byPlan && period == 'week'))
          for (final metric in valueMetrics)
            for (final value in plan.values.where(
              (v) => v.period == period && v.metric == metric,
            ))
              ValueProgressRow(
                key: Key('coach-value-$period-$metric'),
                label: valuePeriodName(l10n, period),
                note: byPlan ? l10n.trainingValueYours : null,
                text: valueProgressText(
                  l10n,
                  units,
                  metric,
                  value.current,
                  value.target,
                ),
                progress: fractionOf(value.current, value.target),
              ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return AppCard(
      key: const Key('coach-values'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          AppText(l10n.trainingValuesTitle, token: TextToken.cardTitle),
          ...rows,
        ],
      ),
    );
  }

  /// The week against the plan: the hours and the rides ridden of the ones the plan asks for.
  Widget _weekByPlan(AppLocalizations l10n, Units units, PlanWeek week) {
    return ValueProgressRow(
      key: const Key('coach-value-plan-week'),
      label: l10n.thisWeek,
      note: l10n.homeWeekByPlan,
      text: [
        valueProgressText(
          l10n,
          units,
          'time',
          week.riddenSeconds,
          week.plannedSeconds,
        ),
        valueProgressText(
          l10n,
          units,
          'rides',
          week.doneCount.toDouble(),
          week.plannedCount.toDouble(),
        ),
      ].join(' · '),
      progress: week.timeFraction,
    );
  }
}

/// This week's sessions, one card each: the day and how it went, its length, its name and what stands out. A session
/// made easy says so, and says why only when the athlete shares wellbeing. Nothing for an athlete on Manual.
class CoachSessionsCard extends ConsumerWidget {
  const CoachSessionsCard({super.key, required this.plan});

  final CoachPlanResponse plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!plan.planOn || plan.sessions.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    return Column(
      key: const Key('coach-sessions'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AppText(l10n.trainingSessionsTitle, token: TextToken.cardTitle),
        CardGrid(
          children: [
            for (final session in plan.sessions)
              _session(context, units, session, today),
          ],
        ),
      ],
    );
  }

  Widget _session(
    BuildContext context,
    Units units,
    CoachPlanSession session,
    DateTime today,
  ) {
    final l10n = context.l10n;
    final distance = session.distanceM.orElse(null);
    final climbing = session.climbingM.orElse(null);
    final reason = session.easyReason.orElse(null);
    final skipReason = session.skipReason == null
        ? null
        : trainingSkipReason(l10n, session.skipReason!);
    final line = switch (session) {
      _ when session.madeEasy.orElse(null) == true =>
        reason == null
            ? l10n.coachMadeEasy
            : l10n.coachMadeEasyBecause(easyReasonText(l10n, reason)),
      CoachPlanSession(state: 'skipped') when skipReason != null => [
        l10n.trainingStateSkipped,
        lowerFirst(skipReason),
      ].join(' · '),
      _ when (distance ?? 0) > 0 => distanceClimbLine(
        units,
        distance,
        climbing,
      ),
      CoachPlanSession(:final riddenMinutes?) => l10n.coachPlanPlannedRidden(
        sessionLength(session.minutes),
        sessionLength(riddenMinutes),
      ),
      _ => null,
    };
    return SessionDayCard(
      key: Key(
        'coach-session-${DateFormat('yyyy-MM-dd').format(session.localDate)}',
      ),
      date: session.localDate,
      today: today,
      state: session.state == 'planned'
          ? null
          : sessionStateWord(l10n, session.state),
      minutes: session.minutes,
      name: trainingText(
        l10n,
        english: session.englishName,
        italian: session.italianName,
      ),
      line: line,
    );
  }
}
