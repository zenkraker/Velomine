import 'package:intl/intl.dart' show NumberFormat;

import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/line_chart.dart';
import '../../core/widgets/range_selector.dart';
import '../../core/widgets/segmented_control.dart';
import '../../core/widgets/source_note.dart';
import '../../l10n/generated/app_localizations.dart';

/// The numbers a rider trains by — FTP, critical power and the VO2max estimate — above the power curve
/// and the best efforts. Under a number that Velomine worked out, a [SourceNote] says where it came from.
class PowerSummary extends StatelessWidget {
  const PowerSummary({
    super.key,
    required this.curve,
    required this.days,
    required this.onDays,
    this.onUseFtp,
    this.ftpNote,
    this.ftpRideId,
    this.onOpenRide,
    this.onAllDurations,
    this.ftpCaption,
    this.readOnly = false,
  });

  final PowerCurveResponse curve;
  final int days;
  final Future<void> Function(int days) onDays;

  /// Null in a coach's read-only view: only the member can change their FTP.
  final Future<void> Function(int watts)? onUseFtp;

  /// Where the current FTP came from; the member's own history says it.
  final String? ftpNote;

  /// The ride the current FTP came from, when it came from one.
  final String? ftpRideId;

  /// Opens a ride by its id, for a note that can be read back.
  final void Function(String rideId)? onOpenRide;

  /// Opens every duration Velomine has bests for: the rider card's own sheet. Null while that card has
  /// not arrived, and the link goes with it.
  final VoidCallback? onAllDurations;

  /// The line at the end of the phone's FTP card title: the sport and the day the number was set.
  final String? ftpCaption;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final estimate = curve.ftp;
    final criticalPower = curve.criticalPower;
    final vo2Max = curve.vo2Max;
    final differs = estimate != null && estimate.watts != curve.currentFtpW;

