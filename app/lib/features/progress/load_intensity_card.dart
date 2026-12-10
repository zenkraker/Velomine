import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/segmented_control.dart';
import 'intensity_card.dart';
import 'training_summary.dart';

/// The phone's "Load & intensity" card (Stitch Fitness): one card where the wide page has three, with a Daily |
/// Zones switch over the daily load bars or the intensity split, and the figures under both.
class LoadIntensityCard extends StatefulWidget {
  const LoadIntensityCard({
    super.key,
    required this.training,
    required this.days,
    this.efficiency,
  });

  final TrainingResponse training;
  final int days;

  /// The latest weekly efficiency factor, the grid's fourth figure.
  final double? efficiency;

  @override
  State<LoadIntensityCard> createState() => _LoadIntensityCardState();
}

class _LoadIntensityCardState extends State<LoadIntensityCard> {
  bool _zones = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final training = widget.training;
    final intensity = training.intensity;
    return AppCard(
      key: const Key('load-intensity-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: AppText(
                  l10n.loadIntensityTitle,
                  token: TextToken.cardTitle,
                ),
              ),
              if (intensity != null)
                SegmentedControl<bool>(
                  buttonKey: const Key('load-intensity-switch'),
                  segments: [
                    ButtonSegment(value: false, label: AppText(l10n.loadDaily)),
                    ButtonSegment(value: true, label: AppText(l10n.loadZones)),
                  ],
                  selected: _zones,
                  onChanged: (value) => setState(() => _zones = value),
                ),
            ],
          ),
          if (_zones && intensity != null)
            IntensityCard(
              bare: true,
              intensity: intensity,
              weeks: training.intensityWeeks,
            )
          else
            DailyLoadCard(training: training, bare: true),
          LoadFigures(
            training: training,
            compact: true,
            days: widget.days,
            efficiency: widget.efficiency,
          ),
        ],
      ),
    );
  }
}
