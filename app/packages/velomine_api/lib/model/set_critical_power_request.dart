//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class SetCriticalPowerRequest {
  /// Returns a new [SetCriticalPowerRequest] instance.
  SetCriticalPowerRequest({
    required this.criticalPowerW,
    required this.wPrimeJ,
  });

  /// Minimum value: 50
  /// Maximum value: 600
  final int criticalPowerW;

  /// Minimum value: 3000
  /// Maximum value: 50000
  final int wPrimeJ;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetCriticalPowerRequest &&
    other.criticalPowerW == criticalPowerW &&
    other.wPrimeJ == wPrimeJ;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (criticalPowerW.hashCode) +
    (wPrimeJ.hashCode);

  @override
  String toString() => 'SetCriticalPowerRequest[criticalPowerW=$criticalPowerW, wPrimeJ=$wPrimeJ]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'criticalPowerW'] = this.criticalPowerW;
      json[r'wPrimeJ'] = this.wPrimeJ;
    return json;
  }

  /// Clones this instance of [SetCriticalPowerRequest] and returns a new one where some of the
  /// properties have changed.
  SetCriticalPowerRequest copyWith({
    int? criticalPowerW,
    int? wPrimeJ,
  }) => SetCriticalPowerRequest(
    criticalPowerW: criticalPowerW ?? this.criticalPowerW,
    wPrimeJ: wPrimeJ ?? this.wPrimeJ,
  );

  /// Returns a new [SetCriticalPowerRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetCriticalPowerRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'criticalPowerW'), 'Required key "SetCriticalPowerRequest[criticalPowerW]" is missing from JSON.');
        assert(json[r'criticalPowerW'] != null, 'Required key "SetCriticalPowerRequest[criticalPowerW]" has a null value in JSON.');
        assert(json.containsKey(r'wPrimeJ'), 'Required key "SetCriticalPowerRequest[wPrimeJ]" is missing from JSON.');
        assert(json[r'wPrimeJ'] != null, 'Required key "SetCriticalPowerRequest[wPrimeJ]" has a null value in JSON.');
        return true;
      }());

      return SetCriticalPowerRequest(
        criticalPowerW: mapValueOfType<int>(json, r'criticalPowerW')!,
        wPrimeJ: mapValueOfType<int>(json, r'wPrimeJ')!,
      );
    }
    return null;
  }

  static List<SetCriticalPowerRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetCriticalPowerRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetCriticalPowerRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetCriticalPowerRequest> mapFromJson(dynamic json) {
    final map = <String, SetCriticalPowerRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetCriticalPowerRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetCriticalPowerRequest-objects as value to a dart map
  static Map<String, List<SetCriticalPowerRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetCriticalPowerRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetCriticalPowerRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'criticalPowerW',
    'wPrimeJ',
  };
}

