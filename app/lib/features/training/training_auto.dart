import 'package:intl/intl.dart' show DateFormat;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/profile_screen.dart' show weekDayName;
import 'training_text.dart';
import 'training_view_model.dart';

/// The one line under a session's name: how far and how much climbing when it carries them, and how hard.
String sessionTargetsLine(
  AppLocalizations l10n,
  Units units,
  TrainingWeekSession session,
) {
  final parts = [
    ?aboutLine(l10n, units, session),
    ?sessionEffort(l10n, session),
  ];
  return parts.isEmpty ? sessionLine(l10n, session) : parts.join(' · ');
}

/// Today (Auto): the session with its length, why it changed when it did, its effort, and the one button a today card
/// has by hand, or a rest day, or the day the plan starts.
class TrainingToday extends ConsumerWidget {
  const TrainingToday({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final state = ref.watch(trainingViewModelProvider);
    final notifier = ref.read(trainingViewModelProvider.notifier);
    final plan = state.plan;
    final session = state.thisWeek?.sessions
        .where((session) => DateUtils.isSameDay(session.localDate, today))
        .firstOrNull;

    final Widget content;
    if (session != null) {
      // Made easy today and not yet ridden: the planned ride can come back.
      final restorable =
          !session.canMakeEasy &&
          session.easyReason != null &&
          session.rideId == null;
      content = Column(
        key: const Key('training-today-session'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              AppBadge(
                l10n.trainingTodayCaption(weekdayLong(l10n, today)),
                tone: AppBadgeTone.good,
              ),
              AppText(
                sessionLength(session.minutes),
                token: TextToken.caption,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          // Why today is not what the plan said this morning: the reason, and where the hard day went.
          if (session.easyReason case final reason?)
            AppText(
              easyLine(l10n, reason, movedTo: session.easyMovedTo),
              key: const Key('training-today-reason'),
              token: TextToken.caption,
              color: VelomineColors.of(context).signal,
            ),
          AppText(sessionName(l10n, session), token: TextToken.stat),
          AppText(
            sessionTargetsLine(l10n, units, session),
            key: const Key('training-today-targets'),
            token: TextToken.body,
            color: scheme.onSurfaceVariant,
          ),
          if (session.canMakeEasy)
            FilledButton.tonal(
              key: const Key('training-make-easy'),
              onPressed: () => notifier.makeEasy(session.id),
              child: AppText(l10n.trainingMakeEasy),
            )
          else if (restorable)
            FilledButton.tonal(
              key: const Key('training-restore'),
              onPressed: () => notifier.backToPlan(session.id),
              child: AppText(l10n.trainingRestorePlanned),
            ),
        ],
      );
    } else if (plan?.lastPlannedFor == null) {
      // The planning has not run yet: say when the first week begins instead of showing a rest day that is not one.
      content = AppText(
        l10n.trainingPlanStarts(
          weekDayName(l10n, plan?.firstDayOfWeek ?? 'monday'),
        ),
        key: const Key('training-plan-starts'),
        token: TextToken.stat,
      );
    } else {
      content = Column(
        key: const Key('training-today-rest'),
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          AppText(l10n.trainingRestDay, token: TextToken.stat),
          AppText(
            l10n.trainingRestDaySentence,
            token: TextToken.body,
            color: scheme.onSurfaceVariant,
          ),
        ],
      );
    }
    return AppCard(key: const Key('training-today'), child: content);
  }
}

/// This week's sessions, one card each: the day and how it went, its length, its name, and what it asks or, once
/// ridden, the ride that ticked it. Each opens the session's page.
class TrainingSessions extends ConsumerWidget {
  const TrainingSessions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final state = ref.watch(trainingViewModelProvider);
    final week = state.thisWeek;
    if (week == null || week.sessions.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('training-this-week'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppText(
                l10n.trainingSessionsTitle,
                token: TextToken.cardTitle,
              ),
            ),
            AppText(
              week.sessions
                  .map((s) => weekdayAbbr(s.localDate, locale: l10n.localeName))
                  .join(' · '),
              token: TextToken.caption,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
        if (week.note case final note?)
          AppText(
            weekNoteText(l10n, note),
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
        CardGrid(
          children: [
            for (final session in week.sessions)
              _card(context, units, session, today),
          ],
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    Units units,
    TrainingWeekSession session,
    DateTime today,
  ) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final day = weekdayLong(l10n, session.localDate);
    final caption = [
      DateUtils.isSameDay(session.localDate, today)
          ? l10n.trainingTodayCaption(day)
          : day,
      ?sessionState(l10n, session),
    ].join(' · ');
    // A ridden session names its ride (the rider's own title, then how far and how high); a planned one, or a ride
    // with none of those, says what it asks.
    final distance = session.rideDistanceM.orElse(null);
    final climbing = session.rideClimbingM.orElse(null);
    final ridden = [
      ?session.rideName.orElse(null)?.trim(),
      if ((distance ?? 0) > 0) km(units, distance),
      if ((climbing ?? 0) > 0) elevation(units, climbing),
    ].where((part) => part.isNotEmpty);
    final line = ridden.isEmpty
        ? sessionTargetsLine(l10n, units, session)
        : ridden.join(' · ');
    return AppCard(
      key: Key(
        'training-day-${DateFormat('yyyy-MM-dd').format(session.localDate)}',
      ),
      onTap: () => context.push('/training/sessions/${session.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: AppText(
                  caption,
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              AppText(
                sessionLength(session.minutes),
                token: TextToken.caption,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          AppText(sessionName(l10n, session), token: TextToken.cardTitle),
          AppText(line, token: TextToken.body, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// What the plan used: the numbers it was built from, and the way to My Condition to add what is missing. Missing data
/// never blocks the plan.
class TrainingUsed extends ConsumerWidget {
  const TrainingUsed({super.key, this.showTitle = false});

  /// The session page names the card; on Training the sentence stands alone.
  final bool showTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final used = ref.watch(trainingViewModelProvider.select((s) => s.used));
    if (used == null) return const SizedBox.shrink();
    final line = usedLine(l10n, units, used);
    // An estimated or missing maximum heart rate is the one number a rider can add to make the targets better.
    final addMax =
        used.maxHeartRate.source_ == 'estimated' ||
        used.maxHeartRate.source_ == 'missing';
    return AppCard(
      key: const Key('training-used'),
      onTap: () => context.push('/condition'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          if (showTitle)
            AppText(l10n.trainingUsedTitle, token: TextToken.cardTitle),
          AppText(
            line ?? l10n.trainingUsedNothing,
            token: TextToken.body,
            color: scheme.onSurfaceVariant,
          ),
          CardLink(
            addMax ? l10n.trainingUsedMaxHeartRate : l10n.navCondition,
            key: const Key('training-used-link'),
            onPressed: () => context.push('/condition'),
          ),
        ],
      ),
    );
  }
}
