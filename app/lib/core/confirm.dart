import 'widgets/kit_icon_button.dart';
import 'widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'motion.dart';
import 'tokens.dart';

/// Asks before something is lost for good: one dialog with Cancel and a red action that names what it does.
/// Returns true only when the action is chosen; Cancel, a tap outside and Back all return false.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Key key,
  String? cancelLabel,
}) => _confirm(
  context,
  title: title,
  body: body,
  action: action,
  key: key,
  cancelLabel: cancelLabel,
  destructive: true,
);

/// Asks before something that is not lost for good, such as approving a request: the same dialog with
/// a normal primary action. Returns true only when the action is chosen.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Key key,
  String? cancelLabel,
}) => _confirm(
  context,
  title: title,
  body: body,
  action: action,
  key: key,
  cancelLabel: cancelLabel,
  destructive: false,
);

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
  required Key key,
  required bool destructive,
  String? cancelLabel,
}) async {
  final sure = await showDialog<bool>(
    context: context,
    animationStyle: reduceMotion(context)
        ? AnimationStyle.noAnimation
        : AnimationStyle(
            duration: AppMotion.standard,
            curve: AppMotion.emphasized,
            reverseDuration: AppMotion.exit,
            reverseCurve: AppMotion.exitCurve,
          ),
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        // `modal-standard`: a 40 px close button at the top end, a 48 dp hit area.
        title: Row(
          children: [
            Expanded(child: AppText(title)),
            KitIconButton(
              key: const Key('dialog-close'),
              tooltip: context.l10n.close,
              icon: Icons.close,
              framed: false,
              onPressed: () => Navigator.pop(context, false),
            ),
          ],
        ),
        content: AppText(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: AppText(cancelLabel ?? context.l10n.cancel),
          ),
          FilledButton(
            key: key,
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: AppText(action),
          ),
        ],
      );
    },
  );
  return sure == true;
}
