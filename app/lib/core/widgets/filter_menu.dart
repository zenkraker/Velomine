import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../tokens.dart';

/// The kit's compact filter dropdown: a tonal pill that reads "Name: Value ▾" and opens the choices under it.
/// Every option's item has the key `<keyPrefix><value>`; the button itself has [buttonKey].
class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    super.key,
    required this.buttonKey,
    required this.keyPrefix,
    required this.name,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Key buttonKey;
  final String keyPrefix;

  /// The word before the colon, for example "Surface".
  final String name;

  /// Each choice's value and its label, in the order shown.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final current = options.firstWhere(
      (o) => o.$1 == selected,
      orElse: () => options.first,
    );
    return MenuAnchor(
      menuChildren: [
        for (final (value, label) in options)
          MenuItemButton(
            key: Key('$keyPrefix${value ?? 'all'}'),
            style: MenuItemButton.styleFrom(
              backgroundColor: value == selected ? colors.accentSoft : null,
              foregroundColor: value == selected ? colors.accentStrong : null,
            ),
            onPressed: () => onSelected(value),
            child: Text(label),
          ),
      ],
      builder: (context, controller, _) => FilledButton.tonal(
        key: buttonKey,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Text('$name:'),
            Text(current.$2),
            const Icon(Icons.expand_more, size: AppIconSize.compact),
          ],
        ),
      ),
    );
  }
}
