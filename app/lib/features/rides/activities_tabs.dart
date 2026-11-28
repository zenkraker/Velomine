import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/widgets/chip_row.dart';

/// The Activities pages as chips in one row, under 600 dp only: a phone has nowhere else to put them, while a
/// wider window has the rail or the sidebar. Next is first and the Logbook second, as in the sidebar.
class ActivitiesTabs extends StatelessWidget {
  const ActivitiesTabs({super.key, required this.location});

  /// The route on screen: its chip is the chosen one.
  final String location;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = [
      (
        path: '/next',
        label: l10n.navNext,
        key: const Key('activities-tab-next'),
      ),
      (
        path: '/rides',
        label: l10n.navRides,
        key: const Key('activities-tab-logbook'),
      ),
    ];
    return ChipRow(
      selected: tabs.indexWhere((tab) => tab.path == location),
      chips: [
        for (final tab in tabs)
          ChoiceChip(
            key: tab.key,
            label: Text(tab.label),
            selected: location == tab.path,
            onSelected: (_) {
              if (location != tab.path) context.go(tab.path);
            },
          ),
      ],
    );
  }
}
