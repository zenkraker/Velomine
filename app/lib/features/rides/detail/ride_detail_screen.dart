import 'dart:async' show scheduleMicrotask;

import '../../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../../core/failure.dart';
import '../../../core/format.dart';
import '../../../core/heart_rate_zones.dart';
import '../../../core/hooks.dart';
import '../../../core/placeholder_block.dart';
import '../../../core/confirm.dart';
import '../../../core/l10n.dart';
import '../../../core/rider_mode.dart';
import '../../../core/theme.dart';
import '../../../core/user_message_text.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../core/widgets/toolbar_row.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../rides_screen.dart';
import '../ride_text_sheet.dart';
import '../ride_title.dart';
import '../ride_type_chips.dart';
import '../ride_type_sheet.dart';
import '../../training/events_view_model.dart';
import 'lap_range.dart';
import 'lap_table.dart';
import 'effort_word.dart';
import 'power_record_chips.dart';
import 'ride_detail_state.dart';
import 'ride_detail_view_model.dart';
import 'ride_feel_card.dart';
import 'ride_selection.dart';
import 'ride_series.dart';
import 'route_map.dart';
import 'scale.dart';
import 'series_chart.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/figure_grid.dart';
import '../../../core/widgets/error_state.dart';
import '../../../core/widgets/form_sheet.dart';
import '../../../core/widgets/ftp_suggestion_card.dart';
import '../../../core/widgets/heart_rate_note_card.dart';
import '../../../core/widgets/training_question_card.dart';
import '../../../core/widgets/inline_error.dart';
import '../../../core/widgets/more_details.dart';
import 'details_open.dart';
import '../../../core/widgets/page_menu.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/segmented_control.dart';
import '../../../core/units.dart';
import '../../../core/widgets/source_note.dart';
import '../../accounts/effort_source_text.dart';

/// The two shapes the server hands a ride's file out in.
const rideFileFormatOriginal = 'original';
const rideFileFormatFit = 'fit';

/// Whether the ride's own file is already a FIT file, so the server only has to hand it back.
bool isFitFile(String fileName) {
  final name = fileName.toLowerCase();
  return name.endsWith('.fit') || name.endsWith('.fit.gz');
}

class RideDetailScreen extends ConsumerWidget {
  const RideDetailScreen({
    super.key,
    required this.id,
    required this.layout,
    required this.onDeleted,
    required this.serverUrl,
    required this.openLink,
    this.tileUrl,
    this.attribution,
  });

  final String id;

  /// The server this session belongs to, used for the ride file's download address.
  final String serverUrl;

  /// Opens the download in the browser, which saves it.
  final LinkOpener openLink;

  /// What this rider's mode puts first. Required, so a screen showing someone else's ride is given
  /// [RiderModeLayout.full] explicitly instead of silently following the viewer's mode.
  final RiderModeLayout layout;
  final VoidCallback onDeleted;
  final String? tileUrl;
  final String? attribution;

  /// Offers the ride's file to the browser: the original as received, or a FIT file written from it.
  Future<void> _download(
    BuildContext context,
    WidgetRef ref,
    String format,
  ) async {
    final path = await ref
        .read(rideDetailViewModelProvider(id).notifier)
        .rideFileLink(format);
    if (path == null || !context.mounted) return;
    await openLink(Uri.parse('$serverUrl$path'));
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.deleteRideTitle,
      body: l10n.deleteRideBody,
      action: l10n.delete,
      key: const Key('confirm-delete'),
    );
    if (ok &&
        await ref.read(rideDetailViewModelProvider(id).notifier).deleteRide()) {
      onDeleted();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(rideDetailViewModelProvider(id));
    final selection = ref.watch(rideSelectionProvider(id));
    final l10n = context.l10n;

    listenUserMessages(
      ref,
      context,
      rideDetailViewModelProvider(id).select((s) => s.messages),
      ref.read(rideDetailViewModelProvider(id).notifier).messageShown,
    );

    final ride = s.ride;
    final menu = ride == null ? null : _menu(context, ref, ride);

    return PageScaffold(
      // The title is the page's name, so a rename shows here at once.
      parent: l10n.navRides,
      title: s.ride == null ? l10n.rideDetailTitle : rideTitle(l10n, s.ride!),
      titleKey: const Key('ride-title'),
      // When it was and what it was, in the header, as the mock-up draws it.
      subtitle: ride == null ? null : _rideSubtitle(context, ride),
      menu: menu,
      children: _body(context, ref, s, selection),
    );
  }

  Future<void> _editType(
    BuildContext context,
    WidgetRef ref,
    RideResponse ride,
  ) {
    final notifier = ref.read(rideDetailViewModelProvider(id).notifier);
    return showRideTypeSheet(
      context,
      ride,
      ({
        String? discipline,
        String? assist,
        String? environment,
        bool? commute,
      }) => notifier.setType(
        discipline: discipline,
        assist: assist,
        environment: environment,
        commute: commute,
      ),
    );
  }

