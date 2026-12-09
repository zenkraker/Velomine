import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// The kit's pill that states where a thing stands and still takes a tap, such as a club row's "Requested":
/// the raised card ground with the strong accent as its ink, never a button fill. 36 high in caption type
/// on a phone, 48 high in button-label type from the tablet width.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    return Material(
      color: colors.cardRaised,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: wide ? AppControl.tapTarget : AppControl.pillCompact,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? AppSpacing.lg : AppSpacing.md,
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style:
                    (wide
                            ? theme.textTheme.labelLarge
                            : theme.textTheme.bodySmall)
                        ?.copyWith(color: colors.accentStrong),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
