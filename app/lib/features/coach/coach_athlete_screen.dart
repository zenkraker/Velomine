import '../../core/widgets/loading_state.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../rides/ride_title.dart';
import 'coach_athlete_view_model.dart';
import 'coach_plan_cards.dart';
import '../../core/tokens.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/units.dart';
import '../progress/power_summary.dart'
    show CriticalPowerCard, criticalPowerInUse;

/// One athlete as their coach sees them: shared summary, training load and recent rides.
class CoachAthleteScreen extends ConsumerWidget {
  const CoachAthleteScreen({
    super.key,
    required this.clubId,
    required this.userId,
    required this.onOpenRide,
  });

  final String clubId;
  final String userId;
  final void Function(String rideId) onOpenRide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(coachAthleteViewModelProvider(clubId, userId));
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final summary = c.summary;
    return PageScaffold(
      title: summary?.displayName ?? l10n.athletesTitle,
      parent: l10n.athletesTitle,
      subtitle: l10n.coachReadOnly,
      children: [
        if (c.notFound)
          EmptyState(
            key: const Key('coach-athlete-not-found'),
            message: l10n.coachAthleteNotFound,
            icon: Icons.person_off_outlined,
          )
        else if (c.load.running && summary == null)
          const LoadingState()
        else if (summary != null) ...[
          // What the athlete shares, in the design's order, right under their name.
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (summary.sharesRides)
                AppBadge(l10n.sharesRides, tone: AppBadgeTone.good),
              if (summary.sharesAnalytics)
                AppBadge(l10n.sharesTraining, tone: AppBadgeTone.good),
              if (summary.sharesWellbeing)
                AppBadge(l10n.sharesWellbeing, tone: AppBadgeTone.good),
              if (summary.sharesRoutes)
                AppBadge(l10n.sharesRoutes, tone: AppBadgeTone.good),
            ],
          ),
          if (c.load.failure case final failure?)
            ErrorState(
              message: failureText(l10n, failure),
              actionKey: const Key('coach-athlete-error'),
            ),
          // The design's cards, read-only: the goals and the event, the values and this week's sessions, then the shared
          // rides and the wellbeing scores.
          // The kit's fitness, fatigue and form tiles need numbers the server does not send; the two loads it does
          // send stand in their place, for the one who shares training.
          if (summary.sharesAnalytics &&
              (summary.tss7 != null || summary.tss42 != null))
            StatCardRow(
              key: const Key('coach-athlete-load'),
              children: [
                if (summary.tss7 case final tss?)
                  StatCard(
                    title: l10n.coachEffortIn(l10n.days7),
                    value: '${tss.round()}',
                  ),
                if (summary.tss42 case final tss?)
                  StatCard(
                    title: l10n.coachEffortIn(l10n.days42),
                    value: '${tss.round()}',
                  ),
              ],
            ),
          if (c.plan case final plan?) ...[
            CoachKpiStrip(plan: plan),
            CoachValuesCard(plan: plan),
            CoachSessionsCard(plan: plan),
          ],
          CardGrid(
            key: const Key('coach-athlete-parts'),
            columns: 2,
            tabletColumns: 2,
            children: [
              // Which critical power and W′ the athlete's W′ balances use: their own, with the day they set them, else the fit.
              if (summary.sharesAnalytics)
                if (c.powerCurve case final curve?
                    when criticalPowerInUse(curve) != null)
                  CriticalPowerCard(curve: curve, byRider: true),
              if (summary.sharesRides)
                SectionCard(
                  key: const Key('coach-rides-card'),
                  title: l10n.coachRecentRides,
                  description: l10n.coachSharedWith,
                  children: [
                    if (c.rides.isEmpty)
                      EmptyState(
                        key: const Key('coach-no-rides'),
                        message: l10n.coachNoRides,
                        icon: Icons.directions_bike,
                        framed: false,
                      )
                    else
                      Column(
                        children: [
                          for (final (i, ride) in c.rides.indexed) ...[
                            if (i > 0) const Divider(),
                            _coachRideRow(
                              context,
                              ride,
                              units,
                              () => onOpenRide(ride.id),
                            ),
                          ],
                        ],
                      ),
                  ],
                ),
              if (c.wellbeing case final wellbeing?)
                _CoachWellbeingCard(wellbeing: wellbeing),
            ],
          ),
        ],
      ],
    );
  }
}

