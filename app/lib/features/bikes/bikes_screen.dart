import '../../core/widgets/loading_state.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import 'bike_forms.dart';
import 'bikes_view_models.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/fact_grid.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/badge.dart';

class BikesScreen extends ConsumerWidget {
  const BikesScreen({super.key, required this.onOpen});

  final void Function(String id) onOpen;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final data = await showBikeForm(context);
    if (data == null || !context.mounted) return;
    final id = await ref
        .read(bikesViewModelProvider.notifier)
        .add(data.toCreate());
    if (id != null && context.mounted) onOpen(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(bikesViewModelProvider);
    final l10n = context.l10n;
    final notifier = ref.read(bikesViewModelProvider.notifier);
    final onAdd = s.action.running ? null : () => _add(context, ref);
    // The one action, a filled pill in the header at every width.
    final add = FilledButton.icon(
      key: const Key('add-bike'),
      onPressed: onAdd,
      icon: const Icon(Icons.add),
      label: AppText(l10n.addBike),
    );

    listenUserMessages(
      ref,
      context,
      bikesViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    return PageScaffold(
      title: l10n.navWorkshop,
      parent: l10n.profileTitle,
      primaryAction: add,
      children: [
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('bikes-error'),
            onRetry: s.load.running ? null : notifier.refresh,
          ),
        if (s.load.running && s.bikes.isEmpty)
          const LoadingState()
        else if (s.bikes.isEmpty && s.load.failure == null)
          EmptyState(
            key: const Key('no-bikes'),
            message: l10n.noBikes,
            icon: Icons.pedal_bike,
            // A different key: the page's own add button may be in the tree already.
            action: FilledButton.icon(
              key: const Key('no-bikes-add'),
              onPressed: s.action.running ? null : () => _add(context, ref),
              icon: const Icon(Icons.add),
              label: AppText(l10n.addBike),
            ),
          ),
        // One card under the other at every width, as the design draws the list.
        for (final bike in s.bikes) _BikeCard(bike: bike, onOpen: onOpen),
      ],
    );
  }
}

/// One bike as a card: what it is, how far it has gone, and what needs doing.
class _BikeCard extends ConsumerWidget {
  const _BikeCard({required this.bike, required this.onOpen});

  final BikeResponse bike;
  final void Function(String id) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final make = [bike.brand, bike.model].whereType<String>().join(' ');
    final facts = <(String, String)>[
      (l10n.statDistance, km(units, bike.distanceM)),
      (l10n.statRides, bike.rideCount.toString()),
      (l10n.statMovingTime, duration(bike.movingS)),
    ];
    return AppCard(
      key: Key('bike-${bike.id}'),
      child: InkWell(
        onTap: () => onOpen(bike.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(
                  Icons.directions_bike,
                  size: AppIconSize.medium,
                  color: bike.isActive
                      ? VelomineColors.of(context).accentStrong
                      : scheme.outline,
                ),
                // The badge sits beside the name, and drops under it when both do not fit (large text, a long name).
                Expanded(
                  child: OverflowBar(
                    spacing: AppSpacing.sm,
                    overflowSpacing: AppSpacing.xs,
                    children: [
                      AppText(
                        bike.name,
                        token: TextToken.cardTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // The words, not colour alone: the mock-up's badge, as the profile's bike row draws it.
                      if (bike.serviceDueCount > 0)
                        AppBadge(
                          l10n.bikeServiceDue,
                          key: const Key('service-due'),
                          tone: AppBadgeTone.bad,
                        )
                      else if (bike.serviceSoonCount > 0)
                        AppBadge(
                          l10n.bikeServiceSoon,
                          key: const Key('service-soon'),
                          tone: AppBadgeTone.care,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            AppText(
              [
                bikeKindName(l10n, bike.kind),
                if (make.isNotEmpty) make,
              ].join(' · '),
              token: TextToken.caption,
              color: scheme.onSurfaceVariant,
            ),
            if (bike.isDefault || !bike.isActive)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (bike.isDefault)
                    AppBadge(l10n.defaultBike, tone: AppBadgeTone.good),
                  if (!bike.isActive) AppBadge(l10n.archived),
                ],
              ),
            // The numbers sit one `space-lg` under the name block, which spaces its lines by `space-sm`.
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: FactGrid(
                facts: facts,
                columns: 3,
                gap:
                    MediaQuery.sizeOf(context).width >=
                        AppBreakpoint.compactWidth
                    ? AppSpacing.lg
                    : AppSpacing.md,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