    // A phone reads one FTP card with the other two numbers inside it, then one Power profile card that
    // switches between the chart and the table; wider windows keep the five cards.
    if (!readOnly &&
        MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          PowerPhoneFtpCard(
            curve: curve,
            caption: ftpCaption,
            ftpNote: ftpNote,
            onOpenRide: switch ((ftpRideId, onOpenRide)) {
              (final id?, final open?) => () => open(id),
              _ => null,
            },
            onUseFtp: onUseFtp,
          ),
          PowerPhoneProfileCard(
            curve: curve,
            days: days,
            onDays: onDays,
            chart: _chart(context, l10n, text),
            onAllDurations: onAllDurations,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        CardGrid(
          columns: 3,
          children: [
            AppCard(
              key: const Key('power-ftp-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  AppText(l10n.ftpCurrent, token: TextToken.cardTitle),
                  _Number(
                    value: curve.currentFtpW?.toString() ?? '–',
                    unit: [
                      if (curve.currentFtpW != null) 'W',
                      if (curve.ftp?.wPerKg case final wPerKg?)
                        '· $wPerKg W/kg',
                    ].join(' '),
                  ),
                  if (ftpNote case final note?)
                    SourceNote(
                      note,
                      onTap: switch ((ftpRideId, onOpenRide)) {
                        (final id?, final open?) => () => open(id),
                        _ => null,
                      },
                    ),
                  // The estimate is a second opinion, so it is offered here and nowhere else: this is
                  // the number the member would change.
                  if (estimate != null) ...[
                    AppText(
                      l10n.ftpEstimateToday(
                        estimate.watts,
                        estimate.method == '8min'
                            ? l10n.ftpMethod8
                            : l10n.ftpMethod20,
                      ),
                      key: const Key('ftp-estimate-today'),
                      token: TextToken.caption,
                    ),
                    SourceNote(
                      estimate.method == '8min'
                          ? l10n.ftpEstimateSource8(dateOnly(estimate.from))
                          : l10n.ftpEstimateSource20(dateOnly(estimate.from)),
                    ),
                    if (!readOnly && differs && onUseFtp != null)
                      FilledButton.tonal(
                        key: const Key('use-ftp'),
                        onPressed: () => onUseFtp!(estimate.watts),
                        child: AppText(l10n.ftpUse(estimate.watts)),
                      ),
                  ],
                ],
              ),
            ),
            AppCard(
              key: const Key('critical-power-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  AppText(l10n.criticalPowerTitle, token: TextToken.cardTitle),
                  if (criticalPower != null) ...[
                    _Number(
                      key: const Key('critical-power-row'),
                      value: '${criticalPower.cpW}',
                      unit:
                          'W · W′ ${_oneDecimal(criticalPower.wPrimeJ / 1000)} kJ',
                    ),
                    AppText(
                      [
                        l10n.criticalPowerExplain,
                        if (criticalPower.peakW case final peak?)
                          l10n.criticalPowerPeak('$peak'),
                      ].join(' '),
                      token: TextToken.caption,
                    ),
                    SourceNote(
                      l10n.criticalPowerSource(
                        _durationList(l10n, criticalPower.durations),
                      ),
                    ),
                  ] else
                    AppText(
                      l10n.criticalPowerUnavailable,
                      key: const Key('critical-power-unavailable'),
                      token: TextToken.caption,
                    ),
                ],
              ),
            ),
            if (!readOnly)
              AppCard(
                key: const Key('vo2max-card'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    AppText(l10n.vo2MaxEstimate, token: TextToken.cardTitle),
                    if (vo2Max != null) ...[
                      _Number(
                        value: decimal(vo2Max.value, 1),
                        unit: 'ml/kg/min',
                      ),
                      SourceNote(l10n.vo2MaxSource(dateOnly(vo2Max.from))),
                    ] else
                      AppText(
                        curve.weightKg == null
                            ? l10n.vo2MaxNeedsWeight
                            : l10n.vo2MaxNeedsEffort,
                        token: TextToken.caption,
                      ),
                  ],
                ),
              ),
          ],
        ),
        CardGrid(
          columns: 3,
          hero: 2,
          children: [
            AppCard(
              key: const Key('power-curve-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  RangeSelector<int>(
                    title: readOnly ? l10n.coachPowerCurve : l10n.powerCurve,
                    segmentKey: const Key('power-range'),
                    segments: [
                      ButtonSegment(
                        value: 30,
                        label: AppText(l10n.range30Days),
                      ),
                      ButtonSegment(
                        value: 90,
                        label: AppText(l10n.range90Days),
                      ),
                      ButtonSegment(
                        value: 365,
                        label: AppText(l10n.rangeOneYear),
                      ),
                    ],
                    selected: days,
                    onChanged: onDays,
                  ),
                  if (!curve.hasPower)
                    AppText(
                      l10n.powerCurveEmpty,
                      key: const Key('power-curve-empty'),
                      token: TextToken.body,
                    )
                  else ...[
                    ..._chartWidgets(l10n, text),
                  ],
                ],
              ),
            ),
            AppCard(
              key: const Key('best-efforts-card'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  AppText(l10n.powerBestEfforts, token: TextToken.cardTitle),
                  if (!curve.hasPower)
                    AppText(l10n.powerCurveEmpty, token: TextToken.caption)
                  else ...[
                    _BestEffortsTable(
                      points: curve.points,
                      weightKg: curve.weightKg,
                    ),
                    // The design's "All durations →" has no key of its own: the whole rider card is
                    // the only place every best duration is listed, so it carries the link.
                    if (onAllDurations case final open?)
                      CardLink(
                        l10n.riderCardWhole,
                        key: const Key('power-all-durations'),
                        onPressed: open,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The sentence under the title and the power curve chart.
  List<Widget> _chartWidgets(AppLocalizations l10n, TextTheme text) => [
    AppText(l10n.powerCurveSentence(days), token: TextToken.caption),
    Semantics(
      container: true,
      label: l10n.powerCurveSummary(
        _wattsNear(5),
        _wattsNear(60),
        _wattsNear(300),
        _wattsNear(1200),
        curve.ftp?.watts.toString() ?? '–',
      ),
      child: ExcludeSemantics(
        child: PowerCurveChart(
          paintKey: const Key('power-curve-chart'),
          seconds: [for (final point in curve.points) point.seconds.toDouble()],
          watts: [for (final point in curve.points) point.watts.toDouble()],
          // The durations the axis names, on the log time axis.
          marks: [
            for (final seconds in const [1, 5, 30, 60, 300, 1200, 3600])
              (seconds: seconds.toDouble(), label: _shortDuration(seconds)),
          ],
          ftp: curve.currentFtpW,
          ftpLabel: curve.currentFtpW == null
              ? null
              : l10n.ftpValue(curve.currentFtpW!),
          emptyMessage: l10n.powerCurveEmpty,
          height: AppChart.height + 60,
        ),
      ),
    ),
  ];

  Widget _chart(BuildContext context, AppLocalizations l10n, TextTheme text) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: _chartWidgets(l10n, text),
      );

  /// The best power at the point closest to [seconds], or a dash before any ride has power; the chart's points
  /// are a fixed set of durations.
  String _wattsNear(int seconds) {
    if (curve.points.isEmpty) return '–';
    var best = curve.points.first;
    for (final point in curve.points) {
      if ((point.seconds - seconds).abs() < (best.seconds - seconds).abs()) {
        best = point;
      }
    }
    return '${best.watts}';
  }

  /// A fraction with one decimal in the app's language: "20.0", "20,0".
  static String _oneDecimal(double value) => NumberFormat('0.0').format(value);

  /// The used window lengths in words, as a list: "2, 5, 10 and 20 minutes".
  static String _durationList(AppLocalizations l10n, List<int> seconds) {
    final names = [for (final s in seconds) _durationName(l10n, s)];
    if (names.length < 2) return names.join();
    return l10n.criticalPowerDurationList(
      names.sublist(0, names.length - 1).join(', '),
      names.last,
    );
  }

  static String _durationName(AppLocalizations l10n, int seconds) =>
      seconds % 60 == 0
      ? l10n.criticalPowerMinutes(seconds ~/ 60)
      : l10n.criticalPowerSeconds(seconds);

  /// A duration as the table and the axis write it: "5s", "1m", "1h".
  static String _shortDuration(int seconds) {
    if (seconds < 60) return '${seconds}s';
    if (seconds < 3600) return '${seconds ~/ 60}m';
    return '${seconds ~/ 3600}h';
  }
}

/// The big number of a power card with its unit beside it, in the stat card's own type.
class _Number extends StatelessWidget {
  const _Number({super.key, required this.value, required this.unit});

  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return AppText.rich(
      TextSpan(
        children: [
          AppSpan(context, text: value, token: TextToken.kpi),
          if (unit.isNotEmpty)
            AppSpan(
              context,
              text: ' $unit',
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
        ],
      ),
    );
  }
}

/// Every duration the server sent, with its watts and its watts per kilogram when the weight is known.
class _BestEffortsTable extends StatelessWidget {
  const _BestEffortsTable({required this.points, this.weightKg});

  final List<PowerCurvePoint> points;
  final double? weightKg;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(),
        1: IntrinsicColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      children: [
        TableRow(
          children: [
            AppText(
              l10n.bestEffortsDuration,
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            AppText(
              l10n.bestEffortsPower,
              token: TextToken.caption,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              textAlign: TextAlign.end,
            ),
            if (weightKg != null)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.lg),
                child: AppText(
                  l10n.bestEffortsWPerKg,
                  token: TextToken.caption,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  textAlign: TextAlign.end,
                ),
              ),
          ],
        ),
        for (final point in points)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: AppText(
                  PowerSummary._shortDuration(point.seconds),
                  token: TextToken.caption,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: AppText(
                  '${point.watts} W',
                  token: TextToken.caption,
                  textAlign: TextAlign.end,
                ),
              ),
              if (weightKg case final weight?)
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.lg,
                    top: AppSpacing.xs,
                  ),
                  child: AppText(
                    decimal((point.watts / weight), 1),
                    token: TextToken.caption,
                    textAlign: TextAlign.end,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// The phone's one FTP card: the number with its unit and the sport and day it was set, the estimate in a
/// raised line, and the other three numbers (critical power, VO2max, the 5 s peak) in a row under a hairline.
class PowerPhoneFtpCard extends StatelessWidget {
  const PowerPhoneFtpCard({
    super.key,
    required this.curve,
    required this.caption,
    required this.ftpNote,
    required this.onOpenRide,
    required this.onUseFtp,
  });

  final PowerCurveResponse curve;
  final String? caption;
  final String? ftpNote;
  final VoidCallback? onOpenRide;
  final Future<void> Function(int watts)? onUseFtp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final estimate = curve.ftp;
    final peak = curve.points.where((p) => p.seconds == 5).firstOrNull;
    final criticalPower = curve.criticalPower;
    final vo2Max = curve.vo2Max;
    Widget figure(String label, String value, {Key? key}) => Expanded(
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          AppText(
            label,
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          AppText(value, token: TextToken.stat),
        ],
      ),
    );
    return AppCard(
      key: const Key('power-ftp-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText(l10n.ftpCurrent, token: TextToken.cardTitle),
              if (caption case final caption?)
                AppText(
                  caption,
                  token: TextToken.caption,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            ],
          ),
          _Number(
            value: curve.currentFtpW?.toString() ?? '–',
            unit: [
              if (curve.currentFtpW != null) 'W',
              if (estimate?.wPerKg case final wPerKg?) '· $wPerKg W/kg',
            ].join(' '),
          ),
          if (ftpNote case final note?) SourceNote(note, onTap: onOpenRide),
          if (estimate != null) ...[
            Container(
              key: const Key('ftp-estimate-today'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: VelomineColors.of(context).cardRaised,
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
              child: AppText(
                l10n.ftpEstimateToday(
                  estimate.watts,
                  estimate.method == '8min'
                      ? l10n.ftpMethod8
                      : l10n.ftpMethod20,
                ),
                token: TextToken.caption,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (estimate.watts != curve.currentFtpW && onUseFtp != null)
              FilledButton.tonal(
                key: const Key('use-ftp'),
                onPressed: () => onUseFtp!(estimate.watts),
                child: AppText(l10n.ftpUse(estimate.watts)),
              ),
          ],
          const Divider(height: AppSpacing.xs),
          Row(
            spacing: AppSpacing.md,
            children: [
              figure(
                l10n.powerFigureCp,
                criticalPower == null ? '–' : '${criticalPower.cpW} W',
                key: const Key('critical-power-row'),
              ),
              figure(
                l10n.powerFigureVo2Max,
                vo2Max == null ? '–' : decimal(vo2Max.value, 1),
                key: const Key('vo2max-card'),
              ),
              figure(
                l10n.powerFigurePeak5,
                peak == null ? '–' : '${peak.watts} W',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The phone's Power profile card: the power curve and the best efforts as one card with a Chart | Table switch,
/// and the range under it.
class PowerPhoneProfileCard extends StatefulWidget {
  const PowerPhoneProfileCard({
    super.key,
    required this.curve,
    required this.days,
    required this.onDays,
    required this.chart,
    required this.onAllDurations,
  });

  final PowerCurveResponse curve;
  final int days;
  final Future<void> Function(int days) onDays;
  final Widget chart;
  final VoidCallback? onAllDurations;

  @override
  State<PowerPhoneProfileCard> createState() => _PowerPhoneProfileCardState();
}

class _PowerPhoneProfileCardState extends State<PowerPhoneProfileCard> {
  /// `chart` or `table`: what the card shows, for as long as the page is open.
  String _view = 'chart';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final curve = widget.curve;
    return AppCard(
      key: const Key('power-curve-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              AppText(l10n.powerProfile, token: TextToken.cardTitle),
              SegmentedControl<String>(
                buttonKey: const Key('power-view'),
                segments: [
                  ButtonSegment(
                    value: 'chart',
                    label: AppText(l10n.powerViewChart),
                  ),
                  ButtonSegment(
                    value: 'table',
                    label: AppText(l10n.powerViewTable),
                  ),
                ],
                selected: _view,
                onChanged: (view) => setState(() => _view = view),
              ),
            ],
          ),
          SegmentedControl<int>(
            buttonKey: const Key('power-range'),
            scrollable: true,
            segments: [
              ButtonSegment(value: 30, label: AppText(l10n.range30Days)),
              ButtonSegment(value: 90, label: AppText(l10n.range90Days)),
              ButtonSegment(value: 365, label: AppText(l10n.rangeOneYear)),
            ],
            selected: widget.days,
            onChanged: widget.onDays,
          ),
          if (!curve.hasPower)
            AppText(
              l10n.powerCurveEmpty,
              key: const Key('power-curve-empty'),
              token: TextToken.body,
            )
          else if (_view == 'chart')
            widget.chart
          else ...[
            KeyedSubtree(
              key: const Key('best-efforts-card'),
              child: _BestEffortsTable(
                points: curve.points,
                weightKg: curve.weightKg,
              ),
            ),
            if (widget.onAllDurations case final open?)
              CardLink(
                l10n.riderCardWhole,
                key: const Key('power-all-durations'),
                onPressed: open,
              ),
          ],
        ],
      ),
    );
  }
}
