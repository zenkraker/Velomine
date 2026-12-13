import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/clock.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/stat_card.dart';
import '../goals/goals.dart';
import '../rides/home_tabs.dart';
import '../rides/ride_title.dart';
import '../rides/rides_view_model.dart';
import '../rides/upload_action.dart';
import '../training/training_text.dart';
import 'home_view_model.dart';
import 'home_state.dart';

/// Home: where Velomine opens. What to ride today, then how the rider is doing, each card leading to its page.
/// Information only: the cards hold no buttons of their own, the page's one action is in its header.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(homeViewModelProvider);
    final vm = ref.read(homeViewModelProvider.notifier);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    // An upload started here says why it failed here.
    listenUserMessages(
      ref,
      context,
      ridesViewModelProvider.select((s) => s.messages),
      ref.read(ridesViewModelProvider.notifier).messageShown,
    );

    final recent = _latest(context, s, wide);
    final goal = _goal(context, ref, s, compact: !wide);
    final week = _week(context, ref, s, compact: !wide);
    final readiness = _readiness(context, s, compact: !wide);
    final event = _nextEvent(context, ref, s);
    return PageScaffold(
      switcher: homeSwitcher(context, '/home'),
      parent: l10n.navHome,
      title: l10n.navHome,
      // The phone's first visit keeps its one action in the welcome card, as the design draws it.
      primaryAction: s.canRecord
          ? (s.firstVisit && !wide ? null : _recordButton(context))
          : UploadAction(onOpenImport: (id) => _openImport(context, id)),
      refresh: vm.load,
      children: [
        if (s.loading && s.rides == null && s.failure == null)
          const LoadingState.rows(),
        if (s.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            onRetry: vm.load,
            actionKey: const Key('home-error'),
          ),
        if (!s.loading || s.rides != null) ...[
          _section(context, l10n.homeToday, _today(context, ref, s)),
          if (s.firstVisit) ...[
            _section(context, l10n.homeGetStarted, _welcome(context, ref, s)),
            _section(
              context,
              l10n.navPlan,
              goal ?? _addGoal(context, compact: !wide),
            ),
          ] else if (wide) ...[
            if (goal != null || week != null)
              _section(
                context,
                l10n.navPlan,
                CardGrid(children: [?goal, ?week]),
              ),
            if (recent != null || readiness != null)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    Expanded(
                      child: recent == null
                          ? const SizedBox.shrink()
                          : _section(
                              context,
                              l10n.homeRecent,
                              recent,
                              fill: true,
                            ),
                    ),
                    Expanded(
                      child: readiness == null
                          ? const SizedBox.shrink()
                          : _section(
                              context,
                              l10n.readiness,
                              readiness,
                              fill: true,
                            ),
                    ),
                  ],
                ),
              ),
          ] else ...[
            if (recent != null) _section(context, l10n.homeRecent, recent),
            if (goal != null || week != null)
              _section(
                context,
                l10n.navPlan,
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      if (goal != null) Expanded(child: goal),
                      if (week != null) Expanded(child: week),
                    ],
                  ),
                ),
              ),
            if (readiness != null) _section(context, l10n.readiness, readiness),
          ],
          if (!s.firstVisit && event != null)
            _section(context, l10n.homeEvents, event),
          if (!s.firstVisit)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                CardLink(
                  l10n.homeAllActivities,
                  key: const Key('home-all-activities'),
                  onPressed: () => context.go('/home/activities'),
                ),
                CardLink(
                  l10n.homeAllTotals,
                  key: const Key('home-all-totals'),
                  onPressed: () => context.go('/progress/totals'),
                ),
              ],
            ),
        ],
      ],
    );
  }

  void _openImport(BuildContext context, String id) =>
      context.push('/rides/import/$id');

  Widget _recordButton(BuildContext context) => FilledButton.icon(
    key: const Key('home-record'),
    onPressed: () => context.push('/record'),
    icon: const Icon(Icons.fiber_manual_record),
    label: AppText(context.l10n.navRecord),
  );
}

/// A group of cards under its small heading, as the design draws Home.
Widget _section(
  BuildContext context,
  String title,
  Widget child, {
  bool fill = false,
}) {
  final body = fill ? Expanded(child: child) : child;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: Semantics(
          header: true,
          child: AppText(
            title,
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      body,
    ],
  );
}

