import '../../core/widgets/kit_icon_button.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/inline_error.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/widgets/app_card.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/fact_grid.dart';
import '../../l10n/generated/app_localizations.dart';
import 'activities_tabs.dart';
import 'bulk/bulk_upload_card.dart';
import 'bulk/bulk_upload_view_model.dart';
import 'ride_filters.dart';
import 'upload_menu.dart';
import '../../core/theme.dart';
import 'ride_title.dart';
import 'ride_type_chips.dart';
import 'rides_view_model.dart';
import '../../core/rider_mode.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/empty_state.dart';

String rideErrorText(AppLocalizations l10n, String? code) => switch (code) {
  'corrupt_file' => l10n.rideErrorCorrupt,
  'invalid_file' => l10n.rideErrorInvalid,
  'unsupported_format' => l10n.rideErrorUnsupported,
  'not_cycling' => l10n.rideErrorNotCycling,
  'no_timestamps' => l10n.rideErrorNoTimestamps,
  'no_records' || 'too_short' => l10n.rideErrorNoRecords,
  'file_too_large' => l10n.rideErrorTooLarge,
  _ => l10n.rideErrorUnknown,
};

class RidesScreen extends ConsumerStatefulWidget {
  const RidesScreen({
    super.key,
    required this.onOpen,
    required this.onOpenImport,
    this.showSoloCard = false,
    this.onOpenClubs,
    this.onDismissSoloCard,
  });

  /// Called with a ride's id when its card is pressed.
  final void Function(String id) onOpen;

  /// Called with an import's id once the archive has been sent.
  final void Function(String id) onOpenImport;

  /// Whether to point a rider without a club at the nearby clubs.
  final bool showSoloCard;
  final VoidCallback? onOpenClubs;
  final VoidCallback? onDismissSoloCard;

  @override
  ConsumerState<RidesScreen> createState() => _RidesScreenState();
}

class _RidesScreenState extends ConsumerState<RidesScreen> {
  bool _filtersOpen = false;

