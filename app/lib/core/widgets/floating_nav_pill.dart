import 'dart:ui' as ui;

import '../theme.dart';
import 'app_text.dart';

import 'package:material_ui/material_ui.dart';

import '../motion.dart';
import '../tokens.dart';

/// The blur behind the glass on this device, 0 for none.
///
/// Every platform gets the blur the glass tokens ask for. Only a system that asks for high contrast
/// drops it, because glass over a blur is the one thing that makes text harder to read.
double pillBlurOf(BuildContext context) {
  if (MediaQuery.highContrastOf(context)) return 0;
  return AppNav.pillBlur;
}

/// One destination of the [FloatingNavPill]: an outlined icon, the filled one while selected, and the label,
/// which shows only while it is selected.
typedef NavPillItem = ({
  Key? key,
  Widget icon,
  Widget selectedIcon,
  String label,
});

/// The phone's navigation: a translucent stadium floating over the content, 16 above the bottom safe area and
/// as wide as its items, the selected one an icon and its label in a row on the soft accent.
///
/// Place it in a [Stack] over the page. [selected] null lights nothing (a pushed screen). When
/// [visible] is false it slides down and fades; under reduced motion the caller keeps it visible.
class FloatingNavPill extends StatelessWidget {
  const FloatingNavPill({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
    this.visible = true,
  });

  final List<NavPillItem> items;
  final int? selected;
  final ValueChanged<int> onSelected;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // It arrives over the enter motion and leaves faster, over the exit motion (DESIGN.md Motion).
    final duration = motionDuration(
      context,
      visible ? AppMotion.standard : AppMotion.exit,
    );
    final curve = motionCurve(
      context,
      visible ? AppMotion.emphasized : AppMotion.exitCurve,
    );
    final blur = pillBlurOf(context);
    final glass = VelomineColors.of(context).glass;
    final surface = ColoredBox(
      // Without the blur the glass turns nearly solid, so the content behind never shows through it.
      color: blur > 0
          ? glass
          : glass.withValues(alpha: AppNav.pillOpacityNoBlur),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        // The pill is as wide as its row (the selected item's label makes it wider, as `navbar.js` draws it); only
        // a window too narrow for the row scales it down rather than overflowing.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.xs,
            children: [
              for (final (i, item) in items.indexed)
                _PillItem(
                  item: item,
                  selected: i == selected,
                  onTap: () => onSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
    return Positioned(
      left: AppNav.pillMargin,
      right: AppNav.pillMargin,
      bottom: safeBottom + AppNav.pillMargin,
      height: AppNav.pillHeight,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: Offset(0, visible ? 0 : AppNav.pillHiddenOffset),
          duration: duration,
          curve: curve,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: duration,
            curve: curve,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppNav.pillMaxWidth,
                ),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const StadiumBorder(),
                    shadows: floatShadowOf(context),
                  ),
                  child: ClipPath(
                    clipper: const ShapeBorderClipper(shape: StadiumBorder()),
                    child: blur > 0
                        ? BackdropFilter(
                            filter: ui.ImageFilter.blur(
                              sigmaX: blur,
                              sigmaY: blur,
                            ),
                            child: surface,
                          )
                        : surface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavPillItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    final duration = motionDuration(context, AppMotion.standard);
    final curve = motionCurve(context, AppMotion.emphasized);
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: item.label,
        child: InkResponse(
          key: item.key,
          onTap: onTap,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          customBorder: const StadiumBorder(),
          // Every item is 48 high. Only the chosen one shows its label, in a row beside its icon on the soft
          // accent, 16 either side (`navbar.js`); the others are 48 wide, an icon alone.
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            constraints: const BoxConstraints(
              minHeight: AppNav.itemSize,
              minWidth: AppNav.itemSize,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: selected ? AppSpacing.lg : AppSpacing.md,
            ),
            decoration: ShapeDecoration(
              shape: const StadiumBorder(),
              color: selected ? scheme.primaryContainer : AppColor.none,
            ),
            child: IconTheme.merge(
              data: IconThemeData(color: color, size: AppIconSize.standard),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  selected ? item.selectedIcon : item.icon,
                  // The label is not animated in: an [AnimatedSize] resizes in its own layout, which the row's FittedBox
                  // (scaling a row too wide for the window) cannot take.
                  if (selected)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.xs,
                      ),
                      // The pill's height is fixed, so its label grows only a little with the text size;
                      // it is never squeezed, because `nav-label` is a size the design fixes at 15.
                      child: MediaQuery.withClampedTextScaling(
                        maxScaleFactor: AppNav.maxLabelScale,
                        child: AppText(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          token: TextToken.navLabel,
                          color: color,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
