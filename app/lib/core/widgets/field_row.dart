import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Fields that belong together side by side, each as wide as the others, tops aligned so one field's error
/// does not push the others down; below 600 dp they stack, one field to a line.
class FieldRow extends StatelessWidget {
  const FieldRow(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth
      ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [for (final child in children) Expanded(child: child)],
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: children,
        );
}
