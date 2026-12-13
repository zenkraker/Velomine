import '../../core/widgets/loading_state.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/badge.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/theme.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/filter_menu.dart';
import '../../core/widgets/kit_icon_button.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/segmented_control.dart';
import '../../core/widgets/toolbar_row.dart';
import 'route_search_view.dart';
import 'route_widgets.dart';
import 'routes_state.dart';
import 'routes_view_model.dart';

class RoutesScreen extends ConsumerStatefulWidget {
  const RoutesScreen({
    super.key,
    required this.onOpen,
    required this.onAdd,
    this.onOpenReports,
    this.initialScope = 'search',
    this.tileUrl,
    this.attribution,
  });

  final void Function(String id) onOpen;
  final VoidCallback onAdd;

  /// Opens the reported routes; only a moderator (a club's admin, or the server's) is offered it.
  final VoidCallback? onOpenReports;

  /// The list the page opens on: the member's own routes, or the ones shared with them (the club page's link).
  final String initialScope;

  /// The map's tile address from the server, and the line that credits it.
  final String? tileUrl;
  final String? attribution;

  @override
  ConsumerState<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends ConsumerState<RoutesScreen> {
  /// The list the List view shows, kept while the rider looks at the map.
  String _listScope = 'mine';

  /// The phone's Filters drawer, open or folded away.
  bool _filtersOpen = false;

  void Function(String id) get onOpen => widget.onOpen;
  VoidCallback get onAdd => widget.onAdd;
  VoidCallback? get onOpenReports => widget.onOpenReports;
  String? get tileUrl => widget.tileUrl;
  String? get attribution => widget.attribution;

  @override
  void initState() {
    super.initState();
    if (widget.initialScope != 'mine') {
      // After this frame: a provider cannot change while the tree builds.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(routesViewModelProvider.notifier)
            .setScope(widget.initialScope);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(routesViewModelProvider);

    listenUserMessages(
      ref,
      context,
      routesViewModelProvider.select((s) => s.messages),
      ref.read(routesViewModelProvider.notifier).messageShown,
    );

    final notifier = ref.read(routesViewModelProvider.notifier);
    final picked = ref.watch(pickedRoutesViewModelProvider);
    listenUserMessages(
      ref,
      context,
      pickedRoutesViewModelProvider.select((s) => s.messages),
      ref.read(pickedRoutesViewModelProvider.notifier).messageShown,
    );
    final search = ref.watch(routeSearchViewModelProvider);
    final searchNotifier = ref.read(routeSearchViewModelProvider.notifier);
    final onMap = s.scope == 'search';
    if (!onMap) _listScope = s.scope;
    // The kit's toolbar: Map | List, then Source, Surface and Sort as dropdowns (the map has its own controls).
    final phone = MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth;
    final viewSwitch = SegmentedControl<bool>(
      scrollable: phone,
      buttonKey: const Key('routes-view'),
      segments: [
        ButtonSegment(
          value: true,
          icon: const Icon(Icons.map_outlined),
          label: AppText(l10n.routesViewMap),
        ),
        ButtonSegment(
          value: false,
          icon: Icon(phone ? Icons.view_agenda_outlined : Icons.grid_view),
          label: AppText(l10n.routesViewList),
        ),
      ],
      selected: onMap,
      onChanged: (map) => notifier.setScope(map ? 'search' : _listScope),
    );
    final dropdowns = [
      // The kit draws Source, Surface and Sort in both views. Source: the map covers every route the rider may see
      // (All routes); the list is one of the two lists the server gives (My routes, Shared).
      FilterMenu<String>(
        buttonKey: const Key('routes-scope'),
        keyPrefix: 'routes-scope-',
        name: l10n.routesFilterSource,
        options: [
          ('search', l10n.routesAll),
          ('mine', l10n.routesMine),
          ('shared', l10n.routesShared),
          ('picked', l10n.routesPickedCount(picked.routes.length)),
        ],
        selected: s.scope,
        onSelected: notifier.setScope,
      ),
      FilterMenu<String?>(
        buttonKey: const Key('routes-surface'),
        keyPrefix: 'routes-surface-',
        name: l10n.routesFilterSurface,
        options: [
          (null, l10n.rideFilterAll),
          for (final surface in routeSurfaceIds)
            (surface, routeSurfaceName(l10n, surface)),
        ],
        selected: onMap ? search.surface : s.surface,
        onSelected: onMap ? searchNotifier.setSurface : notifier.setSurface,
      ),
      FilterMenu<String>(
        buttonKey: const Key('routes-sort'),
        keyPrefix: 'routes-sort-',
        name: l10n.routesFilterSort,
        options: [
          for (final sort in onMap ? routeSearchSortIds : routeSortIds)
            (sort, routeSortName(l10n, sort)),
        ],
        selected: onMap ? search.sort : s.sort,
        onSelected: onMap ? searchNotifier.setSort : notifier.setSort,
      ),
      // The kit's Routes page has no more-menu: the moderators' link sits in the toolbar.
      if (onOpenReports != null)
        TextButton.icon(
          key: const Key('open-route-reports'),
          onPressed: onOpenReports,
          icon: const Icon(Icons.flag_outlined),
          label: AppText(l10n.routesReportsMenu),
        ),
    ];

    final page = PageScaffold(
      title: l10n.navRoutes,
      primaryAction: FilledButton.icon(
        key: const Key('add-route'),
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: AppText(phone ? l10n.routesAddShort : l10n.clubAddRoute),
      ),
      children: [
        // The map search has its own controls: only the choice of list stays.
        if (phone) ...[
          // The kit's phone toolbar: Map | List and one Filters button; Source, Surface and Sort open under it.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: viewSwitch),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton.icon(
                key: const Key('routes-filter'),
                onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
                icon: const Icon(Icons.tune),
                label: AppText(l10n.rideFilterTitle),
              ),
            ],
          ),
          if (onOpenReports != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('open-route-reports'),
                onPressed: onOpenReports,
                icon: const Icon(Icons.flag_outlined),
                label: AppText(l10n.routesReportsMenu),
              ),
            ),
          if (_filtersOpen)
            RoutesFilterDrawer(
              onMap: onMap,
              scope: s.scope,
              pickedCount: picked.routes.length,
              surface: onMap ? search.surface : s.surface,
              sort: onMap ? search.sort : s.sort,
              onScope: notifier.setScope,
              onSurface: onMap
                  ? searchNotifier.setSurface
                  : notifier.setSurface,
              onSort: onMap ? searchNotifier.setSort : notifier.setSort,
              onClose: () => setState(() => _filtersOpen = false),
            ),
        ] else
          ToolbarRow(children: [viewSwitch, ...dropdowns]),
        if (s.scope == 'search')
          RouteSearchView(
            onOpen: onOpen,
            tileUrl: tileUrl,
            attribution: attribution,
          )
        else ...[
          if (s.load.failure case final failure?)
            ErrorState(
              message: failureText(l10n, failure),
              actionKey: const Key('retry-routes'),
              onRetry: () =>
                  ref.read(routesViewModelProvider.notifier).refresh(),
            ),
          if (s.load.running && s.routes.isEmpty)
            const LoadingState()
          else if (s.routes.isEmpty && s.load.failure == null)
            EmptyState(
              key: const Key('no-routes'),
              message: switch (s.scope) {
                'mine' => l10n.clubRoutesEmpty,
                'picked' => l10n.routesPickedEmpty,
                _ => l10n.routesSharedEmpty,
              },
              icon: Icons.route,
              action: s.scope == 'mine'
                  ? OutlinedButton.icon(
                      key: const Key('add-route-empty'),
                      onPressed: onAdd,
                      icon: const Icon(Icons.add),
                      label: AppText(l10n.routesEmptyCta),
                    )
                  : null,
            )
          else
            CardGrid(
              children: [
                for (final route in s.routes)
                  _RouteCard(
                    route: route,
                    onOpen: onOpen,
                    tileUrl: tileUrl,
                    attribution: attribution,
                  ),
              ],
            ),
        ],
      ],
    );
    return page;
  }
}

