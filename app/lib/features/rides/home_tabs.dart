import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/widgets/page_section_switcher.dart';

/// The title menu of Home and its Activities on a phone. Home is first and the Activities second, as in the sidebar.
PageSectionSwitcher homeSwitcher(BuildContext context, String location) {
  final l10n = context.l10n;
  return PageSectionSwitcher(
    sections: [
      (path: '/home', label: l10n.navHome, key: const Key('home-tab-home')),
      (
        path: '/home/activities',
        label: l10n.navActivities,
        key: const Key('home-tab-activities'),
      ),
    ],
    location: location,
    group: l10n.navHome,
  );
}
