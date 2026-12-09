import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/hooks.dart';
import '../../core/l10n.dart';
import '../../home_shell.dart' show feedbackUrl;

/// "Velomine plans your week from your rides. It is new: tell us what feels wrong." with the feedback form,
/// where auto training is switched on and where it is set up.
class AutoTrainingNote extends ConsumerWidget {
  const AutoTrainingNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppText.rich(
      TextSpan(
        text: '${l10n.autoTrainingSentence} ',
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: InkWell(
              key: const Key('training-feedback'),
              onTap: () => ref.read(linkOpenerProvider)(feedbackUrl),
              child: AppText(
                l10n.autoTrainingFeedback,
                token: TextToken.body,
                color: scheme.primary,
                underline: true,
              ),
            ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
      token: TextToken.body,
      color: scheme.onSurfaceVariant,
    );
  }
}
