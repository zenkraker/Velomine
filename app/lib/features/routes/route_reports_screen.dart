import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import 'route_widgets.dart';
import 'routes_view_model.dart';

/// The reported and hidden routes in a moderator's scope: what riders said was wrong, and a button to hide the route
/// from the people it was shared with or to show it again. The route stays with its owner either way.
class RouteReportsScreen extends ConsumerWidget {
  const RouteReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(routeReportsViewModelProvider);
    final notifier = ref.read(routeReportsViewModelProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    listenUserMessages(
      ref,
      context,
      routeReportsViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    return PageScaffold(
      title: l10n.routesReportsTitle,
      parent: l10n.navRoutes,
      subtitle: l10n.routesReportsSubtitle,
      refresh: notifier.refresh,
      children: [
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('retry-route-reports'),
            onRetry: notifier.refresh,
          ),
        if (s.load.running && s.reports.isEmpty)
          const LoadingState()
        else if (s.reports.isEmpty && s.load.failure == null)
          EmptyState(
            key: const Key('no-route-reports'),
            message: l10n.routesReportsEmpty,
            icon: Icons.flag_outlined,
          )
        else
          CardGrid(
            children: [
              for (final report in s.reports)
                AppCard(
                  key: Key('route-report-${report.routeId}'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      AppText(report.name, token: TextToken.cardTitle),
                      AppText(
                        [
                          l10n.routeAddedBy(report.ownerName),
                          routeAudienceName(l10n, report.audience),
                        ].join(' · '),
                        token: TextToken.caption,
                        color: scheme.onSurfaceVariant,
                      ),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          if (report.reportCount > 0)
                            AppBadge(
                              l10n.routeReportCount(report.reportCount),
                              tone: AppBadgeTone.care,
                            ),
                          if (report.hiddenBy != null)
                            AppBadge(
                              l10n.routeHiddenBadge,
                              tone: AppBadgeTone.warn,
                            ),
                        ],
                      ),
                      for (final reason in report.reasons)
                        AppText('“$reason”', token: TextToken.body),
                      Row(
                        spacing: AppSpacing.sm,
                        children: [
                          if (report.hiddenBy == null)
                            OutlinedButton(
                              key: Key('hide-${report.routeId}'),
                              onPressed: s.action.running
                                  ? null
                                  : () => notifier.hide(report.routeId),
                              child: AppText(l10n.routeHide),
                            )
                          else
                            OutlinedButton(
                              key: Key('show-${report.routeId}'),
                              onPressed: s.action.running
                                  ? null
                                  : () => notifier.show(report.routeId),
                              child: AppText(l10n.routeShowAgain),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
