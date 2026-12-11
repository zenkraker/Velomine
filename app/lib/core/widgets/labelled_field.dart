import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';
import 'app_text.dart';

/// A form label above a control that carries no label of its own (chips, a segmented control), in the
/// muted caption every field label uses, with a problem under the control like a field's.
class LabelledField extends StatelessWidget {
  const LabelledField({
    super.key,
    required this.label,
    required this.child,
    this.errorText,
    this.helperText,
  });

  final String label;
  final Widget child;
  final String? errorText;

  /// A muted line under the control that says what the choice does.
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppText(
          label,
          token: TextToken.caption,
          color: scheme.onSurfaceVariant,
        ),
        child,
        if (helperText case final helper?)
          AppText(
            helper,
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
        if (errorText case final error?)
          Semantics(
            liveRegion: true,
            child: AppText(
              error,
              token: TextToken.caption,
              color: scheme.error,
            ),
          ),
      ],
    );
  }
}
