import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:material_ui/material_ui.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_sheet.dart';
import 'club_form_view_model.dart';
import 'widgets/club_form_choices.dart';

/// The "Create a club" sheet: a name, where it is based, its main discipline and how people join. It pops true
/// once the club exists. Where it meets on the map is set afterwards, on the club's own page.
class CreateClubSheet extends ConsumerStatefulWidget {
  const CreateClubSheet({super.key});

  @override
  ConsumerState<CreateClubSheet> createState() => _CreateClubSheetState();
}

class _CreateClubSheetState extends ConsumerState<CreateClubSheet> {
  final _name = TextEditingController();
  final _homeBase = TextEditingController();
  bool _showProblem = false;

  @override
  void dispose() {
    _name.dispose();
    _homeBase.dispose();
    super.dispose();
  }

  bool get _nameMissing => _name.text.trim().isEmpty;
  bool get _homeBaseTooLong => _homeBase.text.trim().length > 100;

  Future<void> _create() async {
    if (_nameMissing || _homeBaseTooLong) {
      setState(() => _showProblem = true);
      return;
    }
    final started = await ref
        .read(clubFormViewModelProvider.notifier)
        .start(_name.text, _homeBase.text);
    if (started && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(clubFormViewModelProvider);
    final failure = s.save.failure;
    return FormSheet(
      title: l10n.createClubTitle,
      saveKey: const Key('start-club'),
      saveLabel: l10n.createClubAction,
      onSave: s.save.running ? null : _create,
      error: failure == null ? null : failureText(l10n, failure),
      children: [
        AppTextField(
          fieldKey: const Key('start-club-name'),
          controller: _name,
          label: l10n.createClubName,
          hint: l10n.createClubNameHint,
          maxLength: 100,
          errorText: _showProblem && _nameMissing
              ? l10n.createClubNameRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppTextField(
          fieldKey: const Key('start-club-home-base'),
          controller: _homeBase,
          label: l10n.createClubHomeBase,
          hint: l10n.createClubHomeBaseHint,
          errorText: _showProblem && _homeBaseTooLong
              ? l10n.createClubHomeBaseTooLong
              : null,
          onChanged: (_) => setState(() {}),
        ),
        const ClubFormChoices(keyPrefix: 'start-club'),
      ],
    );
  }
}