  /// One menu for everything rare about a ride: its text, its type and deleting it. The numbers
  /// stay the loudest thing on the screen, and there is one place to change any of it.
  Widget _menu(BuildContext context, WidgetRef ref, RideResponse ride) {
    final l10n = context.l10n;
    final notifier = ref.read(rideDetailViewModelProvider(id).notifier);
    // The sheet or dialog opens after the menu has closed, so the two never fight for the tap.
    void later(VoidCallback open) => scheduleMicrotask(() {
      if (context.mounted) open();
    });
    return PageMenu(
      buttonKey: const Key('ride-actions'),
      entries: [
        if (ride.status == 'ready') ...[
          PageMenuEntry(
            key: const Key('edit-ride-text'),
            label: l10n.rideTextEdit,
            icon: Icons.edit_outlined,
            onSelected: () => later(
              () => showRideTextSheet(context, ride, notifier.saveDetails),
            ),
          ),
          PageMenuEntry(
            key: const Key('edit-ride-type'),
            label: rideTypeIsSet(ride)
                ? l10n.rideTypeEdit
                : l10n.rideTypeNotSet,
            icon: Icons.directions_bike_outlined,
            onSelected: () => later(() => _editType(context, ref, ride)),
          ),
        ],
        // The files are not destructive, so they sit above the divider with the rest.
        PageMenuEntry(
          key: const Key('download-original'),
          label: l10n.rideDownloadOriginal,
          icon: Icons.download_outlined,
          onSelected: () =>
              later(() => _download(context, ref, rideFileFormatOriginal)),
        ),
        // Only a FIT file read from something else needs writing: its own is what came in.
        if (!isFitFile(ride.fileName))
          PageMenuEntry(
            key: const Key('download-fit'),
            label: l10n.rideDownloadFit,
            icon: Icons.file_download_outlined,
            onSelected: () =>
                later(() => _download(context, ref, rideFileFormatFit)),
          ),
        PageMenuEntry(
          key: const Key('delete'),
          label: l10n.delete,
          icon: Icons.delete_outline,
          destructive: true,
          onSelected: () => later(() => _confirmDelete(context, ref)),
        ),
      ],
    );
  }

  List<Widget> _body(
    BuildContext context,
    WidgetRef ref,
    RideDetailState s,
    RideSelection selection,
  ) {
    final l10n = context.l10n;
    if (s.notFound) {
      return [
        EmptyState(
          key: const Key('not-found'),
          message: l10n.rideNotFound,
          icon: Icons.search_off,
        ),
      ];
    }
    if (s.load.running && s.ride == null) {
      return [
        Semantics(
          liveRegion: true,
          label: l10n.loading,
          child: Column(
            key: const Key('ride-loading'),
            children: [
              Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: AppSpacing.sm),
                        child: PlaceholderBlock(height: AppLoading.rowHeight),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const PlaceholderBlock(
                height: AppChart.height,
                radius: AppRadius.medium,
              ),
            ],
          ),
        ),
      ];
    }
    final ride = s.ride;
    if (ride == null) {
      return [
        ErrorState(
          message: s.load.failure == null
              ? l10n.couldNotLoadRide
              : failureText(l10n, s.load.failure!),
          actionKey: const Key('ride-error'),
          onRetry: s.load.running
              ? null
              : ref.read(rideDetailViewModelProvider(id).notifier).load,
        ),
      ];
    }
    final notifier = ref.read(rideDetailViewModelProvider(id).notifier);
    // The events are read here too: this ride may be the one an event was.
    ref.watch(eventsViewModelProvider);

    final heartRateZones =
        ride.heartRateZones.orElse(null) ?? const <ZoneTime>[];
    final powerZones = ride.powerZones.orElse(null) ?? const <ZoneTime>[];

