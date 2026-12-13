import 'dart:async' show scheduleMicrotask;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/clock.dart';
import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/kit_switch.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_heading.dart';
import '../rides/ride_title.dart';
import 'event_form.dart';
import 'event_text.dart';
import 'events_view_model.dart';

/// Training › Events: every event the rider added, the next first, each with what it asks of the week. Switching on
/// *Prepare for this event* makes one a goal; the nearest prepared event shapes the plan.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final event = await showEventForm(context);
    if (event != null) {
      await ref.read(eventsViewModelProvider.notifier).add(event);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    EventResponse event,
  ) async {
    final changed = await showEventForm(context, event: event);
    if (changed == null) return;
    await ref
        .read(eventsViewModelProvider.notifier)
        .update(
          event.id,
          UpdateEventRequest(
            name: changed.name,
            date: changed.date,
            kind: changed.kind,
            distanceM: changed.distanceM,
            elevationGainM: changed.elevationGainM,
            notes: changed.notes,
            routeId: changed.routeId,
            removeRoute: changed.removeRoute,
            expectedTimeS: changed.expectedTimeS,
            prepare: changed.prepare,
          ),
        );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    EventResponse event,
  ) async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.eventDeleteTitle,
      body: l10n.eventDeleteBody(event.name),
      action: l10n.delete,
      key: const Key('confirm-delete-event'),
      cancelLabel: l10n.keepIt,
    );
    if (ok) await ref.read(eventsViewModelProvider.notifier).delete(event.id);
  }

  /// The event's day's rides, so the rider picks the one that was it.
  Future<void> _linkRide(
    BuildContext context,
    WidgetRef ref,
    EventResponse event,
  ) async {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final rides = await notifier.ridesOn(event.date);
    if (!context.mounted || rides == null) return;
    // One ride that day can only be the event's ride: it is linked without asking.
    if (rides.length == 1) {
      await notifier.linkRide(event.id, rides.single.id);
      return;
    }
    final picked = await showRidePicker(
      context,
      rides: rides,
      units: ref.read(unitsChoiceViewModelProvider),
    );
    if (picked == null) return;
    await notifier.linkRide(event.id, picked.id);
  }

  /// The sheet or dialog opens after the menu has closed, so the two never fight for the tap.
  void _later(BuildContext context, VoidCallback open) => scheduleMicrotask(() {
    if (context.mounted) open();
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(eventsViewModelProvider);
    final units = ref.watch(unitsChoiceViewModelProvider);
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final today = DateUtils.dateOnly(ref.watch(clockProvider)());
    final (:upcoming, :past) = splitEvents(s.events, today);
    final steering = upcoming.where((event) => event.steersPlan).firstOrNull;

    listenUserMessages(
      ref,
      context,
      eventsViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    Widget card(EventResponse event) => EventCard(
      event: event,
      units: units,
      today: today,
      steering: steering,
      busy: s.action.running,
      onPrepare: (on) => notifier.setPrepare(event, on),
      onEdit: () => _later(context, () => _edit(context, ref, event)),
      onLinkRide: () => _later(context, () => _linkRide(context, ref, event)),
      onUnlinkRide: () => notifier.unlinkRide(event.id),
      onDelete: () => _later(context, () => _delete(context, ref, event)),
    );

    return PageScaffold(
      title: l10n.eventsTitle,
      parent: l10n.navTraining,
      subtitle: l10n.eventsSubtitle,
      onBack: () => context.canPop() ? context.pop() : context.go('/training'),
      primaryAction: FilledButton.icon(
        key: const Key('add-event'),
        onPressed: s.action.running ? null : () => _add(context, ref),
        icon: const Icon(Icons.event_outlined),
        label: AppText(l10n.eventAdd),
      ),
      children: [
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('events-error'),
            onRetry: s.load.running ? null : notifier.load,
          )
        else if (s.load.running && s.events.isEmpty)
          const LoadingState.rows(key: Key('events-loading'))
        else if (s.events.isEmpty)
          EmptyState(
            key: const Key('no-events'),
            message: l10n.noEvents,
            icon: Icons.event_busy_outlined,
          )
        else ...[
          if (upcoming.isNotEmpty) ...[
            _heading(context, l10n.eventsUpcoming, upcoming.length),
            for (final event in upcoming) card(event),
          ],
          if (past.isNotEmpty) ...[
            _heading(context, l10n.eventsPast, past.length),
            for (final event in past) card(event),
          ],
          AppCard(
            key: const Key('events-links'),
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (steering != null)
                  AppText(
                    l10n.eventsShape(steering.name),
                    token: TextToken.body,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                CardLink(
                  l10n.trainingGoalsLink,
                  key: const Key('events-goals-link'),
                  onPressed: () => context.push('/training/goals'),
                ),
                CardLink(
                  '${l10n.navTraining} →',
                  key: const Key('events-training-link'),
                  onPressed: () => context.go('/training'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _heading(BuildContext context, String title, int count) =>
      SectionHeading(
        title: title,
        action: AppText(
          context.l10n.eventsCount(count),
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
}

/// One event: its name and whether it is being prepared for, when and what it is, where its preparation stands, the
/// route and the ride, and the switch that makes it a goal.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.units,
    required this.today,
    required this.steering,
    required this.busy,
    required this.onPrepare,
    required this.onEdit,
    required this.onLinkRide,
    required this.onUnlinkRide,
    required this.onDelete,
  });

  final EventResponse event;
  final Units units;
  final DateTime today;

  /// The prepared event that shapes the plan, if there is one.
  final EventResponse? steering;
  final bool busy;
  final ValueChanged<bool> onPrepare;
  final VoidCallback onEdit;
  final VoidCallback onLinkRide;
  final VoidCallback onUnlinkRide;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurfaceVariant;
    final past = event.date.isBefore(today);
    final line = preparationLine(l10n, event, today);
    final percent = event.shareDonePercent;
    final canSwitch = event.prepare || event.date.isAfter(today);
    final nearest = steering;
    final switchNote = event.prepare
        ? l10n.eventPrepareCounts
        : nearest != null && !past
        ? l10n.eventPrepareNearest(nearest.name)
        : null;
    return AppCard(
      key: Key('event-${event.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Icon(Icons.event_outlined, color: muted),
              Expanded(child: AppText(event.name, token: TextToken.cardTitle)),
              if (!past)
                AppBadge(
                  event.prepare ? l10n.eventPreparing : l10n.eventOnCalendar,
                  key: Key('event-status-${event.id}'),
                  tone: event.prepare
                      ? AppBadgeTone.good
                      : AppBadgeTone.neutral,
                ),
              if (percent != null)
                AppText(
                  l10n.goalPercent(percent),
                  key: Key('event-share-${event.id}'),
                  token: TextToken.bodyStrong,
                ),
              PageMenu(
                buttonKey: Key('event-actions-${event.id}'),
                entries: [
                  PageMenuEntry(
                    key: Key('event-edit-${event.id}'),
                    label: l10n.edit,
                    icon: Icons.edit_outlined,
                    onSelected: onEdit,
                  ),
                  if (event.rideId == null)
                    PageMenuEntry(
                      key: Key('event-link-${event.id}'),
                      label: l10n.eventLinkRide,
                      icon: Icons.directions_bike_outlined,
                      onSelected: onLinkRide,
                    )
                  else
                    PageMenuEntry(
                      key: Key('event-unlink-${event.id}'),
                      label: l10n.eventUnlinkRide,
                      icon: Icons.link_off,
                      onSelected: onUnlinkRide,
                    ),
                  PageMenuEntry(
                    key: Key('event-delete-${event.id}'),
                    label: l10n.delete,
                    icon: Icons.delete_outline,
                    destructive: true,
                    onSelected: onDelete,
                  ),
                ],
              ),
            ],
          ),
          AppText(
            eventMeta(l10n, units, event, today),
            key: Key('event-when-${event.id}'),
            token: TextToken.caption,
            color: muted,
          ),
          if (line != null)
            AppText(
              line,
              key: Key('event-preparation-${event.id}'),
              token: TextToken.body,
            )
          else if (!event.prepare && !past)
            AppText(l10n.eventNotAGoal, token: TextToken.caption, color: muted),
          if (event.notes case final notes? when notes.isNotEmpty)
            AppText(notes, token: TextToken.body),
          if (event.routeId != null || (past && event.rideId != null))
            Wrap(
              spacing: AppSpacing.md,
              children: [
                if (event.routeId case final route?)
                  CardLink(
                    l10n.eventRouteLink,
                    key: Key('event-route-${event.id}'),
                    onPressed: () => context.push('/routes/$route'),
                  ),
                if (past)
                  if (event.rideId case final ride?)
                    CardLink(
                      l10n.eventRideLink,
                      key: Key('event-ride-${event.id}'),
                      onPressed: () => context.push('/rides/$ride'),
                    ),
              ],
            ),
          if (canSwitch)
            KitSwitchListTile(
              key: Key('event-prepare-${event.id}'),
              value: event.prepare,
              onChanged: busy ? null : onPrepare,
              title: AppText(l10n.eventPrepare),
              subtitle: switchNote == null
                  ? null
                  : AppText(switchNote, token: TextToken.caption, color: muted),
            ),
        ],
      ),
    );
  }
}

/// Picks one of the rider's rides of an event's day. Returns null when the rider dismisses it.
Future<RideResponse?> showRidePicker(
  BuildContext context, {
  required List<RideResponse> rides,
  required Units units,
}) => showSheet<RideResponse>(
  context,
  builder: (context) {
    final l10n = context.l10n;
    return SheetFrame(
      title: l10n.eventLinkRide,
      children: [
        if (rides.isEmpty)
          EmptyState(
            key: const Key('no-rides-that-day'),
            message: l10n.eventNoRidesThatDay,
            icon: Icons.directions_bike_outlined,
            framed: false,
          )
        else
          for (final ride in rides)
            ListTile(
              key: Key('pick-ride-${ride.id}'),
              title: AppText(rideTitle(l10n, ride)),
              subtitle: AppText(
                [
                  if (ride.distanceM case final distance? when distance > 0)
                    km(units, distance),
                  if (ride.movingS case final moving? when moving > 0)
                    duration(moving),
                ].join(' · '),
              ),
              onTap: () => Navigator.pop(context, ride),
            ),
      ],
    );
  },
);
