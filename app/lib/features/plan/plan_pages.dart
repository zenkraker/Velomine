import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/widgets/page_section_switcher.dart';
import '../../l10n/generated/app_localizations.dart';
import '../club/club_view_model.dart';
import '../training/training_view_model.dart';

/// The Plan pages in the order the sidebar and the phone's title menu show them: Training (only with auto training
/// on), Goals, My Condition and, for a club's coach, the Athletes.
List<PageSection> planPages(
  AppLocalizations l10n, {
  required bool autoTraining,
  required bool coach,
}) => [
  if (autoTraining)
    (
      path: '/training',
      label: l10n.navTraining,
      key: const Key('plan-tab-training'),
    ),
  (path: '/goals', label: l10n.navGoals, key: const Key('plan-tab-goals')),
  (
    path: '/condition',
    label: l10n.navCondition,
    key: const Key('plan-tab-condition'),
  ),
  if (coach)
    (
      path: '/club/athletes',
      label: l10n.athletesTitle,
      key: const Key('plan-tab-athletes'),
    ),
];

/// Whether the member's own plan is on and the operator allows it: the Training page exists only then.
bool autoTrainingOf(WidgetRef ref) =>
    ref.watch(trainingViewModelProvider).on &&
    (ref.watch(sessionViewModelProvider).serverInfo?.autoTrainingEnabled ??
        false);

/// Whether the member coaches in their club (its owner or a coach): the Athletes page is theirs.
bool coachOf(WidgetRef ref) {
  final role = ref.watch(clubViewModelProvider).club?.myRole;
  return role == 'owner' || role == 'coach';
}

/// The title menu of a Plan page on a phone: the pages above, `location` the current one.
PageSectionSwitcher planSwitcher(
  BuildContext context,
  WidgetRef ref,
  String location,
) => PageSectionSwitcher(
  sections: planPages(
    context.l10n,
    autoTraining: autoTrainingOf(ref),
    coach: coachOf(ref),
  ),
  location: location,
  group: context.l10n.navPlan,
);
