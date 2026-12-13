import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/widgets/app_dropdown_field.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/date_field.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/field_row.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/kit_switch.dart';
import '../../core/widgets/loading_state.dart';
import 'event_text.dart';
import 'events_view_model.dart';

/// A route chosen for an event: what the form shows of it until the server copies its numbers into the event.
typedef AttachedRoute = ({
  String id,
  String name,
  double distanceM,
  double? climbingM,
});

/// Asks for a new event, or for the changes to [event]. Returns what the rider typed, or null when cancelled.
Future<EventRequest?> showEventForm(
  BuildContext context, {
  EventResponse? event,
}) => showSheet(context, builder: (_) => EventFormSheet(event: event));

/// The event form: name, date and type; a route to attach, else the distance and climbing typed; the expected time;
/// notes; and *Prepare for this event*, off until the rider turns it on.
class EventFormSheet extends ConsumerStatefulWidget {
  const EventFormSheet({super.key, this.event});

  final EventResponse? event;

  @override
  ConsumerState<EventFormSheet> createState() => _EventFormSheetState();
}

class _EventFormSheetState extends ConsumerState<EventFormSheet> {
  late final _name = TextEditingController(text: widget.event?.name);
  late final _distance = TextEditingController(
    text: _plain(_inUnit(widget.event?.distanceM, _distanceFactor)),
  );
  late final _climbing = TextEditingController(
    text: _plain(_inUnit(widget.event?.elevationGainM, _climbingFactor)),
  );
  late final _time = TextEditingController(text: _typedTime(widget.event));
  late final _notes = TextEditingController(text: widget.event?.notes);
  late String _kind = widget.event?.kind ?? 'race';
  late DateTime _date = widget.event?.date ?? _tomorrow();

  /// A new event starts tomorrow: an event today cannot be prepared for, and one added is almost always ahead.
  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  late bool _prepare = widget.event?.prepare ?? false;

  /// The route the event has, or the one just picked; null for none.
  late AttachedRoute? _route = _startRoute();
  bool _routeRemoved = false;
  bool _badName = false;
  bool _badTime = false;

  // What the form started with; Save stays off until something differs.
  late final _startName = _name.text.trim();
  late final _startDistance = _distance.text.trim();
  late final _startClimbing = _climbing.text.trim();
  late final _startTime = _time.text.trim();
  late final _startNotes = _notes.text.trim();
  late final _startKind = _kind;
  late final _startDate = _date;
  late final _startPrepare = _prepare;
  late final _startRouteId = _route?.id;

  Units get _units => ref.read(unitsChoiceViewModelProvider);
  double get _distanceFactor => _units == Units.imperial ? metresPerMile : 1000;
  double get _climbingFactor => _units == Units.imperial ? metresPerFoot : 1;

  static double? _inUnit(double? metres, double factor) =>
      metres == null ? null : metres / factor;

  /// The time the rider typed, as they would type it again; an estimate from their usual speed is not theirs to edit.
  String _typedTime(EventResponse? event) {
    final seconds = event?.expectedTimeS;
    if (event == null ||
        seconds == null ||
        event.expectedTimeSource != 'typed') {
      return '';
    }
    final minutes = (seconds / 60).round();
    return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')}';
  }

  AttachedRoute? _startRoute() {
    final event = widget.event;
    final id = event?.routeId;
    if (event == null || id == null) return null;
    final known = ref
        .read(eventsViewModelProvider)
        .routes
        .where((route) => route.id == id)
        .firstOrNull;
    return (
      id: id,
      name: known?.name ?? '',
      distanceM: event.distanceM ?? 0,
      climbingM: event.elevationGainM,
    );
  }

  bool get _changed =>
      _name.text.trim() != _startName ||
      _distance.text.trim() != _startDistance ||
      _climbing.text.trim() != _startClimbing ||
      _time.text.trim() != _startTime ||
      _notes.text.trim() != _startNotes ||
      _kind != _startKind ||
      _date != _startDate ||
      _prepare != _startPrepare ||
      _route?.id != _startRouteId;

  /// Preparing needs a day ahead: an event that has passed is not prepared for.
  bool get _canPrepare =>
      _startPrepare || _date.isAfter(DateUtils.dateOnly(DateTime.now()));