    return [
      // The header carries the date and the surface; the body starts with the rider's own words.
      if (ride.description case final description?
          when description.trim().isNotEmpty)
        AppText(
          description,
          key: const Key('ride-description'),
          token: TextToken.body,
        ),
      if (s.load.failure case final failure?)
        InlineError(failureText(l10n, failure), key: const Key('ride-error')),
      if (ride.status == 'processing')
        Row(
          spacing: AppSpacing.sm,
          children: [
            const SizedBox.square(
              dimension: AppLoading.inlineIndicator,
              child: CircularProgressIndicator(),
            ),
            AppText(l10n.readingFile, key: const Key('processing')),
          ],
        )
      else if (ride.status == 'failed')
        InlineError(
          rideErrorText(l10n, ride.error),
          key: const Key('ride-failed'),
        )
      else
        ..._readyBody(
          context,
          ref,
          s,
          ride,
          selection,
          notifier,
          heartRateZones,
          powerZones,
        ),
    ];
  }

  /// Everything the ride has to say, in the order it says it. Each part is tagged with whether only the
  /// training view keeps it on the page: a simple mode folds the advanced parts behind one button, training
  /// leaves them where they were.
  List<Widget> _readyBody(
    BuildContext context,
    WidgetRef ref,
    RideDetailState s,
    RideResponse ride,
    RideSelection selection,
    RideDetailViewModel notifier,
    List<ZoneTime> heartRateZones,
    List<ZoneTime> powerZones,
  ) {
    final l10n = context.l10n;
    final effort = layout.effortWord ? effortWord(heartRateZones) : null;
    final training = ride.training.orElse(null);
    // The W′ balance is a technical chart: it starts folded whatever the rider mode.
    bool folded(Series chart) =>
        _technicalCharts.contains(chart.id) ||
        (layout.foldAdvanced && !layout.rideChartIds.contains(chart.id));
    final shownCharts = [
      for (final chart in s.series?.series ?? const <Series>[])
        if (!folded(chart)) chart,
    ];
    final foldedCharts = [
      for (final chart in s.series?.series ?? const <Series>[])
        if (folded(chart)) chart,
    ];
    // Each part: the widget, whether a simple rider mode folds it, and whether it is technical and always starts folded.
    final items = <(Widget, bool, bool)>[
      // The session this ride might be asks first: it changes what the ride itself is.
      if (training != null)
        (
          TrainingQuestionCard(
            match: training,
            rideStartedAt: ride.startTime,
            busy: s.action.running,
            onYes: () =>
                notifier.answerSession(training.sessionId, ride.id, yes: true),
            onNo: () =>
                notifier.answerSession(training.sessionId, ride.id, yes: false),
            onNotThisSession: () =>
                notifier.answerSession(training.sessionId, ride.id, yes: false),
          ),
          true,
          false,
        ),
      if (ride.ftpSuggestionW.value case final watts?)
        (
          FtpSuggestionCard(
            compact: true,
            watts: watts,
            method: ride.ftpSuggestionMethod.value ?? '20min',
            suggestionId: ride.ftpSuggestionId.value,
            effortWatts: ride.ftpSuggestionEffortW.value,
            busy: s.action.running,
            onAccept: notifier.acceptSuggestion,
            onDismiss: notifier.dismissSuggestion,
          ),
          false,
          false,
        ),
      // One card per number this ride moved: one ride can raise the maximum and the threshold.
      for (final note in [
        ride.heartRateMaxNote.orElse(null),
        ride.heartRateThresholdNote.orElse(null),
      ])
        if (note != null)
          for (final card in _heartRateNoteCard(s, ride, note, notifier))
            (card, false, false),
      // The ride's labels are one strip of badges, as the mock-up draws them: its surface, its records,
      // and the event it was.
      (
        _RideBadges(
          ride: ride,
          onEditType: ride.status == 'ready'
              ? () => _editType(context, ref, ride)
              : null,
        ),
        true,
        false,
      ),
      // The kit asks "How hard was it?" right under the header, before the map.
      (
        RideFeelCard(
          feel: s.feel,
          saving: s.feelCommand.running,
          onSave: notifier.saveFeel,
          onDelete: notifier.deleteFeel,
        ),
        true,
        false,
      ),
      if (s.series?.hasRoute ?? false)
        (
          RouteMap(
            minHeight: (
              phone: AppChart.mapMinHeightPhone,
              wide: AppChart.mapMinHeight,
            ),
            data: s.series!,
            selected: selection.selected,
            selectedLap: selection.selectedLap,
            tileUrl: tileUrl,
            attribution: attribution,
            elevationGainM: ride.elevationGainM,
            virtualWorld: ride.environment == 'virtual',
            title: rideTitle(l10n, ride),
            date: _rideDate(context, ride),
            facts: _mapFacts(context, ride),
          ),
          false,
          false,
        ),
      (
        _Stats(
          ride: ride,
          show: layout.foldAdvanced ? _StatsShow.basic : _StatsShow.all,
        ),
        false,
        false,
      ),
      if (effort case final word?)
        (
          AppText(
            switch (word) {
              EffortWord.easy => l10n.rideEffortEasy,
              EffortWord.steady => l10n.rideEffortSteady,
              EffortWord.hard => l10n.rideEffortHard,
            },
            key: const Key('ride-effort'),
            token: TextToken.cardTitle,
          ),
          false,
          false,
        ),
      // The charts share one card and one cursor, as the mock-up draws them. A simple mode keeps its
      // own charts in the card and folds the rest behind the one button.
      if (shownCharts.isNotEmpty)
        (
          _RideCharts(
            key: const Key('ride-charts'),
            data: s.series!,
            charts: shownCharts,
            selected: selection.selected,
            selectedLap: selection.selectedLap,
          ),
          false,
          false,
        ),
      if (foldedCharts.isNotEmpty)
        (
          _RideCharts(
            key: const Key('ride-charts-more'),
            data: s.series!,
            charts: foldedCharts,
            selected: selection.selected,
            selectedLap: selection.selectedLap,
          ),
          true,
          true,
        ),
      if (layout.foldAdvanced)
        (_Stats(ride: ride, show: _StatsShow.advanced), true, false),
      if (_Stats.hasTechnical(ride))
        (_Stats(ride: ride, show: _StatsShow.technical), true, true),
      if (heartRateZones.isEmpty &&
          powerZones.isEmpty &&
          (ride.avgHeartRate != null || ride.avgPowerW != null))
        (
          AppText(
            l10n.trainingHint,
            key: const Key('training-hint'),
            token: TextToken.caption,
          ),
          true,
          false,
        ),
      if (heartRateZones.isNotEmpty || powerZones.isNotEmpty)
        (
          _ZonesSwitcher(
            heartRateZones: heartRateZones,
            powerZones: powerZones,
            heartRateNote: heartRateZonesSource(
              l10n,
              ride.heartRateZoneModel.orElse(null),
              ride.heartRateZoneReferenceBpm.orElse(null),
              ride.heartRateZoneReferenceSource.orElse(null),
            ),
          ),
          !layout.showZonesAndCharts,
          true,
        ),
      if (s.laps.isNotEmpty)
        (
          LapTable(laps: s.laps, selectedLap: selection.selectedLap),
          true,
          false,
        ),
      if (s.bikes.isNotEmpty || ride.bikeId != null)
        (
          _BikeCard(bikes: s.bikes, ride: ride, onChanged: notifier.setBike),
          false,
          false,
        ),
      if (s.views case final views?)
        // Who else has looked at this ride, most recent first. Only the owner ever sees this.
        (
          SectionCard(
            key: const Key('ride-views'),
            title: l10n.viewsTitle,
            children: [
              if (views.isEmpty)
                EmptyState(
                  key: const Key('ride-views-empty'),
                  message: l10n.rideViewsEmpty,
                  framed: false,
                )
              else
                for (final view in views)
                  AppText(
                    l10n.rideViewedBy(view.viewerName, weekdayTime(view.at)),
                    token: TextToken.body,
                  ),
            ],
          ),
          false,
          false,
        ),
    ];
    bool isFolded((Widget, bool, bool) item) =>
        item.$3 || (layout.foldAdvanced && item.$2);
    final foldedItems = [
      for (final item in items)
        if (isFolded(item)) item.$1,
    ];
    final open = ref.watch(detailsOpenViewModelProvider);
    return [
      for (final item in items)
        if (!isFolded(item)) item.$1,
      // Once opened the details stay open on every activity, until the rider folds them again.
      if (foldedItems.isNotEmpty)
        MoreDetails(
          label: l10n.moreDetailsAll,
          closeLabel: l10n.hideDetails,
          open: open,
          onToggle: ref.read(detailsOpenViewModelProvider.notifier).set,
          children: foldedItems,
        ),
    ];
  }

  /// The card for what this ride did to a heart-rate number, when it caused one: a measured value is a note,
  /// a suggestion is the question. A suggestion already answered, or a value the profile cannot yet say, is
  /// nothing.
  List<Widget> _heartRateNoteCard(
    RideDetailState s,
    RideResponse ride,
    String note,
    RideDetailViewModel notifier,
  ) {
    final isMax = note.startsWith('max');
    final kind = isMax ? 'max' : 'threshold';
    final current = isMax
        ? s.profile?.maxHeartRate
        : s.profile?.thresholdHeartRate.orElse(null);
    if (note.endsWith('suggested')) {
      final suggestion = s.heartRateSuggestions
          .where((x) => x.rideId == ride.id && x.kind == kind)
          .firstOrNull;
      if (suggestion == null) return const [];
      return [
        HeartRateNoteCard(
          kind: kind,
          bpm: suggestion.bpm,
          currentBpm: current,
          suggestionId: suggestion.id,
          zonesFromThreshold:
              ride.heartRateZoneModel.orElse(null) == 'threshold',
          busy: s.action.running,
          onAccept: notifier.acceptHeartRateSuggestion,
          onDismiss: notifier.dismissHeartRateSuggestion,
        ),
      ];
    }
    // The profile carries the number in use and the ride that measured it: the card is this ride's only while the
    // number still came from it, never after another ride or the rider changed it.
    final measuredOn = isMax
        ? s.profile?.maxHeartRateRideId.orElse(null)
        : s.profile?.thresholdHeartRateRideId.orElse(null);
    if (current == null || measuredOn != ride.id) return const [];
    return [
      HeartRateNoteCard(
        kind: kind,
        bpm: current,
        zonesFromThreshold: ride.heartRateZoneModel.orElse(null) == 'threshold',
      ),
    ];
  }
}