/// The page a card opens, named in the accent with an arrow, as the design closes each card. It is words, not a button:
/// the whole card is the target.
Widget _openLine(BuildContext context, String label) => AppText(
  '$label →',
  token: TextToken.caption,
  color: VelomineColors.of(context).accentStrong,
);

/// A line of words with the link that closes its card: side by side, and under each other when the text is large.
Widget _withLink(BuildContext context, Widget text, String link) => SizedBox(
  width: double.infinity,
  child: Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.xs,
    children: [text, _openLine(context, link)],
  ),
);

/// A whole card that opens [location], with [children] inside.
Widget _linkCard(
  BuildContext context, {
  required Key key,
  required String location,
  required List<Widget> children,
  EdgeInsetsGeometry padding = const EdgeInsets.all(AppSpacing.xl),
}) => AppCard(
  key: key,
  padding: padding,
  onTap: () => context.go(location),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: children,
  ),
);

// ---------------------------------------------------------------------------------------------------------------------
// Today

/// Today: the training session, the club activities the rider joined and the events on this day; otherwise one line
/// that points at the routes.
Widget _today(BuildContext context, WidgetRef ref, HomeState s) {
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  final autoEnabled =
      ref.watch(sessionViewModelProvider).serverInfo?.autoTrainingEnabled ??
      false;
  final units = ref.watch(unitsChoiceViewModelProvider);
  final next = s.next;
  final cards = <Widget>[];
  if (next != null) {
    if ((autoEnabled ? next.training : null) case final training?) {
      final session = s.week?.sessions
          .where((session) => session.id == training.sessionId)
          .firstOrNull;
      final block = session == null ? null : mainBlock(session);
      cards.add(
        _linkCard(
          context,
          key: const Key('home-today-training'),
          location: '/training/sessions/${training.sessionId}',
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: AppBadge(
                    l10n.homeTodayTraining,
                    tone: AppBadgeTone.good,
                  ),
                ),
                AppText(
                  sessionLength(training.minutes),
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            if (session?.easyReason case final reason?)
              AppText(
                easyLine(l10n, reason, movedTo: session!.easyMovedTo),
                key: const Key('home-today-reason'),
                token: TextToken.caption,
                color: VelomineColors.of(context).signal,
              ),
            AppText(
              session == null
                  ? trainingText(
                      l10n,
                      english: training.englishName,
                      italian: training.italianName,
                    )
                  : sessionName(l10n, session),
              token: TextToken.stat,
            ),
            _withLink(
              context,
              block == null
                  ? const SizedBox.shrink()
                  : AppText(
                      targetLine(
                        l10n,
                        block,
                        estimated: session!.heartRateEstimated,
                      ),
                      key: const Key('home-today-targets'),
                      token: TextToken.body,
                      color: scheme.onSurfaceVariant,
                    ),
              l10n.homeLinkSession,
            ),
          ],
        ),
      );
    }
    for (final activity in next.clubActivities) {
      cards.add(
        _linkCard(
          context,
          key: Key('home-today-club-${activity.id}'),
          location: '/club/rides/${activity.id}',
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: AppBadge(l10n.homeTodayClubActivity)),
                AppText(
                  TimeOfDay.fromDateTime(activity.startsAt.toLocal())
                      .format(context),
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
            AppText(activity.title, token: TextToken.stat),
            _withLink(
              context,
              activity.routeName == null
                  ? const SizedBox.shrink()
                  : AppText(
                      l10n.homeRoute(activity.routeName!),
                      token: TextToken.body,
                      color: scheme.onSurfaceVariant,
                    ),
              l10n.homeLinkClubRide,
            ),
          ],
        ),
      );
    }
    for (final event in next.events) {
      final route = event.route;
      cards.add(
        _linkCard(
          context,
          key: Key('home-today-event-${event.id}'),
          location: '/progress/events',
          children: [
            AppBadge(l10n.homeTodayEvent),
            AppText(event.name, token: TextToken.stat),
            _withLink(
              context,
              route == null
                  ? const SizedBox.shrink()
                  : AppText(
                      l10n.homeRoute(
                        [
                          route.name,
                          km(units, route.distanceM),
                          if (route.climbingM != null)
                            elevation(units, route.climbingM),
                        ].join(' · '),
                      ),
                      token: TextToken.body,
                      color: scheme.onSurfaceVariant,
                    ),
              l10n.homeLinkEvent,
            ),
          ],
        ),
      );
    }
  }
  if (cards.isEmpty) {
    return AppCard(
      key: const Key('home-today-empty'),
      onTap: () => context.go('/routes'),
      child: _withLink(
        context,
        AppText(
          l10n.homeNothingPlanned,
          token: TextToken.body,
          color: scheme.onSurfaceVariant,
        ),
        l10n.homeBrowseRoutes,
      ),
    );
  }
  return CardGrid(children: cards);
}

