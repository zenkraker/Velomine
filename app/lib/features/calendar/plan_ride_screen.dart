import '../../core/widgets/loading_state.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/location_service.dart';
import '../../core/motion.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/bottom_action_bar.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/segmented_control.dart';
import '../../l10n/generated/app_localizations.dart';
import '../club/location_picker.dart';
import 'club_ride_widgets.dart';
import 'club_rides_view_model.dart';
import 'club_rides_state.dart';

const ridePaceIds = ['easy', 'steady', 'fast'];

/// Everything the form holds, to tell whether the member has changed anything since it was filled.
typedef _PlanRideForm = ({
  String title,
  String meeting,
  String notes,
  String maxRiders,
  DateTime date,
  TimeOfDay time,
  String pace,
  bool noDrop,
  String? routeId,
  GeoPoint? point,
});

/// A form label above a control that carries no label of its own.
class _Labelled extends StatelessWidget {
  const _Labelled({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        AppText(
          label,
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        child,
      ],
    );
  }
}

/// Plans a ride, or changes one; the same form does both.
class PlanRideScreen extends ConsumerStatefulWidget {
  const PlanRideScreen({
    super.key,
    required this.rideId,
    required this.onSaved,
    this.tileUrl,
    this.attribution,
  });

  /// Empty when planning a new ride.
  final String rideId;
  final void Function(String id) onSaved;
  final String? tileUrl;
  final String? attribution;

  @override
  ConsumerState<PlanRideScreen> createState() => _PlanRideScreenState();
}

class _PlanRideScreenState extends ConsumerState<PlanRideScreen> {
  final _title = TextEditingController();
  final _meeting = TextEditingController();
  final _notes = TextEditingController();
  final _maxRiders = TextEditingController();
  final _titleFocus = FocusNode();
  final _meetingFocus = FocusNode();
  final _maxRidersFocus = FocusNode();
  // The cards a problem without a field of its own points at, to scroll them into view.
  final _whenCard = GlobalKey();
  final _meetingCard = GlobalKey();
  late DateTime _date;
  late TimeOfDay _time;
  String _pace = 'steady';
  bool _noDrop = true;
  String? _routeId;
  GeoPoint? _point;
  bool _filled = false;
  String? _problem;
  // The form as it started: the defaults for a new ride, the ride's values once it is loaded.
  _PlanRideForm? _start;

