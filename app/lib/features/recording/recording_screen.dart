import '../../core/widgets/kit_switch.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/app_text.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_map.dart';
import '../rides/ride_type_chips.dart';
import '../routes/route_widgets.dart';
import 'activity_details_sheet.dart';
import '../../l10n/generated/app_localizations.dart';
import 'followed_route.dart';
import 'recorder.dart';
import 'recording_state.dart';
import 'recording_providers.dart';
import 'recording_view_model.dart';
import 'upload_queue.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/units.dart';
import '../../core/confirm.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/filter_menu.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/stat_card.dart';

String recorderErrorText(AppLocalizations l10n, String? code) => switch (code) {
  'permission' => l10n.recorderPermission,
  'gps_off' => l10n.recorderGpsOff,
  'location' => l10n.recorderLocationFailed,
  'unsupported' => l10n.recorderUnsupported,
  'too_short' => l10n.recorderTooShort,
  'fit_failed' => l10n.recorderFitFailed,
  'still_recording' => l10n.recorderStillRecording,
  'not_found' => l10n.recorderRideNotFound,
  'bluetooth_off' => l10n.recorderBluetoothOff,
  'bluetooth_denied' => l10n.recorderBluetoothDenied,
  'sensor_not_found' => l10n.recorderSensorNotFound,
  'recorder_unreadable' => l10n.recorderUnreadable,
  _ => l10n.recorderFailed,
};

/// Record a ride with the phone, and see the rides saved on this phone. [routeId] is the route "Ride this" opened the
/// recorder with, chosen above Start.
class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key, this.routeId});

  final String? routeId;

  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(recordingViewModelProvider.notifier)
          .attachRoute(widget.routeId),
    );
  }

  /// Save activity: what the rider says about the ride they just stopped. Leaving the sheet any other way keeps the
  /// ride with what it was recorded as, so a ride is never lost to a swipe.
  Future<void> _saveActivity() async {
    final notifier = ref.read(recordingViewModelProvider.notifier);
    final finished = ref.read(recordingViewModelProvider).finished;
    if (finished == null) return;
    final s = ref.read(recordingViewModelProvider);
    await showSheet<void>(
      context,
      builder: (_) => ActivityDetailsSheet(
        movingS: finished.movingS,
        initial: detailsOf(s.rideType, s.ebike),
        onSave: notifier.saveActivity,
        onDiscard: notifier.discardActivity,
      ),
    );
    if (ref.read(recordingViewModelProvider).finished != null) {
      await notifier.saveActivity(
        detailsOf(
          ref.read(recordingViewModelProvider).rideType,
          ref.read(recordingViewModelProvider).ebike,
        ),
      );
    }
  }

  /// Starts recording. The first time, it says how the location is used and waits for a yes: Google Play asks for that
  /// before the phone's own permission question.
  Future<void> _start(RecordingViewModel notifier) async {
    final store = ref.read(recorderSettingsStoreProvider);
    if (!await store.readLocationAccepted()) {
      if (!mounted) return;
      final l10n = context.l10n;
      final accepted = await confirmAction(
        context,
        title: l10n.recorderLocationTitle,
        body: l10n.recorderLocationBody,
        action: l10n.recorderLocationAccept,
        cancelLabel: l10n.recorderLocationDecline,
        key: const Key('location-accept'),
      );
      if (!accepted) return;
      await store.writeLocationAccepted();
    }
    if (!mounted) return;
    await _haptic(ref, notifier.start, HapticFeedback.mediumImpact);
  }

  /// Runs a recorder command and confirms it with a short vibration, but only once it succeeded.
  Future<void> _haptic(
    WidgetRef ref,
    Future<void> Function() command,
    Future<void> Function() feedback,
  ) async {
    await command();
    final state = ref.read(recordingViewModelProvider);
    // The command finishes Ok even when the recorder reports a failure, so the error code decides.
    if (!kIsWeb && state.command.completed && state.errorCode == null) {
      await feedback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(recordingViewModelProvider);
    final recorder = ref.watch(recorderProvider);
    final uploadsEnabled = ref.watch(uploadQueueProvider) != null;
    final notifier = ref.read(recordingViewModelProvider.notifier);
    ref.listen(recordingViewModelProvider.select((s) => s.finished), (
      was,
      finished,
    ) {
      if (was == null && finished != null) _saveActivity();
    });
    return PageScaffold(
      title: context.l10n.navRecord,
      children: [
        if (s.live)
          _LiveCard(
            state: s.snapshot,
            rideType: _rideTypeName(context.l10n, s.rideType),
            sensorsSupported: recorder?.sensorsSupported ?? false,
            busy: s.command.running,
            onPause: () =>
                _haptic(ref, notifier.pause, HapticFeedback.lightImpact),
            onResume: () =>
                _haptic(ref, notifier.resume, HapticFeedback.mediumImpact),
            onStop: () =>
                _haptic(ref, notifier.stop, HapticFeedback.heavyImpact),
          )
        else
          _StartCard(
            busy: s.command.running,
            loading: s.loading,
            autoPause: s.autoPause,
            onStart: () => _start(notifier),
          ),
        // The phone may stop the GPS with the screen off: what it costs, and the way to the setting.
        if (s.snapshot.batteryRestricted)
          SectionCard(
            key: const Key('battery-hint'),
            title: context.l10n.recorderBatteryTitle,
            description: context.l10n.recorderBatteryBody,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('battery-settings'),
                  onPressed: s.command.running
                      ? null
                      : notifier.openBatterySettings,
                  child: AppText(context.l10n.recorderBatteryOpen),
                ),
              ),
            ],
          ),
        if (s.errorCode != null)
          InlineError(
            recorderErrorText(context.l10n, s.errorCode),
            key: const Key('record-error'),
          ),
        SectionCard(
          key: const Key('local-rides'),
          title: context.l10n.onThisPhone,
          children: [
            if (s.loading)
              const LoadingState.rows(key: Key('local-rides-loading'), count: 2)
            else if (s.recordedRides.isEmpty)
              EmptyState(
                key: const Key('no-local-rides'),
                icon: Icons.directions_bike_outlined,
                message: context.l10n.noLocalRides,
                framed: false,
              )
            else
              for (final ride in s.recordedRides)
                _LocalRideRow(
                  ride: ride,
                  upload: s.uploads[ride.id],
                  busy: s.command.running,
                  onFinalize: () => notifier.finalizeRide(ride.id),
                  onDelete: () => notifier.deleteRide(ride.id),
                  onUpload: uploadsEnabled
                      ? () => notifier.uploadRide(ride.id)
                      : null,
                  onRetryUpload: uploadsEnabled
                      ? () => notifier.retryUpload(ride.id)
                      : null,
                ),
          ],
        ),
      ],
    );
  }
}

