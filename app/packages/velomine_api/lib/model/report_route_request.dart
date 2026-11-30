//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ReportRouteRequest {
  /// Returns a new [ReportRouteRequest] instance.
  ReportRouteRequest({
    required this.reason,
  });

  final String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportRouteRequest &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reason.hashCode);

  @override
  String toString() => 'ReportRouteRequest[reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reason'] = this.reason;
    return json;
  }

  /// Clones this instance of [ReportRouteRequest] and returns a new one where some of the
  /// properties have changed.
  ReportRouteRequest copyWith({
    String? reason,
  }) => ReportRouteRequest(
    reason: reason ?? this.reason,
  );

  /// Returns a new [ReportRouteRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportRouteRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'reason'), 'Required key "ReportRouteRequest[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "ReportRouteRequest[reason]" has a null value in JSON.');
        return true;
      }());

      return ReportRouteRequest(
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<ReportRouteRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportRouteRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportRouteRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportRouteRequest> mapFromJson(dynamic json) {
    final map = <String, ReportRouteRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportRouteRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportRouteRequest-objects as value to a dart map
  static Map<String, List<ReportRouteRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportRouteRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportRouteRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reason',
  };
}

