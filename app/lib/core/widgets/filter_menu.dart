import 'package:material_ui/material_ui.dart';

import 'app_text.dart';

import '../theme.dart';
import '../tokens.dart';

/// The kit's compact filter dropdown: a pill on the card ground that reads "Name: Value ▾" and opens the choices under it.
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
    this.captions = const {},
  });

  final Key buttonKey;
  final String keyPrefix;

  /// The word before the colon, for example "Surface".
  final String name;

  /// Each choice's value and its label, in the order shown.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  /// A line of smaller words under an option's label, for the options that have one.
  final Map<T, String> captions;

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
            child: captions[value] == null
                ? AppText(label)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(label),
                      AppText(
                        captions[value]!,
                        token: TextToken.caption,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
          ),
      ],
      builder: (context, controller, _) => FilledButton(
        key: buttonKey,
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          minimumSize: const Size(48, AppControl.compact),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          textStyle: Theme.of(context).textTheme.bodySmall,
        ),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            AppText(
              '$name:',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            Flexible(
              child: AppText(
                current.$2,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.expand_more, size: AppIconSize.compact),
          ],
        ),
      ),
    );
  }
}