/// The charts that start folded under "Show all details", by the id of the series they draw.
const _technicalCharts = {'wprime'};

/// The drift in words: below 5 % the heart rate held, 5 to 10 % it moved a little, above 10 % it moved a lot.
String decouplingWord(AppLocalizations l10n, double pct) => pct < 5
    ? l10n.decouplingSteady
    : pct <= 10
    ? l10n.decouplingDrift
    : l10n.decouplingLargeDrift;

/// The ride's numbers as small tiles: only the ones the ride has, and only the ones this view shows.
///
/// The basic tiles answer "how was the ride" (how far, how long, how hard the heart worked); everything else
/// is training analysis and a simple mode folds it away.
class _Stats extends ConsumerWidget {
  const _Stats({required this.ride, required this.show});

  final RideResponse ride;
  final _StatsShow show;

  /// The four numbers the card leads with; the rest are tiles under them.
  static const _headline = {
    'distance',
    'moving-time',
    'climbing',
    'average-power',
  };

  /// The tiles that start folded under "Show all details" whatever the rider mode: the load in heart-rate zones and the
  /// drift of the heart rate.
  static const _technical = {'trimp', 'efficiency', 'decoupling'};

  /// Whether the ride has anything for the technical card: those tiles or the W′ balance's notes.
  static bool hasTechnical(RideResponse ride) =>
      ride.trimp != null ||
      ride.efficiencyFactor.value != null ||
      (ride.decouplingPct.value != null && ride.steady.value == true) ||
      ride.wPrimeRanOut.value == true ||
      ride.minWPrimeBalanceJ.value != null;