class _RouteCard extends ConsumerWidget {
  const _RouteCard({
    required this.route,
    required this.onOpen,
    this.tileUrl,
    this.attribution,
  });

  final RouteSummaryResponse route;
  final void Function(String id) onOpen;
  final String? tileUrl;
  final String? attribution;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final phone = MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth;
    final units = ref.watch(unitsChoiceViewModelProvider);
    return AppCard(
      key: Key('route-${route.id}'),
      onTap: () => onOpen(route.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          // The name leads, as the mock-up draws the card; the line under it tells one route from another.
          AppText(route.name, token: TextToken.cardTitle),
          // The kit's phone list is names and numbers only; the line on the map is a wide card's.
          if (!phone && route.latitude.length > 1)
            // The card's own tap opens the route: the line in it does not pan or zoom.
            IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.medium),
                child: RoutePreview(
                  key: Key('route-line-${route.id}'),
                  latitude: route.latitude,
                  longitude: route.longitude,
                  showElevation: false,
                  tileUrl: tileUrl,
                  attribution: attribution,
                ),
              ),
            ),
          // The kit's footer: the surface on the left, "distance · climb · owner" on the right.
          Row(
            spacing: AppSpacing.sm,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  AppBadge(routeSurfaceName(l10n, route.surface)),
                  // Only its owner sees a hidden route, so the badge tells them why nobody else does.
                  if (route.hiddenBy != null)
                    AppBadge(
                      l10n.routeHiddenBadge,
                      key: Key('route-hidden-${route.id}'),
                      tone: AppBadgeTone.warn,
                    ),
                ],
              ),
              Expanded(
                child: AppText(
                  [
                    routeLineOf(units, route.distanceM, route.climbingM),
                    l10n.routeAddedBy(route.ownerName),
                  ].join(' · '),
                  textAlign: TextAlign.end,
                  token: TextToken.caption,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: RideThisButton(
              key: Key('ride-this-${route.id}'),
              routeId: route.id,
            ),
          ),
        ],
      ),
    );
  }
}

