import 'package:flutter/foundation.dart' show listEquals;

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/units.dart';
import '../../core/widgets/app_text_field.dart';
import '../../l10n/generated/app_localizations.dart';
import 'component_names.dart';
import 'part_identity.dart';
import '../../core/tokens.dart';
import '../../core/widgets/form_sheet.dart';

const bikeKindIds = [
  'road',
  'gravel',
  'mountain',
  'ebike',
  'timetrial',
  'track',
  'city',
  'other',
];

/// The name of a kind of bike in the language on screen; an unknown kind is shown as the server sent it.
String bikeKindName(AppLocalizations l10n, String kind) => switch (kind) {
  'road' => l10n.bikeKindRoad,
  'gravel' => l10n.bikeKindGravel,
  'mountain' => l10n.bikeKindMountain,
  'ebike' => l10n.bikeKindEbike,
  'timetrial' => l10n.bikeKindTimeTrial,
  'track' => l10n.bikeKindTrack,
  'city' => l10n.bikeKindCity,
  'other' => l10n.bikeKindOther,
  _ => kind,
};

/// Rough rolling lengths for common wheel and tyre sizes. They vary with the tyre and the pressure:
/// the dialog says so, and the member can type their own measured value.
const wheelPresets = {
  '700×25c road': 2105,
  '700×32c': 2155,
  '700×40c gravel': 2200,
  '27.5×2.3 mountain': 2150,
  '29×2.2 mountain': 2290,
};

String? _text(String value) => value.trim().isEmpty ? null : value.trim();

/// Metres in one of the member's distance units.
double _metresPerUnit(Units units) => units == Units.imperial ? 1609.344 : 1000;

double? _number(String value) =>
    double.tryParse(value.trim().replaceAll(',', '.'));

enum _BikeProblem { name, year, wheelRange, initialDistance, weight }

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class BikeFormData {
  const BikeFormData({
    required this.name,
    this.brand,
    this.model,
    this.modelYear,
    this.buildSpec,
    this.frameSize,
    required this.kind,
    required this.wheelMm,
    this.weightKg,
    required this.initialKm,
    this.purchasedOn,
    this.units = Units.metric,
  });

  final String name;
  final String? brand;
  final String? model;
  final int? modelYear;
  final String? buildSpec;
  final String? frameSize;
  final String kind;
  final int wheelMm;

  /// The bike's own weight in kilograms; null uses the default for its kind.
  final double? weightKg;

  /// The distance the member typed, in [units].
  final double initialKm;
  final DateTime? purchasedOn;
  final Units units;

  /// The typed distance in metres, which is what the server stores.
  double get initialDistanceM => initialKm * _metresPerUnit(units);

  CreateBikeRequest toCreate() => CreateBikeRequest(
    name: name,
    brand: Optional.present(brand),
    model: Optional.present(model),
    modelYear: Optional.present(modelYear),
    buildSpec: Optional.present(buildSpec),
    frameSize: Optional.present(frameSize),
    kind: kind,
    wheelCircumferenceMm: wheelMm,
    weightKg: Optional.present(weightKg),
    initialDistanceM: initialDistanceM,
    purchasedOn: Optional.present(purchasedOn),
  );

  UpdateBikeRequest toUpdate({required bool isActive}) => UpdateBikeRequest(
    name: name,
    brand: Optional.present(brand),
    model: Optional.present(model),
    modelYear: Optional.present(modelYear),
    buildSpec: Optional.present(buildSpec),
    frameSize: Optional.present(frameSize),
    kind: kind,
    wheelCircumferenceMm: wheelMm,
    weightKg: Optional.present(weightKg),
    initialDistanceM: initialDistanceM,
    purchasedOn: Optional.present(purchasedOn),
    isActive: Optional.present(isActive),
  );
}

Future<DateTime?> _pickDate(BuildContext context, DateTime? initial) =>
    showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );

/// Add a bike, or change one when [bike] is given.
Future<BikeFormData?> showBikeForm(
  BuildContext context, {
  BikeResponse? bike,
}) => showSheet<BikeFormData>(context, builder: (_) => _BikeForm(bike: bike));