  @override
  void initState() {
    super.initState();
    // The offset is kept outside the screen; the list has no size yet, so it is applied after the frame.
    final scroll = ref.read(ridesScrollProvider);
    if (scroll.offset <= 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.controller.hasClients) return;
      scroll.controller.jumpTo(
        scroll.offset.clamp(0, scroll.controller.position.maxScrollExtent),
      );
    });
  }

  /// Called with a ride's id when its card is pressed.
  void Function(String id) get onOpen => widget.onOpen;
  bool get showSoloCard => widget.showSoloCard;
  VoidCallback? get onOpenClubs => widget.onOpenClubs;
  VoidCallback? get onDismissSoloCard => widget.onDismissSoloCard;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(ridesViewModelProvider);
    final layout = ref.watch(riderLayoutProvider);
    final l10n = context.l10n;
    final notifier = ref.read(ridesViewModelProvider.notifier);

    listenUserMessages(
      ref,
      context,
      ridesViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    final upload = s.upload.running
        ? null
        : () => ref.read(ridesViewModelProvider.notifier).upload();
    final startImport = s.import.running
        ? null
        : () async {
            final id = await notifier.startImport();
            if (id != null && context.mounted) widget.onOpenImport(id);
          };
    final bulk = ref.read(bulkUploadViewModelProvider.notifier);
    final bulkSupported = ref.watch(dropSourceProvider).supported;
    final bulkBusy = ref.watch(
      bulkUploadViewModelProvider.select((s) => s.busy),
    );
    final disciplineChips = _rideFilterChips(context, ref);

    // Uploading is the page's one action at every width, and its popover is the one way in.
    final primaryAction = UploadMenu(
      compact: !wide,
      uploading: s.upload.running,
      onBrowse: bulkSupported ? (bulkBusy ? null : bulk.chooseFiles) : upload,
      onStrava: startImport,
      stravaLabel: s.import.running ? l10n.importStarting : null,
    );

    final wideFilters = RideFilters(
      query: s.query,
      dateRange: s.dateRange,
      onQuery: notifier.setQuery,
      onDateRange: notifier.setDateRange,
      type: RideTypeMenu(ref: ref),
    );
    final page = PageScaffold(
      switcher: activitiesSwitcher(context, '/rides'),
      title: l10n.navRides,
      parent: l10n.navActivities,
      // The kit's web Logbook has the subtitle, its phone does not.
      subtitle: MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth
          ? l10n.ridesSubtitle
          : null,
      primaryAction: primaryAction,
      controller: ref.read(ridesScrollProvider).controller,
      refresh: notifier.refresh,
      children: [
        // The kit's Filters button, in view on a phone, opens its drawer in the page; a dot says one is on.
        if (!wide) ...[
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              key: const Key('rides-filter'),
              onPressed: () => setState(() => _filtersOpen = !_filtersOpen),
              icon: Badge(
                isLabelVisible: s.filtered,
                smallSize: 8,
                child: const Icon(Icons.tune),
              ),
              label: AppText(l10n.rideFilterTitle),
            ),
          ),
          if (_filtersOpen)
            _RidesFilterDrawer(
              chips: disciplineChips,
              onClose: () => setState(() => _filtersOpen = false),
            ),
        ],
        // Files are dropped anywhere on the page; this is the progress and the summary of a drop.
        const BulkUploadCard(),
        if (s.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('rides-error'),
            onRetry: s.load.running ? null : notifier.refresh,
          ),
        if (showSoloCard && onOpenClubs != null)
          _SoloBanner(onSee: onOpenClubs!, onDismiss: onDismissSoloCard),
        if (wide) wideFilters,
        if (s.rides.isEmpty && !s.load.running)
          if (s.filtered)
            Column(
              key: const Key('no-rides-match'),
              children: [
                EmptyState(
                  icon: Icons.search_off,
                  message: l10n.noRidesMatch,
                  action: TextButton(
                    key: const Key('clear-filters'),
                    onPressed: notifier.clearFilters,
                    child: AppText(l10n.rideFilterClear),
                  ),
                ),
              ],
            )
          else
            // The ways in are the page's own (the drop area, Upload and the menu), never a wall of
            // import buttons in the empty state.
            EmptyState(
              key: const Key('no-rides'),
              message: l10n.noRides,
              icon: Icons.directions_bike,
            ),
        CardGrid(
          children: [
            for (final ride in s.rides)
              RideCard(
                ride: ride,
                layout: layout,
                onTap: () => onOpen(ride.id),
              ),
          ],
        ),
        if (s.next != null)
          Center(
            child: TextButton(
              key: const Key('load-more'),
              onPressed: s.load.running ? null : notifier.loadMore,
              child: AppText(l10n.loadMore),
            ),
          ),
        if (s.waiting)
          const LoadingState.rows(
            key: Key('rides-loading'),
            count: 5,
            rowHeight: AppLoading.cardRowHeight,
          )
        else if (s.load.running)
          const LoadingState(),
      ],
    );
    return page;
  }
}

/// A phone's filters in the drawer the Filters button opens: the search, the dates and the type chips, all
/// applied as they are chosen.
class _RidesFilterDrawer extends ConsumerWidget {
  const _RidesFilterDrawer({required this.chips, required this.onClose});

  final List<Widget> chips;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(ridesViewModelProvider);
    final notifier = ref.read(ridesViewModelProvider.notifier);
    final l10n = context.l10n;
    return AppCard(
      key: const Key('rides-filter-drawer'),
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
                key: const Key('rides-filter-close'),
                tooltip: l10n.close,
                icon: Icons.close,
                background: VelomineColors.of(context).cardRaised,
                onPressed: onClose,
              ),
            ],
          ),
          RideFilters(
            query: s.query,
            dateRange: s.dateRange,
            onQuery: notifier.setQuery,
            onDateRange: notifier.setDateRange,
          ),
          AppText(
            l10n.rideFilterType,
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: chips,
          ),
        ],
      ),
    );
  }
}

