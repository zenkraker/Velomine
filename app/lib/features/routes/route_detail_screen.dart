import 'dart:async';

import '../../core/widgets/loading_state.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/hooks.dart';
import '../../core/providers.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/confirm.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/figure_grid.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/stat_card.dart';
import '../club/club_view_model.dart';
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
    this.tileUrl,
    this.attribution,
  });

  final String id;
  final VoidCallback onEdit;
  final VoidCallback onDeleted;
  final String serverUrl;
  final LinkOpener openLink;
  final String? tileUrl;
  final String? attribution;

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

    listenUserMessages(
      ref,
      context,
      routeDetailViewModelProvider(id).select((s) => s.messages),
      notifier.messageShown,
    );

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
      // Any rider who can see the route may ride it: it is listed on their Next page.
      PageMenuEntry(
        key: const Key('ride-this'),
        icon: Icons.directions_bike_outlined,
        label: l10n.routeRideThis,
        onSelected: busy
            ? () {}
            : () => scheduleMicrotask(() async {
                if (!context.mounted) return;
                final ok = await ref
                    .read(routeDetailViewModelProvider(id).notifier)
                    .rideThis();
                if (ok) ref.read(savedMarkViewModelProvider.notifier).show();
              }),
      ),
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
              builder: (_) => RouteReportSheet(send: notifier.report),
            );
          }),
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
      primaryAction: FilledButton.icon(
        key: const Key('download-route'),
        onPressed: busy ? null : () => _download(context, ref),
        icon: const Icon(Icons.download),
        label: Text(l10n.routeOpenGpx),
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
          tileUrl: tileUrl,
          attribution: attribution,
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
                    value: duration(route.estimatedTimeS),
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
          Text(
            l10n.routeEstimateNote(
              route.estimateRiderKg,
              route.estimateEffortPercent,
            ),
            key: const Key('route-estimate-note'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else if (route.isLoop != null)
          Text(
            l10n.routeEstimateUnknown,
            key: const Key('route-estimate-unknown'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        if (route.description != null && route.description!.isNotEmpty)
          SectionCard(
            title: l10n.routeDescription,
            children: [
              Text(
                route.description!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        if (route.isMine && route.hiddenBy != null)
          AppCard(
            child: Text(
              routeHiddenText(l10n, route.hiddenBy)!,
              key: const Key('route-hidden'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        if (route.isMine && route.audience == 'only_me')
          AppCard(
            child: Text(
              l10n.routeNotSharedBody,
              key: const Key('route-not-shared'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        if (!route.isMine)
          Text(
            l10n.routeOwnerOnly,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
