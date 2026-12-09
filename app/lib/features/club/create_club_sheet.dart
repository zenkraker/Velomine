import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/form_sheet.dart';
import '../bikes/bike_forms.dart';
import 'club_browse.dart';
import 'start_club_view_model.dart';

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
        .read(startClubViewModelProvider.notifier)
        .start(_name.text, _homeBase.text);
    if (started && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(startClubViewModelProvider);
    final notifier = ref.read(startClubViewModelProvider.notifier);
    final failure = s.create.failure;
    return FormSheet(
      title: l10n.createClubTitle,
      saveKey: const Key('start-club'),
      saveLabel: l10n.createClubAction,
      onSave: s.create.running ? null : _create,
      error: switch ((_showProblem, failure)) {
        (true, _) when _nameMissing => l10n.createClubNameRequired,
        (true, _) when _homeBaseTooLong => l10n.createClubHomeBaseTooLong,
        (_, final failure?) => failureText(l10n, failure),
        _ => null,
      },
      children: [
        AppTextField(
          fieldKey: const Key('start-club-name'),
          controller: _name,
          label: l10n.createClubName,
          hint: l10n.createClubNameHint,
          maxLength: 100,
        ),
        AppTextField(
          fieldKey: const Key('start-club-home-base'),
          controller: _homeBase,
          label: l10n.createClubHomeBase,
          hint: l10n.createClubHomeBaseHint,
        ),
        Text(
          l10n.createClubDiscipline,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final d in clubDisciplines)
              DrawerChip(
                key: Key('start-club-discipline-$d'),
                label: bikeKindName(l10n, d),
                selected: s.discipline == d,
                // Tapping the chosen one again says nothing about the discipline.
                onSelected: () =>
                    notifier.setDiscipline(s.discipline == d ? null : d),
              ),
          ],
        ),
        Text(
          l10n.createClubPolicy,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        DropdownButtonFormField<String>(
          key: const Key('start-club-policy'),
          initialValue: s.joinPolicy,
          isExpanded: true,
          decoration: const InputDecoration(),
          items: [
            DropdownMenuItem(
              value: 'open',
              child: Text(l10n.createClubPolicyOpen),
            ),
            DropdownMenuItem(
              value: 'request',
              child: Text(l10n.createClubPolicyRequest),
            ),
            DropdownMenuItem(
              value: 'code',
              child: Text(l10n.createClubPolicyCode),
            ),
          ],
          onChanged: (policy) => notifier.setJoinPolicy(policy ?? s.joinPolicy),
        ),
      ],
    );
  }
}
