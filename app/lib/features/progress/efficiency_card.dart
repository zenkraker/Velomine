import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_text.dart';

import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/area_chart.dart';
import '../../core/widgets/card_link.dart';
import '../../l10n/generated/app_localizations.dart';

/// Aerobic efficiency over the last eight weeks: the mean efficiency factor of each week's steady rides, as the
/// latest number and, on a wide window, a line. Its numbers come from My Condition, and the card says so with the way
/// there; before any steady ride it says what is needed and where to add the numbers.
class EfficiencyCard extends StatelessWidget {
  const EfficiencyCard({super.key, required this.weeks});

  final List<EfficiencyWeek> weeks;

  /// What the latest number says against the one before it, compared as they read on screen.
  String _sentence(AppLocalizations l10n) {
    if (weeks.isEmpty) return l10n.efficiencyEmpty;
    if (weeks.length < 2) return l10n.efficiencySame;
    int shown(EfficiencyWeek week) => (week.efficiencyFactor * 100).round();
    final change = shown(weeks.last) - shown(weeks[weeks.length - 2]);
    return change > 0
        ? l10n.efficiencyUp
        : change < 0
        ? l10n.efficiencyDown
        : l10n.efficiencySame;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth;
    return AppCard(
      key: const Key('efficiency-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: AppText(
                  l10n.efficiencyTitle,
                  token: TextToken.cardTitle,
                ),
              ),
              // The latest week's factor as the one number, as the kit leads with it.
              if (weeks.isNotEmpty)
                AppText(
                  decimal(weeks.last.efficiencyFactor, 2),
                  key: const Key('efficiency-latest'),
                  token: TextToken.stat,
                  color: VelomineColors.of(context).accentStrong,
                ),
            ],
          ),
          AppText(
            _sentence(l10n),
            key: weeks.isEmpty ? const Key('efficiency-empty') : null,
            token: TextToken.body,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          if (weeks.isNotEmpty && wide)
            AreaChart(
              paintKey: const Key('efficiency-chart'),
              values: [for (final week in weeks) week.efficiencyFactor],
              labels: [for (final week in weeks) dateOnly(week.weekStart)],
              format: (value) => decimal(value, 2),
              semanticLabel: weeks
                  .map(
                    (week) => l10n.efficiencyWeekSemantics(
                      dateOnly(week.weekStart),
                      decimal(week.efficiencyFactor, 2),
                      week.rides,
                    ),
                  )
                  .join('. '),
              emptyMessage: l10n.efficiencyEmpty,
              height: AppProgress.loadChartHeight,
            ),
          CardLink(
            weeks.isEmpty
                ? l10n.efficiencyAddNumbers
                : wide
                ? l10n.efficiencyUses
                : l10n.efficiencyNumbers,
            key: const Key('efficiency-condition'),
            onPressed: () => context.push('/condition'),
          ),
        ],
      ),
    );
  }
}
