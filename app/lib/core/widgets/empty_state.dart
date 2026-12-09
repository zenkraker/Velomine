import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';
import 'app_card.dart';

/// What a list says when it has nothing to show: one line, centred, with room around it and,
/// when there is one, the way forward.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon,
    this.title,
    this.action,
    this.framed = true,
    this.plain = false,
  });

  final String message;
  final IconData? icon;

  /// The kit's card-title heading above the message.
  final String? title;

  /// A button that fills the emptiness: add the thing, clear the filters.
  final Widget? action;

  /// Its own card. False for an empty state that already sits inside a card or a sheet.
  final bool framed;

  /// The kit's Next card: no outline and a bare 32 dp icon, not the 48 round one.
  final bool plain;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          if (icon case final icon? when plain)
            Icon(icon, size: AppIconSize.plain, color: scheme.onSurfaceVariant)
          else if (icon case final icon?)
            Container(
              width: AppIconSize.xlarge,
              height: AppIconSize.xlarge,
              decoration: BoxDecoration(
                color: VelomineColors.of(context).cardRaised,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: scheme.onSurfaceVariant),
            ),
          if (title case final title?)
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: title == null ? null : scheme.onSurfaceVariant,
            ),
          ),
          ?action,
        ],
      ),
    );
    if (!framed) return content;
    // The kit's empty card carries a hairline, as its error card does.
    return AppCard(
      outlined: !plain,
      child: Center(child: content),
    );
  }
}
