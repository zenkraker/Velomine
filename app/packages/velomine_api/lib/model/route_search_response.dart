//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteSearchResponse {
  /// Returns a new [RouteSearchResponse] instance.
  RouteSearchResponse({
    this.routes = const [],
    required this.hasMore,
  });

  final List<RouteSearchHit> routes;

  final bool hasMore;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteSearchResponse &&
    _deepEquality.equals(other.routes, routes) &&
    other.hasMore == hasMore;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (routes.hashCode) +
    (hasMore.hashCode);

  @override
  String toString() => 'RouteSearchResponse[routes=$routes, hasMore=$hasMore]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'routes'] = this.routes;
      json[r'hasMore'] = this.hasMore;
    return json;
  }

  /// Clones this instance of [RouteSearchResponse] and returns a new one where some of the
  /// properties have changed.
  RouteSearchResponse copyWith({
    List<RouteSearchHit>? routes,
    bool? hasMore,
  }) => RouteSearchResponse(
    routes: routes ?? this.routes,
    hasMore: hasMore ?? this.hasMore,
  );

  /// Returns a new [RouteSearchResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteSearchResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'routes'), 'Required key "RouteSearchResponse[routes]" is missing from JSON.');
        assert(json[r'routes'] != null, 'Required key "RouteSearchResponse[routes]" has a null value in JSON.');
        assert(json.containsKey(r'hasMore'), 'Required key "RouteSearchResponse[hasMore]" is missing from JSON.');
        assert(json[r'hasMore'] != null, 'Required key "RouteSearchResponse[hasMore]" has a null value in JSON.');
        return true;
      }());

      return RouteSearchResponse(
        routes: RouteSearchHit.listFromJson(json[r'routes']),
        hasMore: mapValueOfType<bool>(json, r'hasMore')!,
      );
    }
    return null;
  }

  static List<RouteSearchResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteSearchResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteSearchResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteSearchResponse> mapFromJson(dynamic json) {
    final map = <String, RouteSearchResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteSearchResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteSearchResponse-objects as value to a dart map
  static Map<String, List<RouteSearchResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteSearchResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteSearchResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'routes',
    'hasMore',
  };
}