class _BikeForm extends ConsumerStatefulWidget {
  const _BikeForm({this.bike});

  final BikeResponse? bike;

  @override
  ConsumerState<_BikeForm> createState() => _BikeFormState();
}

class _BikeFormState extends ConsumerState<_BikeForm> {
  late final _name = TextEditingController(text: widget.bike?.name);
  late final _brand = TextEditingController(text: widget.bike?.brand);
  late final _model = TextEditingController(text: widget.bike?.model);
  late final _year = TextEditingController(
    text: widget.bike?.modelYear?.toString(),
  );
  late final _spec = TextEditingController(text: widget.bike?.buildSpec);
  late final _size = TextEditingController(text: widget.bike?.frameSize);
  late final _wheel = TextEditingController(
    text: '${widget.bike?.wheelCircumferenceMm ?? 2105}',
  );
  late final _weight = TextEditingController(
    text: widget.bike?.weightKg?.toString() ?? '',
  );
  late final _initial = TextEditingController(
    text: widget.bike == null || widget.bike!.initialDistanceM == 0
        ? ''
        : (widget.bike!.initialDistanceM /
                  _metresPerUnit(ref.read(unitsChoiceViewModelProvider)))
              .toStringAsFixed(0),
  );
  Units get _units => ref.read(unitsChoiceViewModelProvider);
  late String _kind = widget.bike?.kind ?? 'road';
  late DateTime? _purchased = widget.bike?.purchasedOn;
  _BikeProblem? _problem;
  late final _fields = [
    _name,
    _brand,
    _model,
    _year,
    _spec,
    _size,
    _wheel,
    _weight,
    _initial,
  ];
  late final List<Object?> _start;

  @override
  void initState() {
    super.initState();
    _start = _values();
    for (final c in _fields) {
      c.addListener(_edited);
    }
  }

  List<Object?> _values() => [
    ..._fields.map((c) => c.text.trim()),
    _kind,
    _purchased,
  ];

  /// Save is enabled only when something differs from how the sheet opened.
  bool get _changed => !listEquals(_values(), _start);