  /// The tiles a simple rider keeps, by the id the tile is tagged with.
  static const _basic = {
    'distance',
    'moving-time',
    'elapsed-time',
    'climbing',
    'average-speed',
    'average-heart-rate',
    'max-heart-rate',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final phone = MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final tiles = <(String, String, String)>[
      ('distance', l10n.statDistance, km(units, ride.distanceM)),
      ('moving-time', l10n.statMovingTime, duration(ride.movingS)),
      if (ride.elapsedS != null &&
          ride.movingS != null &&
          ride.elapsedS! - ride.movingS! > 60)
        ('elapsed-time', l10n.statElapsedTime, duration(ride.elapsedS)),
      if (ride.elevationGainM != null)
        ('climbing', l10n.statClimbing, elevation(units, ride.elevationGainM)),
      if (ride.elevationLossM != null)
        (
          'descending',
          l10n.statDescending,
          elevation(units, ride.elevationLossM),
        ),
      ('average-speed', l10n.statAverageSpeed, kmh(units, ride.avgSpeedMs)),
      if (ride.maxSpeedMs != null)
        ('top-speed', l10n.statTopSpeed, kmh(units, ride.maxSpeedMs)),
      if (ride.avgPowerW != null)
        ('average-power', l10n.statAveragePower, '${ride.avgPowerW} W'),
      if (ride.estimatedAvgPowerW.value case final estimate?)
        (
          'estimated-average-power',
          phone
              ? l10n.statEstimatedAveragePowerShort
              : l10n.statEstimatedAveragePower,
          '$estimate W',
        ),
      if (ride.normalizedPowerW != null)
        (
          'normalized-power',
          l10n.statNormalizedPower,
          '${ride.normalizedPowerW} W',
        ),
      if (ride.maxPowerW != null)
        ('max-power', l10n.statMaxPower, '${ride.maxPowerW} W'),
      if (ride.intensityFactor != null)
        ('intensity', l10n.statIntensity, decimal(ride.intensityFactor!, 2)),
      if (ride.tss != null) ('tss', l10n.statTss, ride.tss!.round().toString()),
      // The effort score the dashboard uses for this ride, and where it came from.
      if (ride.effortScore.value case final score?)
        ('effort-score', l10n.statEffortScore, score.round().toString()),
      if (ride.efficiencyFactor.value case final efficiency?)
        ('efficiency', l10n.statEfficiency, decimal(efficiency, 2)),
      if (ride.decouplingPct.value case final decoupling?
          when ride.steady.value == true)
        ('decoupling', l10n.statDecoupling, '${decimal(decoupling, 1)} %'),
      if (ride.trimp != null)
        ('trimp', l10n.statTrimp, ride.trimp!.round().toString()),
      if (ride.avgHeartRate != null)
        (
          'average-heart-rate',
          l10n.statAverageHeartRate,
          '${ride.avgHeartRate} bpm',
        ),
      if (ride.maxHeartRate != null)
        ('max-heart-rate', l10n.statMaxHeartRate, '${ride.maxHeartRate} bpm'),
      if (ride.avgCadence != null)
        ('average-cadence', l10n.statAverageCadence, '${ride.avgCadence} rpm'),
    ];
    final basic = show == _StatsShow.all || show == _StatsShow.basic;
    final technical = show == _StatsShow.technical;
    final shown = [
      for (final (id, label, value) in tiles)
        if (switch (show) {
          _StatsShow.all => !_technical.contains(id),
          _StatsShow.basic => _basic.contains(id),
          _StatsShow.advanced =>
            !_basic.contains(id) && !_technical.contains(id),
          _StatsShow.technical => _technical.contains(id),
        })
          (id: id, label: label, value: value),
    ];
    // The four numbers a ride leads with, then everything else as tiles on the same card.
    final headlines = [
      for (final tile in shown)
        if (_headline.contains(tile.id)) tile,
    ];
    final rest = [
      for (final tile in shown)
        if (!_headline.contains(tile.id)) tile,
    ];
    return SectionCard(
      key: Key(technical ? 'ride-numbers-technical' : 'ride-numbers'),
      title: technical ? l10n.rideTechnicalNumbers : l10n.rideNumbers,
      children: [
        if (headlines.isNotEmpty)
          FigureGrid(
            columns: phone ? 3 : null,
            spacing: AppSpacing.xl,
            children: [
              for (final tile in headlines)
                _Headline(
                  key: Key('stat-${tile.id}'),
                  label: tile.label,
                  value: tile.value,
                ),
            ],
          ),
        // The kit's phone card: three columns, a hairline, then two; a wide one is two wrapping rows.
        if (phone && headlines.isNotEmpty && rest.isNotEmpty) const Divider(),
        if (rest.isNotEmpty)
          FigureGrid(
            columns: phone ? 2 : null,
            spacing: AppSpacing.md,
            children: [
              for (final tile in rest)
                StatFigure(
                  key: Key('stat-${tile.id}'),
                  label: tile.label,
                  value: tile.value,
                ),
            ],
          ),
        if (basic && ride.speedSource == 'gps')
          AppText(l10n.speedFromGps, token: TextToken.caption),
        if (technical) ...[
          if (ride.wPrimeRanOut.value == true)
            AppText(
              l10n.wPrimeRanOut(decimal((ride.wPrimeJ.value ?? 0) / 1000, 1)),
              key: const Key('wprime-ran-out'),
              token: TextToken.caption,
            )
          else if (ride.minWPrimeBalanceJ.value case final low?)
            AppText(
              l10n.wPrimeLowest(
                decimal((low / 1000), 1),
                decimal((ride.wPrimeJ.value ?? 0) / 1000, 1),
              ),
              key: const Key('wprime-lowest'),
              token: TextToken.caption,
            ),
          // TRIMP is Edwards' score, and the card says so next to the number.
          if (ride.tss != null || ride.trimp != null)
            AppText(
              l10n.loadHint,
              key: const Key('load-hint'),
              token: TextToken.caption,
            ),
          if (ride.efficiencyFactor.value != null) ...[
            if (ride.decouplingPct.value case final decoupling?
                when ride.steady.value == true)
              AppText(
                l10n.decoupling(
                  decimal(decoupling, 1),
                  decouplingWord(l10n, decoupling),
                ),
                key: const Key('decoupling'),
                token: TextToken.body,
              ),
            SourceNote(l10n.decouplingSource),
          ],
        ] else if (show != _StatsShow.basic) ...[
          if (ride.effortScore.value != null)
            if (effortSourceText(l10n, ride.effortSource.orElse(null))
                case final note?)
              SourceNote(note, key: const Key('effort-source')),
          if (ride.estimatedAvgPowerW.value != null)
            SourceNote(
              l10n.estimatedPowerSource,
              key: const Key('estimated-power-source'),
            ),
        ],
      ],
    );
  }
}