  @override
  void initState() {
    super.initState();
    for (final controller in [_name, _distance, _climbing, _time, _notes]) {
      controller.addListener(() => setState(() {}));
    }
  }

  static String _plain(double? value) => value == null
      ? ''
      : (value == value.roundToDouble()
            ? value.toInt().toString()
            : value.toStringAsFixed(1));

  @override
  void dispose() {
    _name.dispose();
    _distance.dispose();
    _climbing.dispose();
    _time.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// The number the rider typed in the server's metres; null for an empty or unusable one.
  static double? _metres(TextEditingController controller, double factor) {
    final text = controller.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    return text.isEmpty || value == null || value < 0 ? null : value * factor;
  }

  Future<void> _attach() async {
    final picked = await showSheet<AttachedRoute>(
      context,
      builder: (_) => const RoutePickerSheet(),
    );
    if (picked == null) return;
    setState(() {
      _route = picked;
      _routeRemoved = false;
    });
  }

  void _submit() {
    final name = _name.text.trim();
    final timeText = _time.text.trim();
    final seconds = timeText.isEmpty ? null : parseExpectedTime(timeText);
    setState(() {
      _badName = name.isEmpty;
      _badTime = timeText.isNotEmpty && seconds == null;
    });
    if (_badName || _badTime) return;
    final route = _route;
    Navigator.pop(
      context,
      EventRequest(
        name: name,
        date: _date,
        kind: Optional.present(_kind),
        // The numbers of an attached route are the server's to copy; typed ones apply to an event without one.
        distanceM: route != null
            ? const Optional.absent()
            : Optional.present(_metres(_distance, _distanceFactor)),
        elevationGainM: route != null
            ? const Optional.absent()
            : Optional.present(_metres(_climbing, _climbingFactor)),
        notes: Optional.present(
          _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        ),
        routeId: route != null && route.id != _startRouteId
            ? Optional.present(route.id)
            : const Optional.absent(),
        removeRoute: route == null && _routeRemoved
            ? const Optional.present(true)
            : const Optional.absent(),
        // Empty clears a time that was typed before; left alone it stays what the server has.
        expectedTimeS: seconds != null
            ? Optional.present(seconds)
            : _startTime.isNotEmpty
            ? const Optional.present(0)
            : const Optional.absent(),
        prepare: Optional.present(_prepare && _canPrepare),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final editing = widget.event != null;
    final route = _route;
    return FormSheet(
      title: editing ? l10n.eventChange : l10n.eventAdd,
      saveKey: const Key('event-save'),
      onSave: _changed ? _submit : null,
      children: [
        AppTextField(
          fieldKey: const Key('event-name'),
          controller: _name,
          autofocus: !editing,
          textCapitalization: TextCapitalization.sentences,
          maxLength: 100,
          label: l10n.eventName,
          errorText: _badName ? l10n.errorEventName : null,
          onDone: (_) => _submit(),
        ),
        DateField(
          key: const Key('event-date'),
          label: l10n.dateLabel,
          value: _date,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          onChanged: (d) => setState(() {
            _date = d;
            if (!_canPrepare) _prepare = false;
          }),
        ),
        AppDropdownField<String>(
          fieldKey: const Key('event-kind'),
          label: l10n.eventKind,
          value: _kind,
          options: [
            for (final kind in eventKindIds)
              (
                kind,
                kind == 'sportive'
                    ? l10n.eventKindSportiveOption
                    : eventKindName(l10n, kind),
              ),
          ],
          onChanged: (v) => setState(() => _kind = v ?? _kind),
        ),
        if (route == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              key: const Key('event-route-attach'),
              onPressed: _attach,
              icon: const Icon(Icons.route_outlined),
              label: AppText(l10n.eventAttachRoute),
            ),
          )
        else
          Row(
            key: const Key('event-route'),
            spacing: AppSpacing.sm,
            children: [
              Icon(Icons.route_outlined, color: scheme.onSurfaceVariant),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      route.name.isEmpty ? l10n.eventRouteAttached : route.name,
                      token: TextToken.bodyStrong,
                    ),
                    AppText(
                      [
                        if (route.distanceM > 0) km(units, route.distanceM),
                        if (route.climbingM case final climb? when climb > 0)
                          elevation(units, climb),
                      ].join(' · '),
                      token: TextToken.caption,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('event-route-remove'),
                onPressed: () => setState(() {
                  _route = null;
                  _routeRemoved = _startRouteId != null;
                }),
                child: AppText(l10n.eventRouteRemove),
              ),
            ],
          ),
        if (route == null)
          FieldRow([
            _number(
              key: const Key('event-distance'),
              controller: _distance,
              label: l10n.eventDistance,
              unit: distanceUnit(units),
            ),
            _number(
              key: const Key('event-climbing'),
              controller: _climbing,
              label: l10n.eventClimbing,
              unit: elevationUnit(units),
            ),
          ]),
        AppTextField(
          fieldKey: const Key('event-time'),
          controller: _time,
          label: l10n.eventExpectedLabel,
          hint: l10n.eventExpectedHint,
          helper: l10n.eventExpectedHelp,
          errorText: _badTime ? l10n.errorEventTime : null,
        ),
        AppTextField(
          fieldKey: const Key('event-notes'),
          controller: _notes,
          maxLength: 500,
          minLines: 2,
          maxLines: 4,
          label: l10n.eventNotes,
        ),
        KitSwitchListTile(
          key: const Key('event-prepare'),
          value: _prepare && _canPrepare,
          onChanged: _canPrepare ? (on) => setState(() => _prepare = on) : null,
          title: AppText(l10n.eventPrepare),
          subtitle: AppText(
            _canPrepare ? l10n.eventPrepareHelp : l10n.eventPrepareFuture,
            token: TextToken.caption,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _number({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String unit,
  }) => AppTextField(
    fieldKey: key,
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    label: label,
    suffix: unit,
  );
}

/// Picks the route an event is about: one of the routes the rider can see, or a GPX file, which becomes a route of
/// their own first. Returns the route, or null when dismissed.
class RoutePickerSheet extends ConsumerStatefulWidget {
  const RoutePickerSheet({super.key});

  @override
  ConsumerState<RoutePickerSheet> createState() => _RoutePickerSheetState();
}

class _RoutePickerSheetState extends ConsumerState<RoutePickerSheet> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(eventsViewModelProvider.notifier).loadRoutes(),
    );
  }

  Future<void> _file() async {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final file = await ref.read(gpxFilePickerProvider)();
    if (file == null) return;
    final route = await notifier.importGpx(file);
    if (route == null || !mounted) return;
    Navigator.pop<AttachedRoute>(context, (
      id: route.id,
      name: route.name,
      distanceM: route.distanceM,
      climbingM: route.climbingM,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(eventsViewModelProvider);
    final units = ref.watch(unitsChoiceViewModelProvider);
    final failure = state.routesLoad.failure;
    return SheetFrame(
      title: l10n.eventAttachRoute,
      children: [
        OutlinedButton.icon(
          key: const Key('event-route-gpx'),
          onPressed: state.importing.running ? null : _file,
          icon: const Icon(Icons.file_open_outlined),
          label: AppText(l10n.addRouteChooseFile),
        ),
        if (failure != null)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('event-routes-error'),
            onRetry: ref.read(eventsViewModelProvider.notifier).loadRoutes,
          )
        else if (state.routesLoad.running && state.routes.isEmpty)
          const LoadingState()
        else if (state.routes.isEmpty)
          EmptyState(
            key: const Key('event-no-routes'),
            message: l10n.eventNoRoutes,
            icon: Icons.route_outlined,
            framed: false,
          )
        else
          for (final route in state.routes)
            ListTile(
              key: Key('pick-route-${route.id}'),
              title: AppText(route.name),
              subtitle: AppText(
                [
                  km(units, route.distanceM),
                  if (route.climbingM case final climb? when climb > 0)
                    elevation(units, climb),
                ].join(' · '),
              ),
              onTap: () => Navigator.pop<AttachedRoute>(context, (
                id: route.id,
                name: route.name,
                distanceM: route.distanceM,
                climbingM: route.climbingM,
              )),
            ),
      ],
    );
  }
}