  void _edited() => setState(() {});

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _model.dispose();
    _year.dispose();
    _spec.dispose();
    _size.dispose();
    _wheel.dispose();
    _weight.dispose();
    _initial.dispose();
    super.dispose();
  }

  void _submit() {
    final wheel = int.tryParse(_wheel.text.trim());
    final weight = _weight.text.trim().isEmpty ? null : _number(_weight.text);
    final initial = _initial.text.trim().isEmpty ? 0.0 : _number(_initial.text);
    final year = _year.text.trim().isEmpty
        ? null
        : int.tryParse(_year.text.trim());
    if (_name.text.trim().isEmpty) {
      setState(() => _problem = _BikeProblem.name);
    } else if (_year.text.trim().isNotEmpty &&
        (year == null || year < 1900 || year > 2100)) {
      setState(() => _problem = _BikeProblem.year);
    } else if (wheel == null || wheel < 1000 || wheel > 2600) {
      setState(() => _problem = _BikeProblem.wheelRange);
    } else if (weight != null && (weight < 3 || weight > 40)) {
      setState(() => _problem = _BikeProblem.weight);
    } else if (initial == null || initial < 0) {
      setState(() => _problem = _BikeProblem.initialDistance);
    } else {
      Navigator.pop(
        context,
        BikeFormData(
          name: _name.text.trim(),
          brand: _text(_brand.text),
          model: _text(_model.text),
          modelYear: year,
          buildSpec: _text(_spec.text),
          frameSize: _text(_size.text),
          kind: _kind,
          wheelMm: wheel,
          weightKg: weight,
          initialKm: initial,
          purchasedOn: _purchased,
          units: _units,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = switch (_problem) {
      null => null,
      _BikeProblem.name => l10n.errorBikeName,
      _BikeProblem.year => l10n.errorModelYear,
      _BikeProblem.wheelRange => l10n.errorWheelRange,
      _BikeProblem.weight => l10n.errorBikeWeight,
      _BikeProblem.initialDistance => l10n.errorInitialDistance,
    };
    return FormSheet(
      title: widget.bike == null ? l10n.addBikeTitle : l10n.editBikeTitle,
      saveKey: const Key('bike-save'),
      onSave: _changed ? _submit : null,
      error: problem,
      children: [
        AppTextField(
          fieldKey: const Key('bike-name'),
          controller: _name,
          label: l10n.name,
        ),
        DropdownButtonFormField<String>(
          key: const Key('bike-kind'),
          initialValue: _kind,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.kind),
          items: [
            for (final id in bikeKindIds)
              DropdownMenuItem(
                value: id,
                child: AppText(bikeKindName(l10n, id)),
              ),
          ],
          onChanged: (v) => setState(() => _kind = v ?? _kind),
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppTextField(
                fieldKey: const Key('bike-brand'),
                controller: _brand,
                label: l10n.brand,
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('bike-model'),
                controller: _model,
                label: l10n.model,
              ),
            ),
          ],
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppTextField(
                fieldKey: const Key('bike-year'),
                controller: _year,
                keyboardType: TextInputType.number,
                label: l10n.modelYear,
                helper: l10n.modelYearHelper,
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('bike-size'),
                controller: _size,
                label: l10n.frameSize,
                helper: l10n.frameSizeHelper,
              ),
            ),
          ],
        ),
        AppTextField(
          fieldKey: const Key('bike-spec'),
          controller: _spec,
          label: l10n.buildSpec,
          helper: l10n.buildSpecHelper,
        ),
        AppTextField(
          fieldKey: const Key('bike-wheel'),
          controller: _wheel,
          keyboardType: TextInputType.number,
          label: l10n.wheelCircumference,
          helper: l10n.wheelHelper,
        ),
        AppTextField(
          fieldKey: const Key('bike-weight'),
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          label: l10n.bikeWeight,
          helper: l10n.bikeWeightHelper,
        ),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final e in wheelPresets.entries)
              ActionChip(
                label: AppText('${e.key} · ${e.value}'),
                onPressed: () => setState(() => _wheel.text = '${e.value}'),
              ),
          ],
        ),
        AppTextField(
          fieldKey: const Key('bike-initial'),
          controller: _initial,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          label: l10n.initialDistance,
          suffix: distanceUnit(ref.watch(unitsChoiceViewModelProvider)),
          helper: l10n.initialHelper,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('bike-purchased'),
            icon: const Icon(Icons.event),
            label: AppText(
              _purchased == null
                  ? l10n.purchaseDate
                  : l10n.boughtOn(isoDate(_purchased!)),
            ),
            onPressed: () async {
              final d = await _pickDate(context, _purchased);
              if (d != null) setState(() => _purchased = dateOnly(d));
            },
          ),
        ),
      ],
    );
  }
}

class PartFormData {
  const PartFormData({
    required this.type,
    this.brand,
    this.model,
    this.mpn,
    this.gtin,
    this.custom = false,
    required this.installedOn,
    this.removedOn,
    this.expectedKm,
    this.expectedHours,
    this.expectedMonths,
    this.units = Units.metric,
  });

  final String type;
  final String? brand;
  final String? model;
  final String? mpn;
  final String? gtin;
  final bool custom;
  final DateTime installedOn;
  final DateTime? removedOn;

  /// The limit the member typed, in [units].
  final double? expectedKm;
  final double? expectedHours;
  final int? expectedMonths;
  final Units units;

  /// The typed limit in metres, which is what the server stores.
  double? get expectedDistanceM =>
      expectedKm == null ? null : expectedKm! * _metresPerUnit(units);

  CreateComponentRequest toCreate() => CreateComponentRequest(
    type: type,
    brand: Optional.present(brand),
    model: Optional.present(model),
    mpn: Optional.present(mpn),
    gtin: Optional.present(gtin),
    custom: Optional.present(custom),
    installedOn: installedOn,
    removedOn: Optional.present(removedOn),
    expectedDistanceM: Optional.present(expectedDistanceM),
    expectedHours: Optional.present(expectedHours),
    expectedMonths: Optional.present(expectedMonths),
  );