/// The one number a card leads with: its name, then the figure at the kpi size.
class _Headline extends StatelessWidget {
  const _Headline({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        AppText(
          label,
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        // In the phone's three columns a long value (1 h 35 min) shrinks to fit rather than breaking in two.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: AppText(
            value,
            token: TextToken.kpiFor(MediaQuery.sizeOf(context).width),
          ),
        ),
      ],
    );
  }
}

/// Which of the ride's tiles this view draws; the technical ones sit under "Show all details".
enum _StatsShow { all, basic, advanced, technical }

/// Time in each training zone, as a bar per zone, with one switch between the heart-rate zones and the
/// power zones: the ride's zones are one card, as the mock-up draws them.
class _ZonesSwitcher extends StatefulWidget {
  const _ZonesSwitcher({
    required this.heartRateZones,
    required this.powerZones,
    this.heartRateNote,
  });

  final List<ZoneTime> heartRateZones;
  final List<ZoneTime> powerZones;

  /// Where the heart-rate zones came from, when the server says.
  final String? heartRateNote;

  @override
  State<_ZonesSwitcher> createState() => _ZonesSwitcherState();
}

class _ZonesSwitcherState extends State<_ZonesSwitcher> {
  String _kind = 'heart';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final heartRate = widget.heartRateZones.isNotEmpty;
    final power = widget.powerZones.isNotEmpty;
    final kind = heartRate ? _kind : 'power';
    final zones = kind == 'heart' ? widget.heartRateZones : widget.powerZones;
    final colors = VelomineColors.of(context);
    final maxSeconds = zones.fold<double>(
      0,
      (largest, zone) => zone.seconds > largest ? zone.seconds : largest,
    );
    final total = zones.fold<double>(0, (sum, zone) => sum + zone.seconds);
    return AppCard(
      key: const Key('zones'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppText(
                kind == 'heart' ? l10n.heartRateZones : l10n.powerZones,
                token: TextToken.cardTitle,
              ),
              if (heartRate && power)
                SegmentedControl<String>(
                  buttonKey: const Key('zone-switch'),
                  segments: [
                    ButtonSegment(
                      value: 'heart',
                      label: AppText(l10n.heartRate),
                    ),
                    ButtonSegment(
                      value: 'power',
                      label: AppText(l10n.metricPower),
                    ),
                  ],
                  selected: kind,
                  onChanged: (value) => setState(() => _kind = value),
                ),
            ],
          ),
          for (final (index, zone) in zones.indexed) ...[
            Semantics(
              label: l10n.zoneSemantics(
                zone.zone,
                _range(l10n, zone, kind),
                duration(zone.seconds),
              ),
              child: Row(
                children: [
                  SizedBox(
                    // The design's 120 px label column: the number and its word.
                    width: AppProgress.zoneNameWidth,
                    child: AppText(
                      l10n.zoneName('${zone.zone}'),
                      token: TextToken.axis,
                    ),
                  ),
                  SizedBox(
                    width: AppProgress.zoneRangeWidth,
                    child: AppText(
                      _range(l10n, zone, kind),
                      token: TextToken.axis,
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: maxSeconds <= 0 ? 0 : zone.seconds / maxSeconds,
                      // The hard zones carry the accent, the easy ones stay quiet.
                      color: zone.zone >= 4
                          ? colors.accentStrong
                          : colors.barMuted,
                    ),
                  ),
                  SizedBox(
                    width: AppProgress.zoneTimeWidth,
                    child: AppText(
                      duration(zone.seconds),
                      textAlign: TextAlign.right,
                      token: TextToken.axis,
                    ),
                  ),
                ],
              ),
            ),
            if (index < zones.length - 1) const SizedBox(height: AppSpacing.xs),
          ],
          if (kind == 'heart')
            if (widget.heartRateNote case final note?) SourceNote(note),
          // The ride's time in these zones, said once, under the rows it is the sum of.
          AppText(duration(total), token: TextToken.caption),
        ],
      ),
    );
  }

  String _range(AppLocalizations l10n, ZoneTime zone, String kind) =>
      zone.to == null
      ? l10n.zoneRangeOpen(zone.from, kind == 'heart' ? 'bpm' : 'W')
      : l10n.zoneRange(zone.from, zone.to!, kind == 'heart' ? 'bpm' : 'W');
}