// ---------------------------------------------------------------------------------------------------------------------
// First visit

/// Ways to bring the first activities in: files, the Strava archive and, on the Android phone, a recording.
Widget _welcome(BuildContext context, WidgetRef ref, HomeState s) {
  final l10n = context.l10n;
  final handlers = uploadHandlers(
    context,
    ref,
    onOpenImport: (id) => context.push('/rides/import/$id'),
  );
  final upload = OutlinedButton(
    key: const Key('home-upload-files'),
    onPressed: handlers.browse,
    child: AppText(l10n.homeUploadFiles),
  );
  final strava = OutlinedButton(
    key: const Key('home-import-strava'),
    onPressed: handlers.strava,
    child: AppText(l10n.importFromStrava),
  );
  return AppCard(
    key: const Key('home-welcome'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            AppText(l10n.homeWelcomeTitle, token: TextToken.stat),
            AppText(
              s.canRecord ? l10n.homeWelcomeBodyRecord : l10n.homeWelcomeBody,
              token: TextToken.body,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            if (s.canRecord)
              FilledButton.icon(
                key: const Key('home-record-first'),
                onPressed: () => context.push('/record'),
                icon: const Icon(Icons.fiber_manual_record),
                label: AppText(l10n.homeRecordARide),
              )
            else
              FilledButton.icon(
                key: const Key('home-upload-files'),
                onPressed: handlers.browse,
                icon: const Icon(Icons.upload_file),
                label: AppText(l10n.homeUploadFiles),
              ),
            if (s.canRecord) upload,
            strava,
          ],
        ),
      ],
    ),
  );
}

/// The one nudge towards a goal, for a rider who has none yet.
Widget _addGoal(BuildContext context, {required bool compact}) {
  final l10n = context.l10n;
  return _linkCard(
    context,
    key: const Key('home-add-goal'),
    location: '/goals',
    padding: compact
        ? const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          )
        : const EdgeInsets.all(AppSpacing.xl),
    children: [
      _withLink(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            AppText(
              l10n.homeAddGoalTitle,
              token: compact ? TextToken.bodyStrong : TextToken.cardTitle,
            ),
            AppText(
              l10n.homeAddGoalBody,
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        l10n.navGoals,
      ),
    ],
  );
}

// ---------------------------------------------------------------------------------------------------------------------
// How the rider is doing

/// The rider's leading goal: the event that steers the plan while it is in its preparation, otherwise the first
/// long-term goal; with neither there is no card.
Widget? _goal(
  BuildContext context,
  WidgetRef ref,
  HomeState s, {
  required bool compact,
}) {
  final l10n = context.l10n;
  final units = ref.watch(unitsChoiceViewModelProvider);
  final today = DateUtils.dateOnly(ref.watch(clockProvider)());
  final autoEnabled =
      ref.watch(sessionViewModelProvider).serverInfo?.autoTrainingEnabled ??
      false;
  if (s.steering case final event?) {
    final days = DateUtils.dateOnly(event.date).difference(today).inDays;
    final (page, label) = autoEnabled
        ? ('/training', l10n.navTraining)
        : ('/progress/events', l10n.homeEvents);
    return StatCard(
      key: const Key('home-goal'),
      title: event.name,
      value: days <= 0 ? l10n.eventToday : '$days',
      unit: days <= 0 ? null : (days == 1 ? l10n.dayUnit : l10n.daysUnit),
      state: event.shareDonePercent == null
          ? null
          : l10n.goalPercent(event.shareDonePercent!),
      sentence: compact
          ? null
          : l10n.homeGoalEventLine(
              monthDay(event.date, locale: l10n.localeName),
            ),
      compact: compact,
      link: compact ? null : label,
      onLink: () => context.go(page),
      onTap: () => context.go(page),
    );
  }
  final goal = s.goals.firstOrNull;
  if (goal == null) return null;
  final (name, line) = switch (goal.kind) {
    'faster' => (l10n.homeGoalFaster, l10n.homeGoalFasterLine),
    'endurance' => (l10n.homeGoalEndurance, l10n.homeGoalEnduranceLine),
    _ => (l10n.homeGoalFitter, l10n.homeGoalFitterLine),
  };
  final current = _measure(units, goal.measure, goal.currentValue);
  final target = goal.targetValue;
  return StatCard(
    key: const Key('home-goal'),
    title: name,
    value: current.value,
    unit: [
      ?current.unit,
      if (target != null)
        l10n.homeOf(_measureText(units, goal.measure, target)),
    ].join(' '),
    state: goal.percent == null ? null : l10n.goalPercent(goal.percent!),
    sentence: compact ? null : line,
    compact: compact,
    link: compact ? null : l10n.navGoals,
    onLink: () => context.go('/goals'),
    onTap: () => context.go('/goals'),
  );
}