  UpdateComponentRequest toUpdate() => UpdateComponentRequest(
    type: type,
    brand: Optional.present(brand),
    model: Optional.present(model),
    mpn: Optional.present(mpn),
    gtin: Optional.present(gtin),
    custom: Optional.present(custom),
    installedOn: installedOn,
    removedOn: Optional.present(removedOn),
    expectedDistanceM: Optional.present(expectedDistanceM),
    expectedHours: Optional.present(expectedHours),
    expectedMonths: Optional.present(expectedMonths),
  );
}

/// Add a part, change one ([part]), or fit a new one of the same kind ([replacing]: starts from the old limits, installed today).
/// [search] offers the parts the club has used before as the member types.
Future<PartFormData?> showPartForm(
  BuildContext context, {
  required List<ComponentTypeResponse> types,
  required DateTime today,
  required Future<List<PartResponse>> Function(String query, String? type)
  search,
  ComponentResponse? part,
  ComponentResponse? replacing,
}) => showSheet<PartFormData>(
  context,
  builder: (_) => _PartForm(
    types: types,
    today: today,
    search: search,
    part: part,
    replacing: replacing,
  ),
);

class _PartForm extends ConsumerStatefulWidget {
  const _PartForm({
    required this.types,
    required this.today,
    required this.search,
    this.part,
    this.replacing,
  });

  final List<ComponentTypeResponse> types;
  final DateTime today;
  final Future<List<PartResponse>> Function(String query, String? type) search;
  final ComponentResponse? part;
  final ComponentResponse? replacing;

  @override
  ConsumerState<_PartForm> createState() => _PartFormState();
}

String _fmt(num? v) => v == null
    ? ''
    : (v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1));

enum _PartProblem { type, limits, gtin, removedBeforeInstalled }

/// Asks for the name of a build template in a sheet. Returns null when the member dismisses it.
Future<String?> showTemplateNameDialog(BuildContext context) =>
    showSheet<String>(context, builder: (_) => const _TemplateNameSheet());

class _TemplateNameSheet extends StatefulWidget {
  const _TemplateNameSheet();

  @override
  State<_TemplateNameSheet> createState() => _TemplateNameSheetState();
}

class _TemplateNameSheetState extends State<_TemplateNameSheet> {
  final _name = TextEditingController();
  bool _missing = false;
  late final List<Object?> _start;

  @override
  void initState() {
    super.initState();
    _start = _values();
    _name.addListener(() => setState(() {}));
  }

  List<Object?> _values() => [_name.text.trim()];

  bool get _changed => !listEquals(_values(), _start);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _missing = true);
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FormSheet(
      title: l10n.saveTemplateTitle,
      saveKey: const Key('template-save'),
      onSave: _changed ? _submit : null,
      error: _missing ? l10n.errorTemplateName : null,
      children: [
        AppTextField(
          fieldKey: const Key('template-name'),
          controller: _name,
          autofocus: true,
          label: l10n.templateName,
          hint: l10n.templateNameHint,
          onDone: (_) => _submit(),
        ),
      ],
    );
  }
}

/// Picks one of the member's build templates in a sheet. Returns null when there is none or the member
/// dismisses it.
Future<BikeTemplateResponse?> showApplyTemplateDialog(
  BuildContext context, {
  required List<BikeTemplateResponse> templates,
}) => showSheet<BikeTemplateResponse>(
  context,
  builder: (context) {
    final l10n = context.l10n;
    return SheetFrame(
      title: l10n.applyTemplateTitle,
      children: templates.isEmpty
          ? [AppText(l10n.noTemplates, key: const Key('no-templates'))]
          : [
              for (final template in templates)
                ListTile(
                  key: Key('template-${template.id}'),
                  contentPadding: EdgeInsets.zero,
                  title: AppText(template.name),
                  subtitle: AppText(l10n.templateParts(template.parts.length)),
                  onTap: () => Navigator.pop(context, template),
                ),
            ],
    );
  },
);

class _PartFormState extends ConsumerState<_PartForm> {
  late final ComponentResponse? _from = widget.part ?? widget.replacing;
  late String? _type = _from?.type;
  late final _brand = TextEditingController(text: widget.part?.brand);
  late final _model = TextEditingController(text: widget.part?.model);
  late final _mpn = TextEditingController(text: widget.part?.mpn);
  late final _gtin = TextEditingController(text: widget.part?.gtin);
  late bool _custom =
      widget.part?.isCustom ?? widget.replacing?.isCustom ?? false;
  late final _km = TextEditingController(
    text: _fmt(
      _from?.expectedDistanceM == null
          ? null
          : _from!.expectedDistanceM! /
                _metresPerUnit(ref.read(unitsChoiceViewModelProvider)),
    ),
  );