/// The ride's labels as one strip of badges: its surface and records, then the event it was. Nothing to
/// label draws nothing.
class _RideBadges extends ConsumerWidget {
  const _RideBadges({required this.ride, this.onEditType});

  final RideResponse ride;
  final VoidCallback? onEditType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final records = ride.powerRecords.orElse(const []) ?? const <PowerRecord>[];
    final event = ref
        .watch(eventsViewModelProvider)
        .events
        .where((e) => e.rideId == ride.id)
        .firstOrNull;
    if (!rideTypeIsSet(ride) && records.isEmpty && event == null) {
      return const SizedBox.shrink();
    }
    return ToolbarRow(
      children: [
        RideTypeChips(ride: ride, onTap: onEditType),
        PowerRecordChips(records: records),
        if (event != null)
          AppBadge(
            l10n.eventYourRide(event.name),
            key: const Key('ride-event'),
          ),
      ],
    );
  }
}

/// The ride's charts in one card, as the mock-up draws them: the sentence about the cursor, then one chart
/// per signal. Every chart shares the cursor and the chosen lap.
class _RideCharts extends ConsumerWidget {
  const _RideCharts({
    super.key,
    required this.data,
    required this.charts,
    required this.selected,
    required this.selectedLap,
  });

  final RideSeries data;
  final List<Series> charts;
  final ValueNotifier<int?> selected;
  final ValueNotifier<LapRange?> selectedLap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = VelomineColors.of(context);
    final units = ref.watch(unitsChoiceViewModelProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          ValueListenableBuilder<int?>(
            valueListenable: selected,
            builder: (_, index, _) => AppText(
              index == null
                  ? (MediaQuery.sizeOf(context).width <
                            AppBreakpoint.compactWidth
                        ? l10n.momentHintTouch
                        : l10n.momentHint)
                  : _moment(l10n, data, index, units),
              key: const Key('moment'),
              token: TextToken.body,
            ),
          ),
          for (final chart in charts)
            SeriesChart(
              series: chart,
              time: data.time,
              selected: selected,
              selectedLap: selectedLap,
              color:
                  colors.series[chart.id] ??
                  Theme.of(context).colorScheme.primary,
            ),
        ],
      ),
    );
  }
}

