import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/source_note.dart';
import '../../l10n/generated/app_localizations.dart';
import 'my_condition_view_model.dart';

const powerSet = 'power';
const heartRateMaxSet = 'heart-rate-max';
const heartRateThresholdSet = 'heart-rate-threshold';

/// The sets My Condition lists: power, then the heart-rate model in use. A set the rider has no number for has no
/// zones to show. The other model's bounds stay saved, so they apply when the rider's model changes.
List<ZoneSetResponse> zonesInUse(ZonesResponse zones) {
  final model = zones.heartRateModel;
  final wanted = {powerSet, if (model != null) 'heart-rate-$model'};
  return [
    for (final set in zones.sets)
      if (wanted.contains(set.set_) && set.reference != null) set,
  ];
}

/// The zones in use, each set with the number it comes from, and the way to move their limits by hand and back to
/// automatic.
class ZonesCard extends StatelessWidget {
  const ZonesCard({super.key, required this.zones, this.onReset});

  final ZonesResponse zones;

  /// Back to the standard bounds; null while the screen has nothing to reset.
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sets = zonesInUse(zones);
    return SectionCard(
      title: l10n.zonesTitle,
      action: OutlinedButton.icon(
        key: const Key('zones-edit'),
        onPressed: sets.isEmpty
            ? null
            : () => showSheet<void>(
                context,
                builder: (_) => ZonesSheet(sets: sets),
              ),
        icon: const Icon(Icons.tune),
        label: AppText(l10n.zonesEdit),
      ),
      menu: PageMenu(
        buttonKey: const Key('zones-actions'),
        entries: [
          PageMenuEntry(
            key: const Key('zones-reset'),
            label: l10n.zonesBackToAutomatic,
            icon: Icons.restart_alt,
            onSelected: () => onReset?.call(),
          ),
        ],
      ),
      children: [
        for (final set in sets) ...[
          AppText(
            _heading(l10n, set, zones.heartRateModel),
            token: TextToken.bodyStrong,
            key: Key('zones-heading-${set.set_}'),
          ),
          for (var zone = 0; zone <= limits(set).length; zone++) ...[
            if (zone > 0) const Divider(height: AppSpacing.xs),
            _ZoneRow(
              zone: zone + 1,
              limits: limits(set),
              unit: set.set_ == powerSet ? 'W' : 'bpm',
            ),
          ],
          if (set.custom)
            SourceNote(
              l10n.zonesCustom,
              key: Key('profile-zones-custom-${set.set_}'),
            ),
        ],
      ],
    );
  }

  /// "Power · 7 zones from FTP 255 W", "Heart rate · 5 zones from threshold 168 bpm": the model's own number of
  /// zones and the number they are a share of. The server holds the model; the app only words it.
  static String _heading(
    AppLocalizations l10n,
    ZoneSetResponse set,
    String? heartRateModel,
  ) {
    final reference = '${set.reference}';
    final count = set.bounds.length + 1;
    return switch (set.set_) {
      powerSet => l10n.zonesPowerHeading(count, reference),
      _ when heartRateModel == 'threshold' => l10n.zonesHeartThresholdHeading(
        count,
        reference,
      ),
      _ => l10n.zonesHeartMaxHeading(count, reference),
    };
  }
}

/// The limits of a set in watts or bpm, between its zones: its bounds, which the server holds as fractions of the
/// reference, times the reference, rounded as the edit sheet rounds them.
List<int> limits(ZoneSetResponse set) => [
  for (final bound in set.bounds) (bound * set.reference!).round(),
];

/// One zone of the list: its number and the watts or bpm it runs between, "< 140 W", "140–191 W", "> 383 W". A zone
/// ends where the next begins, so the limits are shared.
class _ZoneRow extends StatelessWidget {
  const _ZoneRow({
    required this.zone,
    required this.limits,
    required this.unit,
  });

