import 'package:material_ui/material_ui.dart';

import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';

/// The kit's switch: a 48 x 28 pill with a 20 thumb inset by 4, in a 48 dp tap area. Off it is the `track` fill with
/// an ink-muted thumb; on it is the accent with an on-accent thumb. Material fixes its own switch at 52 x 32, so the
/// kit's is drawn here. A null [onChanged] draws it disabled.
///
/// It takes focus, shows a 2 px accent ring 2 px outside the track while focused (`outline: 2px, offset 2`), and
/// toggles on Space and Enter. Inside a row that is itself focusable, [focusable] is false, so the row has one
/// tab stop.
class KitSwitch extends StatefulWidget {
  const KitSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.focusable = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  /// Whether the switch itself is a tab stop.
  final bool focusable;

  @override
  State<KitSwitch> createState() => _KitSwitchState();
}

class _KitSwitchState extends State<KitSwitch> {
  bool _focused = false;

  void _toggle() => widget.onChanged?.call(!widget.value);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    final duration = motionDuration(context, AppMotion.fast);
    final curve = motionCurve(context, Curves.easeOut);
    final enabled = widget.onChanged != null;
    final value = widget.value;
    // The ring sits 2 outside the track and is 2 thick: 4 beyond it.
    const ringReach = AppStroke.line * 2;
    return Semantics(
      toggled: value,
      enabled: enabled,
      onTap: enabled ? _toggle : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled && widget.focusable,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (shown) => setState(() => _focused = shown),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? _toggle : null,
          child: Opacity(
            opacity: enabled ? 1 : AppOpacity.disabled,
            child: SizedBox(
              width: AppControl.switchWidth,
              height: AppControl.tapTarget,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: duration,
                    curve: curve,
                    width: AppControl.switchWidth,
                    height: AppControl.switchHeight,
                    padding: const EdgeInsets.all(AppControl.switchInset),
                    decoration: BoxDecoration(
                      color: value ? colors.accent : colors.track,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    alignment: value
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Container(
                      key: const Key('kit-switch-thumb'),
                      width: AppControl.switchThumb,
                      height: AppControl.switchThumb,
                      decoration: BoxDecoration(
                        color: value
                            ? colors.onAccent
                            : scheme.onSurfaceVariant,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  if (_focused)
                    Positioned.fill(
                      left: -ringReach,
                      right: -ringReach,
                      top:
                          (AppControl.tapTarget - AppControl.switchHeight) / 2 -
                          ringReach,
                      bottom:
                          (AppControl.tapTarget - AppControl.switchHeight) / 2 -
                          ringReach,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          key: const Key('kit-switch-focus-ring'),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colors.accent,
                              width: AppStroke.line,
                            ),
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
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

/// A row with a title (and a line under it) and a [KitSwitch]: what `SwitchListTile` is, with the kit's switch. The
/// row is 48 high at least (the theme's list tile), is one tab stop, and reads to a screen reader as one switch named
/// by its title and line.
class KitSwitchListTile extends StatelessWidget {
  const KitSwitchListTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.controlAffinity = ListTileControlAffinity.trailing,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget title;
  final Widget? subtitle;

  /// Whether the switch comes after the text (the default) or before it.
  final ListTileControlAffinity controlAffinity;

  @override
  Widget build(BuildContext context) {
    final control = KitSwitch(
      value: value,
      onChanged: onChanged,
      focusable: false,
    );
    final leading = controlAffinity == ListTileControlAffinity.leading;
    // One node: the row's tap, the switch's toggled state and the words, merged.
    return MergeSemantics(
      child: ListTile(
        enabled: onChanged != null,
        title: title,
        subtitle: subtitle,
        leading: leading ? control : null,
        trailing: leading ? null : control,
        onTap: onChanged == null ? null : () => onChanged!(!value),
      ),
    );
  }
}
