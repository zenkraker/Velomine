import 'package:material_ui/material_ui.dart';

import 'app_text.dart';

import 'package:flutter/gestures.dart' show PointerDeviceKind;

import '../theme.dart';
import '../tokens.dart';

/// The kit's round icon button, drawn at the kit's size (40 by default) with a 48 dp tap area around it:
/// on the card ground when [framed], bare with a hover fill when not, the soft accent with [selectedIcon]
/// while [selected]. [badge] is the unread count drawn on its corner.
class KitIconButton extends StatefulWidget {
  const KitIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selectedIcon,
    this.framed = true,
    this.selected = false,
    this.size = AppControl.round,
    this.badge = 0,
    this.dot = false,
    this.background,
    this.foreground,
  });

  final String tooltip;
  final IconData icon;
  final IconData? selectedIcon;
  final VoidCallback? onPressed;
  final bool framed;
  final bool selected;

  /// The drawn diameter; the tap area stays 48.
  final double size;

  /// An unread count; zero draws none.
  final int badge;

  /// A small dot on the corner, for a state with no count (a filter that is on).
  final bool dot;

  /// Overrides the framed ground and the ink, for a button that is not the card's.
  final Color? background;
  final Color? foreground;

  @override
  State<KitIconButton> createState() => _KitIconButtonState();
}

class _KitIconButtonState extends State<KitIconButton> {
  bool _hovered = false;
  bool _tooltipOff = false;
  // Not a touch until a touch says so: a tap that comes through the semantics (a screen reader, a test driver)
  // has no pointer of its own.
  bool _byMouse = true;

  /// A button that opens something (the `⋯` menu) must not leave its label hanging beside it: after a click
  /// the tooltip is off until the pointer leaves. The hover is only seen after the frame, so it cannot be
  /// asked here.
  void _press() {
    if (_byMouse) setState(() => _tooltipOff = true);
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    final ground = widget.selected
        ? colors.accentSoft
        : _hovered
        ? (widget.framed ? colors.cardRaised : scheme.surfaceContainer)
        : (widget.framed ? scheme.surfaceContainer : AppColor.none);
    final ink = widget.selected ? colors.onAccentSoft : scheme.onSurface;
    Widget icon = Icon(
      widget.selected ? (widget.selectedIcon ?? widget.icon) : widget.icon,
      size: AppIconSize.medium,
      color: widget.foreground ?? ink,
    );
    if (widget.dot) {
      icon = Badge(smallSize: 8, child: icon);
    } else if (widget.badge > 0) {
      icon = Badge(label: AppText('${widget.badge}'), child: icon);
    }
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.tooltip,
      excludeSemantics: true,
      onTap: widget.onPressed == null ? null : _press,
      child: Tooltip(
        // The label is on the semantics above; an empty message draws no tooltip.
        message: _tooltipOff ? '' : widget.tooltip,
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _tooltipOff = false;
          }),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) =>
                _byMouse = details.kind == PointerDeviceKind.mouse,
            onTap: widget.onPressed == null ? null : _press,
            child: SizedBox(
              width: AppControl.tapTarget,
              height: AppControl.tapTarget,
              child: Center(
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.background ?? ground,
                    shape: BoxShape.circle,
                  ),
                  child: icon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
