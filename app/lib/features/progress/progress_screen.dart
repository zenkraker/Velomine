import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../accounts/ftp_source_text.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/placeholder_block.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/segmented_control.dart';
import '../../core/widgets/stat_card.dart';
import '../training/training_text.dart';
import '../training/training_view_model.dart' as auto_training;
import 'events.dart';
import 'progress_filter_sheet.dart';
import 'progress_tabs.dart';
import 'progress_view_models.dart';
import 'totals_chart.dart';

/// Where the FTP the power curve was read with came from, for its source note. [rideDate] is the day
/// of the ride a test FTP came from, which the history row's own `setAt` is not.
String? ftpSourceNote(
  AppLocalizations l10n,
  List<FtpHistoryEntry> history, {
  DateTime? rideDate,
}) {
  final newest = history.firstOrNull;
  if (newest == null) return null;
  return ftpSourceText(l10n, newest.source_, newest.setAt, rideDate: rideDate);
}

/// Progress: one overview that answers "how am I today and this week?" and opens the page that answers
/// the next question. The deep charts live on the four sub-pages; a training rider keeps the analysis
/// here, behind one fold for a simple mode.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(progressFiltersViewModelProvider);
    final totals = ref.watch(totalsViewModelProvider);
    final training = ref.watch(trainingViewModelProvider);
    // The auto-training week behind the Today strip, which is there only while the rider turned it on.
    final plan = ref.watch(auto_training.trainingViewModelProvider);
    final autoTraining =
        plan.on &&
        (ref.watch(sessionProvider).serverInfo?.autoTrainingEnabled ?? false);
    final todayWeek = autoTraining ? plan.thisWeek : null;
    final readiness = ref.watch(readinessViewModelProvider);
    final events = ref.watch(eventsViewModelProvider);
    final units = ref.watch(unitsChoiceViewModelProvider);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    // The overview's last card grows to the bottom of the window, as `ProgressDesktop.md` draws it.
    final fill =
        MediaQuery.sizeOf(context).width >= AppBreakpoint.expandedWidth;

    // Every card on the page says so when its own number did not arrive.
    final failures = [
      totals.load.failure,
      training.load.failure,
      readiness.load.failure,
    ].whereType<Failure>();

    // The period, in the gender the language needs: "Questa settimana", "Questo mese", "Quest'anno".
    final thisPeriod = switch (filters.period) {
      'week' => l10n.thisWeek,
      'month' => l10n.thisMonth,
      _ => l10n.thisYear,
    };
    final weeks = totals.load.value?.totals ?? const <PeriodTotals>[];
    // The server sends every period, empty ones too: with no ride in any of them there is nothing to show yet.
    final latestWeek = weeks.any((week) => week.rides > 0) ? weeks.last : null;
    final earlier = weeks.length > 1
        ? weeks.sublist(0, weeks.length - 1)
        : const <PeriodTotals>[];
    final averageM = earlier.isEmpty
        ? null
        : earlier.map((week) => week.distanceM).reduce((a, b) => a + b) /
              earlier.length;

    final readinessCard = switch (readiness.load.value) {
      // No score yet is a fact the card carries: a dash and what makes one appear, not a hole in the row.
      final r? when r.score == null => StatCard(
        key: const Key('metric-readiness'),
        title: l10n.readiness,
        value: '–',
        sentence: l10n.readinessNoData,
        compact: !wide,
        link: l10n.wellbeing,
        onLink: () => context.go('/progress/wellbeing'),
      ),
      final r? => StatCard(
        key: const Key('metric-readiness'),
        title: l10n.readiness,
        value: '${r.score}',
        state: switch (r.band) {
          'hard' => l10n.readinessHard,
          'easy' => l10n.readinessEasy,
          'rest' => l10n.readinessRest,
          _ => l10n.readinessNormal,
        },
        stateCare: r.band == 'easy' || r.band == 'rest',
        // The phone's 2 x 2 grid keeps the number, the state and the link; the sentence is for the wide cards.
        sentence: !wide
            ? null
            : switch (r.band) {
                'hard' => l10n.readinessAdviceHard,
                'easy' => l10n.readinessAdviceEasy,
                'rest' => l10n.readinessAdviceRest,
                _ => l10n.readinessAdviceNormal,
              },
        compact: !wide,
        link: l10n.wellbeing,
        onLink: () => context.go('/progress/wellbeing'),
      ),
      null => null,
    };
    final formCard = switch (training.load.value) {
      // The server sends every day of the range, so an empty range is one without load, not one without days.
      final t? when t.days.any((day) => day.load > 0) => StatCard(
        key: const Key('metric-form'),
        title: l10n.form,
        value: t.days.last.form.round().toString(),
        // The design's state word for a form under load.
        state: l10n.formStateBuilding,
        sentence: !wide
            ? null
            : l10n.formFitnessFatigue(
                t.days.last.fitness.round(),
                t.days.last.fatigue.round(),
              ),
        // Two across on a phone: smaller number, no sentence.
        compact: !wide,
        link: l10n.fitness,
        onLink: () => context.go('/progress/fitness'),
      ),
      // A rider with no load in the range gets the card's empty state, not a hole in the row.
      _? => StatCard(
        key: const Key('metric-form'),
        title: l10n.form,
        value: '–',
        sentence: l10n.dailyLoadEmpty,
        compact: !wide,
        link: l10n.fitness,
        onLink: () => context.go('/progress/fitness'),
      ),
      null => null,
    };
    // The week's distance against the recent average; two across on a phone it keeps its size down
    // and drops the sentence.
    StatCard? periodCard() => switch (latestWeek) {
      final week? => StatCard(
        key: const Key('metric-period'),
        title: thisPeriod,
        value: distanceParts(units, week.distanceM).value,
        unit: distanceParts(units, week.distanceM).unit,
        // The sentence keeps the rides and the time the week took: the average alone does not say how
        // much riding it stands for.
        sentence: !wide
            ? null
            : averageM == null
            ? l10n.periodTotals(
                week.rides,
                duration(week.movingS),
                elevation(units, week.elevationGainM),
              )
            : '${l10n.goalRideCount(week.rides)}, ${duration(week.movingS)}. '
                  '${l10n.weekAgainstAverage(week.distanceM > averageM
                      ? 'above'
                      : week.distanceM < averageM
                      ? 'below'
                      : 'other', km(units, averageM))}',
        compact: !wide,
        link: l10n.navTotals,
        onLink: () => context.go('/progress/totals'),
      ),
      // Nothing ridden yet is a fact too: the card says so instead of leaving a hole. While the totals
      // are still on their way the page waits rather than claiming there are none.
      null when !totals.load.running => StatCard(
        key: const Key('metric-period'),
        title: thisPeriod,
        value: '–',
        sentence: l10n.totalsEmpty,
        compact: !wide,
        link: l10n.navTotals,
        onLink: () => context.go('/progress/totals'),
      ),
      null => null,
    };
    final nextCard = _NextEventCard(next: events.next, compact: !wide);
    final metrics = <Widget>[
      ?readinessCard,
      ?formCard,
      ?periodCard(),
      nextCard,
    ];

    final periods = SegmentedControl<String>(
      buttonKey: const Key('progress-period'),
      segments: [
        ButtonSegment(value: 'week', label: AppText(l10n.periodWeeks)),
        ButtonSegment(value: 'month', label: AppText(l10n.periodMonths)),
        ButtonSegment(value: 'year', label: AppText(l10n.periodYears)),
      ],
      selected: filters.period,
      onChanged: (period) =>
          ref.read(progressFiltersViewModelProvider.notifier).setPeriod(period),
    );

    return PageScaffold(
      switcher: progressSwitcher(context, '/progress'),
      // On a phone the caption names the group and the title menu names the page, as the other four pages do.
      parent: wide ? null : l10n.navProgress,
      title: l10n.navProgress,
      subtitle: l10n.progressSubtitle,
      fillLast: fill,
      // No `⋯` menu: its one entry was the sport filter, which the kit draws as one "Sport: Road" dropdown.
      primaryAction: sportMenu(context, ref, filters.discipline),
      children: [
        if (failures.isNotEmpty)
          ErrorState(
            message: failureText(l10n, failures.first),
            // Retry reloads every number that failed, not only the chart's.
            onRetry: () {
              if (totals.load.failure != null) {
                ref.read(totalsViewModelProvider.notifier).load();
              }
              if (training.load.failure != null) {
                ref.read(trainingViewModelProvider.notifier).load();
              }
              if (readiness.load.failure != null) {
                ref.read(readinessViewModelProvider.notifier).load();
              }
            },
            actionKey: const Key('progress-error'),
          ),
        // Today's session, a link to Training, and only while auto training is on.
        if (todayWeek != null) _TodayTrainingStrip(week: todayWeek, wide: wide),
        // A wide window puts the four facts in one row; a phone leads with readiness, puts Form and this
        // period side by side under it and ends with the next event, as the phone mock-up draws them.
        if (wide)
          StatCardRow(children: metrics)
        else ...[
          _phoneGrid([?readinessCard, ?formCard, ?periodCard(), nextCard]),
        ],
        // The chart's own loading state: the page is not empty while the totals arrive.
        if (totals.load.running && totals.load.value == null)
          Semantics(
            liveRegion: true,
            label: l10n.loading,
            child: const PlaceholderBlock(
              key: Key('totals-loading'),
              height: AppChart.height,
              radius: AppRadius.large,
            ),
          ),
        if (totals.load.value case final data?)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              // The card reaches the window's bottom, so its link sits at the foot of it, as the mock-up
              // draws it with a spacer above the link.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // The phone's title is the one word; a wide window names the period too and hints at the hover.
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              !wide
                                  ? l10n.statDistance
                                  : switch (data.period) {
                                      'week' => l10n.totalsTitleWeekly,
                                      'month' => l10n.totalsTitleMonthly,
                                      _ => l10n.totalsTitleYearly,
                                    },
                              token: TextToken.cardTitle,
                            ),
                            if (wide)
                              AppText(
                                l10n.progressChartHover,
                                token: TextToken.caption,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                          ],
                        ),
                        periods,
                      ],
                    ),
                    if (!wide && data.totals.isNotEmpty)
                      _peakSummary(
                        context,
                        totals: data.totals,
                        period: thisPeriod.toLowerCase(),
                        units: units,
                      ),
                    TotalsChart(period: data.period, totals: data.totals),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CardLink(
                    l10n.navTotals,
                    key: const Key('progress-totals-link'),
                    onPressed: () => context.go('/progress/totals'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Days to the next event, and which event it is. With nothing planned it says so and still leads to
/// Goals, which is where an event is added.
class _NextEventCard extends ConsumerWidget {
  const _NextEventCard({required this.next, required this.compact});

  final EventResponse? next;

  /// The phone's 2 x 2 grid: no sentence and the short link.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final event = next;
    if (event == null) {
      return StatCard(
        key: const Key('metric-next-event'),
        title: l10n.nextEvent,
        value: '–',
        sentence: l10n.noEventPlanned,
        compact: compact,
        link: compact ? l10n.navGoals : l10n.navGoalsAndEvents,
        onLink: () => context.go('/goals'),
      );
    }
    final days = DateUtils.dateOnly(event.date)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    return StatCard(
      key: const Key('metric-next-event'),
      title: l10n.nextEvent,
      value: days <= 0 ? l10n.eventToday : '$days',
      unit: days <= 0 ? null : (days == 1 ? l10n.dayUnit : l10n.daysUnit),
      sentence: compact
          ? null
          : '${event.name} · ${dateLong(event.date, locale: Localizations.localeOf(context).toLanguageTag())}'
                '${eventDetail(l10n, units, event).isEmpty ? '' : ' · ${eventDetail(l10n, units, event)}'}',
      compact: compact,
      link: compact ? l10n.navGoals : l10n.navGoalsAndEvents,
      onLink: () => context.go('/goals'),
    );
  }
}

/// Today's session, linking to Training: a wide pill "Today: Strong and steady 3×10 · 1 h 15 →", or on a phone a card
/// with the length on the first line, the session under it and "Training →" at the end. It is a link, not a
/// fact card, and it is not there while auto training is off.
class _TodayTrainingStrip extends StatelessWidget {
  const _TodayTrainingStrip({required this.week, required this.wide});

  final TrainingWeek week;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = VelomineColors.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final session = week.sessions
        .where((session) => DateUtils.isSameDay(session.localDate, today))
        .firstOrNull;
    final name = session == null
        ? l10n.trainingRestDay
        : sessionName(l10n, session);
    final length = session == null ? null : sessionLength(session.minutes);
    final link = AppText(
      l10n.navTraining,
      token: TextToken.navLabel,
      color: palette.accentStrong,
    );
    final arrow = ExcludeSemantics(
      child: Icon(
        Icons.arrow_forward,
        size: AppTraining.stripIcon,
        color: palette.accentStrong,
      ),
    );
    if (wide) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: ActionChip(
          key: const Key('progress-today-training'),
          // The arrow follows the words, as the kit draws it, and wraps with them.
          label: AppText.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: l10n.trainingTodayStrip(
                    length == null ? name : '$name · $length',
                  ),
                ),
                const TextSpan(text: '  '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: arrow,
                ),
              ],
            ),
          ),
          onPressed: () => context.go('/training'),
        ),
      );
    }
    return AppCard(
      key: const Key('progress-today-training'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      onTap: () => context.go('/training'),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  length == null
                      ? l10n.trainingTodayStrip(name)
                      : l10n.trainingTodayStrip(length),
                  token: TextToken.body,
                ),
                if (length != null)
                  AppText(
                    name,
                    token: TextToken.caption,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
          link,
          arrow,
        ],
      ),
    );
  }
}

/// "Peak 101 km (19 Oct) · this week 69.7 km.": the biggest period in the chart and the current one, in
/// words, which the phone's chart has no hover to say.
Widget _peakSummary(
  BuildContext context, {
  required List<PeriodTotals> totals,
  required String period,
  required Units units,
}) {
  final l10n = context.l10n;
  final peak = totals.reduce((a, b) => b.distanceM > a.distanceM ? b : a);
  return AppText(
    l10n.progressPeakSummary(
      km(units, peak.distanceM),
      monthDay(peak.start),
      period,
      km(units, totals.last.distanceM),
    ),
    token: TextToken.caption,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

/// The two across, two down grid of the phone's fact cards, each row as tall as its taller card.
Widget _phoneGrid(List<Widget> cards) => Column(
  spacing: AppSpacing.md,
  children: [
    for (var i = 0; i < cards.length; i += 2)
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Expanded(child: cards[i]),
            Expanded(
              child: i + 1 < cards.length ? cards[i + 1] : const SizedBox(),
            ),
          ],
        ),
      ),
  ],
);
