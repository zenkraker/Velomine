import 'package:material_ui/material_ui.dart';

import '../../core/widgets/chip_ground.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/segmented_control.dart';
import '../../core/widgets/toolbar_row.dart';
import 'route_widgets.dart';
import 'routes_state.dart';
import 'routes_view_model.dart';

/// The routes the rider may see, on a map: pan or zoom and, once the map is still, the best fifty that start in view
/// appear as pins with a list beside them. Each card says how long the route would take the rider, worked out from their
/// own FTP and weight (the reference rider's, labelled, when they have none). Exact controls sit above the map.
class RouteSearchView extends ConsumerStatefulWidget {
  const RouteSearchView({
    super.key,
    required this.onOpen,
    this.tileUrl,
    this.attribution,
  });

  final void Function(String id) onOpen;
  final String? tileUrl;
  final String? attribution;

  /// Under this width the list goes under the map instead of beside it.
  static const _sideBySide = 900.0;

  @override
  ConsumerState<RouteSearchView> createState() => _RouteSearchViewState();
}

class _RouteSearchViewState extends ConsumerState<RouteSearchView> {
  final _sentence = TextEditingController();

  void Function(String id) get onOpen => widget.onOpen;
  String? get tileUrl => widget.tileUrl;
  String? get attribution => widget.attribution;