/// Where the cursor is, with the distance when the ride has one: "At 5:30 · 12.4 km".
String _moment(AppLocalizations l10n, RideSeries data, int index, Units units) {
  final distance = data.distance == null ? null : data.distance![index];
  return l10n.momentAt(
    clock(data.time[index]),
    distance == null ? '' : ' · ${km(units, distance)}',
  );
}

/// Which bike was ridden, as the mock-up's Bike card draws it: the bike with how far it has gone and one
/// button to change it. An archived bike is only offered when this ride already uses it.
class _BikeCard extends ConsumerWidget {
  const _BikeCard({
    required this.bikes,
    required this.ride,
    required this.onChanged,
  });

  final List<BikeResponse> bikes;
  final RideResponse ride;
  final ValueChanged<String?> onChanged;

  Future<void> _change(BuildContext context) async {
    final l10n = context.l10n;
    final shown = bikes.where((b) => b.isActive || b.id == ride.bikeId);
    // An empty id is "no bike": the sheet has to tell it from a dismissed one.
    final options = [
      (key: 'none', id: '', name: l10n.noBike),
      for (final bike in shown) (key: bike.id, id: bike.id, name: bike.name),
    ];
    final picked = await showSheet<String>(
      context,
      builder: (context) => SheetFrame(
        title: l10n.bike,
        children: [
          for (final option in options)
            ListTile(
              key: Key('ride-bike-option-${option.key}'),
              title: AppText(option.name),
              trailing: option.id == (ride.bikeId ?? '')
                  ? const Icon(Icons.check)
                  : null,
              onTap: () => Navigator.of(context).pop(option.id),
            ),
        ],
      ),
    );
    if (picked != null) onChanged(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final bike = bikes.where((b) => b.id == ride.bikeId).firstOrNull;
    final caption = bike == null
        ? null
        : [
            if (bike.isDefault) l10n.defaultBike,
            km(units, bike.distanceM),
          ].join(' · ');
    return SectionCard(
      key: const Key('ride-bike'),
      title: l10n.bike,
      children: [
        Row(
          spacing: AppSpacing.md,
          children: [
            Icon(Icons.directions_bike_outlined, color: muted),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(bike?.name ?? l10n.noBike, token: TextToken.body),
                  if (caption != null)
                    AppText(caption, token: TextToken.caption, color: muted),
                ],
              ),
            ),
            TextButton(
              key: const Key('ride-bike-change'),
              onPressed: () => _change(context),
              child: AppText(l10n.change),
            ),
          ],
        ),
      ],
    );
  }
}

/// The ride's date as the map card says it: the day and the start time in the member's clock.
String _rideDate(BuildContext context, RideResponse ride) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final uploaded = ride.uploadedAt.toLocal();
  final start = ride.startTime?.toLocal() ?? uploaded;
  return weekdayDateTime(start, locale: locale);
}

/// The one line under the title: when the ride was and what it was.
String _rideSubtitle(BuildContext context, RideResponse ride) => [
  _rideDate(context, ride),
  if (ride.discipline case final discipline?)
    disciplineName(context.l10n, discipline),
].join(' · ');

/// The facts the map card has room for: distance, moving time and climbing, when the ride has them.
List<({String label, String value})> _mapFacts(
  BuildContext context,
  RideResponse ride,
) {
  final l10n = context.l10n;
  final units = ProviderScope.containerOf(context)
      .read(unitsChoiceViewModelProvider);
  return [
    if (ride.distanceM != null && ride.distanceM! > 0)
      (label: l10n.statDistance, value: km(units, ride.distanceM)),
    if (ride.movingS != null && ride.movingS! > 0)
      (label: l10n.statMovingTime, value: duration(ride.movingS)),
    if (ride.elevationGainM != null && ride.elevationGainM! > 0)
      (label: l10n.statClimbing, value: elevation(units, ride.elevationGainM)),
  ];
}
