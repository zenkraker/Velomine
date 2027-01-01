import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/section_card.dart';
import 'blocked_riders_view_model.dart';

/// The riders the member blocked, each with the way to undo it.
class BlockedRidersCard extends ConsumerStatefulWidget {
  const BlockedRidersCard({super.key});

  @override
  ConsumerState<BlockedRidersCard> createState() => _BlockedRidersCardState();
}

class _BlockedRidersCardState extends ConsumerState<BlockedRidersCard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(ref.read(blockedRidersViewModelProvider.notifier).load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(blockedRidersViewModelProvider);
    final notifier = ref.read(blockedRidersViewModelProvider.notifier);
    final riders = s.riders;
    final failure = s.load.failure;
    return SectionCard(
      key: const Key('blocked-riders'),
      title: l10n.blockedRidersTitle,
      description: l10n.blockedRidersHelp,
      children: [
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('blocked-riders-error'),
            onRetry: notifier.load,
          )
        else if (riders == null)
          const LoadingState.rows(count: 1)
        else if (riders.isEmpty)
          AppText(l10n.blockedRidersEmpty)
        else
          for (final rider in riders)
            ListTile(
              leading: Avatar(rider.displayName),
              title: AppText(rider.displayName),
              trailing: TextButton(
                key: Key('unblock-${rider.userId}'),
                onPressed: s.action.running
                    ? null
                    : () => notifier.unblock(rider.userId),
                child: AppText(l10n.riderUnblock),
              ),
            ),
      ],
    );
  }
}