  @override
  void dispose() {
    _sentence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(routeSearchViewModelProvider);
    final notifier = ref.read(routeSearchViewModelProvider.notifier);
    final colors = VelomineColors.of(context);
    final units = ref.watch(unitsChoiceViewModelProvider);

    listenUserMessages(
      ref,
      context,
      routeSearchViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    final selected = s.selected;
    final map = ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Semantics(
        label: l10n.routesSearchMapLabel,
        child: AppMap(
          key: const Key('route-search-map'),
          tileUrl: tileUrl,
          attribution: attribution,
          center: s.center,
          zoom: s.zoom,
          interactive: true,
          dimTiles: true,
          onMoved: notifier.moved,
          onViewChanged: notifier.viewChanged,
          lines: [
            if (selected != null && selected.latitude.length > 1)
              AppMapLine(
                points: [
                  for (var i = 0; i < selected.latitude.length; i++)
                    (lat: selected.latitude[i], lon: selected.longitude[i]),
                ],
                color: colors.accentStrong,
                width: AppRouteSearch.line,
                borderColor: colors.routeGlow,
                borderWidth: AppRouteSearch.lineGlow,
              ),
          ],
          dots: [
            for (final hit in s.hits)
              AppMapDot(
                id: hit.id,
                at: (lat: hit.startLatitude, lon: hit.startLongitude),
                color: hit.id == s.selectedId
                    ? colors.accentStrong
                    : colors.accent,
                ringColor: Theme.of(context).colorScheme.surface,
                size: hit.id == s.selectedId
                    ? AppRouteSearch.pinSelected
                    : AppRouteSearch.pin,
                ringWidth: AppRouteSearch.pinRing,
                onTap: () => notifier.select(hit.id),
              ),
          ],
        ),
      ),
    );

    // The kit's `In this area` card: a heading with the count, a tile for each route, a link to the chosen one.
    Widget listCard({required bool openLink}) => AppCard(
      key: const Key('route-search-rail'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.routesInThisArea,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                l10n.routesInView(s.hits.length),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (s.load.failure case final failure?)
            ErrorState(
              message: failureText(l10n, failure),
              actionKey: const Key('retry-route-search'),
              onRetry: notifier.search,
            ),
          if (s.hits.isEmpty && !s.load.running && s.load.failure == null)
            Text(
              l10n.routesSearchEmpty,
              key: const Key('route-search-empty'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          for (final hit in s.sortedHits)
            _hitCard(context, notifier, hit, hit.id == s.selectedId, units),
          if (s.hasMore)
            Text(
              l10n.routesSearchMore,
              key: const Key('route-search-more'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (selected != null && openLink)
            CardLink(
              l10n.routeSearchOpen,
              onPressed: () => onOpen(selected.id),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        _sentenceBox(context, s, notifier),
        _controls(context, s, notifier),
        LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth >= RouteSearchView._sideBySide
              ? SizedBox(
                  height: AppRouteSearch.mapHeightSide,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.lg,
                    children: [
                      Expanded(flex: 3, child: map),
                      Expanded(
                        flex: 2,
                        child: SingleChildScrollView(
                          child: listCard(openLink: true),
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    SizedBox(
                      height: AppRouteSearch.mapHeightStacked,
                      child: map,
                    ),
                    // The kit's phone: the chosen route's card under the map, with its way in.
                    if (selected != null) _preview(context, selected, units),
                    listCard(openLink: false),
                  ],
                ),
        ),
      ],
    );
  }

  /// The sentence box: what the rider feels like riding, in their own words. Under it the wishes it was read as, as chips
  /// the rider can drop; wishes that pull apart, as chips to choose between; and what could not be used.
  Widget _sentenceBox(
    BuildContext context,
    RouteSearchState s,
    RouteSearchViewModel notifier,
  ) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppTextField(
          fieldKey: const Key('route-search-sentence'),
          controller: _sentence,
          label: l10n.routesIntentLabel,
          hint: l10n.routesIntentHint,
          maxLength: 200,
          textInputAction: TextInputAction.search,
          onDone: notifier.interpret,
          suffixIcon: IconButton(
            key: const Key('route-search-sentence-send'),
            tooltip: l10n.routesIntentSend,
            icon: const Icon(Icons.search),
            onPressed: s.reading.running
                ? null
                : () => notifier.interpret(_sentence.text),
          ),
        ),
        if (s.wishes.isNotEmpty || s.conflicts.isNotEmpty)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final wish in s.wishes)
                InputChip(
                  key: Key('wish-$wish'),
                  label: Text(routeIntentName(l10n, wish)),
                  onDeleted: () => notifier.removeWish(wish),
                ),
            ],
          ),
        for (final conflict in s.conflicts)
          Column(
            key: Key('wish-conflict-${conflict.a}-${conflict.b}'),
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                l10n.routesIntentConflict(
                  routeIntentName(l10n, conflict.a),
                  routeIntentName(l10n, conflict.b),
                ),
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: muted),
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final side in [conflict.a, conflict.b])
                    ActionChip(
                      key: Key('choose-$side'),
                      label: Text(routeIntentName(l10n, side)),
                      onPressed: () => notifier.chooseWish(conflict, side),
                    ),
                ],
              ),
            ],
          ),
        if (s.unusable.isNotEmpty)
          Text(
            l10n.routesIntentUnusable(s.unusable.join(', ')),
            key: const Key('route-search-unusable'),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: muted),
          ),
        if (s.reading.value?.mode == 'words')
          Text(
            l10n.routesIntentWords,
            key: const Key('route-search-words'),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: muted),
          ),
      ],
    );
  }

  /// The exact controls: surface, longest distance, longest time, and what the rider can ride at their easy effort.
  Widget _controls(
    BuildContext context,
    RouteSearchState s,
    RouteSearchViewModel notifier,
  ) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ToolbarRow(
          children: [
            SegmentedControl<double?>(
              scrollable: true,
              buttonKey: const Key('route-search-distance'),
              segments: [
                ButtonSegment(value: null, label: Text(l10n.routesAnyDistance)),
                for (final km in const [30000.0, 60000.0, 100000.0])
                  ButtonSegment(
                    value: km,
                    label: Text(l10n.routesUpTo('${(km / 1000).round()} km')),
                  ),
              ],
              selected: s.maxDistanceM,
              onChanged: notifier.setMaxDistance,
            ),
            SegmentedControl<double?>(
              scrollable: true,
              buttonKey: const Key('route-search-time'),
              segments: [
                ButtonSegment(value: null, label: Text(l10n.routesAnyTime)),
                for (final seconds in const [3600.0, 7200.0, 10800.0])
                  ButtonSegment(
                    value: seconds,
                    label: Text(
                      l10n.routesUpTo('${(seconds / 3600).round()} h'),
                    ),
                  ),
              ],
              selected: s.maxTimeS,
              onChanged: notifier.setMaxTime,
            ),
            ChipGround(
              child: FilterChip(
                key: const Key('route-search-easy'),
                label: Text(l10n.routesEasyOnly),
                selected: s.easy,
                onSelected: notifier.setEasy,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _hitCard(
    BuildContext context,
    RouteSearchViewModel notifier,
    RouteSearchHit hit,
    bool selected,
    Units units,
  ) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final time = hit.estimatedTimeS;
    final colors = VelomineColors.of(context);
    final badges = [
      if (!hit.isMine) AppBadge(routeAudienceName(l10n, hit.audience)),
      if (hit.isEasy == true)
        AppBadge(l10n.routeEasyBadge, tone: AppBadgeTone.good),
    ];
    return Material(
      key: Key('search-route-${hit.id}'),
      color: colors.cardRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.medium),
        side: selected ? BorderSide(color: colors.accentSoft) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => notifier.select(hit.id),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(child: Text(hit.name, style: text.titleSmall)),
                  Text(
                    routeSurfaceName(l10n, hit.surface),
                    style: text.bodySmall?.copyWith(
                      color: selected ? colors.accentStrong : muted,
                    ),
                  ),
                ],
              ),
              Text(
                [
                  routeLineOf(units, hit.distanceM, hit.climbingM),
                  hit.isMine
                      ? l10n.routeSearchYours
                      : l10n.routeAddedBy(hit.ownerName),
                ].join(' · '),
                style: text.bodySmall?.copyWith(color: muted),
              ),
              if (time != null)
                Text(
                  hit.isReferenceEstimate
                      ? l10n.routeSearchEstimateReference(
                          duration(time),
                          hit.effortWatts,
                        )
                      : l10n.routeSearchEstimateYou(
                          duration(time),
                          hit.effortWatts,
                        ),
                  key: Key('search-estimate-${hit.id}'),
                  style: text.bodyMedium,
                )
              else
                Text(
                  l10n.routeSearchNoEstimate,
                  style: text.bodySmall?.copyWith(color: muted),
                ),
              if (badges.isNotEmpty)
                Wrap(spacing: AppSpacing.sm, children: badges),
            ],
          ),
        ),
      ),
    );
  }

  /// The phone's card for the chosen route: its name and surface, "distance · climb · owner" and the way in.
  Widget _preview(BuildContext context, RouteSearchHit hit, Units units) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return AppCard(
      key: const Key('route-search-preview'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: Text(hit.name, style: text.titleMedium)),
              AppBadge(routeSurfaceName(l10n, hit.surface)),
            ],
          ),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(
                  [
                    routeLineOf(units, hit.distanceM, hit.climbingM),
                    hit.isMine
                        ? l10n.routeSearchYours
                        : l10n.routeAddedBy(hit.ownerName),
                  ].join(' · '),
                  style: text.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              CardLink(l10n.routeSearchOpen, onPressed: () => onOpen(hit.id)),
            ],
          ),
        ],
      ),
    );
  }
}