  Units get _units => ref.read(unitsChoiceViewModelProvider);
  late final _hours = TextEditingController(text: _fmt(_from?.expectedHours));
  late final _months = TextEditingController(text: _fmt(_from?.expectedMonths));
  late DateTime _installed = widget.part?.installedOn ?? dateOnly(widget.today);
  late DateTime? _removed = widget.part?.removedOn;
  _PartProblem? _problem;
  late final _fields = [_brand, _model, _mpn, _gtin, _km, _hours, _months];
  late final List<Object?> _start;

  @override
  void initState() {
    super.initState();
    _start = _values();
    for (final c in _fields) {
      c.addListener(_edited);
    }
  }

  List<Object?> _values() => [
    ..._fields.map((c) => c.text.trim()),
    _type,
    _custom,
    _installed,
    _removed,
  ];

  /// Save is enabled only when something differs from how the sheet opened (for a replacement, the replaced part's values).
  bool get _changed => !listEquals(_values(), _start);

  void _edited() => setState(() {});

  @override
  void dispose() {
    _brand.dispose();
    _model.dispose();
    _mpn.dispose();
    _gtin.dispose();
    _km.dispose();
    _hours.dispose();
    _months.dispose();
    super.dispose();
  }

  /// A known part fills what the club already knows about it, so the member only confirms the dates and limits.
  void _applyKnownPart(PartResponse part) {
    setState(() {
      if (widget.replacing == null) {
        _type = part.type;
        if (widget.part == null) {
          final t = widget.types.where((t) => t.id == part.type).firstOrNull;
          if (t != null) {
            _km.text = _fmt(
              t.typicalDistanceM == null
                  ? null
                  : t.typicalDistanceM! / _metresPerUnit(_units),
            );
            _hours.text = _fmt(t.typicalHours);
            _months.text = _fmt(t.typicalMonths);
          }
        }
      }
      _brand.text = part.brand;
      _model.text = part.model;
      _mpn.text = part.mpn ?? '';
      _gtin.text = part.gtin ?? '';
    });
  }

  /// Picking a kind of part offers its typical limits, unless the member already typed some.
  void _pickType(String? id) {
    setState(() {
      _type = id;
      final t = widget.types.where((t) => t.id == id).firstOrNull;
      if (t == null || widget.part != null || widget.replacing != null) return;
      _km.text = _fmt(
        t.typicalDistanceM == null
            ? null
            : t.typicalDistanceM! / _metresPerUnit(_units),
      );
      _hours.text = _fmt(t.typicalHours);
      _months.text = _fmt(t.typicalMonths);
    });
  }