  _PlanRideForm get _form => (
    title: _title.text.trim(),
    meeting: _meeting.text.trim(),
    notes: _notes.text.trim(),
    maxRiders: _maxRiders.text.trim(),
    date: _date,
    time: _time,
    pace: _pace,
    noDrop: _noDrop,
    routeId: _routeId,
    point: _point,
  );

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _date = DateTime(now.year, now.month, now.day).add(const Duration(days: 1));
    _time = const TimeOfDay(hour: 8, minute: 0);
    _start = _form;
  }

  @override
  void dispose() {
    _title.dispose();
    _meeting.dispose();
    _notes.dispose();
    _maxRiders.dispose();
    _titleFocus.dispose();
    _meetingFocus.dispose();
    _maxRidersFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (picked != null) setState(() => _date = picked);
    _fixed('past');
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
    _fixed('past');
  }

  Future<void> _pickMeeting() async {
    final picked = await Navigator.of(context).push<GeoPoint>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initial: _point,
          tileUrl: widget.tileUrl ?? '',
          attribution: widget.attribution ?? '',
        ),
      ),
    );
    if (picked == null) return;
    setState(() => _point = picked);
    _fixed('point');
  }

  Future<void> _save(PlanRideState s, PlanRideViewModel notifier) async {
    final startsAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    final maxRiders = _maxRiders.text.trim().isEmpty
        ? null
        : int.tryParse(_maxRiders.text.trim());
    final problem = _title.text.trim().isEmpty
        ? 'title'
        : _meeting.text.trim().isEmpty
        ? 'meeting'
        : _point == null
        ? 'point'
        : startsAt.isBefore(DateTime.now())
        ? 'past'
        : maxRiders == null && _maxRiders.text.trim().isNotEmpty
        ? 'max'
        : maxRiders != null && (maxRiders < 1 || maxRiders > 500)
        ? 'max'
        : null;
    if (problem != null) {
      setState(() => _problem = problem);
      // Bring the field that is wrong into view: focusing a text field scrolls to it.
      switch (problem) {
        case 'title':
          _titleFocus.requestFocus();
        case 'meeting':
          _meetingFocus.requestFocus();
        case 'max':
          _maxRidersFocus.requestFocus();
        default:
          final card = problem == 'point' ? _meetingCard : _whenCard;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (card.currentContext case final target? when mounted) {
              Scrollable.ensureVisible(
                target,
                duration: motionDuration(context, AppMotion.standard),
              );
            }
          });
      }
      return;
    }

    setState(() => _problem = null);
    final id = await notifier.save(
      title: _title.text.trim(),
      startsAt: startsAt,
      utcOffsetMinutes: startsAt.timeZoneOffset.inMinutes,
      meetingName: _meeting.text.trim(),
      latitude: _point!.latitude,
      longitude: _point!.longitude,
      pace: _pace,
      noDrop: _noDrop,
      routeId: _routeId,
      notes: _notes.text,
      maxRiders: maxRiders,
    );
    if (id != null && mounted) widget.onSaved(id);
  }

  /// The problem's sentence when [field] is the one it is about, shown under that field.
  String? _problemFor(String field, AppLocalizations l10n) => _problem != field
      ? null
      : switch (field) {
          'title' => l10n.rideFormNeedTitle,
          'meeting' => l10n.rideFormNeedMeeting,
          'point' => l10n.rideFormNeedPoint,
          'past' => l10n.rideFormFuture,
          _ => l10n.rideFormMaxRange,
        };

  /// Editing the field the problem is about clears it.
  void _fixed(String field) {
    if (_problem == field) setState(() => _problem = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(planRideViewModelProvider(widget.rideId));
    final notifier = ref.read(
      planRideViewModelProvider(widget.rideId).notifier,
    );

    listenUserMessages(
      ref,
      context,
      planRideViewModelProvider(widget.rideId).select((s) => s.messages),
      notifier.messageShown,
    );

    final editing = widget.rideId.isNotEmpty;
    final detail = s.detail;
    if (editing && detail != null && !_filled) {
      _filled = true;
      final ride = detail.ride;
      _title.text = ride.title;
      _meeting.text = ride.meetingName;
      _notes.text = detail.notes ?? '';
      _maxRiders.text = ride.maxRiders?.toString() ?? '';
      _pace = ride.pace;
      _noDrop = ride.noDrop;
      _routeId = ride.routeId;
      _point = (
        latitude: detail.meetingLatitude,
        longitude: detail.meetingLongitude,
      );
      final local = ride.startsAt.toUtc().add(
        Duration(minutes: ride.utcOffsetMinutes),
      );
      _date = DateTime(local.year, local.month, local.day);
      _time = TimeOfDay(hour: local.hour, minute: local.minute);
      _start = _form;
    }

    // The real header while the ride is read, so the page is opaque from its first frame.
    if (s.load.running && (editing && detail == null)) {
      return PageScaffold(
        title: l10n.editRideTitle,
        parent: l10n.clubCalendarCaption,
        maxWidth: AppLayout.contentNarrow,
        children: const [
          LoadingState.rows(key: Key('plan-ride-loading'), count: 4),
        ],
      );
    }

    return PageScaffold(
      title: editing ? l10n.editRideTitle : l10n.planRideTitle,
      parent: l10n.clubCalendarCaption,
      maxWidth: AppLayout.contentNarrow,
      bottomAction: ListenableBuilder(
        listenable: Listenable.merge([_title, _meeting, _notes, _maxRiders]),
        builder: (context, _) => BottomActionBar.button(
          buttonKey: const Key('save-ride'),
          label: l10n.rideFormSave,
          busy: s.action.running,
          // Save stays off until the form differs from where it started.
          onPressed: s.action.running || _start == null || _form == _start
              ? null
              : () => _save(s, notifier),
        ),
      ),
      children: [
        // The form's own fields: the page header already names the screen.
        AppCard(
          key: _whenCard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              AppTextField(
                fieldKey: const Key('ride-title'),
                controller: _title,
                focusNode: _titleFocus,
                label: l10n.rideFormTitle,
                errorText: _problemFor('title', l10n),
                onChanged: (_) => _fixed('title'),
              ),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('ride-date'),
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today),
                      label: AppText(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(_date),
                      ),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('ride-time'),
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule),
                      label: AppText(_time.format(context)),
                    ),
                  ),
                ],
              ),
              if (_problemFor('past', l10n) case final past?)
                InlineError(past, key: const Key('plan-ride-past-problem')),
            ],
          ),
        ),
        SectionCard(
          key: _meetingCard,
          title: l10n.rideMeeting,
          children: [
            AppTextField(
              fieldKey: const Key('ride-meeting'),
              controller: _meeting,
              focusNode: _meetingFocus,
              label: l10n.rideFormMeetingName,
              errorText: _problemFor('meeting', l10n),
              onChanged: (_) => _fixed('meeting'),
            ),
            if (_point case final point?)
              MeetingMap(
                key: const Key('ride-meeting-map'),
                latitude: point.latitude,
                longitude: point.longitude,
                tileUrl: widget.tileUrl,
                attribution: widget.attribution,
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const Key('ride-meeting-point'),
                onPressed: _pickMeeting,
                icon: const Icon(Icons.place_outlined),
                // The kit's phone button is the short "Pick on the map".
                label: AppText(
                  MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth
                      ? l10n.rideFormPickMeetingShort
                      : l10n.rideFormPickMeeting,
                ),
              ),
            ),
            if (_problemFor('point', l10n) case final point?)
              InlineError(point, key: const Key('plan-ride-point-problem')),
          ],
        ),
        SectionCard(
          title: l10n.rideFormDetails,
          children: [
            DropdownButtonFormField<String?>(
              key: const Key('ride-route'),
              initialValue: _routeId,
              decoration: InputDecoration(labelText: l10n.rideFormRoute),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: AppText(l10n.rideFormNoRoute),
                ),
                for (final route in s.routes)
                  DropdownMenuItem(
                    value: route.id,
                    child: AppText(
                      '${route.name} · ${km(ref.watch(unitsChoiceViewModelProvider), route.distanceM)}',
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _routeId = value),
            ),
            _Labelled(
              label: l10n.rideFormPace,
              child: SegmentedControl<String>(
                buttonKey: const Key('ride-pace'),
                segments: [
                  for (final pace in ridePaceIds)
                    ButtonSegment(
                      value: pace,
                      label: AppText(ridePaceName(l10n, pace)),
                    ),
                ],
                selected: _pace,
                onChanged: (value) => setState(() => _pace = value),
              ),
            ),
            SwitchListTile(
              key: const Key('ride-no-drop'),
              contentPadding: EdgeInsets.zero,
              title: AppText(l10n.rideFormNoDrop),
              value: _noDrop,
              onChanged: (value) => setState(() => _noDrop = value),
            ),
            AppTextField(
              fieldKey: const Key('ride-max-riders'),
              controller: _maxRiders,
              focusNode: _maxRidersFocus,
              label: l10n.rideFormMaxRiders,
              errorText: _problemFor('max', l10n),
              onChanged: (_) => _fixed('max'),
              keyboardType: TextInputType.number,
            ),
            AppTextField(
              fieldKey: const Key('ride-notes'),
              controller: _notes,
              label: l10n.rideFormNotes,
            ),
          ],
        ),
        if (s.action.failure case final failure?)
          InlineError(
            failureText(l10n, failure),
            key: const Key('plan-ride-error'),
          ),
      ],
    );
  }
}
