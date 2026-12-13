import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/units.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/card_grid.dart';
import '../../core/widgets/card_link.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/field_row.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../../core/widgets/source_note.dart';
import '../../l10n/generated/app_localizations.dart';
import '../accounts/ftp_source_text.dart';
import '../accounts/heart_rate_source_text.dart';
import '../progress/ftp_history_sheet.dart';
import '../progress/power_summary.dart' show criticalPowerInUse;
import 'my_condition_state.dart';
import 'my_condition_view_model.dart';
import 'plan_pages.dart';
import 'zones_card.dart';

/// Plan › My Condition: every number Velomine calculates with, each with where it came from and saved on its own
/// when the rider leaves it, then the zones those numbers give.
class MyConditionScreen extends ConsumerStatefulWidget {
  const MyConditionScreen({super.key, this.atCriticalPower = false});

  /// Scroll to the critical power fields once the page has what it shows: Progress › Power sends the rider here.
  final bool atCriticalPower;

  @override
  ConsumerState<MyConditionScreen> createState() => _MyConditionScreenState();
}

class _MyConditionScreenState extends ConsumerState<MyConditionScreen> {
  final _ftp = TextEditingController();
  final _criticalPower = TextEditingController();
  final _wPrime = TextEditingController();
  final _weight = TextEditingController();
  final _birthYear = TextEditingController();
  final _maxHr = TextEditingController();
  final _thresholdHr = TextEditingController();
  final _focus = {
    for (final field in ConditionField.values) field: FocusNode(),
  };

  /// Whether a field is saving itself. The screen keeps the text the rider is typing while it is true.
  bool _saving = false;

  final _criticalPowerKey = GlobalKey();
  bool _scrolledToCriticalPower = false;

  /// Field saves run one after another, so a field left during another's save is sent after it, not dropped.
  Future<void> _fieldSaves = Future.value();

  /// The text of each field save not yet done, so the same text is never queued twice, and how many are not yet done.
  final _queuedText = <TextEditingController, String>{};
  int _pendingSaves = 0;

  /// Read through this, not `ref`, because a queued save can run after the State is disposed.
  late final ProviderContainer _container;
  late final ProviderSubscription<ProfileResponse?> _profileSub;
  late final ProviderSubscription<PowerCurveResponse?> _curveSub;

  Map<ConditionField, TextEditingController> get _controllers => {
    ConditionField.ftp: _ftp,
    ConditionField.criticalPower: _criticalPower,
    ConditionField.wPrime: _wPrime,
    ConditionField.weight: _weight,
    ConditionField.birthYear: _birthYear,
    ConditionField.maxHeartRate: _maxHr,
    ConditionField.thresholdHeartRate: _thresholdHr,
  };

  MyConditionViewModel get _model =>
      _container.read(myConditionViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    for (final (field, node) in _focus.entries.map((e) => (e.key, e.value))) {
      node.addListener(() {
        if (!node.hasFocus && mounted) _commit(field);
      });
    }
    // A field saving itself must not rewrite the fields the rider is still typing in.
    _profileSub = ref.listenManual(
      myConditionViewModelProvider.select((s) => s.profile),
      (_, profile) {
        if (profile != null && !_saving) _fill(profile);
      },
      fireImmediately: true,
    );
    _curveSub = ref.listenManual(
      myConditionViewModelProvider.select((s) => s.curve),
      (_, curve) {
        if (!_saving) _fillCriticalPower(curve);
      },
      fireImmediately: true,
    );
    // The page shows what it held, then what the server holds now: a ride may have measured a number meanwhile.
    Future.microtask(() => _model.load());
  }

  Units get _units => _container.read(unitsChoiceViewModelProvider);

  String _weightText(double? kg) => kg == null
      ? ''
      : _units == Units.imperial
      ? (kg * poundsPerKg).toStringAsFixed(1)
      : kg.toString();

  void _fill(ProfileResponse p) {
    if (!mounted) return;
    _ftp.text = p.ftpW?.toString() ?? '';
    _weight.text = _weightText(p.weightKg);
    _birthYear.text = p.birthYear?.toString() ?? '';
    // Only a number the rider or a ride set is written in the field; an estimate is its hint text, so leaving the
    // field alone saves nothing.
    _maxHr.text = heartRateIsSet(p.maxHeartRateSource.orElse(null))
        ? p.maxHeartRate?.toString() ?? ''
        : '';
    _thresholdHr.text = heartRateIsSet(p.thresholdHeartRateSource.orElse(null))
        ? p.thresholdHeartRate.orElse(null)?.toString() ?? ''
        : '';
  }

