import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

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
class KitSwitch extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    return KitControl(
      onActivate: onChanged == null ? null : () => onChanged!(!value),
      focusable: focusable,
      semantics: SemanticsProperties(toggled: value),
      width: AppControl.switchWidth,
      size: const Size(AppControl.switchWidth, AppControl.switchHeight),
      radius: AppRadius.pill,
      ringKey: const Key('kit-switch-focus-ring'),
      builder: (duration, curve) => AnimatedContainer(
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
            color: value ? colors.onAccent : scheme.onSurfaceVariant,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// The kit's checkbox: a 20 square with the small radius, a hairline in `outlineVariant` on the surface when off, the
/// accent with a 16 on-accent check when on, in a 48 dp tap area. Material fixes its own at 18, so the kit's is drawn
/// here. Focus, keys and [focusable] work as on [KitSwitch].
class KitCheckbox extends StatelessWidget {
  const KitCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.focusable = true,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool focusable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    return KitControl(
      onActivate: onChanged == null ? null : () => onChanged!(!value),
      focusable: focusable,
      semantics: SemanticsProperties(checked: value),
      width: AppControl.tapTarget,
      size: const Size.square(AppControl.checkbox),
      radius: AppRadius.small,
      ringKey: const Key('kit-checkbox-focus-ring'),
      builder: (duration, curve) => AnimatedContainer(
        key: const Key('kit-checkbox-box'),
        duration: duration,
        curve: curve,
        width: AppControl.checkbox,
        height: AppControl.checkbox,
        decoration: BoxDecoration(
          color: value ? colors.accent : scheme.surface,
          border: Border.all(
            color: value ? colors.accent : scheme.outlineVariant,
            width: AppStroke.hairline,
          ),
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        child: value
            ? Icon(
                Icons.check,
                size: AppControl.checkboxCheck,
                color: colors.onAccent,
              )
            : null,
      ),
    );
  }
}

/// The kit's radio: a 20 ring 2 thick in ink-muted when off, the accent with a 10 accent dot when chosen, in a 48 dp
/// tap area. Material draws its own at 16 (18 with the stroke), so the kit's is drawn here. Choosing calls
/// [onChanged] with [value]. Focus, keys and [focusable] work as on [KitSwitch].
class KitRadio<T> extends StatelessWidget {
  const KitRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.focusable = true,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool focusable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = VelomineColors.of(context);
    final chosen = value == groupValue;
    return KitControl(
      onActivate: onChanged == null ? null : () => onChanged!(value),
      focusable: focusable,
      semantics: SemanticsProperties(
        checked: chosen,
        inMutuallyExclusiveGroup: true,
      ),
      width: AppControl.tapTarget,
      size: const Size.square(AppControl.radio),
      radius: AppRadius.pill,
      ringKey: const Key('kit-radio-focus-ring'),
      builder: (duration, curve) => AnimatedContainer(
        key: const Key('kit-radio-ring'),
        duration: duration,
        curve: curve,
        width: AppControl.radio,
        height: AppControl.radio,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: chosen ? colors.accent : scheme.onSurfaceVariant,
            width: AppControl.radioRing,
          ),
        ),
        child: chosen
            ? Container(
                key: const Key('kit-radio-dot'),
                width: AppControl.radioDot,
                height: AppControl.radioDot,
                decoration: BoxDecoration(
                  color: colors.accent,
                  shape: BoxShape.circle,
                ),
              )
            : null,
      ),
    );
  }
}

/// The frame the kit's switch, checkbox and radio are built on: one semantics node with their state, a 48 high tap area, focus
/// with a 2 px accent ring 2 px outside the drawn [size], Space and Enter, and the disabled opacity.
class KitControl extends StatefulWidget {
  const KitControl({
    super.key,
    required this.onActivate,
    required this.focusable,
    required this.semantics,
    required this.width,
    required this.size,
    required this.radius,
    required this.ringKey,
    required this.builder,
  });