/// The phone's `Filters` card: Source, Surface and Sort as 40 high chips on the raised fill, and a 40 px close.
class RoutesFilterDrawer extends StatelessWidget {
  const RoutesFilterDrawer({
    super.key,
    required this.onMap,
    required this.scope,
    required this.pickedCount,
    required this.surface,
    required this.sort,
    required this.onScope,
    required this.onSurface,
    required this.onSort,
    required this.onClose,
  });

  final bool onMap;
  final String scope;

  /// How many routes the rider picked: it stands in the Picked chip.
  final int pickedCount;
  final String? surface;
  final String sort;
  final ValueChanged<String> onScope;
  final ValueChanged<String?> onSurface;
  final ValueChanged<String> onSort;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final colors = VelomineColors.of(context);
    Widget group<T>(
      String name,
      String keyPrefix,
      List<(T, String)> options,
      T selected,
      ValueChanged<T> onSelected,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        AppText(name, token: TextToken.caption, color: muted),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (value, label) in options)
              DrawerChip(
                key: Key('$keyPrefix${value ?? 'all'}'),
                label: label,
                selected: value == selected,
                onSelected: () => onSelected(value),
              ),
          ],
        ),
      ],
    );
    return AppCard(
      key: const Key('routes-filter-drawer'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  l10n.rideFilterTitle,
                  token: TextToken.cardTitle,
                ),
              ),
              KitIconButton(
                key: const Key('routes-filter-close'),
                tooltip: l10n.close,
                icon: Icons.close,
                background: colors.cardRaised,
                onPressed: onClose,
              ),
            ],
          ),
          group<String>(
            l10n.routesFilterSource,
            'routes-scope-',
            [
              ('search', l10n.routesAll),
              ('mine', l10n.routesMine),
              ('shared', l10n.routesShared),
              ('picked', l10n.routesPickedCount(pickedCount)),
            ],
            scope,
            onScope,
          ),
          group<String?>(
            l10n.routesFilterSurface,
            'routes-surface-',
            [
              (null, l10n.routesFilterAll),
              for (final s in routeSurfaceIds) (s, routeSurfaceName(l10n, s)),
            ],
            surface,
            onSurface,
          ),
          group<String>(
            l10n.routesFilterSort,
            'routes-sort-',
            [
              for (final s in onMap ? routeSearchSortIds : routeSortIds)
                (s, routeSortName(l10n, s)),
            ],
            sort,
            onSort,
          ),
        ],
      ),
    );
  }
}
