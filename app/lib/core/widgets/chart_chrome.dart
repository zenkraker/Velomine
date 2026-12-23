import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart' as fl;
import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../theme.dart';
import 'app_text.dart';

import '../tokens.dart';

/// The tile provider's credit, one look on every map.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    color: VelomineColors.of(context).glass,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    child: AppText(
      text,
      token: TextToken.axis,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

/// A round control that floats over a map, so both maps place the same button.
class MapControl extends StatelessWidget {
  const MapControl({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  /// Filled for a control that closes or expands; plain for one that toggles a layer.
  final bool filled;

  @override
  Widget build(BuildContext context) => filled
      ? IconButton.filledTonal(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
        )
      : IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          style: IconButton.styleFrom(
            backgroundColor: VelomineColors.of(context).glass,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          icon: Icon(icon, size: AppIconSize.compact),
        );
}

/// The title row every chart carries: its colour, its name and the value under the finger.
class ChartHeader extends StatelessWidget {
  const ChartHeader({
    super.key,
    required this.title,
    this.color,
    this.readout,
    this.readoutKey,
  });

  final String title;
  final Color? color;
  final String? readout;
  final Key? readoutKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (color != null) ...[
          Container(
            width: AppSpacing.md,
            height: AppSpacing.md,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        // The title takes what it needs and the readout the rest, flush with the end: a Flexible next to an
        // Expanded would split the row in half and leave the readout floating at its middle.
        AppText(title, token: TextToken.bodyStrong),
        if (readout != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppText(
              readout!,
              key: readoutKey,
              textAlign: TextAlign.end,
              token: TextToken.caption,
            ),
          ),
        ],
      ],
    );
  }
}

/// The style of the numbers written inside a chart's plot area: the axis size in the muted ink.
TextStyle chartLabelStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.labelSmall!.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
}

/// How many bars carry a date under them, so the labels never touch: a fixed step on a wide bar,
/// and a wider one when the bars get narrow.
int barLabelStep({required double slot, required bool compact}) => math.max(
  compact ? AppChart.compactLabelStep : AppChart.mediumLabelStep,
  (AppChart.minLabelWidth / slot).ceil(),
);

/// The faint horizontal lines behind every chart.
fl.FlGridData chartGrid(BuildContext context) {
  final color = Theme.of(context).colorScheme.outlineVariant;
  return fl.FlGridData(
    drawVerticalLine: false,
    getDrawingHorizontalLine: (_) =>
        fl.FlLine(color: color, strokeWidth: AppStroke.hairline),
  );
}

/// The axes every chart has: the values on the left, worded by [format], and one of [labels] under every [step]th
/// point, counted from the last. No [labels] leaves the bottom free for a chart that places its own.
fl.FlTitlesData chartTitles(
  BuildContext context, {
  String Function(double value) format = _tick,
  List<String> labels = const [],
  int step = 1,
}) {
  final color = Theme.of(context).colorScheme.onSurfaceVariant;
  const none = fl.AxisTitles(sideTitles: fl.SideTitles(showTitles: false));
  return fl.FlTitlesData(
    topTitles: none,
    rightTitles: none,
    leftTitles: fl.AxisTitles(
      sideTitles: fl.SideTitles(
        showTitles: true,
        reservedSize: AppChart.gutterLeft,
        minIncluded: false,
        maxIncluded: false,
        getTitlesWidget: (value, _) => AppText(
          format(value),
          token: TextToken.axis,
          color: color,
          textAlign: TextAlign.right,
        ),
      ),
    ),
    bottomTitles: labels.isEmpty
        ? none
        : fl.AxisTitles(
            sideTitles: fl.SideTitles(
              showTitles: true,
              reservedSize: AppChart.dateLabelHeight,
              interval: 1,
              getTitlesWidget: (value, _) {
                final index = value.round();
                if (index < 0 ||
                    index >= labels.length ||
                    (labels.length - 1 - index) % step != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: AppText(
                    labels[index],
                    token: TextToken.axis,
                    color: color,
                  ),
                );
              },
            ),
          ),
  );
}

/// The design's fill under a line: 35 % at the line, gone at the base.
LinearGradient chartFill(Color color) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0)],
);

/// A tick as it reads: whole numbers where it can, so 40 is "40" and not "40.0".
String _tick(double value) =>
    value == value.roundToDouble() ? '${value.round()}' : decimal(value, 1);
