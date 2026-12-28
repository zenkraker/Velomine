import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../../core/format.dart';
import '../../../core/l10n.dart';
import '../../../core/tokens.dart';
import 'lap_range.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/units.dart';

/// The ride's laps as a compact table. Tapping a lap highlights its range on every chart and the map.
///
/// The columns are the mock-up's: the lap, then distance, moving time and average power, each number at the
/// end of its column. Its caption row is a size under the numbers.
class LapTable extends ConsumerWidget {
  const LapTable({super.key, required this.laps, required this.selectedLap});

  final List<LapResponse> laps;
  final ValueNotifier<LapRange?> selectedLap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final units = ref.watch(unitsChoiceViewModelProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final withDistance = laps.any((lap) => lap.distanceM > 0);
    Widget head(String label) => Expanded(
      child: AppText(
        label,
        textAlign: TextAlign.right,
        token: TextToken.caption,
        color: muted,
      ),
    );
    Widget cell(String value) => Expanded(
      child: AppText(value, textAlign: TextAlign.right, token: TextToken.body),
    );

    return SectionCard(
      key: const Key('laps'),
      title: l10n.lapsTitle,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppText(
                    l10n.lap,
                    token: TextToken.caption,
                    color: muted,
                  ),
                ),
                if (withDistance) head(l10n.statDistance),
                head(l10n.statMovingTime),
                head(l10n.statAveragePower),
              ],
            ),
            const Divider(height: AppSpacing.md),
            ValueListenableBuilder<LapRange?>(
              valueListenable: selectedLap,
              builder: (context, range, _) => Column(
                children: [
                  for (final lap in laps)
                    InkWell(
                      key: Key(
                        range?.startS == lap.startS
                            ? 'lap-${lap.index}-selected'
                            : 'lap-${lap.index}',
                      ),
                      onTap: () =>
                          selectedLap.value = LapRange(lap.startS, lap.endS),
                      child: Container(
                        color: range?.startS == lap.startS
                            ? Theme.of(context).colorScheme.secondaryContainer
                            : null,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: AppText(
                                '${lap.index}',
                                token: TextToken.body,
                              ),
                            ),
                            if (withDistance) cell(km(units, lap.distanceM)),
                            cell(duration(lap.movingS)),
                            cell(
                              lap.avgPowerW == null
                                  ? '–'
                                  : '${lap.avgPowerW} W',
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
