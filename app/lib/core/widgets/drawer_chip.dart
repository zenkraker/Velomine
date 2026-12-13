import 'package:material_ui/material_ui.dart';

import 'app_text.dart';

import '../theme.dart';
import '../tokens.dart';
import 'chip_ground.dart';

/// A choice in the Filters card a phone opens (Logbook, Routes): 36 high on the raised fill, the chosen one
/// `accent-soft` with `on-accent-soft`, with a 48 dp tap area.
class DrawerChip extends StatelessWidget {
  const DrawerChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = VelomineColors.of(context);
    return ChipGround(
      child: ChoiceChip(
        label: AppText(label),
        selected: selected,
        showCheckmark: false,
        side: BorderSide.none,
        // The theme's own `color` wins over backgroundColor, so the fills are given as a state colour.
        color: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accentSoft
              : colors.cardRaised,
        ),
        labelStyle: text.bodySmall?.copyWith(
          color: selected ? colors.onAccentSoft : null,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          // No hairline here, so the 36 is the caption's 18 and 9 above and below.
          vertical: AppControl.chipVerticalPadding + 1,
        ),
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
