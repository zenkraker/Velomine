//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NextRouteItem {
  /// Returns a new [NextRouteItem] instance.
  NextRouteItem({
    required this.id,
    required this.name,
    required this.surface,
    required this.distanceM,
    required this.climbingM,
  });

  final String id;

  final String name;

  final String surface;

  final double distanceM;

  final double? climbingM;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextRouteItem &&
    other.id == id &&
    other.name == name &&
    other.surface == surface &&
    other.distanceM == distanceM &&
    other.climbingM == climbingM;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (surface.hashCode) +
    (distanceM.hashCode) +
    (climbingM == null ? 0 : climbingM!.hashCode);

  @override
  String toString() => 'NextRouteItem[id=$id, name=$name, surface=$surface, distanceM=$distanceM, climbingM=$climbingM]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'surface'] = this.surface;
      json[r'distanceM'] = this.distanceM;
    if (this.climbingM != null) {
      json[r'climbingM'] = this.climbingM;
    } else {
      json[r'climbingM'] = null;
    }
    return json;
  }

  /// Clones this instance of [NextRouteItem] and returns a new one where some of the
  /// properties have changed.
  NextRouteItem copyWith({
    String? id,
    String? name,
    String? surface,
    double? distanceM,
    double? climbingM,
    bool climbingMSetToNull = false,
  }) => NextRouteItem(
    id: id ?? this.id,
    name: name ?? this.name,
    surface: surface ?? this.surface,
    distanceM: distanceM ?? this.distanceM,
    climbingM: climbingMSetToNull ? null : climbingM ?? this.climbingM,
  );

  /// Returns a new [NextRouteItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextRouteItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "NextRouteItem[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "NextRouteItem[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "NextRouteItem[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "NextRouteItem[name]" has a null value in JSON.');
        assert(json.containsKey(r'surface'), 'Required key "NextRouteItem[surface]" is missing from JSON.');
        assert(json[r'surface'] != null, 'Required key "NextRouteItem[surface]" has a null value in JSON.');
        assert(json.containsKey(r'distanceM'), 'Required key "NextRouteItem[distanceM]" is missing from JSON.');
        assert(json[r'distanceM'] != null, 'Required key "NextRouteItem[distanceM]" has a null value in JSON.');
        assert(json.containsKey(r'climbingM'), 'Required key "NextRouteItem[climbingM]" is missing from JSON.');
        return true;
      }());

      return NextRouteItem(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        surface: mapValueOfType<String>(json, r'surface')!,
        distanceM: mapValueOfType<double>(json, r'distanceM')!,
        climbingM: mapValueOfType<double>(json, r'climbingM'),
      );
    }
    return null;
  }

  static List<NextRouteItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextRouteItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextRouteItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextRouteItem> mapFromJson(dynamic json) {
    final map = <String, NextRouteItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextRouteItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextRouteItem-objects as value to a dart map
  static Map<String, List<NextRouteItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextRouteItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextRouteItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'surface',
    'distanceM',
    'climbingM',
  };
}

