import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/drawer_chip.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/segmented_control.dart';
import '../../l10n/generated/app_localizations.dart';
import '../club/club_view_model.dart';
import '../recording/recording_providers.dart';
import 'routes_view_model.dart';
import '../rides/detail/lap_range.dart';
import '../rides/detail/ride_series.dart';
import '../rides/detail/route_map.dart';
import '../rides/detail/series_chart.dart';

/// The name of a route's surface in the language on screen; an unknown surface is shown as sent.
String routeSurfaceName(AppLocalizations l10n, String surface) =>
    switch (surface) {
      'road' => l10n.routeSurfaceRoad,
      'gravel' => l10n.routeSurfaceGravel,
      'mountain' => l10n.routeSurfaceMountain,
      'mixed' => l10n.routeSurfaceMixed,
      _ => surface,
    };

/// Who may see a route, in the language on screen.
String routeAudienceName(AppLocalizations l10n, String audience) =>
    switch (audience) {
      'club' => l10n.routeAudienceClub,
      'everyone' => l10n.routeAudienceEveryone,
      _ => l10n.routeAudienceOnlyMe,
    };

/// One sentence on what the audience means, so the choice is never a guess.
String routeAudienceHelp(AppLocalizations l10n, String audience) =>
    switch (audience) {
      'club' => l10n.routeAudienceClubHelp,
      'everyone' => l10n.routeAudienceEveryoneHelp,
      _ => l10n.routeAudienceOnlyMeHelp,
    };

/// The name of a wish in the route search, in the language on screen.
String routeIntentName(AppLocalizations l10n, String intent) =>
    switch (intent) {
      'easy' => l10n.routeIntentEasy,
      'hard' => l10n.routeIntentHard,
      'steep' => l10n.routeIntentSteep,
      'flat' => l10n.routeIntentFlat,
      'rolling' => l10n.routeIntentRolling,
      'short' => l10n.routeIntentShort,
      'long' => l10n.routeIntentLong,
      'loop' => l10n.routeIntentLoop,
      'road' => l10n.routeIntentRoad,
      'gravel' => l10n.routeIntentGravel,
      _ => intent,
    };

String routeSortName(AppLocalizations l10n, String sort) => switch (sort) {
  'best' => l10n.routesSortBest,
  'shortest' => l10n.routesSortShortest,
  'longest' => l10n.routesSortLongest,
  _ => l10n.routesSortNewest,
};

/// A route's line in the shape the ride map draws: one sample a second is enough, only the shape matters.
RideSeries? routeSeries(
  List<double> latitude,
  List<double> longitude,
  List<double>? elevation,
  Units units,
) {
  if (latitude.length < 2 || longitude.length != latitude.length) return null;
  return RideSeries.from(
    RideStreamsResponse(
      time: [for (var i = 0; i < latitude.length; i++) i.toDouble()],
      latitude: latitude,
      longitude: longitude,
      altitude: elevation,
    ),
    units,
  );
}

/// How far along the line each point is, in kilometres or miles: the elevation profile's axis.
List<double> routeDistances(
  List<double> latitude,
  List<double> longitude,
  Units units,
) {
  final metresPerUnit = units == Units.imperial ? 1609.344 : 1000.0;
  var metres = 0.0;
  return [
    0,
    for (var i = 1; i < latitude.length; i++)
      (metres += haversineMetres(
            latitude[i - 1],
            longitude[i - 1],
            latitude[i],
            longitude[i],
          )) /
          metresPerUnit,
  ];
}

/// The route on the project's own map, with an elevation profile under it when the line has one.
class RoutePreview extends ConsumerStatefulWidget {
  const RoutePreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.elevation,
    this.showElevation = true,
    this.radius = AppRadius.small,
    this.mapMinHeight,
  });

  /// The route page's map is at least this tall: 220 on a phone, 320 wide.
  final ({double phone, double wide})? mapMinHeight;

  final List<double> latitude;
  final List<double> longitude;
  final List<double>? elevation;
  final bool showElevation;
  final double radius;

  @override
  ConsumerState<RoutePreview> createState() => _RoutePreviewState();
}

class _RoutePreviewState extends ConsumerState<RoutePreview> {
  final _selected = ValueNotifier<int?>(null);
  final _selectedLap = ValueNotifier<LapRange?>(null);