  /// The rider's own critical power and W′ in their fields, or empty fields when the numbers come from the fit.
  void _fillCriticalPower(PowerCurveResponse? curve) {
    if (!mounted) return;
    final own = curve == null ? null : criticalPowerInUse(curve);
    final set = own != null && own.own;
    _criticalPower.text = set ? '${own.cpW}' : '';
    _wPrime.text = set ? (own.wPrimeJ / 1000).toStringAsFixed(1) : '';
  }

  @override
  void dispose() {
    // Only the field still being typed in can hold a value nobody has saved: the others were saved when they were
    // left. Its save takes the text now, so it still sends once the State is gone.
    for (final (field, node) in _focus.entries.map((e) => (e.key, e.value))) {
      if (node.hasFocus) _commit(field);
    }
    _profileSub.close();
    _curveSub.close();
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  /// Saves one field when the rider leaves it or presses done.
  void _commit(ConditionField field) {
    // The two critical power fields are sent together, so both texts are taken now, before the save waits its turn.
    final cp = _criticalPower.text;
    final wPrime = _wPrime.text;
    _queueSave(
      _controllers[field]!,
      (text) => switch (field) {
        ConditionField.criticalPower ||
        ConditionField.wPrime => _model.saveCriticalPower(cp, wPrime),
        ConditionField.maxHeartRate || ConditionField.thresholdHeartRate =>
          _model.commitHeartRate(field, text),
        _ => _model.saveField(field, text, units: _units),
      },
    );
  }

  /// Queues one field's save with the text the field holds now. The text is taken here, not when the save runs, so
  /// a save that runs after the screen is gone still sends what was typed. The same text is never queued twice.
  void _queueSave(
    TextEditingController controller,
    Future<bool> Function(String text) save,
  ) {
    final text = controller.text;
    if (_queuedText[controller] == text) return;
    _queuedText[controller] = text;
    Future<void> run() async {
      if (mounted) setState(() => _saving = true);
      try {
        await save(text);
      } finally {
        _pendingSaves--;
        if (_queuedText[controller] == text) _queuedText.remove(controller);
        if (mounted) setState(() => _saving = false);
      }
    }

    // Idle, the save starts now, so the request is out before the screen is gone; busy, it waits its turn.
    _pendingSaves++;
    _fieldSaves = _pendingSaves == 1 ? run() : _fieldSaves.then((_) => run());
  }

  /// Back to the standard zones, after the rider says so. All three sets go, so a limit saved for the model the
  /// rider is not on cannot come back when their model changes.
  Future<void> _resetZones() async {
    final l10n = context.l10n;
    final sure = await confirmDestructive(
      context,
      title: l10n.zonesResetTitle,
      body: l10n.zonesResetBody,
      action: l10n.zonesResetAction,
      key: const Key('confirm-zones-reset'),
    );
    if (!sure || !mounted) return;
    final notifier = ref.read(myConditionViewModelProvider.notifier);
    for (final set in const [
      powerSet,
      heartRateMaxSet,
      heartRateThresholdSet,
    ]) {
      if (await notifier.resetZones(set) != null) return;
    }
  }

  /// A number field and, under it, the lines that say where the number came from and what a ride suggests.
  Widget _cell(Widget field, [List<Widget> notes = const []]) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [field, ...notes],
  );