  void _submit() {
    double? limit(TextEditingController c) {
      final t = c.text.trim();
      return t.isEmpty ? null : double.tryParse(t.replaceAll(',', '.'));
    }

    final km = limit(_km), hours = limit(_hours), months = limit(_months);
    final gtin = _text(_gtin.text);
    bool bad(double? v, TextEditingController c) =>
        c.text.trim().isNotEmpty && (v == null || v <= 0);
    if (_type == null) {
      setState(() => _problem = _PartProblem.type);
    } else if (bad(km, _km) || bad(hours, _hours) || bad(months, _months)) {
      setState(() => _problem = _PartProblem.limits);
    } else if (gtin != null && !isValidGtin(gtin)) {
      setState(() => _problem = _PartProblem.gtin);
    } else if (_removed != null && _removed!.isBefore(_installed)) {
      setState(() => _problem = _PartProblem.removedBeforeInstalled);
    } else {
      Navigator.pop(
        context,
        PartFormData(
          type: _type!,
          brand: _text(_brand.text),
          model: _text(_model.text),
          mpn: _text(_mpn.text),
          gtin: gtin,
          custom: _custom,
          installedOn: _installed,
          removedOn: _removed,
          expectedKm: km,
          expectedHours: hours,
          expectedMonths: months?.round(),
          units: _units,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final replacingName = widget.replacing == null
        ? ''
        : componentTypeName(
            l10n,
            widget.replacing!.type,
            widget.replacing!.typeName,
          );
    final title = widget.replacing != null
        ? l10n.replacePartTitle(replacingName.toLowerCase())
        : widget.part != null
        ? l10n.editPartTitle
        : l10n.addPartTitle;
    final problem = switch (_problem) {
      null => null,
      _PartProblem.type => l10n.errorChoosePart,
      _PartProblem.limits => l10n.errorLimits,
      _PartProblem.gtin => l10n.errorGtin,
      _PartProblem.removedBeforeInstalled => l10n.errorRemovedBeforeInstalled,
    };
    return FormSheet(
      title: title,
      saveKey: const Key('part-save'),
      onSave: _changed ? _submit : null,
      error: problem,
      children: [
        Autocomplete<PartResponse>(
          optionsBuilder: (value) async {
            final text = value.text.trim();
            if (text.length < 2) return const <PartResponse>[];
            return widget.search(text, _type);
          },
          displayStringForOption: (p) =>
              [p.brand, p.model].where((s) => s.isNotEmpty).join(' '),
          fieldViewBuilder: (context, controller, focusNode, _) => AppTextField(
            fieldKey: const Key('part-search'),
            controller: controller,
            focusNode: focusNode,
            label: l10n.findPart,
            hint: l10n.findPartHint,
          ),
          onSelected: _applyKnownPart,
        ),
        DropdownButtonFormField<String>(
          key: const Key('part-type'),
          initialValue: _type,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.partLabel),
          items: [
            for (final t in widget.types)
              DropdownMenuItem(
                value: t.id,
                child: AppText(
                  '${componentTypeName(l10n, t.id, t.name)} '
                  '(${componentGroupName(l10n, t.group)})',
                ),
              ),
          ],
          onChanged: widget.replacing != null ? null : _pickType,
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-brand'),
                controller: _brand,
                label: l10n.brand,
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-model'),
                controller: _model,
                label: l10n.model,
              ),
            ),
          ],
        ),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-mpn'),
                controller: _mpn,
                label: l10n.mpn,
                helper: l10n.mpnHelper,
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-gtin'),
                controller: _gtin,
                keyboardType: TextInputType.number,
                label: l10n.gtin,
                helper: l10n.gtinHelper,
              ),
            ),
          ],
        ),
        CheckboxListTile(
          key: const Key('part-custom'),
          value: _custom,
          contentPadding: EdgeInsets.zero,
          title: AppText(l10n.custom),
          subtitle: AppText(l10n.customHelper),
          onChanged: (v) => setState(() => _custom = v ?? false),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('part-installed'),
            icon: const Icon(Icons.event),
            label: AppText(l10n.installedOn(isoDate(_installed))),
            onPressed: () async {
              final d = await _pickDate(context, _installed);
              if (d != null) setState(() => _installed = dateOnly(d));
            },
          ),
        ),
        if (widget.part != null)
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                TextButton.icon(
                  key: const Key('part-removed'),
                  icon: const Icon(Icons.event_busy),
                  label: AppText(
                    _removed == null
                        ? l10n.stillOnBike
                        : l10n.removedOn(isoDate(_removed!)),
                  ),
                  onPressed: () async {
                    final d = await _pickDate(context, _removed);
                    if (d != null) {
                      setState(() => _removed = dateOnly(d));
                    }
                  },
                ),
                if (_removed != null)
                  IconButton(
                    tooltip: l10n.putBackOnBike,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _removed = null),
                  ),
              ],
            ),
          ),
        AppText(l10n.partLimitsHelp, token: TextToken.caption),
        Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-km'),
                controller: _km,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                label: distanceUnit(ref.watch(unitsChoiceViewModelProvider)),
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-hours'),
                controller: _hours,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                label: l10n.hours,
              ),
            ),
            Expanded(
              child: AppTextField(
                fieldKey: const Key('part-months'),
                controller: _months,
                keyboardType: TextInputType.number,
                label: l10n.months,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
