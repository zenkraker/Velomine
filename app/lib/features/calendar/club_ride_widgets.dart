import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_map.dart';
import '../../l10n/generated/app_localizations.dart';

String ridePaceName(AppLocalizations l10n, String pace) => switch (pace) {
  'easy' => l10n.ridePaceEasy,
  'fast' => l10n.ridePaceFast,
  _ => l10n.ridePaceSteady,
};

/// The wall clock the ride was planned at, not the clock of the phone looking at it: an eight o'clock ride is eight
/// wherever the member is, because the offset was kept with the instant.
///
/// Every date on a club ride is `intl`'s `DateFormat` in the language on screen, so one page never shows two styles
/// side by side (`docs/design/pages/README.md`, *In Flutter*).
String rideStartText(
  BuildContext context,
  DateTime startsAt,
  int utcOffsetMinutes,
) =>
    DateFormat.MMMEd(Localizations.localeOf(context).toLanguageTag())
        .add_Hm()
        .format(_wallClock(startsAt, utcOffsetMinutes));

/// The ride's day number and short month, for the date block that leads its calendar row.
({String day, String month}) rideDateBlock(
  DateTime startsAt,
  int utcOffsetMinutes, {
  String? locale,
}) {
  final local = _wallClock(startsAt, utcOffsetMinutes);
  return (
    day: DateFormat.d(locale).format(local),
    month: DateFormat.MMM(locale).format(local),
  );
}

/// The ride's wall clock without the date, which its date block already carries: "Sat 08:30".
String rideRowTime(
  BuildContext context,
  DateTime startsAt,
  int utcOffsetMinutes,
) =>
    DateFormat.E(Localizations.localeOf(context).toLanguageTag())
        .add_jm()
        .format(_wallClock(startsAt, utcOffsetMinutes));

/// The ride's own clock: the instant moved by the offset kept with it.
DateTime _wallClock(DateTime startsAt, int utcOffsetMinutes) =>
    startsAt.toUtc().add(Duration(minutes: utcOffsetMinutes));

/// How many are in, or how many places are left.
String ridePlaces(AppLocalizations l10n, ClubRideSummaryResponse ride) =>
    ride.maxRiders == null
    ? l10n.rideCountIn(ride.signUpCount)
    : l10n.ridePlacesLeft(
        (ride.maxRiders! - ride.signUpCount).clamp(0, ride.maxRiders!),
        ride.maxRiders!,
      );

/// The meeting point on the project's own map, as a pin over tiles. Read-only.
class MeetingMap extends StatelessWidget {
  const MeetingMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.tileUrl,
    this.attribution,
  });

  final double latitude;
  final double longitude;
  final String? tileUrl;
  final String? attribution;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.medium),
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: AppMap(
        tileUrl: tileUrl,
        attribution: attribution,
        center: (lat: latitude, lon: longitude),
        zoom: 15,
        overlay: [
          Center(
            child: Icon(
              Icons.place,
              key: const Key('meeting-pin'),
              size: AppIconSize.large,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    ),
  );
}

/// The line under a ride's title: where it meets and at what pace, with the route it follows. No-drop and the places
/// are badges of their own, as the mock-up draws the row.
String rideSubtitle(AppLocalizations l10n, ClubRideSummaryResponse ride) => [
  ride.meetingName,
  ridePaceName(l10n, ride.pace),
  if (ride.routeName != null) ride.routeName!,
].join(' · ');

/// One club ride in a list (the calendar, the club's Upcoming card): its date block leads, then the name, the
/// details and its state as badges (cancelled, no-drop, in, full or the places left).
class ClubRideRow extends StatelessWidget {
  const ClubRideRow({super.key, required this.ride, required this.onOpen});

  final ClubRideSummaryResponse ride;
  final void Function(String id) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The mock-up draws the states as badges after the fact and keeps pace and place in the line.
    final badges = [
      if (ride.isCancelled)
        AppBadge(l10n.rideCancelled, tone: AppBadgeTone.bad)
      else ...[
        if (ride.noDrop) AppBadge(l10n.rideNoDrop),
        if (ride.isSignedUp)
          AppBadge(l10n.rideSignedUp, tone: AppBadgeTone.good)
        else if (ride.isFull)
          AppBadge(l10n.rideFull, tone: AppBadgeTone.care)
        else
          AppBadge(ridePlaces(l10n, ride)),
      ],
    ];
    return InkWell(
      key: Key('club-ride-${ride.id}'),
      onTap: () => onOpen(ride.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            _RideDateBlock(ride: ride),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(ride.title, token: TextToken.bodyStrong),
                      AppText(
                        [
                          rideRowTime(
                            context,
                            ride.startsAt,
                            ride.utcOffsetMinutes,
                          ),
                          rideSubtitle(l10n, ride),
                          // The kit's phone row leaves the planner out.
                          if (ride.createdByName != null &&
                              MediaQuery.sizeOf(context).width >=
                                  AppBreakpoint.compactWidth)
                            l10n.ridePlannedBy(ride.createdByName!),
                        ].join(' · '),
                        token: TextToken.caption,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: badges,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The day and the month of the ride's wall clock, as the row's leading block.
class _RideDateBlock extends StatelessWidget {
  const _RideDateBlock({required this.ride});

  final ClubRideSummaryResponse ride;

  @override
  Widget build(BuildContext context) {
    final date = rideDateBlock(
      ride.startsAt,
      ride.utcOffsetMinutes,
      locale: Localizations.localeOf(context).toLanguageTag(),
    );
    return Container(
      key: Key('club-ride-date-${ride.id}'),
      width: AppTraining.dateWidth,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: VelomineColors.of(context).cardRaised,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppText(date.day, token: TextToken.stat),
          AppText(
            date.month,
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
