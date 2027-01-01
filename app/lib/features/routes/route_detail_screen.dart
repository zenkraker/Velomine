import 'dart:async';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import '../../core/widgets/loading_state.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/hooks.dart';
import '../../core/providers.dart';
import '../../core/confirm.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/figure_grid.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/stat_card.dart';
import '../club/club_view_model.dart';
import '../moderation/report_sheet.dart';
import '../moderation/rider_actions.dart';
import 'route_widgets.dart';
import 'routes_view_model.dart';

class RouteDetailScreen extends ConsumerWidget {
  const RouteDetailScreen({
    super.key,
    required this.id,
    required this.onEdit,
    required this.onDeleted,
    required this.serverUrl,
    required this.openLink,
  });

  final String id;
  final VoidCallback onEdit;
  final VoidCallback onDeleted;
  final String serverUrl;
  final LinkOpener openLink;

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final path = await ref
        .read(routeDetailViewModelProvider(id).notifier)
        .download();
    if (path == null || !context.mounted) return;
    await openLink(Uri.parse('$serverUrl$path'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(routeDetailViewModelProvider(id));
    final notifier = ref.read(routeDetailViewModelProvider(id).notifier);

    // The real header while the route is read, so the page is opaque from its first frame.
    if (s.load.running && s.detail == null) {
      return PageScaffold(
        title: l10n.clubRoutesTitle,
        parent: l10n.navRoutes,
        maxWidth: AppLayout.contentNarrow,
        children: const [
          LoadingState.rows(key: Key('route-loading'), count: 4),
        ],
      );
    }
    if (s.notFound) {
      return PageScaffold(
        title: l10n.clubRoutesTitle,
        parent: l10n.navRoutes,
        maxWidth: AppLayout.contentNarrow,
        children: [
          EmptyState(
            key: const Key('route-missing'),
            message: l10n.failureMissing,
            icon: Icons.route,
          ),
        ],
      );
    }
    final route = s.detail;
    if (route == null) {
      return PageScaffold(
        title: l10n.clubRoutesTitle,
        parent: l10n.navRoutes,
        maxWidth: AppLayout.contentNarrow,
        children: [
          ErrorState(
            message: s.load.failure == null
                ? l10n.couldNotLoadRide
                : failureText(l10n, s.load.failure!),
            actionKey: const Key('route-error'),
            onRetry: notifier.load,
          ),
        ],
      );
    }

    final busy = s.action.running;
    // A club's admin looks after the routes shared with their club, the server's admin the ones shared with everyone.
    final moderates =
        !route.isMine &&
        ((route.audience == 'club' &&
                ref.watch(clubViewModelProvider).club?.myRole == 'owner') ||
            (route.audience == 'everyone' &&
                ref.watch(sessionViewModelProvider).isAdmin));

    // Destructive entries open a dialog after the menu has closed, never inside its callback.
    void confirmThen({
      required String title,
      required String body,
      required String action,
      required String confirmKey,
      required Future<void> Function() run,
    }) {
      scheduleMicrotask(() async {
        if (!context.mounted) return;
        final ok = await confirmDestructive(
          context,
          title: title,
          body: body,
          action: action,
          key: Key(confirmKey),
        );
        if (ok) await run();
      });
    }

    final entries = [
      if (route.isMine)
        PageMenuEntry(
          key: const Key('edit-route'),
          icon: Icons.edit_outlined,
          label: l10n.routeEdit,
          onSelected: onEdit,
        ),
      // The member who added the route decides who sees it: nobody else gets an entry here, as the design draws it.
      if (route.isMine)
        PageMenuEntry(
          key: const Key('route-audience-menu'),
          icon: Icons.visibility_outlined,
          label: l10n.routeShareEntry,
          onSelected: busy
              ? () {}
              : () => scheduleMicrotask(() {
                  if (!context.mounted) return;
                  showSheet<void>(
                    context,
                    builder: (_) => Consumer(
                      builder: (context, ref, _) => SheetFrame(
                        title: l10n.routeAudienceTitle,
                        children: [
                          RouteAudienceChoice(
                            audience:
                                ref
                                    .watch(routeDetailViewModelProvider(id))
                                    .detail
                                    ?.audience ??
                                route.audience,
                            onChanged: notifier.setAudience,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
        ),
      if (!route.isMine)
        PageMenuEntry(
          key: const Key('report-route'),
          icon: Icons.flag_outlined,
          label: l10n.routeReport,
          onSelected: () => scheduleMicrotask(() {
            if (!context.mounted) return;
            showSheet<void>(
              context,
              builder: (_) => ReportSheet(
                title: l10n.routeReport,
                help: l10n.routeReportHelp,
                reasonLabel: l10n.routeReportReason,
                send: notifier.report,
              ),
            );
          }),
        ),
      if (!route.isMine)
        ...riderActions(
          context,
          ref,
          id: route.ownerId,
          name: route.ownerName,
          onBlocked: onDeleted,
        ),
      if (moderates)
        PageMenuEntry(
          key: const Key('hide-route'),
          icon: Icons.visibility_off_outlined,
          label: l10n.routeHideEntry,
          destructive: true,
          onSelected: busy
              ? () {}
              : () => confirmThen(
                  title: l10n.routeHideEntry,
                  body: l10n.routesReportsSubtitle,
                  action: l10n.routeHide,
                  confirmKey: 'confirm-hide-route',
                  run: () async {
                    if (await notifier.hide() && context.mounted) onDeleted();
                  },
                ),
        ),
      if (route.isMine)
        PageMenuEntry(
          key: const Key('delete-route'),
          icon: Icons.delete_outline,
          label: l10n.routeDeleteEntry,
          destructive: true,
          onSelected: busy
              ? () {}
              : () => confirmThen(
                  title: l10n.routeDeleteConfirmTitle,
                  body: l10n.routeDeleteConfirmBody(route.name),
                  action: l10n.delete,
                  confirmKey: 'confirm-delete-route',
                  run: () async {
                    if (await notifier.delete() && context.mounted) {
                      onDeleted();
                    }
                  },
                ),
        ),
    ];

    return PageScaffold(
      title: route.name,
      parent: l10n.navRoutes,
      titleKey: const Key('route-title'),
      subtitle: l10n.routeAddedBy(route.ownerName),
      maxWidth: AppLayout.contentNarrow,
      // The kit's header: Ride this beside Download GPX.
      primaryAction: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RideThisButton(key: const Key('ride-this'), routeId: id),
          FilledButton.icon(
            key: const Key('download-route'),
            onPressed: busy ? null : () => _download(context, ref),
            icon: const Icon(Icons.download),
            label: AppText(l10n.routeOpenGpx),
          ),
        ],
      ),
      menu: entries.isEmpty
          ? null
          : PageMenu(buttonKey: const Key('route-actions'), entries: entries),
      children: [
        RoutePreview(
          latitude: route.latitude,
          longitude: route.longitude,
          elevation: route.elevation,
          radius: AppRadius.large,
          mapMinHeight: (
            phone: AppChart.routeMapMinHeightPhone,
            wide: AppChart.routeMapMinHeight,
          ),
        ),
        SectionCard(
          title: l10n.routeTheRoute,
          children: [
            FigureGrid(
              // The kit's grid: two columns on a phone, three from 600 and five from 768.
              columns: switch (MediaQuery.sizeOf(context).width) {
                < 600 => 2,
                < 768 => 3,
                _ => 5,
              },
              children: [
                StatFigure(
                  label: l10n.statDistance,
                  value: km(
                    ref.watch(unitsChoiceViewModelProvider),
                    route.distanceM,
                  ),
                ),
                StatFigure(
                  label: l10n.statClimbing,
                  value: elevation(
                    ref.watch(unitsChoiceViewModelProvider),
                    route.climbingM,
                  ),
                ),
                StatFigure(
                  label: l10n.addRouteSurface,
                  value: routeSurfaceName(l10n, route.surface),
                ),
                if (route.estimatedTimeS != null)
                  StatFigure(
                    key: const Key('route-estimate'),
                    label: l10n.routeEstimatedTime,
                    value: duration(
                      route.riderTimeS.orElse(null) ?? route.estimatedTimeS,
                    ),
                  ),
                StatFigure(
                  key: const Key('route-audience-figure'),
                  label: l10n.routeAudienceTitle,
                  value: routeAudienceName(l10n, route.audience),
                ),
                // How many of the club's rides were planned on it; a route kept private has none to count.
                if (route.isShared)
                  StatFigure(
                    key: const Key('route-club-rides'),
                    label: l10n.routeClubRides,
                    value: '${route.clubRideCount}',
                  ),
              ],
            ),
          ],
        ),
        // An estimate, never a promise: it says whose effort it assumes. A line with no elevation has none.
        if (route.estimatedTimeS != null)
          AppText(
            route.riderTimeS.orElse(null) == null
                ? l10n.routeEstimateNote(
                    route.estimateRiderKg,
                    route.estimateEffortPercent,
                  )
                : route.riderTimeSource.orElse(null) == 'rides'
                ? l10n.routeEstimateNoteRides
                : l10n.routeEstimateNoteFtp,
            key: const Key('route-estimate-note'),
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          )
        else if (route.isLoop != null)
          AppText(
            l10n.routeEstimateUnknown,
            key: const Key('route-estimate-unknown'),
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        if (route.description != null && route.description!.isNotEmpty)
          SectionCard(
            title: l10n.routeDescription,
            children: [AppText(route.description!, token: TextToken.body)],
          ),
        if (route.isMine && route.hiddenBy != null)
          AppCard(
            child: AppText(
              routeHiddenText(l10n, route.hiddenBy)!,
              key: const Key('route-hidden'),
              token: TextToken.body,
            ),
          ),
        if (route.isMine && route.audience == 'only_me')
          AppCard(
            child: AppText(
              l10n.routeNotSharedBody,
              key: const Key('route-not-shared'),
              token: TextToken.body,
            ),
          ),
        if (!route.isMine)
          AppText(
            l10n.routeOwnerOnly,
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
      ],
    );
  }
}
