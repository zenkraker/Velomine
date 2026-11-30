//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class SetRouteAudienceRequest {
  /// Returns a new [SetRouteAudienceRequest] instance.
  SetRouteAudienceRequest({
    required this.audience,
  });

  final String audience;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SetRouteAudienceRequest &&
    other.audience == audience;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (audience.hashCode);

  @override
  String toString() => 'SetRouteAudienceRequest[audience=$audience]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'audience'] = this.audience;
    return json;
  }

  /// Clones this instance of [SetRouteAudienceRequest] and returns a new one where some of the
  /// properties have changed.
  SetRouteAudienceRequest copyWith({
    String? audience,
  }) => SetRouteAudienceRequest(
    audience: audience ?? this.audience,
  );

  /// Returns a new [SetRouteAudienceRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static SetRouteAudienceRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'audience'), 'Required key "SetRouteAudienceRequest[audience]" is missing from JSON.');
        assert(json[r'audience'] != null, 'Required key "SetRouteAudienceRequest[audience]" has a null value in JSON.');
        return true;
      }());

      return SetRouteAudienceRequest(
        audience: mapValueOfType<String>(json, r'audience')!,
      );
    }
    return null;
  }

  static List<SetRouteAudienceRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SetRouteAudienceRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SetRouteAudienceRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SetRouteAudienceRequest> mapFromJson(dynamic json) {
    final map = <String, SetRouteAudienceRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = SetRouteAudienceRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SetRouteAudienceRequest-objects as value to a dart map
  static Map<String, List<SetRouteAudienceRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SetRouteAudienceRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SetRouteAudienceRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'audience',
  };
}

