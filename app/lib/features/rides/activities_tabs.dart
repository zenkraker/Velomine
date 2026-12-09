import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/widgets/page_section_switcher.dart';

/// The title menu of Next and the Logbook on a phone. Next is first and the Logbook second, as in the sidebar.
PageSectionSwitcher activitiesSwitcher(BuildContext context, String location) {
  final l10n = context.l10n;
  return PageSectionSwitcher(
    sections: [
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
    ],
    location: location,
    group: l10n.navActivities,
  );
}
