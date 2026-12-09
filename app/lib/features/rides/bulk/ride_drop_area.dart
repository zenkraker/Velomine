import 'package:flutter/foundation.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/glass_card.dart';
import 'bulk_upload_state.dart';
import 'bulk_upload_view_model.dart';

/// Wraps the whole web app so a folder or ride files can be dropped on any page.
///
/// It shows a clear target while files are being dragged, says plainly when a drop cannot be used, and calls
/// [onStarted] when a drop begins so the app can bring the progress into view.
class RideDropArea extends ConsumerWidget {
  const RideDropArea({super.key, required this.onStarted, required this.child});

  final VoidCallback onStarted;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kIsWeb) return child;
    final l10n = context.l10n;

    ref.listen(bulkUploadViewModelProvider.select((s) => s.notice), (
      _,
      notice,
    ) {
      if (notice == null) return;
      final text = switch (notice) {
        BulkNotice.signedOut => l10n.bulkSignedOut,
        BulkNotice.nothingUsable => l10n.bulkNothing,
      };
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: AppText(text, key: const Key('bulk-notice'))),
      );
      ref.read(bulkUploadViewModelProvider.notifier).noticeShown();
    });
    ref.listen(bulkUploadViewModelProvider.select((s) => s.phase), (
      before,
      phase,
    ) {
      if (before == BulkPhase.idle && phase == BulkPhase.scanning) onStarted();
    });

    final dragging = ref.watch(
      bulkUploadViewModelProvider.select((s) => s.dragging),
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        if (dragging)
          const Positioned.fill(child: IgnorePointer(child: _DropTarget())),
      ],
    );
  }
}

class _DropTarget extends StatelessWidget {
  const _DropTarget();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    // A floating element, so it is the glass card the app uses for those, over the dimmed page.
    return Material(
      key: const Key('bulk-drop-target'),
      color: scheme.surface.withValues(alpha: 0.88),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: GlassCard(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  Icon(
                    Icons.file_download_outlined,
                    size: AppIconSize.xlarge,
                    color: scheme.primary,
                  ),
                  AppText(
                    l10n.bulkDropTitle,
                    token: TextToken.stat,
                    textAlign: TextAlign.center,
                  ),
                  AppText(
                    l10n.bulkDropHint,
                    token: TextToken.body,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
