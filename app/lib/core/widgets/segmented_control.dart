import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// A choice of two to four values on a track, with the chosen one on the soft accent ground (`tabs-horizontal`):
/// 36 high items inside 4 of padding, so the whole control is 44 (`min-h-[36px]` in the kit's tabs).
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    this.buttonKey,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.scrollable = false,
  });

  /// A key on the button itself, for a test that finds or taps it.
  final Key? buttonKey;

  final List<ButtonSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Scrolls sideways when the segments are wider than the row, instead of squeezing them.
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    final control = Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.cardRaised,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: SegmentedButton<T>(
        key: buttonKey,
        showSelectedIcon: false,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.accentSoft
                : Colors.transparent,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onAccentSoft
                : scheme.onSurfaceVariant,
          ),
          side: const WidgetStatePropertyAll(BorderSide.none),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          minimumSize: const WidgetStatePropertyAll(Size(48, 36)),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          // Material's 12 dp each side leaves "Mountain" 46 dp on a phone with five segments, so it broke
          // in the middle of the word; 4 dp keeps whole words on a line.
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          ),
          textStyle: WidgetStatePropertyAll(
            Theme.of(context).textTheme.bodySmall,
          ),
        ),
        segments: [
          for (final segment in segments)
            ButtonSegment(
              value: segment.value,
              icon: segment.icon,
              enabled: segment.enabled,
              tooltip: segment.tooltip,
              label: segment.label == null
                  ? null
                  : DefaultTextStyle.merge(
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      child: segment.label!,
                    ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (selection) => onChanged(selection.single),
      ),
    );
    return scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: control,
          )
        : control;
  }
}
