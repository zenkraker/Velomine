//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NextEventItem {
  /// Returns a new [NextEventItem] instance.
  NextEventItem({
    required this.id,
    required this.name,
    required this.kind,
    required this.route,
  });

  final String id;

  final String name;

  final String kind;

  final NextRouteItem? route;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextEventItem &&
    other.id == id &&
    other.name == name &&
    other.kind == kind &&
    other.route == route;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (kind.hashCode) +
    (route == null ? 0 : route!.hashCode);

  @override
  String toString() => 'NextEventItem[id=$id, name=$name, kind=$kind, route=$route]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'kind'] = this.kind;
    if (this.route != null) {
      json[r'route'] = this.route;
    } else {
      json[r'route'] = null;
    }
    return json;
  }

  /// Clones this instance of [NextEventItem] and returns a new one where some of the
  /// properties have changed.
  NextEventItem copyWith({
    String? id,
    String? name,
    String? kind,
    NextRouteItem? route,
    bool routeSetToNull = false,
  }) => NextEventItem(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    route: routeSetToNull ? null : route ?? this.route,
  );

  /// Returns a new [NextEventItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextEventItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "NextEventItem[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "NextEventItem[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "NextEventItem[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "NextEventItem[name]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "NextEventItem[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "NextEventItem[kind]" has a null value in JSON.');
        assert(json.containsKey(r'route'), 'Required key "NextEventItem[route]" is missing from JSON.');
        return true;
      }());

      return NextEventItem(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        route: NextRouteItem.fromJson(json[r'route']),
      );
    }
    return null;
  }

  static List<NextEventItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextEventItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextEventItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextEventItem> mapFromJson(dynamic json) {
    final map = <String, NextEventItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextEventItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextEventItem-objects as value to a dart map
  static Map<String, List<NextEventItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextEventItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextEventItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'kind',
    'route',
  };
}

