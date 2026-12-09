import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// A card in the page flow: a fill on the page colour, no border and no shadow.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.onTap,
    this.outlined = false,
  });

  final Widget child;

  /// The card's inner margin: the card padding token unless a card draws its own rows.
  final EdgeInsetsGeometry padding;

  /// Makes the whole card a target, for a card that opens the page that explains it.
  final VoidCallback? onTap;

  /// A hairline around the card, as the kit draws its empty and error cards.
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final shape = outlined
        ? RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.large),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          )
        : null;
    if (onTap == null) return Card(shape: shape, child: content);
    return Card(
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