  @override
  void dispose() {
    _selected.dispose();
    _selectedLap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final units = ref.watch(unitsChoiceViewModelProvider);
    final series = routeSeries(
      widget.latitude,
      widget.longitude,
      widget.elevation,
      units,
    );
    if (series == null) return const SizedBox.shrink();
    Series? elevation;
    for (final s in series.series) {
      if (s.id == 'elevation') {
        elevation = s;
        break;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        RouteMap(
          data: series,
          selected: _selected,
          selectedLap: _selectedLap,
          elevationGainM: null,
          radius: widget.radius,
          minHeight: widget.mapMinHeight,
        ),
        if (widget.showElevation && elevation != null)
          SeriesChart(
            series: elevation,
            time: routeDistances(widget.latitude, widget.longitude, units),
            distanceUnit: distanceUnit(units),
            selected: _selected,
            selectedLap: _selectedLap,
            color: Theme.of(context).colorScheme.primary,
          ),
      ],
    );
  }
}

/// The choice of who may see a route: only me, my club or everyone on this server, with what the choice means under
/// it. The club is off for a rider in none.
class RouteAudienceChoice extends ConsumerWidget {
  const RouteAudienceChoice({
    super.key,
    required this.audience,
    required this.onChanged,
  });

  final String audience;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasClub = ref.watch(
      clubViewModelProvider.select((s) => s.club != null),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        SegmentedControl<String>(
          buttonKey: const Key('route-audience'),
          segments: [
            ButtonSegment(
              value: 'only_me',
              label: AppText(routeAudienceName(l10n, 'only_me')),
            ),
            ButtonSegment(
              value: 'club',
              label: AppText(routeAudienceName(l10n, 'club')),
              enabled: hasClub,
            ),
            ButtonSegment(
              value: 'everyone',
              label: AppText(routeAudienceName(l10n, 'everyone')),
            ),
          ],
          selected: audience,
          onChanged: onChanged,
        ),
        AppText(
          key: const Key('route-audience-help'),
          hasClub || audience != 'club'
              ? routeAudienceHelp(l10n, audience)
              : l10n.routeAudienceNoClub,
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}

/// What a route's owner reads when an admin hid it, by who hid it; null when it is shown.
String? routeHiddenText(AppLocalizations l10n, String? hiddenBy) =>
    switch (hiddenBy) {
      'club' => l10n.routeHiddenByClub,
      'server' => l10n.routeHiddenByServer,
      _ => null,
    };

/// The sheet where a rider tells the admins what is wrong with a shared route. [send] answers whether the server took
/// the report; the sheet closes then and keeps the words when it did not.
class RouteReportSheet extends StatefulWidget {
  const RouteReportSheet({super.key, required this.send});

  final Future<bool> Function(String reason) send;

  @override
  State<RouteReportSheet> createState() => _RouteReportSheetState();
}

class _RouteReportSheetState extends State<RouteReportSheet> {
  final _reason = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final sent = await widget.send(_reason.text.trim());
    if (!mounted) return;
    if (sent) {
      Navigator.of(context).pop();
    } else {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: _reason,
      builder: (context, _) => FormSheet(
        title: l10n.routeReport,
        saveKey: const Key('route-report-send'),
        saveLabel: l10n.routeReportSend,
        onSave: _sending || _reason.text.trim().isEmpty ? null : _send,
        children: [
          AppText(l10n.routeReportHelp, token: TextToken.caption),
          AppTextField(
            fieldKey: const Key('route-report-reason'),
            controller: _reason,
            label: l10n.routeReportReason,
            enabled: !_sending,
            maxLength: 300,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

/// "48.2 km · 620 m climbing", the line every route list shows.
String routeLineOf(Units units, double distanceM, double? climbingM) =>
    '${km(units, distanceM)} · ${climbingM == null ? '–' : elevation(units, climbingM, up: true)}';

/// "Ride this" on every route, in a list, on the map and on the route's page. It picks the route; on a phone that can
/// record it also opens the recorder with the route chosen. A picked route reads "Picked", and the same button takes
/// the pick away again.
class RideThisButton extends ConsumerWidget {
  const RideThisButton({super.key, required this.routeId});

  final String routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final picked = ref.watch(
      pickedRoutesViewModelProvider.select((s) => s.has(routeId)),
    );
    return DrawerChip(
      label: picked ? l10n.routePicked : l10n.routeRideThis,
      selected: picked,
      onSelected: () async {
        final notifier = ref.read(pickedRoutesViewModelProvider.notifier);
        if (picked) {
          await notifier.unpick(routeId);
          return;
        }
        final record = ref.read(canRecordProvider);
        final ok = await notifier.pick(routeId, announce: !record);
        if (ok && record && context.mounted) {
          context.push('/record', extra: routeId);
        }
      },
    );
  }
}