/// A long-term goal's number as its measure writes it: watts, a distance, or fitness points.
({String value, String? unit}) _measure(
  Units units,
  String measure,
  double? value,
) => switch (measure) {
  'best_20min_power' => (
    value: value == null ? '–' : '${value.round()}',
    unit: 'W',
  ),
  'longest_ride' => distanceParts(units, value),
  _ => (value: value == null ? '–' : decimal(value, 0), unit: null),
};

String _measureText(Units units, String measure, double value) {
  final parts = _measure(units, measure, value);
  return [parts.value, ?parts.unit].join(' ');
}

/// This week: against the plan the server built, the rider's own weekly values, or the 12-week average, whichever the
/// rider has, in that order.
Widget? _week(
  BuildContext context,
  WidgetRef ref,
  HomeState s, {
  required bool compact,
}) {
  final l10n = context.l10n;
  final units = ref.watch(unitsChoiceViewModelProvider);
  final autoEnabled =
      ref.watch(sessionViewModelProvider).serverInfo?.autoTrainingEnabled ??
      false;
  final thisWeek = s.weeks.lastOrNull;
  if (thisWeek == null) return null;
  final riddenS = thisWeek.movingS;

  String value = duration(riddenS);
  String of;
  String rides;
  String why;
  String page = '/progress/totals';
  String link = l10n.navTotals;
  final planned = s.week?.sessions.where((x) => x.state != 'skipped').toList();
  if (s.planOn && planned != null) {
    of = duration(
      planned.fold<int>(0, (sum, session) => sum + session.minutes) * 60,
    );
    rides = l10n.homeRidesOf(thisWeek.rides, planned.length);
    why = l10n.homeWeekByPlan;
    page = '/training';
    link = l10n.navTraining;
  } else if (s.values.isNotEmpty) {
    // The value to read the week against: time first, then distance, climbing and the number of rides.
    final goal = [
      for (final metric in const ['time', 'distance', 'elevation', 'rides'])
        ...s.values.where((value) => value.metric == metric).take(1),
    ].first;
    value = goalValue(l10n, units, goal.metric, goal.current);
    of = goalValue(l10n, units, goal.metric, goal.target);
    final count = s.values.where((v) => v.metric == 'rides').firstOrNull;
    rides = count == null || goal.metric == 'rides'
        ? l10n.homeRidesDone(thisWeek.rides)
        : l10n.homeRidesOf(count.current.round(), count.target.round());
    why = l10n.homeWeekByValue;
    page = autoEnabled ? '/training' : '/goals';
    link = autoEnabled ? l10n.navTraining : l10n.navGoals;
  } else {
    final earlier = s.weeks.take(s.weeks.length - 1).toList();
    if (earlier.isEmpty) return null;
    of = duration(
      earlier.fold<double>(0, (sum, week) => sum + week.movingS) /
          earlier.length,
    );
    rides = l10n.homeRidesDone(thisWeek.rides);
    why = l10n.homeWeekByAverage;
  }
  return StatCard(
    key: const Key('home-week'),
    title: l10n.thisWeek,
    value: value,
    unit: l10n.homeOf(of),
    sentence: compact ? null : l10n.homeWeekSentence(rides, why),
    compact: compact,
    link: compact ? null : link,
    onLink: () => context.go(page),
    onTap: () => context.go(page),
  );
}