/// The name of a recorder ride type, including the ones a saved ride has no field for.
String _rideTypeName(AppLocalizations l10n, String id) => switch (id) {
  'indoor' => l10n.rideTypeIndoor,
  'virtual' => l10n.rideTypeVirtual,
  'commute' => l10n.rideTypeCommute,
  _ => disciplineName(l10n, id),
};

/// The height of the recorder's main controls: pressed with gloves or a thumb, mid-ride.
const double _bigControl = 56;

/// The kit's Start recording button (the Record page): 52 high.
const double _startControl = 52;

/// The route above Start, one big Start, auto-pause and the strap: everything a ride needs, on the card, so starting it
/// takes no sheet. What the ride was (surface, where, e-bike, commute) is asked once it is recorded.
class _StartCard extends ConsumerStatefulWidget {
  const _StartCard({
    required this.busy,
    required this.loading,
    required this.autoPause,
    required this.onStart,
  });

  final bool busy;
  final bool loading;
  final bool autoPause;
  final Future<void> Function() onStart;

  @override
  ConsumerState<_StartCard> createState() => _StartCardState();
}

class _StartCardState extends ConsumerState<_StartCard> {
  bool _pairing = false;

  Future<void> _pair() async {
    final notifier = ref.read(recordingViewModelProvider.notifier);
    final sensor = await showSheet<SensorInfo>(
      context,
      builder: (context) => _SensorSheet(
        requestPermission: notifier.requestSensorPermissions,
        scan: notifier.scanSensors,
      ),
    );
    if (sensor == null) return;
    setState(() => _pairing = true);
    await notifier.pairSensor(sensor);
    if (mounted) setState(() => _pairing = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final s = ref.watch(recordingViewModelProvider);
    final notifier = ref.read(recordingViewModelProvider.notifier);
    final units = ref.watch(unitsChoiceViewModelProvider);
    final sensorsSupported =
        ref.watch(recorderProvider)?.sensorsSupported ?? false;
    final chosen = s.route;
    // The chosen route draws its line on the map above Start; no route, no map.
    final line = s.routeId == null
        ? const <LatLon>[]
        : ref.watch(followedRouteLineProvider(s.routeId!)).value ??
              const <LatLon>[];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (line.length >= 2) ...[
            _routeMap(context, ref, line: line),
            AppText(
              [
                ?chosen?.name,
                if (chosen?.distanceM case final distance?)
                  routeLineOf(units, distance, chosen?.climbingM),
              ].join(' · '),
              key: const Key('record-route-badge'),
              token: TextToken.caption,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilterMenu<String>(
              buttonKey: const Key('record-route'),
              keyPrefix: 'record-route-',
              name: l10n.recordRoute,
              options: [
                (_noRoute, l10n.recordRouteNone),
                for (final route in s.routes) (route.id, route.name),
              ],
              captions: {
                _noRoute: l10n.recordRouteFree,
                for (final route in s.routes)
                  route.id: _routeCaption(l10n, units, route),
              },
              selected: s.routeId ?? _noRoute,
              onSelected: (id) =>
                  notifier.chooseRoute(id == _noRoute ? null : id),
            ),
          ),
          FilledButton.icon(
            key: const Key('record-start'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(_startControl),
            ),
            onPressed: widget.busy || widget.loading ? null : widget.onStart,
            icon: const Icon(Icons.play_arrow),
            label: AppText(widget.busy ? l10n.starting : l10n.startRecording),
          ),
          // Said before the system asks: starting needs the position and keeps a notification.
          AppText(
            l10n.recordPermissionHelp,
            key: const Key('record-permission-help'),
            textAlign: TextAlign.center,
            token: TextToken.caption,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          KitSwitchListTile(
            key: const Key('auto-pause-switch'),
            title: AppText(l10n.pauseWhenStopped),
            subtitle: AppText(l10n.pauseWhenStoppedHelp),
            value: widget.autoPause,
            onChanged: notifier.setAutoPause,
          ),
          if (sensorsSupported)
            _SensorTile(
              name: s.snapshot.sensorName,
              status: s.snapshot.sensorStatus,
              busy: _pairing,
              onPair: _pair,
              onForget: notifier.forgetSensor,
            ),
        ],
      ),
    );
  }
}

