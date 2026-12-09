import '../plan/plan_pages.dart';
import '../../core/widgets/loading_state.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../l10n/generated/app_localizations.dart';
import 'coach_athletes_view_model.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/stat_card.dart';

/// The athletes in this club who share rides or training.
class CoachAthletesScreen extends ConsumerWidget {
  const CoachAthletesScreen({
    super.key,
    required this.clubId,
    required this.onOpen,
  });

  final String clubId;
  final void Function(String userId) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(coachAthletesViewModelProvider(clubId));
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    return PageScaffold(
      title: l10n.athletesTitle,
      parent: l10n.navPlan,
      switcher: planSwitcher(context, ref, '/club/athletes'),
      subtitle: l10n.athletesSubtitle,
      children: [
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('coach-athletes-error'),
            onRetry: () => ref
                .read(coachAthletesViewModelProvider(clubId).notifier)
                .refresh(),
          ),
        if (s.load.running && s.athletes.isEmpty)
          const LoadingState.rows()
        else if (s.athletes.isEmpty)
          EmptyState(
            key: const Key('no-athletes'),
            message: l10n.athletesEmpty,
            icon: Icons.people_outline,
          )
        else ...[
          // The kit's squad summary, as far as the server tells it: how many, and how many share their condition.
          // Its status, form and weekly-hours tiles need data the server does not send yet.
          StatCardRow(
            children: [
              StatCard(
                key: const Key('athletes-active'),
                title: l10n.athletesActive,
                value: '${s.athletes.length}',
                sentence: l10n.athletesActiveSharing(
                  s.athletes.where((a) => a.sharesAnalytics).length,
                ),
              ),
            ],
          ),
          // One list card: every athlete is a row, with what they share beside their name.
          AppCard(
            key: const Key('athletes-card'),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    l10n.athletesRoster,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  l10n.athletesRosterHint,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final (i, athlete) in s.athletes.indexed) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    key: Key('athlete-${athlete.userId}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Avatar(athlete.displayName),
                    // The row's lines are the design's body and caption, not the tile's own defaults.
                    title: Text(
                      athlete.displayName,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    // What they share sits under the name, so a phone's narrow row keeps its width for the
                    // name instead of giving it to the badges.
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xs,
                      children: [
                        Text(
                          _loadLine(l10n, athlete),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (athlete.sharesRides) AppBadge(l10n.sharesRides),
                            if (athlete.sharesAnalytics)
                              AppBadge(l10n.sharesTraining),
                            if (athlete.sharesWellbeing)
                              AppBadge(l10n.sharesWellbeing),
                          ],
                        ),
                      ],
                    ),
                    // The kit's "Condition" button on a wide row; a phone's whole row is the way in.
                    trailing: wide
                        ? OutlinedButton(
                            key: Key('athlete-open-${athlete.userId}'),
                            onPressed: () => onOpen(athlete.userId),
                            child: Text(l10n.athletesCondition),
                          )
                        : null,
                    onTap: () => onOpen(athlete.userId),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The last ride and the training load; what the athlete shares is a badge of its own.
String _loadLine(AppLocalizations l10n, CoachAthleteResponse athlete) => [
  if (athlete.lastRideAt != null) l10n.lastRideOn(dateTime(athlete.lastRideAt)),
  if (athlete.tss7 != null) '${l10n.days7}: ${athlete.tss7!.round()} TSS',
  if (athlete.tss42 != null) '${l10n.days42}: ${athlete.tss42!.round()} TSS',
].join(' · ');
