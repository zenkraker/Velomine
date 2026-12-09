import '../../core/widgets/loading_state.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import 'club_ride_widgets.dart';
import 'club_rides_view_model.dart';

class ClubRidesScreen extends ConsumerWidget {
  const ClubRidesScreen({
    super.key,
    required this.canPlan,
    required this.onOpen,
    required this.onPlan,
    required this.onCalendar,
  });

  final bool canPlan;
  final void Function(String id) onOpen;
  final VoidCallback onPlan;
  final VoidCallback onCalendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(clubRidesViewModelProvider);

    listenUserMessages(
      ref,
      context,
      clubRidesViewModelProvider.select((s) => s.messages),
      ref.read(clubRidesViewModelProvider.notifier).messageShown,
    );

    return PageScaffold(
      title: l10n.clubRidesTitle,
      parent: l10n.clubCalendarCaption,
      primaryAction: canPlan
          ? FilledButton.icon(
              key: const Key('plan-ride'),
              onPressed: onPlan,
              icon: const Icon(Icons.add),
              // The kit's phone pill is the bare verb.
              label: AppText(
                MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth
                    ? l10n.clubPlanShort
                    : l10n.clubPlanRide,
              ),
            )
          : null,
      menu: PageMenu(
        buttonKey: const Key('club-rides-actions'),
        entries: [
          PageMenuEntry(
            key: const Key('open-calendar-feed'),
            icon: Icons.calendar_month_outlined,
            label: l10n.calendarTitle,
            onSelected: onCalendar,
          ),
        ],
      ),
      children: [
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('club-rides-error'),
            onRetry: () =>
                ref.read(clubRidesViewModelProvider.notifier).refresh(),
          ),
        if (s.load.running && s.upcoming.isEmpty && s.past.isEmpty)
          const LoadingState()
        else if (s.upcoming.isEmpty && s.past.isEmpty && s.load.failure == null)
          EmptyState(
            key: const Key('no-club-rides'),
            message: l10n.ridesEmpty,
            icon: Icons.event_available,
            action: canPlan
                ? OutlinedButton.icon(
                    key: const Key('plan-ride-empty'),
                    onPressed: onPlan,
                    icon: const Icon(Icons.add),
                    label: AppText(l10n.clubPlanRide),
                  )
                : null,
          )
        else ...[
          if (s.upcoming.isNotEmpty)
            SectionCard(
              key: const Key('club-rides-upcoming'),
              title: l10n.ridesUpcoming,
              children: [
                for (final (i, ride) in s.upcoming.indexed) ...[
                  if (i > 0) const Divider(),
                  ClubRideRow(ride: ride, onOpen: onOpen),
                ],
              ],
            ),
          if (s.past.isNotEmpty)
            SectionCard(
              key: const Key('club-rides-past'),
              title: l10n.ridesPast,
              children: [
                for (final (i, ride) in s.past.indexed) ...[
                  if (i > 0) const Divider(),
                  ClubRideRow(ride: ride, onOpen: onOpen),
                ],
              ],
            ),
        ],
      ],
    );
  }
}
