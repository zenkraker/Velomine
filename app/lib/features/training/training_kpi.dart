import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/goal_gauge.dart';
import '../../l10n/generated/app_localizations.dart';
import 'event_text.dart';
import 'training_text.dart';
import 'training_view_model.dart';

/// The event the server says steers the plan (G3), when there is one.
EventResponse? steeringEvent(Iterable<EventResponse> events) =>
    events.where((event) => event.steersPlan).firstOrNull;

/// The events the rider prepares for that have not happened yet, soonest first with the one that steers the plan
/// ahead of them: each is a goal.
List<EventResponse> goalEvents(List<EventResponse> events, DateTime today) {
  final ahead = [
    for (final event in events)
      if (event.prepare && !event.date.isBefore(today)) event,
  ];
  return [
    ...ahead.where((event) => event.steersPlan),
    ...ahead.where((event) => !event.steersPlan),
  ];
}

/// "36 days", "1 day", "today": how far an event is.
String eventDays(AppLocalizations l10n, DateTime date, DateTime today) {
  final days = daysUntil(date, today);
  if (days <= 0) return l10n.eventToday;
  return '$days ${days == 1 ? l10n.dayUnit : l10n.daysUnit}';
}

/// The KPI strip: one gauge tile for each long-term goal and one for the events the rider prepares for. A rider with
/// neither gets one quiet line that leads to Goals.
class TrainingKpiStrip extends ConsumerWidget {
  const TrainingKpiStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final state = ref.watch(trainingViewModelProvider);
    final events = goalEvents(state.events, today);

    if (state.longTermGoals.isEmpty && events.isEmpty) {
      return AppCard(
        key: const Key('training-add-goal'),
        onTap: () => context.push('/training/goals'),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppText(
                l10n.trainingAddGoalLine,
                token: TextToken.body,
                color: scheme.onSurfaceVariant,
              ),
            ),
            AppText(
              l10n.trainingGoalsLink,
              token: TextToken.bodyStrong,
              color: VelomineColors.of(context).accentStrong,
            ),
          ],
        ),
      );
    }
    return CardGrid(
      key: const Key('training-kpi'),
      columns: 3,
      tabletColumns: 3,
      children: [
        for (final goal in state.longTermGoals)
          GoalKpiTile(
            goal: goal,
            units: units,
            onTap: goal.targetValue == null
                ? null
                : () => context.push('/training/goals'),
            onSetTarget: () => context.push('/training/goals'),
          ),
        if (events.isNotEmpty)
          EventKpiTile(
            name: events.first.name,
            percent: events.first.shareDonePercent,
            line: eventLine(
              l10n,
              events.first.shareDonePercent,
              eventDays(l10n, events.first.date, today),
            ),
            more: events.length - 1,
            onTap: () => context.push('/training/events'),
          ),
      ],
    );
  }
}

/// "Preparation 64 % · 36 days", or the days alone when the preparation has no share yet.
String eventLine(AppLocalizations l10n, int? percent, String when) =>
    percent == null ? when : l10n.trainingEventLine(percent, when);

/// One long-term goal as a KPI tile: a goal with a target and a start shows its share of the way as a gauge; one without
/// shows how it has moved in 90 days and, when [onSetTarget] is given, the way to set a target. [onTap] is null where the
/// tile only reads, as on a coach's view of an athlete.
class GoalKpiTile extends StatelessWidget {
  const GoalKpiTile({
    super.key,
    required this.goal,
    required this.units,
    this.onTap,
    this.onSetTarget,
  });

  final LongTermGoalResponse goal;
  final Units units;
  final VoidCallback? onTap;
  final VoidCallback? onSetTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final measure = goalMeasureName(l10n, goal.measure);
    final target = goal.targetValue;
    final percent = goal.percent;
    final String line;
    if (target != null) {
      final range = longTermRange(units, goal.measure, goal.startValue, target);
      line = l10n.trainingGoalRange(measure, range);
    } else {
      line = _trend(l10n, units, goal, measure);
    }
    return AppCard(
      key: Key('training-goal-${goal.kind}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          AppText(goalKindName(l10n, goal.kind), token: TextToken.cardTitle),
          if (target != null && percent != null)
            GoalGauge(
              gaugeKey: Key('training-gauge-${goal.kind}'),
              progress: percent / 100,
            ),
          AppText(
            line,
            key: Key('training-goal-line-${goal.kind}'),
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
          if (target == null && onSetTarget != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CardLink(
                l10n.trainingSetTarget,
                key: Key('training-set-target-${goal.kind}'),
                onPressed: onSetTarget,
              ),
            ),
        ],
      ),
    );
  }

  String _trend(
    AppLocalizations l10n,
    Units units,
    LongTermGoalResponse goal,
    String measure,
  ) {
    final trend = goal.trend90Days;
    if (trend == null) return l10n.trainingGoalNoData(measure);
    if (trend == 0) return l10n.trainingGoalTrendFlat(measure);
    final change = longTermMeasureText(units, goal.measure, trend.abs());
    return trend > 0
        ? l10n.trainingGoalTrendUp(measure, change)
        : l10n.trainingGoalTrendDown(measure, change);
  }
}

/// The event the rider prepares for as a KPI tile: its name, how far its preparation is and when it is. [more] counts
/// the other events that are goals. [trailing] is a word at the end of the name's row, such as "36 days".
class EventKpiTile extends StatelessWidget {
  const EventKpiTile({
    super.key,
    required this.name,
    required this.percent,
    required this.line,
    this.more = 0,
    this.trailing,
    this.onTap,
  });

  final String name;
  final int? percent;
  final String line;
  final int more;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      key: const Key('training-events-tile'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: AppText(name, token: TextToken.cardTitle)),
              if (trailing case final word?)
                AppText(
                  word,
                  key: const Key('training-event-days'),
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
          if (percent case final share?)
            GoalGauge(
              gaugeKey: const Key('training-gauge-event'),
              progress: share / 100,
            ),
          AppText(
            line,
            key: const Key('training-event-line'),
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
          if (more > 0)
            AppText(
              l10n.trainingEventsMore(more),
              key: const Key('training-events-more'),
              token: TextToken.caption,
              color: scheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

/// "Goals →" and "Events →" at the foot: the two settings pages, each with what is in it.
class TrainingFootLinks extends ConsumerWidget {
  const TrainingFootLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final state = ref.watch(trainingViewModelProvider);
    final goals = state.longTermGoals;
    final coming = splitEvents(state.events, today).upcoming;
    return CardGrid(
      children: [
        _link(
          context,
          key: const Key('training-goals-link'),
          title: l10n.trainingGoalsLink,
          line: goals.isEmpty
              ? l10n.trainingGoalsNone
              : l10n.trainingGoalsActive(
                  goals.length,
                  goals.map((goal) => goalKindName(l10n, goal.kind)).join(', '),
                ),
          location: '/training/goals',
        ),
        _link(
          context,
          key: const Key('training-events-link'),
          title: l10n.trainingEventsLink,
          line: coming.isEmpty
              ? l10n.trainingEventsNone
              : coming.take(2).map((event) => event.name).join(' · '),
          location: '/training/events',
        ),
      ],
    );
  }

  Widget _link(
    BuildContext context, {
    required Key key,
    required String title,
    required String line,
    required String location,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      key: key,
      onTap: () => context.push(location),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                AppText(title, token: TextToken.bodyStrong),
                AppText(
                  line,
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          ExcludeSemantics(
            child: Icon(
              Icons.chevron_right,
              size: AppIconSize.medium,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
