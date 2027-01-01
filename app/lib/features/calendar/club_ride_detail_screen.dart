import '../../core/widgets/loading_state.dart';
import '../../core/widgets/app_text.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/units.dart';
import '../../core/tokens.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../moderation/rider_actions.dart';
import '../routes/route_widgets.dart';
import '../routes/routes_view_model.dart';
import 'club_ride_widgets.dart';
import 'club_rides_view_model.dart';

class ClubRideDetailScreen extends ConsumerWidget {
  const ClubRideDetailScreen({
    super.key,
    required this.id,
    required this.onEdit,
  });

  final String id;
  final VoidCallback onEdit;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.rideCancelConfirmTitle,
      body: l10n.rideCancelConfirmBody,
      action: l10n.rideCancel,
      cancelLabel: l10n.keepIt,
      key: const Key('confirm-cancel-ride'),
    );
    if (sure) {
      await ref.read(clubRideDetailViewModelProvider(id).notifier).cancel();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(clubRideDetailViewModelProvider(id));

    // The real header while the ride is read, so the page is opaque from its first frame.
    if (s.load.running && s.detail == null) {
      return PageScaffold(
        title: l10n.clubRidesTitle,
        parent: l10n.clubCalendarCaption,
        maxWidth: AppLayout.contentNarrow,
        children: const [
          LoadingState.rows(key: Key('club-ride-loading'), count: 4),
        ],
      );
    }
    if (s.notFound) {
      return PageScaffold(
        title: l10n.clubRidesTitle,
        parent: l10n.clubCalendarCaption,
        maxWidth: AppLayout.contentNarrow,
        children: [
          EmptyState(
            key: const Key('club-ride-missing'),
            message: l10n.failureMissing,
            icon: Icons.event_busy,
          ),
        ],
      );
    }
    final detail = s.detail;
    if (detail == null) {
      return PageScaffold(
        title: l10n.clubRidesTitle,
        parent: l10n.clubCalendarCaption,
        maxWidth: AppLayout.contentNarrow,
        children: [
          ErrorState(
            message: s.load.failure == null
                ? l10n.couldNotLoadRide
                : failureText(l10n, s.load.failure!),
            actionKey: const Key('club-ride-error'),
            onRetry: s.load.running
                ? null
                : ref.read(clubRideDetailViewModelProvider(id).notifier).load,
          ),
        ],
      );
    }

    final ride = detail.ride;
    final started = ride.startsAt.isBefore(DateTime.now());
    final route = ride.routeId == null
        ? null
        : ref.watch(routeDetailViewModelProvider(ride.routeId!)).detail;
    final busy = s.action.running;
    final myId = ref.watch(signedInUserIdProvider);
    final planner = ride.createdById;
    // The words on this page are the planner's: another member can report them, or block the planner.
    final others = planner == null || planner == myId
        ? const <PageMenuEntry>[]
        : riderActions(
            context,
            ref,
            id: planner,
            name: ride.createdByName ?? '',
          );

    return PageScaffold(
      title: ride.title,
      parent: l10n.clubCalendarCaption,
      titleKey: const Key('club-ride-title'),
      subtitle: [
        rideStartText(context, ride.startsAt, ride.utcOffsetMinutes),
        if (ride.createdByName != null) l10n.ridePlannedBy(ride.createdByName!),
      ].join(' · '),
      maxWidth: AppLayout.contentNarrow,
      // The page's one action is the member's own place in the ride, whether the planner rides it or not.
      primaryAction: _joinAction(context, ref, detail, started, busy),
      menu: detail.canPlan || others.isNotEmpty
          ? PageMenu(
              buttonKey: const Key('club-ride-actions'),
              entries: [
                if (detail.canPlan)
                  PageMenuEntry(
                    key: const Key('edit-ride'),
                    icon: Icons.edit_outlined,
                    label: l10n.rideEdit,
                    onSelected: onEdit,
                  ),
                ...others,
                if (detail.canPlan && !ride.isCancelled)
                  PageMenuEntry(
                    key: const Key('cancel-ride'),
                    icon: Icons.event_busy,
                    label: l10n.rideCancel,
                    destructive: true,
                    onSelected: busy
                        ? () {}
                        : () => scheduleMicrotask(() {
                            if (context.mounted) _cancel(context, ref);
                          }),
                  ),
              ],
            )
          : null,
      children: [
        // The states read as the mock-up's badges, one line above the content.
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            if (ride.isCancelled)
              AppBadge(l10n.rideCancelled, tone: AppBadgeTone.bad)
            else ...[
              AppBadge(ridePaceName(l10n, ride.pace)),
              if (ride.noDrop) AppBadge(l10n.rideNoDrop),
              if (ride.isFull)
                AppBadge(l10n.rideFull, tone: AppBadgeTone.care)
              else
                AppBadge(ridePlaces(l10n, ride)),
            ],
          ],
        ),
        if (ride.isCancelled)
          AppText(
            l10n.rideCancelledReason,
            key: const Key('ride-cancelled-reason'),
          ),
        if (ride.isFull && !ride.isSignedUp && !ride.isCancelled)
          AppText(l10n.rideFullReason, key: const Key('ride-full-reason')),
        if (started && !ride.isCancelled)
          AppText(
            l10n.rideStartedReason,
            key: const Key('ride-started-reason'),
          ),
        SectionCard(
          title: l10n.rideMeeting,
          children: [
            MeetingMap(
              latitude: detail.meetingLatitude,
              longitude: detail.meetingLongitude,
            ),
            // The place is named under its map, as the mock-up draws the card.
            AppText(detail.ride.meetingName),
          ],
        ),
        if (ride.routeName != null && route != null)
          SectionCard(
            title: l10n.rideRoute,
            description:
                '${ride.routeName} · ${routeLineOf(ref.watch(unitsChoiceViewModelProvider), route.distanceM, route.climbingM)}',
            children: [
              RoutePreview(
                latitude: route.latitude,
                longitude: route.longitude,
                elevation: route.elevation,
              ),
            ],
          ),
        if (detail.notes != null && detail.notes!.isNotEmpty)
          SectionCard(
            title: l10n.rideNotes,
            children: [AppText(detail.notes!)],
          ),
        SectionCard(
          title: l10n.rideWhoIsIn,
          children: [
            if (detail.participants.isEmpty)
              AppText(l10n.rideNobodyIn, key: const Key('ride-nobody-in'))
            else
              // Who is in, as the mock-up draws it: their initials beside their name.
              for (final participant in detail.participants)
                Row(
                  key: Key('participant-${participant.userId}'),
                  spacing: AppSpacing.md,
                  children: [
                    Avatar(participant.displayName),
                    Expanded(child: AppText(participant.displayName)),
                    if (participant.userId != myId)
                      PageMenu(
                        buttonKey: Key(
                          'participant-menu-${participant.userId}',
                        ),
                        entries: riderActions(
                          context,
                          ref,
                          id: participant.userId,
                          name: participant.displayName,
                        ),
                      ),
                  ],
                ),
          ],
        ),
      ],
    );
  }

  Widget _joinAction(
    BuildContext context,
    WidgetRef ref,
    ClubRideDetailResponse detail,
    bool started,
    bool busy,
  ) {
    final l10n = context.l10n;
    final ride = detail.ride;
    final notifier = ref.read(clubRideDetailViewModelProvider(id).notifier);
    if (ride.isSignedUp) {
      if (started && !ride.isCancelled) {
        return FilledButton.tonalIcon(
          key: const Key('ride-signed-up'),
          onPressed: null,
          icon: const Icon(Icons.check),
          label: AppText(l10n.rideSignedUp),
        );
      }
      return OutlinedButton.icon(
        key: const Key('leave-ride'),
        onPressed: busy ? null : notifier.leave,
        icon: const Icon(Icons.logout),
        label: AppText(l10n.rideImOut),
      );
    }
    final unavailable = ride.isCancelled || started || ride.isFull;
    return FilledButton.icon(
      key: const Key('join-ride'),
      onPressed: unavailable || busy ? null : notifier.join,
      icon: const Icon(Icons.directions_bike),
      label: AppText(l10n.rideImIn),
    );
  }
}