/// The menu's value for "None": a free ride.
const _noRoute = 'none';

/// Why a route is on offer, with its length when the server sent it: "Picked · 62 km · 980 m".
String _routeCaption(AppLocalizations l10n, Units units, RecorderRoute route) =>
    [
      switch (route.origin) {
        RecorderRouteOrigin.clubActivity => l10n.recordRouteClubActivity,
        RecorderRouteOrigin.event => l10n.recordRouteEvent,
        RecorderRouteOrigin.picked => l10n.routePicked,
      },
      if (route.distanceM case final distance?)
        routeLineOf(units, distance, route.climbingM),
    ].join(' · ');

/// The paired strap on the start card. Pairing is remembered; the connection belongs to the ride.
class _SensorTile extends StatelessWidget {
  const _SensorTile({
    required this.name,
    required this.status,
    required this.busy,
    required this.onPair,
    required this.onForget,
  });

  final String? name;
  final String status;
  final bool busy;
  final VoidCallback onPair;
  final Future<void> Function() onForget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final paired = name != null;
    final connected = status == 'connected';
    return ListTile(
      leading: Icon(
        paired ? Icons.favorite : Icons.monitor_heart_outlined,
        color: connected ? Theme.of(context).colorScheme.error : null,
      ),
      title: AppText(name ?? l10n.heartRateStrap),
      subtitle: AppText(
        paired ? sensorStatusText(l10n, status) : l10n.nonePaired,
      ),
      trailing: TextButton(
        key: Key(paired ? 'forget-sensor' : 'pair-sensor'),
        onPressed: busy
            ? null
            : () {
                if (paired) {
                  onForget();
                } else {
                  onPair();
                }
              },
        child: AppText(paired ? l10n.forget : l10n.pair),
      ),
    );
  }
}

/// What the status codes from the phone mean to a member.
String sensorStatusText(AppLocalizations l10n, String status) =>
    switch (status) {
      'connected' => l10n.sensorConnected,
      'connecting' => l10n.sensorConnecting,
      'off' => l10n.bluetoothOffState,
      'denied' => l10n.sensorDeniedState,
      _ => l10n.sensorConnectsOnStart,
    };

