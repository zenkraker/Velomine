import 'package:intl/intl.dart' show NumberFormat;

import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/units.dart';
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
    this.onChange,
    this.onChangeCriticalPower,
    this.ftpCaption,
    this.readOnly = false,
    this.units = Units.metric,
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

  /// Opens My Condition, where the numbers are changed. Null in a coach's read-only view: only the member changes them.
  final VoidCallback? onChange;

  /// Where the critical power card's Change goes: My Condition, at its critical power and W′ fields.
  final VoidCallback? onChangeCriticalPower;

  /// The line at the end of the phone's FTP card title: the sport and the day the number was set.
  final String? ftpCaption;
  final bool readOnly;

  /// The member's units, for the weight a sentence names.
  final Units units;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final vo2Max = curve.vo2Max;
    final best5 = curve.points.where((p) => p.seconds == 300).firstOrNull;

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
            onChange: onChange,
            onChangeCriticalPower: onChangeCriticalPower ?? onChange,
          ),
          PowerPhoneProfileCard(
            curve: curve,
            days: days,
            onDays: onDays,
            chart: _chart(context, l10n, text),
            onOpenRide: onOpenRide,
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
            PowerFtpCard(
              curve: curve,
              ftpNote: ftpNote,
              onOpenRide: switch ((ftpRideId, onOpenRide)) {
                (final id?, final open?) => () => open(id),
                _ => null,
              },
              onUseFtp: readOnly ? null : onUseFtp,
              onChange: onChange,
            ),
            CriticalPowerCard(
              curve: curve,
              onChange: onChangeCriticalPower ?? onChange,
              byRider: readOnly,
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
                      SourceNote(
                        best5 != null && curve.weightKg != null
                            ? l10n.vo2MaxFrom(
                                best5.watts,
                                weight(units, curve.weightKg),
                              )
                            : l10n.vo2MaxSource(dateOnly(vo2Max.from)),
                      ),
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
                      onOpenRide: onOpenRide,
                    ),
                    AppText(
                      curve.weightKg == null
                          ? l10n.bestEffortsFooter(days)
                          : l10n.bestEffortsFooterAtWeight(
                              days,
                              weight(units, curve.weightKg),
                            ),
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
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

/// A card's title with, where the numbers may be changed, the way to My Condition at its far end.
class _CardTitle extends StatelessWidget {
  const _CardTitle(this.title, {this.onChange, this.caption});

  final String title;
  final VoidCallback? onChange;

  /// A muted line beside the link, such as the sport and the day a number was set.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: AppText(title, token: TextToken.cardTitle)),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            if (caption case final caption?)
              AppText(
                caption,
                token: TextToken.caption,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            if (onChange != null)
              CardLink(
                l10n.powerChange,
                key: Key('power-change-$title'),
                onPressed: onChange,
              ),
          ],
        ),
      ],
    );
  }
}

/// The estimate a best effort suggests, in a raised line, with the button that adopts it when it differs from the
/// FTP the rider has.
class _FtpEstimate extends StatelessWidget {
  const _FtpEstimate({required this.curve, required this.onUseFtp});

  final PowerCurveResponse curve;
  final Future<void> Function(int watts)? onUseFtp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final estimate = curve.ftp!;
    return Container(
      key: const Key('ftp-estimate-today'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: VelomineColors.of(context).cardRaised,
        borderRadius: BorderRadius.circular(AppRadius.small),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          AppText(
            l10n.ftpEstimateFrom(
              estimate.method == '8min' ? 8 : 20,
              estimate.watts,
            ),
            token: TextToken.caption,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          if (estimate.watts != curve.currentFtpW && onUseFtp != null)
            FilledButton.tonal(
              key: const Key('use-ftp'),
              onPressed: () => onUseFtp!(estimate.watts),
              child: AppText(l10n.ftpUse(estimate.watts)),
            ),
        ],
      ),
    );
  }
}

/// The FTP the rider has, read-only: its number, where it came from and, when a best effort suggests another, the
/// one-tap way to adopt it. Changing it is done in My Condition. [onUseFtp] and [onChange] are null where the viewer
/// cannot change it.
class PowerFtpCard extends StatelessWidget {
  const PowerFtpCard({
    super.key,
    required this.curve,
    this.ftpNote,
    this.onOpenRide,
    this.onUseFtp,
    this.onChange,
  });