  /// The zone's number, from 1.
  final int zone;
  final List<int> limits;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = zone == 1
        ? l10n.zoneBelow(limits.first, unit)
        : zone > limits.length
        ? l10n.zoneAbove(limits.last, unit)
        : l10n.zoneRange(limits[zone - 2], limits[zone - 1], unit);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText('Z$zone', token: TextToken.body),
          AppText(
            range,
            token: TextToken.body,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

/// The rider's own limits: one field per zone in watts or bpm, which the app turns into fractions of the reference
/// so the zones follow the FTP or the heart rate when it changes.
class ZonesSheet extends ConsumerStatefulWidget {
  const ZonesSheet({super.key, required this.sets});

  final List<ZoneSetResponse> sets;

  @override
  ConsumerState<ZonesSheet> createState() => _ZonesSheetState();
}

class _ZonesSheetState extends ConsumerState<ZonesSheet> {
  final _fields = <String, List<TextEditingController>>{};
  String? _error;

  /// The field a typed limit is wrong in, and why; it shows under that field.
  TextEditingController? _badField;
  String? _badReason;
  bool _busy = false;
  // The limits as they were shown when the sheet opened (and after each save): Save waits for a change.
  String _start = '';

  @override
  void initState() {
    super.initState();
    _fill(widget.sets);
    _start = _values();
  }

  String _values() => [
    for (final controllers in _fields.values)
      for (final controller in controllers) controller.text.trim(),
  ].join(',');

  /// The fields show the values in use, so after saving they show what the server kept, not what was typed.
  void _fill(List<ZoneSetResponse> sets) {
    for (final set in sets) {
      final reference = set.reference ?? 0;
      final values = [
        for (final bound in set.bounds) (bound * reference).round().toString(),
      ];
      final existing = _fields[set.set_];
      if (existing == null) {
        _fields[set.set_] = [
          for (final value in values) TextEditingController(text: value),
        ];
      } else {
        for (final (index, controller) in existing.indexed) {
          controller.text = values[index];
        }
      }
    }
  }

  @override
  void dispose() {
    for (final controllers in _fields.values) {
      for (final controller in controllers) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final changes = <String, List<double>>{};
    void bad(TextEditingController field, String reason) => setState(() {
      _badField = field;
      _badReason = reason;
      _error = null;
    });
    for (final set in widget.sets) {
      final reference = set.reference!;
      final bounds = <double>[];
      final controllers = _fields[set.set_]!;
      for (final controller in controllers) {
        final typed = double.tryParse(
          controller.text.trim().replaceAll(',', '.'),
        );
        if (typed == null || typed <= 0) {
          bad(controller, l10n.zonesInvalidLimit);
          return;
        }
        // Two decimals of the reference, which can move a typed watt by one (Story 4, rule 4).
        bounds.add(double.parse((typed / reference).toStringAsFixed(2)));
      }
      for (var i = 1; i < bounds.length; i++) {
        if (bounds[i] <= bounds[i - 1]) {
          bad(controllers[i], l10n.zonesNotRising);
          return;
        }
      }
      changes[set.set_] = bounds;
    }

    setState(() {
      _busy = true;
      _error = null;
      _badField = null;
    });
    final notifier = ref.read(myConditionViewModelProvider.notifier);
    for (final change in changes.entries) {
      final failure = await notifier.setZones(change.key, change.value);
      if (!mounted) return;
      if (failure != null) {
        setState(() {
          _busy = false;
          _error = failureText(l10n, failure);
        });
        return;
      }
    }

    final zones = ref.read(myConditionViewModelProvider).zones;
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (zones != null) {
        _fill([
          for (final set in zones.sets)
            if (changes.containsKey(set.set_)) set,
        ]);
      }
      _start = _values();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.zonesEditTitle,
      saveKey: const Key('zones-save'),
      onSave: _busy || _values() == _start ? null : _save,
      error: _error,
      children: [
        AppText(l10n.zonesEditHelp),
        for (final set in widget.sets) ...[
          if (widget.sets.length > 1)
            AppText(
              set.set_ == powerSet ? l10n.powerZones : l10n.heartRateZones,
              token: TextToken.bodyStrong,
            ),
          for (final (index, controller) in _fields[set.set_]!.indexed)
            AppTextField(
              fieldKey: Key('zone-limit-${set.set_}-${index + 1}'),
              controller: controller,
              label: l10n.zonesLimitLabel(index + 1),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              suffix: set.set_ == powerSet ? 'W' : 'bpm',
              errorText: _badField == controller ? _badReason : null,
              onChanged: (_) => setState(() {}),
            ),
        ],
      ],
    );
  }
}
