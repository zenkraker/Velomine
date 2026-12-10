import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_text.dart';

import '../tokens.dart';
import 'segmented_control.dart';

/// A card title with the range it shows. The segments move under the title when the row does not
/// fit, which is what a phone at a large text size asks for.
class RangeSelector<T> extends StatelessWidget {
  const RangeSelector({
    super.key,
    required this.title,
    required this.segmentKey,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final Key segmentKey;
  final List<ButtonSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// One line under the title, for the numbers the chart's latest day carries.
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    children: [
      if (subtitle case final subtitle?)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(title, token: TextToken.cardTitle),
            AppText(
              subtitle,
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        )
      else
        AppText(title, token: TextToken.cardTitle),
      SegmentedControl<T>(
        buttonKey: segmentKey,
        segments: segments,
        selected: selected,
        onChanged: onChanged,
      ),
    ],
  );
}