/// The kit's compact "Type: All" menu of a wide screen: the surfaces, the trainer and the commutes.
class RideTypeMenu extends StatelessWidget {
  const RideTypeMenu({super.key, required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(ridesViewModelProvider);
    final notifier = ref.read(ridesViewModelProvider.notifier);
    final l10n = context.l10n;
    final colors = VelomineColors.of(context);
    final entries = <(String, String, bool, VoidCallback)>[
      (
        'all',
        l10n.rideFilterAll,
        s.disciplineFilter == null &&
            s.environmentFilter == null &&
            s.commuteFilter == null,
        () => notifier.setDisciplineFilter(null),
      ),
      for (final discipline in ['road', 'gravel', 'mountain', 'track'])
        (
          discipline,
          disciplineName(l10n, discipline),
          s.disciplineFilter == discipline,
          () => notifier.setDisciplineFilter(discipline),
        ),
      (
        'indoor',
        l10n.rideTypeIndoor,
        s.environmentFilter == 'indoor',
        () => notifier.setEnvironmentFilter('indoor'),
      ),
      (
        'commute',
        l10n.rideTypeCommute,
        s.commuteFilter == true,
        () => notifier.setCommuteFilter(true),
      ),
    ];
    final current = entries.firstWhere(
      (e) => e.$3,
      orElse: () => entries.first,
    );
    return MenuAnchor(
      menuChildren: [
        for (final (key, label, selected, onSelected) in entries)
          MenuItemButton(
            key: Key('filter-$key'),
            style: MenuItemButton.styleFrom(
              backgroundColor: selected ? colors.accentSoft : null,
              foregroundColor: selected ? colors.accentStrong : null,
            ),
            onPressed: onSelected,
            child: AppText(label),
          ),
      ],
      builder: (context, controller, _) => FilledButton(
        key: const Key('ride-type-menu'),
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
          foregroundColor: Theme.of(context).colorScheme.onSurface,
        ),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            AppText('${l10n.rideFilterType}:'),
            AppText(current.$2),
            const Icon(Icons.expand_more, size: AppIconSize.compact),
          ],
        ),
      ),
    );
  }
}

/// The one row of filters the design draws: a surface, the trainer (Indoor) or the commutes, never two
/// at once, because a commute can also be a gravel ride.
List<Widget> _rideFilterChips(BuildContext context, WidgetRef ref) {
  final s = ref.watch(ridesViewModelProvider);
  final notifier = ref.read(ridesViewModelProvider.notifier);
  final l10n = context.l10n;
  Widget chip(
    String key,
    String label,
    bool selected,
    VoidCallback onSelected,
  ) => DrawerChip(
    key: Key(key),
    label: label,
    selected: selected,
    onSelected: onSelected,
  );
  final none =
      s.disciplineFilter == null &&
      s.environmentFilter == null &&
      s.commuteFilter == null;
  return [
    chip('filter-all', l10n.rideFilterAll, none, () {
      notifier.setDisciplineFilter(null);
    }),
    for (final discipline in ['road', 'gravel', 'mountain', 'track'])
      chip(
        'filter-$discipline',
        disciplineName(l10n, discipline),
        s.disciplineFilter == discipline,
        () => notifier.setDisciplineFilter(discipline),
      ),
    chip(
      'filter-indoor',
      l10n.rideTypeIndoor,
      s.environmentFilter == 'indoor',
      () => notifier.setEnvironmentFilter('indoor'),
    ),
    chip(
      'filter-commute',
      l10n.rideTypeCommute,
      s.commuteFilter == true,
      () => notifier.setCommuteFilter(true),
    ),
  ];
}

/// A quiet line at the top of the list for a rider without a club, not a card competing with the rides.
class _SoloBanner extends StatelessWidget {
  const _SoloBanner({required this.onSee, this.onDismiss});

  final VoidCallback onSee;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      key: const Key('solo-club-card'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        0,
        AppSpacing.xs,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(
            Icons.explore_outlined,
            color: scheme.onSurfaceVariant,
            size: AppIconSize.medium,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(l10n.soloHintTitle, token: TextToken.bodyStrong),
                AppText(
                  l10n.soloHintBody,
                  token: TextToken.caption,
                  color: scheme.onSurfaceVariant,
                ),
                // Under the words, so the line fits a narrow phone at large text.
                TextButton(
                  key: const Key('open-nearby-from-rides'),
                  onPressed: onSee,
                  child: AppText(l10n.soloHintSee),
                ),
              ],
            ),
          ),
          KitIconButton(
            key: const Key('dismiss-solo-card'),
            framed: false,
            tooltip: l10n.soloHintDismiss,
            onPressed: onDismiss,
            icon: Icons.close,
          ),
        ],
      ),
    );
  }
}

