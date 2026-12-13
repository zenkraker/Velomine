import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';
import 'app_text.dart';
import 'app_text_field.dart';

/// One thing a sentence was read as, drawn as a chip: tap it to change it, its cross drops it.
typedef SentenceChip = ({
  Key key,
  String label,
  VoidCallback onDeleted,
  VoidCallback? onTap,
});

/// Two readings of a sentence that pull apart: the note, and a chip for each side to keep.
typedef SentenceConflict = ({
  Key key,
  String note,
  List<({Key key, String label, VoidCallback onPressed})> choices,
});

/// The sentence field of a page: what the rider writes in their own words, the things it was read as (chips to change
/// or drop), the readings that pull apart (one chip each to choose between) and a note under it. Route search and Goals
/// both use it, so a sentence reads the same wherever it is typed.
class SentenceBox extends StatelessWidget {
  const SentenceBox({
    super.key,
    required this.fieldKey,
    required this.sendKey,
    required this.controller,
    required this.label,
    required this.hint,
    required this.sendTooltip,
    required this.reading,
    required this.onRead,
    this.chips = const [],
    this.conflicts = const [],
    this.notes = const [],
  });

  final Key fieldKey;
  final Key sendKey;
  final TextEditingController controller;
  final String label;
  final String hint;
  final String sendTooltip;

  /// Whether the sentence is being read: the send button waits.
  final bool reading;
  final ValueChanged<String> onRead;
  final List<SentenceChip> chips;
  final List<SentenceConflict> conflicts;

  /// Lines under the rest, each with its own key: what could not be used, or how the sentence was read.
  final List<({Key key, String text})> notes;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppTextField(
          fieldKey: fieldKey,
          controller: controller,
          label: label,
          hint: hint,
          maxLength: 200,
          textInputAction: TextInputAction.search,
          onDone: onRead,
          suffixIcon: IconButton(
            key: sendKey,
            tooltip: sendTooltip,
            icon: const Icon(Icons.search),
            onPressed: reading ? null : () => onRead(controller.text),
          ),
        ),
        if (chips.isNotEmpty)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final chip in chips)
                InputChip(
                  key: chip.key,
                  label: AppText(chip.label),
                  onPressed: chip.onTap,
                  onDeleted: chip.onDeleted,
                ),
            ],
          ),
        for (final conflict in conflicts)
          Column(
            key: conflict.key,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              AppText(conflict.note, token: TextToken.caption, color: muted),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final choice in conflict.choices)
                    ActionChip(
                      key: choice.key,
                      label: AppText(choice.label),
                      onPressed: choice.onPressed,
                    ),
                ],
              ),
            ],
          ),
        for (final note in notes)
          AppText(
            note.text,
            key: note.key,
            token: TextToken.caption,
            color: muted,
          ),
      ],
    );
  }
}