/// The newest activity that is ready, with how many records it set.
Widget? _latest(BuildContext context, HomeState s, bool wide) {
  final ride = s.latest;
  if (ride == null) return null;
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  return Consumer(
    builder: (context, ref, _) {
      final units = ref.watch(unitsChoiceViewModelProvider);
      final facts = [
        if (ride.startTime case final start?)
          weekdayAbbr(start.toLocal(), locale: l10n.localeName),
        if ((ride.distanceM ?? 0) > 0) km(units, ride.distanceM),
        if ((ride.movingS ?? 0) > 0) duration(ride.movingS),
        if ((ride.elevationGainM ?? 0) > 0)
          elevation(units, ride.elevationGainM),
        if ((ride.avgPowerW ?? 0) > 0) '${ride.avgPowerW} W',
      ].join(' · ');
      return _linkCard(
        context,
        key: const Key('home-latest'),
        location: '/rides/${ride.id}',
        padding: wide
            ? const EdgeInsets.all(AppSpacing.xl)
            : const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Flexible(
                child: AppText(
                  rideTitle(l10n, ride),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  token: wide ? TextToken.cardTitle : TextToken.bodyStrong,
                ),
              ),
              if (s.bests > 0)
                AppBadge(
                  l10n.homeBests(s.bests),
                  key: const Key('home-bests'),
                  tone: AppBadgeTone.good,
                ),
            ],
          ),
          AppText(
            facts,
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
          if (wide) _openLine(context, l10n.homeLinkActivity),
        ],
      );
    },
  );
}

/// Readiness, or the way to get one: it comes from the daily check-in.
Widget? _readiness(BuildContext context, HomeState s, {required bool compact}) {
  final readiness = s.readiness;
  if (readiness == null) return null;
  final l10n = context.l10n;
  void open() => context.go('/progress/wellbeing');
  final score = readiness.score;
  if (score == null || !readiness.hasWellbeing) {
    return AppCard(
      key: const Key('home-readiness'),
      onTap: open,
      child: _withLink(
        context,
        AppText(
          l10n.homeCheckIn,
          token: TextToken.body,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        l10n.homeCheckInLink,
      ),
    );
  }
  return StatCard(
    key: const Key('home-readiness'),
    value: '$score',
    state: switch (readiness.band) {
      'hard' => l10n.readinessHard,
      'easy' => l10n.readinessEasy,
      'rest' => l10n.readinessRest,
      _ => l10n.readinessNormal,
    },
    stateCare: readiness.band == 'easy' || readiness.band == 'rest',
    sentence: compact
        ? null
        : switch (readiness.band) {
            'hard' => l10n.readinessAdviceHard,
            'easy' => l10n.readinessAdviceEasy,
            'rest' => l10n.readinessAdviceRest,
            _ => l10n.readinessAdviceNormal,
          },
    compact: compact,
    link: compact ? null : l10n.wellbeing,
    onLink: open,
    onTap: open,
  );
}

/// The next event, or the way to add one: its name, its date and how far away it is.
Widget? _nextEvent(BuildContext context, WidgetRef ref, HomeState s) {
  final l10n = context.l10n;
  final scheme = Theme.of(context).colorScheme;
  final today = DateUtils.dateOnly(ref.watch(clockProvider)());
  final event = s.nextEvent(today);
  final days = event == null
      ? null
      : DateUtils.dateOnly(event.date).difference(today).inDays;
  return AppCard(
    key: const Key('home-next-event'),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    onTap: () => context.go('/progress/events'),
    child: Row(
      spacing: AppSpacing.md,
      children: [
        Icon(
          Icons.event,
          size: AppIconSize.medium,
          color: scheme.onSurfaceVariant,
        ),
        Expanded(
          child: event == null
              ? AppText(
                  l10n.noEventPlanned,
                  token: TextToken.body,
                  color: scheme.onSurfaceVariant,
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(event.name, token: TextToken.bodyStrong),
                    AppText(
                      [
                        dateLong(event.date, locale: l10n.localeName),
                        if (days! <= 0)
                          l10n.eventToday
                        else
                          l10n.homeEventIn(days),
                      ].join(' · '),
                      token: TextToken.caption,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
        ),
        if (event != null &&
            MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth)
          AppBadge(
            event.prepare ? l10n.homeEventPreparing : l10n.homeEventOnCalendar,
            tone: event.prepare ? AppBadgeTone.good : AppBadgeTone.neutral,
          ),
        Flexible(child: _openLine(context, l10n.homeEvents)),
      ],
    ),
  );
}
