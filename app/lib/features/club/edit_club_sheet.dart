import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_sheet.dart';
import 'club_form_view_model.dart';
import 'widgets/club_form_choices.dart';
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
        .read(clubFormViewModelProvider.notifier)
        .save(_homeBase.text);
    if (saved && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(clubFormViewModelProvider);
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
        const ClubFormChoices(keyPrefix: 'edit-club'),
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
