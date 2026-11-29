//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ReportedRoutesResponse {
  /// Returns a new [ReportedRoutesResponse] instance.
  ReportedRoutesResponse({
    this.routes = const [],
  });

  final List<ReportedRouteResponse> routes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportedRoutesResponse &&
    _deepEquality.equals(other.routes, routes);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (routes.hashCode);

  @override
  String toString() => 'ReportedRoutesResponse[routes=$routes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'routes'] = this.routes;
    return json;
  }

  /// Clones this instance of [ReportedRoutesResponse] and returns a new one where some of the
  /// properties have changed.
  ReportedRoutesResponse copyWith({
    List<ReportedRouteResponse>? routes,
  }) => ReportedRoutesResponse(
    routes: routes ?? this.routes,
  );

  /// Returns a new [ReportedRoutesResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportedRoutesResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'routes'), 'Required key "ReportedRoutesResponse[routes]" is missing from JSON.');
        assert(json[r'routes'] != null, 'Required key "ReportedRoutesResponse[routes]" has a null value in JSON.');
        return true;
      }());

      return ReportedRoutesResponse(
        routes: ReportedRouteResponse.listFromJson(json[r'routes']),
      );
    }
    return null;
  }

  static List<ReportedRoutesResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportedRoutesResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportedRoutesResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportedRoutesResponse> mapFromJson(dynamic json) {
    final map = <String, ReportedRoutesResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportedRoutesResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportedRoutesResponse-objects as value to a dart map
  static Map<String, List<ReportedRoutesResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportedRoutesResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportedRoutesResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'routes',
  };
}

