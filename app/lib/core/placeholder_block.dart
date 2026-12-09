import 'package:material_ui/material_ui.dart';

import 'motion.dart';
import 'tokens.dart';

/// A neutral block the size of content that is still loading, so the layout does not jump when it arrives.
/// It pulses slowly, as the kit's `animate-pulse` skeleton, and holds still when the system asks for less motion.
class PlaceholderBlock extends StatefulWidget {
  const PlaceholderBlock({
    super.key,
    required this.height,
    this.width,
    this.radius = AppRadius.small,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  State<PlaceholderBlock> createState() => _PlaceholderBlockState();
}

class _PlaceholderBlockState extends State<PlaceholderBlock>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.5).animate(_pulse),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    ),
  );
}