class _LiveCard extends ConsumerWidget {
  const _LiveCard({
    required this.state,
    required this.rideType,
    required this.sensorsSupported,
    required this.busy,
    required this.onPause,
    required this.onResume,
    required this.onStop,
  });

  final RecorderSnapshot state;

  /// The name the card carries while the ride runs: the ride type the member chose, the only name a ride
  /// has on the phone before it is saved.
  final String rideType;
  final bool sensorsSupported;
  final bool busy;
  final Future<void> Function() onPause;
  final Future<void> Function() onResume;
  final Future<void> Function() onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final paused = state.isPaused;
    final autoPaused = paused && state.autoPaused;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // The route the activity follows, when it was started from one; no route means no map.
    final followed = state.followedRouteId == null
        ? const <LatLon>[]
        : ref.watch(followedRouteLineProvider(state.followedRouteId!)).value ??
              const <LatLon>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        AppCard(
          padding: EdgeInsets.zero,
          child: DefaultTextStyle.merge(
            style: theme.textTheme.bodyMedium,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (followed.length >= 2) ...[
                    _routeMap(
                      context,
                      ref,
                      line: followed,
                      rider: state.latitude == null || state.longitude == null
                          ? null
                          : (lat: state.latitude!, lon: state.longitude!),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  AppText(
                    rideType,
                    key: const Key('record-name'),
                    token: TextToken.cardTitle,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        autoPaused
                            ? Icons.motion_photos_paused
                            : paused
                            ? Icons.pause_circle_outline
                            : Icons.fiber_manual_record,
                        color: paused
                            ? Theme.of(context).colorScheme.secondary
                            : Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppText(
                        autoPaused
                            ? l10n.autoPaused
                            : paused
                            ? l10n.paused
                            : l10n.recording,
                        key: const Key('record-state'),
                        token: TextToken.cardTitle,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: AppText(
                        stopwatch(state.movingS),
                        key: const Key('record-clock'),
                        token: TextToken.kpi,
                      ),
                    ),
                  ),
                  // The clock counts moving time, and the design says so under it.
                  AppText(
                    l10n.moving,
                    key: const Key('record-moving'),
                    textAlign: TextAlign.center,
                    token: TextToken.caption,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.xl,
                    runSpacing: AppSpacing.sm,
                    children: [
                      if (state.elapsedS != state.movingS)
                        StatFigure(
                          label: l10n.statElapsedTime,
                          value: stopwatch(state.elapsedS),
                        ),
                      StatFigure(
                        label: l10n.statDistance,
                        value: km(units, state.distanceM),
                      ),
                      StatFigure(
                        label: l10n.statAverageSpeed,
                        value: kmh(units, state.speedMs),
                      ),
                      StatFigure(
                        label: l10n.gps,
                        value: state.accuracyM == null
                            ? '–'
                            : '±${state.accuracyM!.round()} m',
                      ),
                      if (state.sensorName != null)
                        StatFigure(
                          label: l10n.heartRate,
                          value: state.heartRateBpm == null
                              ? '–'
                              : '${state.heartRateBpm} bpm',
                          valueKey: const Key('readout-heartrate'),
                        ),
                    ],
                  ),
                  if (sensorsSupported && state.sensorName != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(
                          state.sensorConnected
                              ? Icons.favorite
                              : Icons.monitor_heart_outlined,
                          size: AppIconSize.small,
                          color: state.sensorConnected
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AppText(state.sensorName!, token: TextToken.axis),
                        const SizedBox(width: AppSpacing.sm),
                        AppText(
                          sensorStatusText(l10n, state.sensorStatus),
                          key: const Key('sensor-status'),
                          token: TextToken.axis,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  // Two full-width controls one above the other: they never overflow at a narrow width or a
                  // large text size, and each stays a big target.
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      OutlinedButton.icon(
                        key: Key(paused ? 'record-resume' : 'record-pause'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(_bigControl),
                        ),
                        onPressed: busy ? null : (paused ? onResume : onPause),
                        icon: Icon(paused ? Icons.play_arrow : Icons.pause),
                        label: AppText(paused ? l10n.resume : l10n.pause),
                      ),
                      FilledButton.icon(
                        key: const Key('record-stop'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(_bigControl),
                        ),
                        onPressed: busy ? null : onStop,
                        icon: const Icon(Icons.stop),
                        label: AppText(l10n.stopAndSave),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Said under the card, as the design draws it.
        AppText(
          l10n.recordingScreenOff,
          key: const Key('record-screen-off'),
          textAlign: TextAlign.center,
          token: TextToken.caption,
          color: scheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

/// The route the activity follows, drawn as every map draws a route, with the rider's position on it. No turn-by-turn
/// and no off-route alert: it is a reference only.
Widget _routeMap(
  BuildContext context,
  WidgetRef ref, {
  required List<LatLon> line,
  LatLon? rider,
}) {
  final colors = VelomineColors.of(context);
  return SizedBox(
    height: AppRecording.routeMapHeight,
    child: AppMap(
      fit: [...line, ?rider],
      dimTiles: true,
      lines: [
        AppMapLine(
          points: line,
          color: colors.routeGlow,
          width: AppRecording.routeGlowWidth,
        ),
        AppMapLine(
          points: line,
          color: colors.route,
          width: AppRecording.routeWidth,
        ),
      ],
      dots: [
        if (rider case final at?)
          AppMapDot(
            at: at,
            color: colors.route,
            ringColor: colors.halo,
            size: AppRecording.riderDot,
            ringWidth: AppRecording.riderRing,
          ),
      ],
    ),
  );
}

class _LocalRideRow extends ConsumerWidget {
  const _LocalRideRow({
    required this.ride,
    required this.upload,
    required this.busy,
    required this.onFinalize,
    required this.onDelete,
    this.onUpload,
    this.onRetryUpload,
  });

  final LocalRide ride;
  final UploadState? upload;
  final bool busy;
  final VoidCallback onFinalize;
  final VoidCallback onDelete;
  final VoidCallback? onUpload;
  final VoidCallback? onRetryUpload;

  bool get _uploaded => ride.isUploaded || upload?.isUploaded == true;

  bool get _failed => upload?.isFailed == true || ride.uploadState == 'failed';

  String _stateText(AppLocalizations l10n) {
    if (_uploaded) return l10n.uploaded;
    if (upload != null) {
      return switch (upload!.state) {
        UploadState.uploading => l10n.uploading,
        UploadState.processing => l10n.serverReading,
        UploadState.queued => l10n.waitingToUpload,
        UploadState.failed => l10n.uploadFailed,
        _ => l10n.readyToUpload,
      };
    }
    return switch (ride.uploadState) {
      UploadState.uploading => l10n.uploading,
      UploadState.processing => l10n.serverReading,
      UploadState.failed => l10n.uploadFailed,
      _ => _rideStateText(l10n),
    };
  }

  String _rideStateText(AppLocalizations l10n) => switch (ride.state) {
    'recording' => l10n.recordingOnPhone,
    'paused' => l10n.paused,
    'ready' => l10n.readyToUpload,
    'interrupted' => l10n.interrupted,
    'failed' => l10n.couldNotBeSaved,
    _ => ride.state,
  };

  String? _errorText(AppLocalizations l10n) {
    if (_failed) {
      return uploadErrorText(l10n, upload?.error ?? ride.uploadError);
    }
    if (ride.isFailed) return recorderErrorText(l10n, ride.error);
    if (ride.isInterrupted) return l10n.interruptedHelp;
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final error = _errorText(l10n);
    final uploading =
        ride.uploadState == UploadState.uploading ||
        ride.uploadState == UploadState.processing ||
        (upload?.isBusy ?? false);
    final canUpload =
        ride.isReady && !_uploaded && !uploading && onUpload != null;
    // What the row is: the kind of ride, then when it happened and how far, then how its upload stands.
    return ListTile(
      key: Key('local-ride-${ride.id}'),
      leading: const Icon(Icons.directions_bike_outlined),
      title: AppText(_rideTypeName(l10n, ride.rideType ?? 'road')),
      subtitle: AppText(
        '${dayNumber(ride.startedAt)} ${monthShort(ride.startedAt)} · '
        '${km(units, ride.distanceM)}'
        '${error == null ? '' : '\n$error'}',
      ),
      isThreeLine: error != null,
      // Half the row at most, so a long upload state never takes the whole tile.
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            if (ride.isInterrupted && upload == null)
              TextButton(
                key: Key('finalize-${ride.id}'),
                onPressed: busy ? null : onFinalize,
                child: AppText(l10n.finish),
              ),
            // The upload stands as a badge of its own, coloured by what it says.
            Flexible(
              child: AppBadge(
                _stateText(l10n),
                key: Key('local-ride-state-${ride.id}'),
                tone: _uploaded
                    ? AppBadgeTone.good
                    : _failed || ride.isFailed
                    ? AppBadgeTone.bad
                    : AppBadgeTone.neutral,
              ),
            ),
            PageMenu(
              buttonKey: Key('ride-actions-${ride.id}'),
              entries: [
                // What the row can do about its upload, then the one way out of the phone.
                if (canUpload)
                  PageMenuEntry(
                    key: Key(
                      _failed ? 'retry-upload-${ride.id}' : 'upload-${ride.id}',
                    ),
                    icon: _failed ? Icons.refresh : Icons.cloud_upload_outlined,
                    label: _failed ? l10n.retry : l10n.upload,
                    onSelected: busy
                        ? () {}
                        : (_failed ? onRetryUpload : onUpload) ?? () {},
                  ),
                PageMenuEntry(
                  key: Key('delete-${ride.id}'),
                  icon: Icons.delete_outline,
                  label: l10n.deleteFromPhone,
                  destructive: true,
                  onSelected: busy
                      ? () {}
                      : () => scheduleMicrotask(() async {
                          if (!context.mounted) return;
                          final sure = await confirmDestructive(
                            context,
                            title: l10n.deleteLocalRideTitle,
                            body: _uploaded
                                ? l10n.deleteLocalRideBodyUploaded
                                : l10n.deleteLocalRideBodyNotUploaded,
                            action: l10n.delete,
                            key: const Key('confirm-delete-local-ride'),
                          );
                          if (sure) onDelete();
                        }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Finds a strap and returns the one the member taps. Pairing is saved by the recorder, not here.
class _SensorSheet extends StatefulWidget {
  const _SensorSheet({required this.requestPermission, required this.scan});

  final Future<bool> Function() requestPermission;
  final Future<List<SensorInfo>> Function() scan;

  @override
  State<_SensorSheet> createState() => _SensorSheetState();
}

class _SensorSheetState extends State<_SensorSheet> {
  List<SensorInfo>? _found;
  String? _errorCode;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _scan();
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _errorCode = null;
      _found = null;
    });
    try {
      final granted = await widget.requestPermission();
      if (!mounted) return;
      if (!granted) {
        setState(() {
          _scanning = false;
          _errorCode = 'bluetooth_denied';
        });
        return;
      }
      final found = await widget.scan();
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _found = found;
      });
    } on RecorderException catch (e) {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _errorCode = e.code;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _scanning = false;
        _errorCode = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = _found;
    return SheetFrame(
      key: const Key('sensor-sheet'),
      title: l10n.pairStrapTitle,
      children: [
        AppText(l10n.pairStrapHelp),
        if (_scanning) ...[
          const LinearProgressIndicator(),
          AppText(l10n.searchingStraps, key: const Key('sensor-searching')),
        ],
        if (_errorCode != null || _found == null && !_scanning)
          InlineError(
            recorderErrorText(l10n, _errorCode),
            key: const Key('sensor-sheet-error'),
          ),
        if (found != null && found.isEmpty && !_scanning)
          AppText(l10n.noStraps, key: const Key('sensor-none')),
        for (final sensor in found ?? const <SensorInfo>[])
          ListTile(
            key: Key('sensor-${sensor.address}'),
            leading: const Icon(Icons.favorite),
            title: AppText(sensor.name),
            subtitle: AppText(sensor.address),
            trailing: sensor.rssi == null
                ? null
                : AppText(l10n.sensorSignalStrength(sensor.rssi!)),
            onTap: () => Navigator.of(context).pop(sensor),
          ),
        if (!_scanning)
          TextButton(
            key: const Key('sensor-scan-again'),
            onPressed: _scan,
            child: AppText(l10n.searchAgain),
          ),
      ],
    );
  }
}

String uploadErrorText(AppLocalizations l10n, String? code) => switch (code) {
  'no_file' => l10n.uploadNoFile,
  'offline' => l10n.uploadOffline,
  'sign_in' => l10n.uploadSignIn,
  healthConsentReason => l10n.failureHealthConsent,
  'timeout' => l10n.uploadTimeout,
  'server_failed' => l10n.uploadServerFailed,
  unsupportedFormat => l10n.rideErrorUnsupported,
  _ when code?.startsWith('http_') == true => l10n.uploadHttpRefused(
    code!.substring(5),
  ),
  _ => l10n.uploadFailedGeneric,
};
