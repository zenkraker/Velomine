//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ReportRiderRequest {
  /// Returns a new [ReportRiderRequest] instance.
  ReportRiderRequest({
    required this.reason,
  });

  final String reason;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportRiderRequest &&
    other.reason == reason;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reason.hashCode);

  @override
  String toString() => 'ReportRiderRequest[reason=$reason]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reason'] = this.reason;
    return json;
  }

  /// Clones this instance of [ReportRiderRequest] and returns a new one where some of the
  /// properties have changed.
  ReportRiderRequest copyWith({
    String? reason,
  }) => ReportRiderRequest(
    reason: reason ?? this.reason,
  );

  /// Returns a new [ReportRiderRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportRiderRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'reason'), 'Required key "ReportRiderRequest[reason]" is missing from JSON.');
        assert(json[r'reason'] != null, 'Required key "ReportRiderRequest[reason]" has a null value in JSON.');
        return true;
      }());

      return ReportRiderRequest(
        reason: mapValueOfType<String>(json, r'reason')!,
      );
    }
    return null;
  }

  static List<ReportRiderRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportRiderRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportRiderRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportRiderRequest> mapFromJson(dynamic json) {
    final map = <String, ReportRiderRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportRiderRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportRiderRequest-objects as value to a dart map
  static Map<String, List<ReportRiderRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportRiderRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportRiderRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reason',
  };
}

