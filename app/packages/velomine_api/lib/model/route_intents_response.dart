//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteIntentsResponse {
  /// Returns a new [RouteIntentsResponse] instance.
  RouteIntentsResponse({
    required this.mode,
    this.intents = const [],
    this.conflicts = const [],
    this.unusable = const [],
  });

  final String mode;

  final List<String> intents;

  final List<RouteIntentConflict> conflicts;

  final List<String> unusable;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteIntentsResponse &&
    other.mode == mode &&
    _deepEquality.equals(other.intents, intents) &&
    _deepEquality.equals(other.conflicts, conflicts) &&
    _deepEquality.equals(other.unusable, unusable);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (mode.hashCode) +
    (intents.hashCode) +
    (conflicts.hashCode) +
    (unusable.hashCode);

  @override
  String toString() => 'RouteIntentsResponse[mode=$mode, intents=$intents, conflicts=$conflicts, unusable=$unusable]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'mode'] = this.mode;
      json[r'intents'] = this.intents;
      json[r'conflicts'] = this.conflicts;
      json[r'unusable'] = this.unusable;
    return json;
  }

  /// Clones this instance of [RouteIntentsResponse] and returns a new one where some of the
  /// properties have changed.
  RouteIntentsResponse copyWith({
    String? mode,
    List<String>? intents,
    List<RouteIntentConflict>? conflicts,
    List<String>? unusable,
  }) => RouteIntentsResponse(
    mode: mode ?? this.mode,
    intents: intents ?? this.intents,
    conflicts: conflicts ?? this.conflicts,
    unusable: unusable ?? this.unusable,
  );

  /// Returns a new [RouteIntentsResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteIntentsResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'mode'), 'Required key "RouteIntentsResponse[mode]" is missing from JSON.');
        assert(json[r'mode'] != null, 'Required key "RouteIntentsResponse[mode]" has a null value in JSON.');
        assert(json.containsKey(r'intents'), 'Required key "RouteIntentsResponse[intents]" is missing from JSON.');
        assert(json[r'intents'] != null, 'Required key "RouteIntentsResponse[intents]" has a null value in JSON.');
        assert(json.containsKey(r'conflicts'), 'Required key "RouteIntentsResponse[conflicts]" is missing from JSON.');
        assert(json[r'conflicts'] != null, 'Required key "RouteIntentsResponse[conflicts]" has a null value in JSON.');
        assert(json.containsKey(r'unusable'), 'Required key "RouteIntentsResponse[unusable]" is missing from JSON.');
        assert(json[r'unusable'] != null, 'Required key "RouteIntentsResponse[unusable]" has a null value in JSON.');
        return true;
      }());

      return RouteIntentsResponse(
        mode: mapValueOfType<String>(json, r'mode')!,
        intents: json[r'intents'] is Iterable
            ? (json[r'intents'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        conflicts: RouteIntentConflict.listFromJson(json[r'conflicts']),
        unusable: json[r'unusable'] is Iterable
            ? (json[r'unusable'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<RouteIntentsResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteIntentsResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteIntentsResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteIntentsResponse> mapFromJson(dynamic json) {
    final map = <String, RouteIntentsResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteIntentsResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteIntentsResponse-objects as value to a dart map
  static Map<String, List<RouteIntentsResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteIntentsResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteIntentsResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'mode',
    'intents',
    'conflicts',
    'unusable',
  };
}

