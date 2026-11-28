import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_scaffold.dart';
import 'activities_tabs.dart';
import 'next_view_model.dart';

/// Next: what the rider can start. Today that is a plain recording, on the phone; the plan and the routes
/// the rider chose join it with the story that starts the recorder from them.
class NextScreen extends ConsumerWidget {
  const NextScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(nextViewModelProvider);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return PageScaffold(
      title: l10n.navNext,
      parent: l10n.navActivities,
      subtitle: l10n.nextSubtitle,
      primaryAction: s.canRecord
          ? FilledButton.icon(
              key: const Key('just-ride'),
              onPressed: () => context.push('/record'),
              icon: const Icon(Icons.play_arrow),
              label: Text(l10n.nextJustRide),
            )
          : null,
      children: [
        if (!wide) const ActivitiesTabs(location: '/next'),
        if (s.canRecord)
          AppCard(
            key: const Key('next-just-ride'),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                Icon(
                  Icons.directions_bike_outlined,
                  color: scheme.onSurfaceVariant,
                  size: AppIconSize.medium,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.nextJustRide, style: text.titleSmall),
                      Text(
                        l10n.nextJustRideBody,
                        style: text.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          EmptyState(
            key: const Key('next-phone-only'),
            message: l10n.nextPhoneOnly,
            icon: Icons.phone_android,
          ),
      ],
    );
  }
}
