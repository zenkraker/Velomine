import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_text.dart';
import '../../../core/widgets/drawer_chip.dart';
import '../../../core/widgets/labelled_field.dart';
import '../../../core/widgets/segmented_control.dart';
import '../../bikes/bike_forms.dart';
import '../club_browse.dart';
import '../club_form_view_model.dart';

/// The two choices of the "Create a club" and "Edit club" sheets: the main discipline and how people join.
class ClubFormChoices extends ConsumerWidget {
  const ClubFormChoices({super.key, required this.keyPrefix});

  /// What the keys of the sheet's controls start with.
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(clubFormViewModelProvider);
    final notifier = ref.read(clubFormViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LabelledField(
          label: l10n.createClubDiscipline,
          child: Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final d in clubDisciplines)
                DrawerChip(
                  key: Key('$keyPrefix-discipline-$d'),
                  label: bikeKindName(l10n, d),
                  selected: s.discipline == d,
                  onSelected: () => notifier.setDiscipline(d),
                ),
            ],
          ),
        ),
        LabelledField(
          label: l10n.createClubPolicy,
          child: SegmentedControl<String>(
            buttonKey: Key('$keyPrefix-policy'),
            segments: [
              ButtonSegment(
                value: 'open',
                label: AppText(l10n.createClubPolicyOpen),
              ),
              ButtonSegment(
                value: 'request',
                label: AppText(l10n.createClubPolicyRequest),
              ),
              ButtonSegment(
                value: 'code',
                label: AppText(l10n.createClubPolicyCode),
              ),
            ],
            selected: s.joinPolicy,
            onChanged: notifier.setJoinPolicy,
          ),
        ),
      ],
    );
  }
}
