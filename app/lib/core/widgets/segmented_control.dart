import 'package:material_ui/material_ui.dart';

import '../motion.dart';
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
    final index = segments.indexWhere((s) => s.value == selected);
    final control = Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.track,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          // `SegmentedButton` paints each segment square, so the selected ground is drawn here, a pill the
          // width of one segment (they are all the same width) sliding behind the transparent buttons.
          if (index >= 0)
            Positioned.fill(
              child: ExcludeSemantics(
                child: AnimatedAlign(
                  duration: motionDuration(context, AppMotion.fast),
                  alignment: AlignmentDirectional(
                    segments.length == 1
                        ? 0
                        : -1 + 2 * index / (segments.length - 1),
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / segments.length,
                    heightFactor: 1,
                    child: DecoratedBox(
                      key: const Key('segment-indicator'),
                      decoration: BoxDecoration(
                        color: colors.accentSoft,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          SegmentedButton<T>(
            key: buttonKey,
            showSelectedIcon: false,
            style: ButtonStyle(
              backgroundColor: const WidgetStatePropertyAll(AppColor.none),
              foregroundColor: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.selected)
                    ? colors.onAccentSoft
                    : scheme.onSurfaceVariant,
              ),
              side: const WidgetStatePropertyAll(BorderSide.none),
              shape: const WidgetStatePropertyAll(StadiumBorder()),
              minimumSize: const WidgetStatePropertyAll(
                Size(AppControl.tapTarget, AppControl.chipHeight),
              ),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              // `px 12`, the kit's segment.
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
        ],
      ),
    );
    // With `px 12` a segment is wider than it was, so at twice the text size two labels no longer fit a card's row:
    // the labels grow with the system size up to 1.5 times, as the pill's and the toolbar's do.
    final clamped = MediaQuery.withClampedTextScaling(
      maxScaleFactor: AppControl.maxSegmentTextScale,
      child: control,
    );
    return scrollable
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: clamped,
          )
        : clamped;
  }
}
