import 'package:material_ui/material_ui.dart';

import '../../core/widgets/kit_switch.dart';
import '../../core/confirm.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/segmented_control.dart';
import 'recording_state.dart';
import '../../core/theme.dart';

/// Save activity: how long the ride was and the details the rider may add, all optional. Save keeps the activity with
/// them, Discard throws it away after asking.
class ActivityDetailsSheet extends StatefulWidget {
  const ActivityDetailsSheet({
    super.key,
    required this.movingS,
    required this.initial,
    required this.onSave,
    required this.onDiscard,
  });

  final int movingS;

  /// What the last activity was, so the usual choice is already made.
  final ActivityDetails initial;
  final Future<void> Function(ActivityDetails details) onSave;
  final Future<void> Function() onDiscard;

  @override
  State<ActivityDetailsSheet> createState() => _ActivityDetailsSheetState();
}

class _ActivityDetailsSheetState extends State<ActivityDetailsSheet> {
  late ActivityDetails _details = widget.initial;
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    await action();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _discard() async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.deleteLocalRideTitle,
      body: l10n.deleteLocalRideBodyNotUploaded,
      action: l10n.activityDiscard,
      key: const Key('confirm-discard-activity'),
    );
    if (sure) await _run(widget.onDiscard);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SheetFrame(
      key: const Key('save-activity-sheet'),
      title: l10n.saveActivity,
      bottom: Wrap(
        alignment: WrapAlignment.end,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        children: [
          TextButton(
            key: const Key('discard-activity'),
            onPressed: _busy ? null : _discard,
            child: AppText(
              l10n.activityDiscard,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          FilledButton(
            key: const Key('save-activity'),
            onPressed: _busy ? null : () => _run(() => widget.onSave(_details)),
            child: AppText(l10n.saveActivity),
          ),
        ],
      ),
      children: [
        AppText(
          stopwatch(widget.movingS.toDouble()),
          key: const Key('save-activity-duration'),
          token: TextToken.caption,
          color: muted,
        ),
        Row(
          spacing: AppSpacing.sm,
          children: [
            Expanded(
              child: AppText(l10n.activityDetails, token: TextToken.bodyStrong),
            ),
            AppText(
              l10n.activityDetailsOptional,
              token: TextToken.caption,
              color: muted,
            ),
          ],
        ),
        AppText(l10n.activitySurface, token: TextToken.caption, color: muted),
        SegmentedControl<String>(
          buttonKey: const Key('activity-surface'),
          segments: [
            ButtonSegment(value: 'road', label: AppText(l10n.bikeKindRoad)),
            ButtonSegment(value: 'gravel', label: AppText(l10n.bikeKindGravel)),
            ButtonSegment(value: 'mountain', label: AppText(l10n.activityMtb)),
          ],
          selected: _details.surface,
          onChanged: (surface) => setState(
            () => _details = (
              surface: surface,
              indoor: _details.indoor,
              ebike: _details.ebike,
              commute: _details.commute,
            ),
          ),
        ),
        AppText(l10n.activityWhere, token: TextToken.caption, color: muted),
        SegmentedControl<bool>(
          buttonKey: const Key('activity-where'),
          segments: [
            ButtonSegment(value: false, label: AppText(l10n.activityOutdoors)),
            ButtonSegment(value: true, label: AppText(l10n.activityIndoors)),
          ],
          selected: _details.indoor,
          onChanged: (indoor) => setState(
            () => _details = (
              surface: _details.surface,
              indoor: indoor,
              ebike: _details.ebike,
              commute: _details.commute,
            ),
          ),
        ),
        KitCheckboxListTile(
          key: const Key('activity-ebike'),
          controlAffinity: ListTileControlAffinity.leading,
          title: AppText(l10n.recorderEbike),
          value: _details.ebike,
          onChanged: (value) => setState(
            () => _details = (
              surface: _details.surface,
              indoor: _details.indoor,
              ebike: value,
              commute: _details.commute,
            ),
          ),
        ),
        KitCheckboxListTile(
          key: const Key('activity-commute'),
          controlAffinity: ListTileControlAffinity.leading,
          title: AppText(l10n.rideTypeCommute),
          value: _details.commute,
          onChanged: (value) => setState(
            () => _details = (
              surface: _details.surface,
              indoor: _details.indoor,
              ebike: _details.ebike,
              commute: value,
            ),
          ),
        ),
      ],
    );
  }
}