class RideCard extends ConsumerWidget {
  const RideCard({
    super.key,
    required this.ride,
    required this.layout,
    this.onTap,
  });

  final RideResponse ride;

  /// What this rider's mode puts on a card. Required, so a card showing someone else's ride is given
  /// [RiderModeLayout.full] explicitly instead of silently following the viewer's mode.
  final RiderModeLayout layout;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final units = ref.watch(unitsChoiceViewModelProvider);
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final ready = ride.status == 'ready';
    // A file with no samples parses but says nothing: it reads as empty, not as a ride of zeros.
    final empty =
        ready && (ride.distanceM ?? 0) <= 0 && (ride.movingS ?? 0) <= 0;
    // Each number carries its name: a row of unlabelled values is a puzzle on a phone. A number the
    // ride does not have is left out, not shown as zero, and the mode decides which ones the card lists.
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth;
    // The mock-up's card: six named numbers in three columns on a wide screen, and on a phone the short names of
    // the five that fit (no speed, no cadence).
    final facts = <(String, String, String)>[
      if (ready) ...[
        if ((ride.distanceM ?? 0) > 0)
          ('distance', l10n.statDistance, km(units, ride.distanceM)),
        if ((ride.movingS ?? 0) > 0)
          (
            'moving-time',
            compact ? l10n.rideFactTime : l10n.statMovingTime,
            duration(ride.movingS),
          ),
        if ((ride.elevationGainM ?? 0) > 0)
          (
            'climbing',
            compact ? l10n.rideFactClimb : l10n.statClimbing,
            elevation(units, ride.elevationGainM),
          ),
        if (!compact && (ride.avgSpeedMs ?? 0) > 0)
          ('average-speed', l10n.rideFactAvgSpeed, kmh(units, ride.avgSpeedMs)),
        if ((ride.avgPowerW ?? 0) > 0)
          (
            'average-power',
            compact ? l10n.rideFactPower : l10n.rideFactAvgPower,
            '${ride.avgPowerW} W',
          ),
        if ((ride.avgHeartRate ?? 0) > 0)
          (
            'average-heart-rate',
            l10n.rideFactAvgHr,
            '${ride.avgHeartRate} bpm',
          ),
        if (!compact && (ride.avgCadence ?? 0) > 0)
          (
            'average-cadence',
            l10n.rideFactAvgCadence,
            '${ride.avgCadence} rpm',
          ),
      ],
    ].where((fact) => layout.rideListFacts.contains(fact.$1)).toList();
    return AppCard(
      key: Key('ride-${ride.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: AppText(
                  rideTitle(l10n, ride),
                  key: const Key('ride-title'),
                  token: TextToken.cardTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // When it happened, as the caption at the card's end rather than a line of its own. It gives
              // way to the title rather than running over the card's edge.
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppText(
                    rideDate(
                      ride.startTime ?? ride.uploadedAt,
                      compact: compact,
                    ),
                    key: const Key('ride-date'),
                    textAlign: TextAlign.end,
                    token: TextToken.caption,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (ready && rideTypeIsSet(ride))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: RideTypeChips(ride: ride),
            ),
          const SizedBox(height: AppSpacing.sm),
          if (ride.status == 'processing')
            Row(
              children: [
                const SizedBox.square(
                  dimension: AppLoading.inlineIndicator,
                  child: CircularProgressIndicator(),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppText(l10n.readingFile, key: const Key('processing')),
              ],
            )
          else if (ride.status == 'failed')
            InlineError(
              rideErrorText(l10n, ride.error),
              key: const Key('ride-failed'),
            )
          else if (empty || facts.isEmpty)
            AppText(
              l10n.rideNoData,
              key: const Key('ride-no-data'),
              token: TextToken.body,
              color: scheme.onSurfaceVariant,
            )
          else
            FactGrid(
              columns: 3,
              facts: [for (final (_, label, value) in facts) (label, value)],
            ),
        ],
      ),
    );
  }
}