  Widget _number(
    String key,
    TextEditingController controller,
    ConditionField field,
    String label,
    String suffix, {
    String? hint,
    bool decimals = false,
    String? errorText,
  }) => AppTextField(
    fieldKey: Key(key),
    controller: controller,
    focusNode: _focus[field],
    hint: hint,
    keyboardType: TextInputType.numberWithOptions(decimal: decimals),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        RegExp(decimals ? r'[0-9.,]' : r'[0-9]'),
      ),
    ],
    label: label,
    suffix: suffix,
    onDone: (_) => _commit(field),
    errorText: errorText,
  );

  /// The estimate a field shows as its hint, and nothing for a number the rider has.
  static String? _estimate(int? bpm, String? source) =>
      heartRateIsSet(source) ? null : bpm?.toString();

  /// Opens the ride a measured number came from; nothing to open when it was typed or the ride is gone.
  VoidCallback? _rideLink(String? source, String? rideId) =>
      source == 'measured' && rideId != null
      ? () => context.push('/rides/$rideId')
      : null;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(myConditionViewModelProvider);
    final model = ref.read(myConditionViewModelProvider.notifier);
    final units = ref.watch(unitsChoiceViewModelProvider);
    // The weight is shown in the unit the account holds, so a change of units rewrites it.
    ref.listen(unitsChoiceViewModelProvider, (_, _) {
      final profile = ref.read(myConditionViewModelProvider).profile;
      if (profile != null && !_saving) _fill(profile);
    });
    final l10n = context.l10n;
    listenUserMessages(
      ref,
      context,
      myConditionViewModelProvider.select((s) => s.messages),
      model.messageShown,
    );
    final profile = s.profile;
    String? problemOf(ConditionField field) => s.problem != field
        ? null
        : switch (field) {
            ConditionField.ftp => l10n.errorFtp,
            ConditionField.criticalPower => l10n.errorCriticalPower,
            ConditionField.wPrime => l10n.errorWPrime,
            ConditionField.weight => l10n.errorWeight,
            ConditionField.birthYear => l10n.errorBirthYear,
            _ => l10n.errorHeartRate,
          };
    // Once the page has read what it shows, so what is above the fields has settled.
    if (widget.atCriticalPower &&
        !_scrolledToCriticalPower &&
        profile != null &&
        !s.load.idle &&
        !s.load.running) {
      _scrolledToCriticalPower = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_criticalPowerKey.currentContext case final target? when mounted) {
          Scrollable.ensureVisible(target, alignment: 0.1);
        }
      });
    }
    final failure = s.load.failure;
    return PageScaffold(
      title: l10n.navCondition,
      parent: l10n.navPlan,
      subtitle: l10n.conditionSubtitle,
      switcher: planSwitcher(context, ref, '/condition'),
      // The mock-up draws it as a narrow page: one column of cards.
      maxWidth: AppLayout.contentNarrow,
      children: [
        if (s.load.running && profile == null)
          const LoadingState()
        else if (failure != null && profile == null)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('condition-error'),
            onRetry: s.load.running ? null : model.load,
          ),
        if (profile != null)
          CardGrid(
            columns: 1,
            tabletColumns: 1,
            children: [
              _powerCard(context, l10n, s, profile, units, problemOf),
              SectionCard(
                title: l10n.conditionHeartTitle,
                children: [
                  FieldRow([
                    _maxHeartCell(l10n, s, profile, problemOf),
                    _thresholdHeartCell(l10n, s, profile, problemOf),
                  ]),
                  // A maximum lowered below a set threshold afterwards is allowed, so the page says which number
                  // zones use.
                  if (profile.maxHeartRate case final max?)
                    if (profile.thresholdHeartRate.orElse(null)
                        case final threshold? when threshold > max)
                      SourceNote(
                        l10n.thresholdAboveMax(max),
                        key: const Key('condition-threshold-hr-above-max'),
                      ),
                ],
              ),
              SectionCard(
                title: l10n.conditionBodyTitle,
                children: [
                  FieldRow([
                    _cell(
                      _number(
                        'condition-weight',
                        _weight,
                        ConditionField.weight,
                        l10n.weight,
                        units == Units.imperial ? 'lb' : 'kg',
                        decimals: true,
                        errorText: problemOf(ConditionField.weight),
                      ),
                      [
                        // Without a weight, a ride with no power meter has nothing to estimate watts from.
                        if (profile.weightKg != null)
                          SourceNote(l10n.conditionSetByYou)
                        else if (profile.hasRidesWithoutPower.orElse(false) ??
                            false)
                          SourceNote(l10n.profileWeightEstimateHint),
                      ],
                    ),
                    _cell(
                      _number(
                        'condition-birth-year',
                        _birthYear,
                        ConditionField.birthYear,
                        l10n.birthYear,
                        '',
                        errorText: problemOf(ConditionField.birthYear),
                      ),
                      [SourceNote(l10n.birthYearHelper)],
                    ),
                  ]),
                ],
              ),
              // The zones in use, from the numbers above: a list, with their limits editable and back to automatic.
              if (s.zones case final zones?)
                if (zonesInUse(zones).isNotEmpty)
                  ZonesCard(zones: zones, onReset: _resetZones),
            ],
          ),
      ],
    );
  }

  Widget _powerCard(
    BuildContext context,
    AppLocalizations l10n,
    MyConditionState s,
    ProfileResponse profile,
    Units units,
    String? Function(ConditionField) problemOf,
  ) {
    final model = ref.read(myConditionViewModelProvider.notifier);
    final ftp = profile.ftpW;
    final kilos = profile.weightKg;
    final source = profileFtpSourceText(
      l10n,
      profile,
      testRideStart: s.rides.ftpStart,
    );
    // "3.6 W/kg at 71.0 kg · Set by you": the number per kilo only when both numbers are there.
    final note = [
      if (ftp != null && kilos != null)
        l10n.conditionFtpPerKilo(decimal(ftp / kilos, 1), weight(units, kilos)),
      ?source,
    ].join(' · ');
    final suggestion = s.ftpSuggestion;
    return SectionCard(
      title: l10n.metricPower,
      action: CardLink(
        l10n.conditionHistory,
        onPressed: () =>
            showFtpHistorySheet(context, model.ftpHistory, model.ftpRideDates),
      ),
      children: [
        _cell(
          _number(
            'condition-ftp',
            _ftp,
            ConditionField.ftp,
            'FTP',
            'W',
            errorText: problemOf(ConditionField.ftp),
          ),
          [
            if (ftp == null && !s.hasPowerRides)
              SourceNote(
                l10n.conditionNoPowerRides,
                key: const Key('condition-ftp-source'),
              )
            else if (note.isNotEmpty)
              SourceNote(note, key: const Key('condition-ftp-source')),
            if (suggestion != null)
              _Suggestion(
                keyPrefix: 'condition-ftp',
                text: l10n.conditionSuggests(
                  '${suggestion.watts} W',
                  monthDay(s.rides.suggestions[suggestion.rideId]),
                ),
                use: l10n.ftpSuggestionUse('${suggestion.watts}'),
                busy: s.answer.running,
                onUse: () => model.useFtpSuggestion(suggestion.id),
                onDismiss: () => model.dismissFtpSuggestion(suggestion.id),
              ),
          ],
        ),
        _criticalPowerCell(l10n, s, problemOf),
      ],
    );
  }

  /// The rider's own critical power and W′, side by side, and under them where the numbers in use come from.
  Widget _criticalPowerCell(
    AppLocalizations l10n,
    MyConditionState s,
    String? Function(ConditionField) problemOf,
  ) {
    final curve = s.curve;
    final inUse = curve == null ? null : criticalPowerInUse(curve);
    final fit = curve?.criticalPower;
    final fitHint = fit == null
        ? l10n.criticalPowerNoFit
        : l10n.criticalPowerFitHint(
            '${fit.cpW}',
            decimal(fit.wPrimeJ / 1000, 1),
          );
    final note = curve == null
        ? null
        : inUse != null && inUse.own
        ? [
            l10n.criticalPowerSetByYou(dateOnly(inUse.setAt?.toLocal())),
            if (fit != null) fitHint,
          ].join(' · ')
        : fitHint;
    return KeyedSubtree(
      key: _criticalPowerKey,
      child: _cell(
        FieldRow([
          _number(
            'condition-critical-power',
            _criticalPower,
            ConditionField.criticalPower,
            l10n.criticalPowerTitle,
            'W',
            errorText: problemOf(ConditionField.criticalPower),
          ),
          _number(
            'condition-w-prime',
            _wPrime,
            ConditionField.wPrime,
            'W′',
            'kJ',
            decimals: true,
            errorText: problemOf(ConditionField.wPrime),
          ),
        ]),
        [
          if (note != null)
            SourceNote(note, key: const Key('condition-critical-power-source')),
        ],
      ),
    );
  }

  /// What a ride suggests for one heart-rate number, under that number's field.
  Widget? _heartRateSuggestion(
    AppLocalizations l10n,
    MyConditionState s,
    String kind,
  ) {
    final suggestion = s.heartRateSuggestions
        .where((h) => h.kind == kind)
        .firstOrNull;
    if (suggestion == null) return null;
    final model = ref.read(myConditionViewModelProvider.notifier);
    return _Suggestion(
      keyPrefix: 'condition-$kind-hr',
      text: l10n.conditionSuggests(
        '${suggestion.bpm} bpm',
        monthDay(s.rides.suggestions[suggestion.rideId]),
      ),
      use: l10n.heartRateSuggestionUse(suggestion.bpm),
      busy: s.answer.running,
      onUse: () => model.useHeartRateSuggestion(suggestion.id),
      onDismiss: () => model.dismissHeartRateSuggestion(suggestion.id),
    );
  }

  Widget _maxHeartCell(
    AppLocalizations l10n,
    MyConditionState s,
    ProfileResponse profile,
    String? Function(ConditionField) problemOf,
  ) {
    final source = profile.maxHeartRateSource.orElse(null);
    final rideId = profile.maxHeartRateRideId.orElse(null);
    // Without a year of birth or a strap there is no number at all, and the field says it is optional.
    final note = profile.maxHeartRate == null
        ? l10n.conditionOptional
        : source == 'estimate'
        ? l10n.conditionMaxHeartEstimate(profile.maxHeartRate!)
        : heartRateSourceText(
            l10n,
            source,
            profile.maxHeartRateSetAt.orElse(null),
            rideId: rideId,
            rideDate: s.rides.maxHeartRate,
          );
    return _cell(
      _number(
        'condition-max-hr',
        _maxHr,
        ConditionField.maxHeartRate,
        l10n.maxHeartRateField,
        'bpm',
        hint: _estimate(profile.maxHeartRate, source),
        errorText: problemOf(ConditionField.maxHeartRate),
      ),
      [
        if (note != null)
          SourceNote(
            note,
            key: const Key('condition-max-hr-source'),
            onTap: _rideLink(source, rideId),
          ),
        ?_heartRateSuggestion(l10n, s, 'max'),
      ],
    );
  }

  Widget _thresholdHeartCell(
    AppLocalizations l10n,
    MyConditionState s,
    ProfileResponse profile,
    String? Function(ConditionField) problemOf,
  ) {
    final threshold = profile.thresholdHeartRate.orElse(null);
    final source = profile.thresholdHeartRateSource.orElse(null);
    final rideId = profile.thresholdHeartRateRideId.orElse(null);
    final note = threshold == null
        ? l10n.conditionOptional
        : heartRateSourceText(
            l10n,
            source,
            profile.thresholdHeartRateSetAt.orElse(null),
            threshold: true,
            rideId: rideId,
            rideDate: s.rides.thresholdHeartRate,
          );
    return _cell(
      _number(
        'condition-threshold-hr',
        _thresholdHr,
        ConditionField.thresholdHeartRate,
        l10n.thresholdHeartRateField,
        'bpm',
        hint: _estimate(threshold, source),
        errorText: problemOf(ConditionField.thresholdHeartRate),
      ),
      [
        if (note != null)
          SourceNote(
            note,
            key: const Key('condition-threshold-hr-source'),
            onTap: _rideLink(source, rideId),
          ),
        ?_heartRateSuggestion(l10n, s, 'threshold'),
      ],
    );
  }
}

/// A number a ride suggests, under its field: the sentence, the one way to take it, and the way to let it go.
class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.keyPrefix,
    required this.text,
    required this.use,
    required this.busy,
    required this.onUse,
    required this.onDismiss,
  });

  final String keyPrefix;
  final String text;
  final String use;
  final bool busy;
  final VoidCallback onUse;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: Key('$keyPrefix-suggestion'),
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        AppText(
          text,
          token: TextToken.caption,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        Wrap(
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.tonal(
              key: Key('$keyPrefix-use'),
              onPressed: busy ? null : onUse,
              child: AppText(use),
            ),
            TextButton(
              key: Key('$keyPrefix-dismiss'),
              onPressed: busy ? null : onDismiss,
              child: AppText(l10n.ftpSuggestionDismiss),
            ),
          ],
        ),
      ],
    );
  }
}
