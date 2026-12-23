//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class MeResponse {
  /// Returns a new [MeResponse] instance.
  MeResponse({
    required this.id,
    required this.email,
    required this.displayName,
    this.roles = const [],
    required this.language,
    required this.telemetryConsentRequired,
    required this.telemetryCrash,
    required this.telemetryUsage,
    required this.units,
    required this.riderMode,
    required this.riderModeSupported,
    required this.termsRequired,
    required this.healthDataAllowed,
  });

  final String id;

  final String email;

  final String displayName;

  final List<String> roles;

  final String? language;

  final bool telemetryConsentRequired;

  final bool telemetryCrash;

  final bool telemetryUsage;

  final String units;

  final String? riderMode;

  final bool? riderModeSupported;

  final bool? termsRequired;

  final bool? healthDataAllowed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MeResponse &&
    other.id == id &&
    other.email == email &&
    other.displayName == displayName &&
    _deepEquality.equals(other.roles, roles) &&
    other.language == language &&
    other.telemetryConsentRequired == telemetryConsentRequired &&
    other.telemetryCrash == telemetryCrash &&
    other.telemetryUsage == telemetryUsage &&
    other.units == units &&
    other.riderMode == riderMode &&
    other.riderModeSupported == riderModeSupported &&
    other.termsRequired == termsRequired &&
    other.healthDataAllowed == healthDataAllowed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (email.hashCode) +
    (displayName.hashCode) +
    (roles.hashCode) +
    (language == null ? 0 : language!.hashCode) +
    (telemetryConsentRequired.hashCode) +
    (telemetryCrash.hashCode) +
    (telemetryUsage.hashCode) +
    (units.hashCode) +
    (riderMode == null ? 0 : riderMode!.hashCode) +
    (riderModeSupported == null ? 0 : riderModeSupported!.hashCode) +
    (termsRequired == null ? 0 : termsRequired!.hashCode) +
    (healthDataAllowed == null ? 0 : healthDataAllowed!.hashCode);

  @override
  String toString() => 'MeResponse[id=$id, email=$email, displayName=$displayName, roles=$roles, language=$language, telemetryConsentRequired=$telemetryConsentRequired, telemetryCrash=$telemetryCrash, telemetryUsage=$telemetryUsage, units=$units, riderMode=$riderMode, riderModeSupported=$riderModeSupported, termsRequired=$termsRequired, healthDataAllowed=$healthDataAllowed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'email'] = this.email;
      json[r'displayName'] = this.displayName;
      json[r'roles'] = this.roles;
    if (this.language != null) {
      json[r'language'] = this.language;
    } else {
      json[r'language'] = null;
    }
      json[r'telemetryConsentRequired'] = this.telemetryConsentRequired;
      json[r'telemetryCrash'] = this.telemetryCrash;
      json[r'telemetryUsage'] = this.telemetryUsage;
      json[r'units'] = this.units;
    if (this.riderMode != null) {
      json[r'riderMode'] = this.riderMode;
    } else {
      json[r'riderMode'] = null;
    }
    if (this.riderModeSupported != null) {
      json[r'riderModeSupported'] = this.riderModeSupported;
    } else {
      json[r'riderModeSupported'] = null;
    }
    if (this.termsRequired != null) {
      json[r'termsRequired'] = this.termsRequired;
    } else {
      json[r'termsRequired'] = null;
    }
    if (this.healthDataAllowed != null) {
      json[r'healthDataAllowed'] = this.healthDataAllowed;
    } else {
      json[r'healthDataAllowed'] = null;
    }
    return json;
  }

  /// Clones this instance of [MeResponse] and returns a new one where some of the
  /// properties have changed.
  MeResponse copyWith({
    String? id,
    String? email,
    String? displayName,
    List<String>? roles,
    String? language,
    bool languageSetToNull = false,
    bool? telemetryConsentRequired,
    bool? telemetryCrash,
    bool? telemetryUsage,
    String? units,
    String? riderMode,
    bool riderModeSetToNull = false,
    bool? riderModeSupported,
    bool riderModeSupportedSetToNull = false,
    bool? termsRequired,
    bool termsRequiredSetToNull = false,
    bool? healthDataAllowed,
    bool healthDataAllowedSetToNull = false,
  }) => MeResponse(
    id: id ?? this.id,
    email: email ?? this.email,
    displayName: displayName ?? this.displayName,
    roles: roles ?? this.roles,
    language: languageSetToNull ? null : language ?? this.language,
    telemetryConsentRequired: telemetryConsentRequired ?? this.telemetryConsentRequired,
    telemetryCrash: telemetryCrash ?? this.telemetryCrash,
    telemetryUsage: telemetryUsage ?? this.telemetryUsage,
    units: units ?? this.units,
    riderMode: riderModeSetToNull ? null : riderMode ?? this.riderMode,
    riderModeSupported: riderModeSupportedSetToNull ? null : riderModeSupported ?? this.riderModeSupported,
    termsRequired: termsRequiredSetToNull ? null : termsRequired ?? this.termsRequired,
    healthDataAllowed: healthDataAllowedSetToNull ? null : healthDataAllowed ?? this.healthDataAllowed,
  );

  /// Returns a new [MeResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static MeResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "MeResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "MeResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "MeResponse[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "MeResponse[email]" has a null value in JSON.');
        assert(json.containsKey(r'displayName'), 'Required key "MeResponse[displayName]" is missing from JSON.');
        assert(json[r'displayName'] != null, 'Required key "MeResponse[displayName]" has a null value in JSON.');
        assert(json.containsKey(r'roles'), 'Required key "MeResponse[roles]" is missing from JSON.');
        assert(json[r'roles'] != null, 'Required key "MeResponse[roles]" has a null value in JSON.');
        assert(json.containsKey(r'language'), 'Required key "MeResponse[language]" is missing from JSON.');
        assert(json.containsKey(r'telemetryConsentRequired'), 'Required key "MeResponse[telemetryConsentRequired]" is missing from JSON.');
        assert(json[r'telemetryConsentRequired'] != null, 'Required key "MeResponse[telemetryConsentRequired]" has a null value in JSON.');
        assert(json.containsKey(r'telemetryCrash'), 'Required key "MeResponse[telemetryCrash]" is missing from JSON.');
        assert(json[r'telemetryCrash'] != null, 'Required key "MeResponse[telemetryCrash]" has a null value in JSON.');
        assert(json.containsKey(r'telemetryUsage'), 'Required key "MeResponse[telemetryUsage]" is missing from JSON.');
        assert(json[r'telemetryUsage'] != null, 'Required key "MeResponse[telemetryUsage]" has a null value in JSON.');
        assert(json.containsKey(r'units'), 'Required key "MeResponse[units]" is missing from JSON.');
        assert(json[r'units'] != null, 'Required key "MeResponse[units]" has a null value in JSON.');
        assert(json.containsKey(r'riderMode'), 'Required key "MeResponse[riderMode]" is missing from JSON.');
        assert(json.containsKey(r'riderModeSupported'), 'Required key "MeResponse[riderModeSupported]" is missing from JSON.');
        assert(json.containsKey(r'termsRequired'), 'Required key "MeResponse[termsRequired]" is missing from JSON.');
        assert(json.containsKey(r'healthDataAllowed'), 'Required key "MeResponse[healthDataAllowed]" is missing from JSON.');
        return true;
      }());

      return MeResponse(
        id: mapValueOfType<String>(json, r'id')!,
        email: mapValueOfType<String>(json, r'email')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        roles: json[r'roles'] is Iterable
            ? (json[r'roles'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        language: mapValueOfType<String>(json, r'language'),
        telemetryConsentRequired: mapValueOfType<bool>(json, r'telemetryConsentRequired')!,
        telemetryCrash: mapValueOfType<bool>(json, r'telemetryCrash')!,
        telemetryUsage: mapValueOfType<bool>(json, r'telemetryUsage')!,
        units: mapValueOfType<String>(json, r'units')!,
        riderMode: mapValueOfType<String>(json, r'riderMode'),
        riderModeSupported: mapValueOfType<bool>(json, r'riderModeSupported'),
        termsRequired: mapValueOfType<bool>(json, r'termsRequired'),
        healthDataAllowed: mapValueOfType<bool>(json, r'healthDataAllowed'),
      );
    }
    return null;
  }

  static List<MeResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MeResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MeResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MeResponse> mapFromJson(dynamic json) {
    final map = <String, MeResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = MeResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MeResponse-objects as value to a dart map
  static Map<String, List<MeResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MeResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MeResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'email',
    'displayName',
    'roles',
    'language',
    'telemetryConsentRequired',
    'telemetryCrash',
    'telemetryUsage',
    'units',
    'riderMode',
    'riderModeSupported',
    'termsRequired',
    'healthDataAllowed',
  };
}

