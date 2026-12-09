import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'floating_nav_pill.dart';

/// One page of a group of sibling pages: its route, its name and the key a test finds it by.
typedef PageSection = ({String path, String label, Key key});

/// The phone's section switcher (`velomine-switcher`): the page title itself is a 48 high button with a
/// chevron that opens a small menu of the sibling pages (Activities: Next and Logbook; Progress: Overview,
/// Fitness, Power, Totals, Wellbeing). The current page is on `accent-soft`. From 600 dp the sidebar or the
/// rail holds the pages, so [PageScaffold] draws this only below that width.
class PageSectionSwitcher extends StatelessWidget {
  const PageSectionSwitcher({
    super.key,
    required this.sections,
    required this.location,
    required this.group,
  });

  final List<PageSection> sections;

  /// The route on screen: its entry is the current one.
  final String location;

  /// The name of the group, "Progress": the menu is announced as "Progress sections".
  final String group;

  /// The key of the title button, for a test that opens the menu.
  static const triggerKey = Key('section-switcher');

  @override
  Widget build(BuildContext context) {
    final colors = VelomineColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final current = sections.firstWhere(
      (s) => s.path == location,
      orElse: () => sections.first,
    );
    final label = context.l10n.sectionsOf(group);
    return MenuAnchor(
      alignmentOffset: const Offset(0, AppSpacing.xs),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.cardRaised),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: WidgetStatePropertyAll(floatShadowOf(context).first.color),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(AppSpacing.xs)),
        minimumSize: const WidgetStatePropertyAll(Size(210, 0)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.large)),
          ),
        ),
      ),
      menuChildren: [
        for (final section in sections)
          MenuItemButton(
            key: section.key,
            style: MenuItemButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(AppRadius.medium),
                ),
              ),
              backgroundColor: section == current ? colors.accentSoft : null,
              foregroundColor: section == current
                  ? colors.onAccentSoft
                  : scheme.onSurface,
            ),
            onPressed: () {
              if (section.path != location) context.go(section.path);
            },
            child: Text(
              section.label,
              style: VelomineText.of(context).navLabel,
            ),
          ),
      ],
      builder: (context, controller, _) => Semantics(
        header: true,
        button: true,
        expanded: controller.isOpen,
        label: '${current.label}, $label',
        excludeSemantics: true,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
        child: InkWell(
          key: triggerKey,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.xs,
              children: [
                Flexible(
                  child: Text(
                    current.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VelomineText.of(context).pageTitleMobile,
                  ),
                ),
                AnimatedRotation(
                  turns: controller.isOpen ? 0.5 : 0,
                  duration: motionDuration(context, AppMotion.fast),
                  child: Icon(
                    Icons.expand_more,
                    size: 22,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
