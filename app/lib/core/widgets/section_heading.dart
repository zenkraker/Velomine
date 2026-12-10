import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_text.dart';

import '../tokens.dart';

/// A heading between the groups of a page, with the action that adds to the group.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.action});

  final String title;

  /// The button that adds to the group, right of the title.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      child: AppText(title, token: TextToken.cardTitle),
    );
    final action = this.action;
    if (action == null) return heading;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [heading, action],
    );
  }
}
