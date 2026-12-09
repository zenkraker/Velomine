import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Figures ([StatFigure] and the like) in [columns] equal columns, the kit's phone grids; with no count they
/// wrap at their own width, as its wide ones do.
class FigureGrid extends StatelessWidget {
  const FigureGrid({
    super.key,
    required this.children,
    this.columns,
    this.spacing = AppSpacing.xl,
  });

  final List<Widget> children;
  final int? columns;

  /// The gap between wrapping figures; a fixed grid always uses `space-md`.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final count = columns;
    if (count == null) {
      return Wrap(
        spacing: spacing,
        runSpacing: AppSpacing.md,
        children: children,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.md;
        final width = (constraints.maxWidth - gap * (count - 1)) / count;
        return Wrap(
          spacing: gap,
          runSpacing: AppSpacing.md,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}
