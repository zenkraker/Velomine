import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';

/// The page's one way in for activities, as the mock-up draws it: a single Upload button whose popover offers
/// the files (or a folder dropped on the page) and the Strava archive.
class UploadMenu extends StatelessWidget {
  const UploadMenu({
    super.key,
    required this.compact,
    required this.uploading,
    required this.onBrowse,
    required this.onStrava,
    this.stravaLabel,
  });

  /// A phone: the short label and "tap" instead of "click".
  final bool compact;

  /// A file is going up: the button says so and does not open.
  final bool uploading;

  /// Null while a chooser or a bulk run is busy.
  final VoidCallback? onBrowse;

  /// Null while the archive is being sent.
  final VoidCallback? onStrava;
  final String? stravaLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final label = uploading
        ? l10n.uploading
        : compact
        ? l10n.uploadRideShort
        : l10n.uploadRide;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          key: const Key('upload-browse'),
          onPressed: onBrowse,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(AppRadius.medium),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  Icon(Icons.description_outlined, color: scheme.primary),
                  Text(
                    l10n.uploadBrowseTitle,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    compact
                        ? l10n.uploadBrowseHintTouch
                        : l10n.uploadBrowseHint,
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(),
        MenuItemButton(
          key: const Key('import-strava'),
          leadingIcon: const Icon(Icons.cloud_upload_outlined),
          onPressed: onStrava,
          child: Text(stravaLabel ?? l10n.importFromStrava),
        ),
      ],
      builder: (context, controller, _) => FilledButton.icon(
        key: const Key('upload'),
        onPressed: uploading
            ? null
            : () => controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.upload_file),
        iconAlignment: IconAlignment.start,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Text(label),
            const Icon(Icons.expand_more, size: AppIconSize.small),
          ],
        ),
      ),
    );
  }
}
