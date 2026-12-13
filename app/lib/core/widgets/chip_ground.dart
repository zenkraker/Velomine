import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Wraps a [ChoiceChip] or [FilterChip] so an unselected chip is the kit's hairline outline with no fill, drawn
/// at the kit's 36 high (the theme's padding) with a 48 dp tap area (the theme's padded tap target).
///
/// A chip's own Material has no colour and falls back to the canvas colour, a grey patch on a white card in Day;
/// a clear canvas colour for the chip alone removes it.
class ChipGround extends StatelessWidget {
  const ChipGround({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(canvasColor: AppColor.none),
    child: child,
  );
}
