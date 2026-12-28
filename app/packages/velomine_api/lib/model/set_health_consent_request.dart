//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class SetHealthConsentRequest {
  /// Returns a new [SetHealthConsentRequest] instance.
  SetHealthConsentRequest({
    required this.allowed,
  });

  final bool allowed;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetHealthConsentRequest &&
    other.allowed == allowed;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (allowed.hashCode);

  @override
  String toString() => 'SetHealthConsentRequest[allowed=$allowed]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'allowed'] = this.allowed;
    return json;
  }

  /// Clones this instance of [SetHealthConsentRequest] and returns a new one where some of the
  /// properties have changed.
  SetHealthConsentRequest copyWith({
    bool? allowed,
  }) => SetHealthConsentRequest(
    allowed: allowed ?? this.allowed,
  );

  /// Returns a new [SetHealthConsentRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetHealthConsentRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'allowed'), 'Required key "SetHealthConsentRequest[allowed]" is missing from JSON.');
        assert(json[r'allowed'] != null, 'Required key "SetHealthConsentRequest[allowed]" has a null value in JSON.');
        return true;
      }());

      return SetHealthConsentRequest(
        allowed: mapValueOfType<bool>(json, r'allowed')!,
      );
    }
    return null;
  }

  static List<SetHealthConsentRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetHealthConsentRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetHealthConsentRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetHealthConsentRequest> mapFromJson(dynamic json) {
    final map = <String, SetHealthConsentRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetHealthConsentRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetHealthConsentRequest-objects as value to a dart map
  static Map<String, List<SetHealthConsentRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetHealthConsentRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetHealthConsentRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'allowed',
  };
}

