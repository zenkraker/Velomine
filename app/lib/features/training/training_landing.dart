import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_text.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../plan/plan_pages.dart';

/// The Training page while auto training is off: what it does, and the button to its setup.
class TrainingLanding extends ConsumerWidget {
  const TrainingLanding({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return PageScaffold(
      title: l10n.navTraining,
      parent: l10n.navPlan,
      switcher: planSwitcher(context, ref, '/training'),
      subtitle: l10n.trainingOffNote,
      children: [
        SectionCard(
          key: const Key('training-off-card'),
          title: l10n.trainingOffTitle,
          description: l10n.trainingOffBody,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                key: const Key('training-set-up'),
                onPressed: () => context.push('/training/setup'),
                child: AppText(l10n.trainingSetupTitle),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
