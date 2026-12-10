import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/labelled_field.dart';
import '../../core/widgets/segmented_control.dart';
import '../bikes/bike_forms.dart';
import 'club_browse.dart';
import 'edit_club_view_model.dart';
import 'widgets/club_labels.dart';

/// The owner's "Edit club" sheet: where the club is based, its main discipline and how people join. It pops true
/// once the club is saved.
class EditClubSheet extends ConsumerStatefulWidget {
  const EditClubSheet({super.key, required this.club});

  final ClubResponse club;

  @override
  ConsumerState<EditClubSheet> createState() => _EditClubSheetState();
}

class _EditClubSheetState extends ConsumerState<EditClubSheet> {
  late final _homeBase = TextEditingController(
    text: widget.club.homeBase ?? '',
  );
  bool _showProblem = false;

  @override
  void dispose() {
    _homeBase.dispose();
    super.dispose();
  }

  bool get _homeBaseTooLong => _homeBase.text.trim().length > 100;

  Future<void> _save() async {
    if (_homeBaseTooLong) {
      setState(() => _showProblem = true);
      return;
    }
    final saved = await ref
        .read(editClubViewModelProvider.notifier)
        .save(_homeBase.text);
    if (saved && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(editClubViewModelProvider);
    final notifier = ref.read(editClubViewModelProvider.notifier);
    return FormSheet(
      title: l10n.clubEdit,
      saveKey: const Key('edit-club-save'),
      saveLabel: s.save.running ? l10n.clubEditSaving : null,
      cancelLabel: l10n.cancel,
      onSave: s.save.running ? null : _save,
      error: s.save.failure == null ? null : l10n.clubEditFailed,
      children: [
        AppTextField(
          fieldKey: const Key('edit-club-home-base'),
          controller: _homeBase,
          label: l10n.createClubHomeBase,
          hint: l10n.clubEditHomeBaseHint,
          helper: l10n.clubEditHomeBaseHelp,
          errorText: _showProblem && _homeBaseTooLong
              ? l10n.createClubHomeBaseTooLong
              : null,
        ),
        LabelledField(
          label: l10n.createClubDiscipline,
          child: Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final d in clubDisciplines)
                DrawerChip(
                  key: Key('edit-club-discipline-$d'),
                  label: bikeKindName(l10n, d),
                  selected: s.discipline == d,
                  // Tapping the chosen one again says nothing about the discipline.
                  onSelected: () =>
                      notifier.setDiscipline(s.discipline == d ? null : d),
                ),
            ],
          ),
        ),
        LabelledField(
          label: l10n.createClubPolicy,
          child: SegmentedControl<String>(
            buttonKey: const Key('edit-club-policy'),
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
        AppText(
          clubPolicyHint(l10n, s.joinPolicy),
          key: const Key('edit-club-policy-hint'),
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        AppText(
          l10n.clubEditPolicyNote,
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