  final VoidCallback? onActivate;
  final bool focusable;
  final SemanticsProperties semantics;

  /// The tap area's width; it is [AppControl.tapTarget] high.
  final double width;

  /// What is drawn, centred in the tap area.
  final Size size;

  /// The drawn control's corner radius; the ring follows it.
  final double radius;
  final Key ringKey;
  final Widget Function(Duration duration, Curve curve) builder;

  @override
  State<KitControl> createState() => _KitControlState();
}

class _KitControlState extends State<KitControl> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final activate = widget.onActivate;
    final enabled = activate != null;
    final s = widget.semantics;
    // The ring sits 2 outside the control and is 2 thick: 4 beyond it.
    const ringReach = AppStroke.line * 2;
    final dx = (widget.width - widget.size.width) / 2 - ringReach;
    final dy = (AppControl.tapTarget - widget.size.height) / 2 - ringReach;
    return Semantics(
      toggled: s.toggled,
      checked: s.checked,
      inMutuallyExclusiveGroup: s.inMutuallyExclusiveGroup,
      enabled: enabled,
      onTap: activate,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled && widget.focusable,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (shown) => setState(() => _focused = shown),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              activate?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: activate,
          child: Opacity(
            opacity: enabled ? 1 : AppOpacity.disabled,
            child: SizedBox(
              width: widget.width,
              height: AppControl.tapTarget,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  widget.builder(
                    motionDuration(context, AppMotion.fast),
                    motionCurve(context, Curves.easeOut),
                  ),
                  if (_focused)
                    Positioned.fill(
                      left: dx,
                      right: dx,
                      top: dy,
                      bottom: dy,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          key: widget.ringKey,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: colors.accent,
                              width: AppStroke.line,
                            ),
                            borderRadius: BorderRadius.circular(
                              widget.radius + ringReach,
                            ),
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
  Widget build(BuildContext context) => _controlTile(
    control: KitSwitch(value: value, onChanged: onChanged, focusable: false),
    onTap: onChanged == null ? null : () => onChanged!(!value),
    title: title,
    subtitle: subtitle,
    leading: controlAffinity == ListTileControlAffinity.leading,
  );
}

/// What `CheckboxListTile` is, with the kit's checkbox: one tab stop and one screen-reader node, like
/// [KitSwitchListTile].
class KitCheckboxListTile extends StatelessWidget {
  const KitCheckboxListTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    this.subtitle,
    this.controlAffinity = ListTileControlAffinity.trailing,
    this.dense,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget title;
  final Widget? subtitle;
  final ListTileControlAffinity controlAffinity;
  final bool? dense;

  @override
  Widget build(BuildContext context) => _controlTile(
    control: KitCheckbox(value: value, onChanged: onChanged, focusable: false),
    onTap: onChanged == null ? null : () => onChanged!(!value),
    title: title,
    subtitle: subtitle,
    leading: controlAffinity == ListTileControlAffinity.leading,
    dense: dense,
  );
}

/// What `RadioListTile` is, with the kit's radio, before the text: one tab stop and one screen-reader node, like
/// [KitSwitchListTile].
class KitRadioListTile<T> extends StatelessWidget {
  const KitRadioListTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.title,
    this.subtitle,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final Widget title;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) => _controlTile(
    control: KitRadio<T>(
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      focusable: false,
    ),
    onTap: onChanged == null ? null : () => onChanged!(value),
    title: title,
    subtitle: subtitle,
    leading: true,
  );
}

// One node: the row's tap, the control's state and the words, merged.
Widget _controlTile({
  required Widget control,
  required VoidCallback? onTap,
  required Widget title,
  required Widget? subtitle,
  required bool leading,
  bool? dense,
}) => MergeSemantics(
  child: ListTile(
    enabled: onTap != null,
    dense: dense,
    title: title,
    subtitle: subtitle,
    leading: leading ? control : null,
    trailing: leading ? null : control,
    onTap: onTap,
  ),
);
