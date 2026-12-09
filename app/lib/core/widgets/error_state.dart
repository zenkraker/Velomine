import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../theme.dart';
import '../tokens.dart';
import 'app_card.dart';

/// What a screen says when its data did not arrive: one message and, when the page can ask again, the way to.
/// As the kit's `AsyncError` card: a hairline card, a soft round icon, the message and a retry pill.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    this.onRetry,
    this.actionKey,
  });

  final String message;
  final VoidCallback? onRetry;

  /// A key on the retry button, for the test that presses it.
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    return AppCard(
      outlined: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Container(
            width: AppIconSize.xlarge,
            height: AppIconSize.xlarge,
            decoration: BoxDecoration(
              color: colors.signalSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cloud_off_outlined, color: scheme.error),
          ),
          // The kit's error card: a card-title heading above the muted message.
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              Text(
                context.l10n.errorStateTitle,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          if (onRetry != null)
            FilledButton.icon(
              key: actionKey,
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: AppIconSize.compact),
              label: Text(context.l10n.retry),
            ),
        ],
      ),
    );
  }
}
