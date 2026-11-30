//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteIntentConflict {
  /// Returns a new [RouteIntentConflict] instance.
  RouteIntentConflict({
    required this.a,
    required this.b,
  });

  final String a;

  final String b;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteIntentConflict &&
    other.a == a &&
    other.b == b;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (a.hashCode) +
    (b.hashCode);

  @override
  String toString() => 'RouteIntentConflict[a=$a, b=$b]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'a'] = this.a;
      json[r'b'] = this.b;
    return json;
  }

  /// Clones this instance of [RouteIntentConflict] and returns a new one where some of the
  /// properties have changed.
  RouteIntentConflict copyWith({
    String? a,
    String? b,
  }) => RouteIntentConflict(
    a: a ?? this.a,
    b: b ?? this.b,
  );

  /// Returns a new [RouteIntentConflict] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteIntentConflict? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'a'), 'Required key "RouteIntentConflict[a]" is missing from JSON.');
        assert(json[r'a'] != null, 'Required key "RouteIntentConflict[a]" has a null value in JSON.');
        assert(json.containsKey(r'b'), 'Required key "RouteIntentConflict[b]" is missing from JSON.');
        assert(json[r'b'] != null, 'Required key "RouteIntentConflict[b]" has a null value in JSON.');
        return true;
      }());

      return RouteIntentConflict(
        a: mapValueOfType<String>(json, r'a')!,
        b: mapValueOfType<String>(json, r'b')!,
      );
    }
    return null;
  }

  static List<RouteIntentConflict> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteIntentConflict>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteIntentConflict.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteIntentConflict> mapFromJson(dynamic json) {
    final map = <String, RouteIntentConflict>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteIntentConflict.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteIntentConflict-objects as value to a dart map
  static Map<String, List<RouteIntentConflict>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteIntentConflict>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteIntentConflict.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'a',
    'b',
  };
}

