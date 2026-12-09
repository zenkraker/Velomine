import 'package:material_ui/material_ui.dart';

import '../../core/l10n.dart';
import '../../core/widgets/page_section_switcher.dart';

/// One Progress page as the tabs show it: its route, its name and the key a test finds it by.
typedef ProgressTab = PageSection;

/// The five Progress pages, in the order the sidebar and the tabs show them.
List<ProgressTab> progressTabs(BuildContext context) {
  final l10n = context.l10n;
  return [
    (
      path: '/progress',
      label: l10n.navOverview,
      key: const Key('progress-tab-overview'),
    ),
    (
      path: '/progress/fitness',
      label: l10n.fitness,
      key: const Key('progress-tab-fitness'),
    ),
    (
      path: '/progress/power',
      label: l10n.metricPower,
      key: const Key('progress-tab-power'),
    ),
    (
      path: '/progress/totals',
      label: l10n.navTotals,
      key: const Key('progress-tab-totals'),
    ),
    (
      path: '/progress/wellbeing',
      label: l10n.wellbeing,
      key: const Key('progress-tab-wellbeing'),
    ),
  ];
}

/// The title menu of a Progress page on a phone: the five pages, `location` the current one.
PageSectionSwitcher progressSwitcher(BuildContext context, String location) =>
    PageSectionSwitcher(
      sections: progressTabs(context),
      location: location,
      group: context.l10n.navProgress,
    );
