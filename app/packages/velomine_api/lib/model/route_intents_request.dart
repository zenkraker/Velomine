//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteIntentsRequest {
  /// Returns a new [RouteIntentsRequest] instance.
  RouteIntentsRequest({
    required this.text,
  });

  final String text;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteIntentsRequest &&
    other.text == text;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (text.hashCode);

  @override
  String toString() => 'RouteIntentsRequest[text=$text]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'text'] = this.text;
    return json;
  }

  /// Clones this instance of [RouteIntentsRequest] and returns a new one where some of the
  /// properties have changed.
  RouteIntentsRequest copyWith({
    String? text,
  }) => RouteIntentsRequest(
    text: text ?? this.text,
  );

  /// Returns a new [RouteIntentsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteIntentsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'text'), 'Required key "RouteIntentsRequest[text]" is missing from JSON.');
        assert(json[r'text'] != null, 'Required key "RouteIntentsRequest[text]" has a null value in JSON.');
        return true;
      }());

      return RouteIntentsRequest(
        text: mapValueOfType<String>(json, r'text')!,
      );
    }
    return null;
  }

  static List<RouteIntentsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteIntentsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteIntentsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteIntentsRequest> mapFromJson(dynamic json) {
    final map = <String, RouteIntentsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteIntentsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteIntentsRequest-objects as value to a dart map
  static Map<String, List<RouteIntentsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteIntentsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteIntentsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'text',
  };
}