/// One shared ride as the mock-up's row: the ride's name over its day, distance and time.
Widget _coachRideRow(
  BuildContext context,
  RideResponse ride,
  Units units,
  VoidCallback onTap,
) {
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();
  return ListTile(
    key: Key('coach-ride-${ride.id}'),
    leading: const Icon(Icons.directions_bike),
    title: AppText(rideTitle(l10n, ride), token: TextToken.bodyStrong),
    subtitle: AppText(
      [
        monthDay((ride.startTime ?? ride.uploadedAt).toLocal(), locale: locale),
        if ((ride.distanceM ?? 0) > 0) km(units, ride.distanceM),
        duration(ride.movingS),
      ].join(' · '),
      token: TextToken.caption,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
    onTap: onTap,
  );
}

/// What a coach may see of wellbeing: daily scores and per-ride RPE, never the member's notes, as the mock-up's
/// table draws them.
class _CoachWellbeingCard extends StatelessWidget {
  const _CoachWellbeingCard({required this.wellbeing});

  final CoachWellbeingResponse wellbeing;

  /// A cell that carries no value: the day has no check-in, or no ride of its own.
  static const _none = '–';

  static const _dayWidth = 88.0;
  static const _numberWidth = 56.0;
  static const _rpeWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final heads = [
      l10n.wellbeingDay,
      l10n.wellbeingFatigue,
      l10n.wellbeingSoreness,
      l10n.wellbeingMood,
      l10n.wellbeingRpeColumn,
    ];
    final rpeByDay = {
      for (final ride in wellbeing.rides) _dayOf(ride.date): ride.rpe,
    };
    final checkInByDay = {
      for (final checkIn in wellbeing.checkIns) _dayOf(checkIn.date): checkIn,
    };
    // Newest first, one row a day, whether it holds a check-in, an RPE, or both.
    final days = {...rpeByDay.keys, ...checkInByDay.keys}.toList()
      ..sort((a, b) => b.compareTo(a));

    Widget cell(String value, double width, {bool mutedText = false}) =>
        SizedBox(
          width: width,
          child: AppText(
            value,
            textAlign: TextAlign.right,
            token: TextToken.caption,
            color: mutedText
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
          ),
        );

    return SectionCard(
      key: const Key('coach-wellbeing'),
      title: l10n.coachWellbeing,
      description: l10n.coachWellbeingNoNotes,
      children: [
        if (days.isEmpty)
          AppText(
            l10n.coachWellbeingEmpty,
            key: const Key('coach-wellbeing-empty'),
            token: TextToken.body,
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: _dayWidth,
                      child: AppText(heads.first, token: TextToken.axis),
                    ),
                    for (final head in heads.skip(1).take(3))
                      cell(head, _numberWidth, mutedText: true),
                    cell(heads.last, _rpeWidth, mutedText: true),
                  ],
                ),
                const Divider(),
                for (final day in days)
                  Padding(
                    key: Key('coach-wellbeing-$day'),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: _dayWidth,
                          child: AppText(
                            monthDay(day, locale: locale),
                            token: TextToken.caption,
                          ),
                        ),
                        cell(
                          checkInByDay[day]?.fatigue.toString() ?? _none,
                          _numberWidth,
                        ),
                        cell(
                          checkInByDay[day]?.soreness.toString() ?? _none,
                          _numberWidth,
                        ),
                        cell(
                          checkInByDay[day]?.mood.toString() ?? _none,
                          _numberWidth,
                        ),
                        cell(
                          rpeByDay[day] == null
                              ? _none
                              : l10n.wellbeingRpeSaved(rpeByDay[day]!),
                          _rpeWidth,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The calendar day of a server date, without the time: both the scores and the RPE are kept a day at a time.
DateTime _dayOf(DateTime value) => DateTime(value.year, value.month, value.day);