  final PowerCurveResponse curve;
  final String? ftpNote;
  final VoidCallback? onOpenRide;
  final Future<void> Function(int watts)? onUseFtp;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final estimate = curve.ftp;
    return AppCard(
      key: const Key('power-ftp-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          _CardTitle(l10n.ftpCurrent, onChange: onChange),
          _Number(
            value: curve.currentFtpW?.toString() ?? '–',
            unit: [
              if (curve.currentFtpW != null) 'W',
              if (curve.ftp?.wPerKg case final wPerKg?) '· $wPerKg W/kg',
            ].join(' '),
          ),
          if (ftpNote case final note?) SourceNote(note, onTap: onOpenRide),
          // The estimate is a second opinion, so it is offered here and nowhere else: this is the number the
          // member would change.
          if (estimate != null) ...[
            _FtpEstimate(curve: curve, onUseFtp: onUseFtp),
            SourceNote(
              estimate.method == '8min'
                  ? l10n.ftpEstimateSource8(dateOnly(estimate.from))
                  : l10n.ftpEstimateSource20(dateOnly(estimate.from)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The durations the table lists, as the design draws them.
const _bestEffortSeconds = [5, 60, 300, 1200, 3600];

/// The bests at the listed durations with their watts and, when the weight is known, watts per kilogram. A best
/// that names its ride opens it.
class _BestEffortsTable extends StatelessWidget {
  const _BestEffortsTable({
    required this.points,
    this.weightKg,
    this.onOpenRide,
  });

  final List<PowerCurvePoint> points;
  final double? weightKg;
  final void Function(String rideId)? onOpenRide;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    Widget cell(Widget child, {double width = AppTable.countWidth}) => SizedBox(
      width: width,
      child: Align(alignment: Alignment.centerRight, child: child),
    );
    // One best effort: a row that opens its ride when it has one.
    Widget row(Key key, VoidCallback? onTap, Widget child) => InkWell(
      key: key,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: onTap == null ? 0 : AppControl.tapTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppText(
                l10n.bestEffortsDuration,
                token: TextToken.caption,
                color: muted,
              ),
            ),
            cell(
              AppText(
                l10n.bestEffortsPower,
                token: TextToken.caption,
                color: muted,
              ),
            ),
            if (weightKg != null)
              cell(
                AppText(
                  l10n.bestEffortsWPerKg,
                  token: TextToken.caption,
                  color: muted,
                ),
              ),
          ],
        ),
        for (final point in points.where(
          (p) => _bestEffortSeconds.contains(p.seconds),
        ))
          row(
            Key('best-effort-${point.seconds}'),
            switch ((point.rideId.orElse(null), onOpenRide)) {
              (final id?, final open?) => () => open(id),
              _ => null,
            },
            Row(
              children: [
                Expanded(
                  child: AppText(
                    PowerSummary._shortDuration(point.seconds),
                    token: TextToken.caption,
                  ),
                ),
                cell(AppText('${point.watts} W', token: TextToken.caption)),
                if (weightKg case final weight?)
                  cell(
                    AppText(
                      decimal(point.watts / weight, 1),
                      token: TextToken.caption,
                      color: muted,
                    ),
                  ),
              ],
            ),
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
    this.onChange,
    this.onChangeCriticalPower,
  });

  final PowerCurveResponse curve;
  final String? caption;
  final String? ftpNote;
  final VoidCallback? onOpenRide;
  final Future<void> Function(int watts)? onUseFtp;
  final VoidCallback? onChange;
  final VoidCallback? onChangeCriticalPower;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final estimate = curve.ftp;
    final peak = curve.points.where((p) => p.seconds == 5).firstOrNull;
    final criticalPower = criticalPowerInUse(curve);
    final vo2Max = curve.vo2Max;
    Widget figure(
      String label,
      String value, {
      Key? key,
      List<Widget> notes = const [],
    }) => Expanded(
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
          ...notes,
        ],
      ),
    );
    return AppCard(
      key: const Key('power-ftp-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          _CardTitle(l10n.ftpCurrent, caption: caption, onChange: onChange),
          _Number(
            value: curve.currentFtpW?.toString() ?? '–',
            unit: [
              if (curve.currentFtpW != null) 'W',
              if (estimate?.wPerKg case final wPerKg?) '· $wPerKg W/kg',
            ].join(' '),
          ),
          if (ftpNote case final note?) SourceNote(note, onTap: onOpenRide),
          if (estimate != null) _FtpEstimate(curve: curve, onUseFtp: onUseFtp),
          const Divider(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.md,
            children: [
              figure(
                l10n.powerFigureCp,
                criticalPower == null ? '–' : '${criticalPower.cpW} W',
                key: const Key('critical-power-row'),
                notes: [
                  if (criticalPower != null)
                    AppText(
                      l10n.criticalPowerWPrime(
                        PowerSummary._oneDecimal(criticalPower.wPrimeJ / 1000),
                      ),
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  if (criticalPower != null && criticalPower.own)
                    AppText(
                      l10n.criticalPowerSetByYou(
                        dateOnly(criticalPower.setAt?.toLocal()),
                      ),
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  if (onChangeCriticalPower != null)
                    CardLink(
                      l10n.powerChange,
                      key: const Key('power-change-critical-power'),
                      onPressed: onChangeCriticalPower,
                    ),
                ],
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
    required this.onOpenRide,
  });

  final PowerCurveResponse curve;
  final int days;
  final Future<void> Function(int days) onDays;
  final Widget chart;
  final void Function(String rideId)? onOpenRide;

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
          else
            KeyedSubtree(
              key: const Key('best-efforts-card'),
              child: _BestEffortsTable(
                points: curve.points,
                weightKg: curve.weightKg,
                onOpenRide: widget.onOpenRide,
              ),
            ),
        ],
      ),
    );
  }
}

/// The critical power and W′ in use: the rider's own pair with the day they set it, else the fit from their best
/// efforts. Null when there is neither.
({int cpW, int wPrimeJ, bool own, DateTime? setAt})? criticalPowerInUse(
  PowerCurveResponse curve,
) {
  final cpW = curve.riderCriticalPowerW.orElse(null);
  final wPrimeJ = curve.riderWPrimeJ.orElse(null);
  if (cpW != null && wPrimeJ != null) {
    return (
      cpW: cpW,
      wPrimeJ: wPrimeJ,
      own: true,
      setAt: curve.riderCriticalPowerSetAt.orElse(null),
    );
  }
  final fit = curve.criticalPower;
  return fit == null
      ? null
      : (cpW: fit.cpW, wPrimeJ: fit.wPrimeJ, own: false, setAt: null);
}

/// The critical power in use, read-only, with where it came from: "Set by you on {date}" for the rider's own numbers
/// ("Set by the rider" to a coach, [byRider]), else the efforts the fit came from. Changing it is done in My
/// Condition; [onChange] is null where the viewer cannot.
class CriticalPowerCard extends StatelessWidget {
  const CriticalPowerCard({
    super.key,
    required this.curve,
    this.onChange,
    this.byRider = false,
  });

  final PowerCurveResponse curve;
  final VoidCallback? onChange;
  final bool byRider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inUse = criticalPowerInUse(curve);
    final fit = curve.criticalPower;
    return AppCard(
      key: const Key('critical-power-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          _CardTitle(l10n.criticalPowerTitle, onChange: onChange),
          if (inUse != null) ...[
            _Number(
              key: const Key('critical-power-row'),
              value: '${inUse.cpW}',
              unit:
                  'W · W′ ${PowerSummary._oneDecimal(inUse.wPrimeJ / 1000)} kJ',
            ),
            AppText(
              [
                l10n.criticalPowerExplain,
                if (!inUse.own && fit?.peakW != null)
                  l10n.criticalPowerPeak('${fit!.peakW}'),
              ].join(' '),
              token: TextToken.caption,
            ),
            SourceNote(
              inUse.own
                  ? (byRider
                        ? l10n.criticalPowerSetByRider(
                            dateOnly(inUse.setAt?.toLocal()),
                          )
                        : l10n.criticalPowerSetByYou(
                            dateOnly(inUse.setAt?.toLocal()),
                          ))
                  : l10n.criticalPowerSource(
                      PowerSummary._durationList(l10n, fit!.durations),
                    ),
              key: const Key('critical-power-source'),
            ),
          ] else
            AppText(
              l10n.criticalPowerUnavailable,
              key: const Key('critical-power-unavailable'),
              token: TextToken.caption,
            ),
        ],
      ),
    );
  }
}
