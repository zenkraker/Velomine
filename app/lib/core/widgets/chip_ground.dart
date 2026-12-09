import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Wraps a [ChoiceChip] or [FilterChip] so an unselected chip is the kit's hairline outline with no fill, drawn
/// at the kit's 26 high with a 48 dp tap area.
///
/// A chip's own Material has no colour and falls back to the canvas colour, a grey patch on a white card in Day;
/// a clear canvas colour for the chip alone removes it. The lowest density gives the 26 high chip (Material's
/// is 32 at least), and takes the padded tap target down with it, so the 48 is added back here: the box is 48
/// high and a tap in it, above or below the chip, reaches the chip.
class ChipGround extends StatelessWidget {
  const ChipGround({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => _TapPad(
    child: Theme(
      data: Theme.of(context).copyWith(
        canvasColor: Colors.transparent,
        visualDensity: const VisualDensity(vertical: -4),
      ),
      child: child,
    ),
  );
}

class _TapPad extends SingleChildRenderObjectWidget {
  const _TapPad({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapPad();
}

class _RenderTapPad extends RenderShiftedBox {
  _RenderTapPad() : super(null);

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(constraints.loosen(), parentUsesSize: true);
    size = constraints.constrain(
      Size(
        child.size.width,
        child.size.height < AppControl.tapTarget
            ? AppControl.tapTarget
            : child.size.height,
      ),
    );
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(
      size - child.size as Offset,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child!;
    final offset = (child.parentData! as BoxParentData).offset;
    // A tap in the padding above or below counts as a tap at the chip's nearest edge.
    final local = Offset(
      position.dx - offset.dx,
      (position.dy - offset.dy).clamp(0.0, child.size.height - 0.01),
    );
    return result.addWithPaintOffset(
      offset: offset,
      position: position,
      hitTest: (result, _) => child.hitTest(result, position: local),
    );
  }
}
