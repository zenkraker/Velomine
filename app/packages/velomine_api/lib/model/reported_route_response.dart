//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ReportedRouteResponse {
  /// Returns a new [ReportedRouteResponse] instance.
  ReportedRouteResponse({
    required this.routeId,
    required this.name,
    required this.ownerName,
    required this.audience,
    required this.hiddenBy,
    required this.reportCount,
    this.reasons = const [],
  });

  final String routeId;

  final String name;

  final String ownerName;

  final String audience;

  final String? hiddenBy;

  final int reportCount;

  final List<String> reasons;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportedRouteResponse &&
    other.routeId == routeId &&
    other.name == name &&
    other.ownerName == ownerName &&
    other.audience == audience &&
    other.hiddenBy == hiddenBy &&
    other.reportCount == reportCount &&
    _deepEquality.equals(other.reasons, reasons);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (routeId.hashCode) +
    (name.hashCode) +
    (ownerName.hashCode) +
    (audience.hashCode) +
    (hiddenBy == null ? 0 : hiddenBy!.hashCode) +
    (reportCount.hashCode) +
    (reasons.hashCode);

  @override
  String toString() => 'ReportedRouteResponse[routeId=$routeId, name=$name, ownerName=$ownerName, audience=$audience, hiddenBy=$hiddenBy, reportCount=$reportCount, reasons=$reasons]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'routeId'] = this.routeId;
      json[r'name'] = this.name;
      json[r'ownerName'] = this.ownerName;
      json[r'audience'] = this.audience;
    if (this.hiddenBy != null) {
      json[r'hiddenBy'] = this.hiddenBy;
    } else {
      json[r'hiddenBy'] = null;
    }
      json[r'reportCount'] = this.reportCount;
      json[r'reasons'] = this.reasons;
    return json;
  }

  /// Clones this instance of [ReportedRouteResponse] and returns a new one where some of the
  /// properties have changed.
  ReportedRouteResponse copyWith({
    String? routeId,
    String? name,
    String? ownerName,
    String? audience,
    String? hiddenBy,
    bool hiddenBySetToNull = false,
    int? reportCount,
    List<String>? reasons,
  }) => ReportedRouteResponse(
    routeId: routeId ?? this.routeId,
    name: name ?? this.name,
    ownerName: ownerName ?? this.ownerName,
    audience: audience ?? this.audience,
    hiddenBy: hiddenBySetToNull ? null : hiddenBy ?? this.hiddenBy,
    reportCount: reportCount ?? this.reportCount,
    reasons: reasons ?? this.reasons,
  );

  /// Returns a new [ReportedRouteResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportedRouteResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'routeId'), 'Required key "ReportedRouteResponse[routeId]" is missing from JSON.');
        assert(json[r'routeId'] != null, 'Required key "ReportedRouteResponse[routeId]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "ReportedRouteResponse[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "ReportedRouteResponse[name]" has a null value in JSON.');
        assert(json.containsKey(r'ownerName'), 'Required key "ReportedRouteResponse[ownerName]" is missing from JSON.');
        assert(json[r'ownerName'] != null, 'Required key "ReportedRouteResponse[ownerName]" has a null value in JSON.');
        assert(json.containsKey(r'audience'), 'Required key "ReportedRouteResponse[audience]" is missing from JSON.');
        assert(json[r'audience'] != null, 'Required key "ReportedRouteResponse[audience]" has a null value in JSON.');
        assert(json.containsKey(r'hiddenBy'), 'Required key "ReportedRouteResponse[hiddenBy]" is missing from JSON.');
        assert(json.containsKey(r'reportCount'), 'Required key "ReportedRouteResponse[reportCount]" is missing from JSON.');
        assert(json[r'reportCount'] != null, 'Required key "ReportedRouteResponse[reportCount]" has a null value in JSON.');
        assert(json.containsKey(r'reasons'), 'Required key "ReportedRouteResponse[reasons]" is missing from JSON.');
        assert(json[r'reasons'] != null, 'Required key "ReportedRouteResponse[reasons]" has a null value in JSON.');
        return true;
      }());

      return ReportedRouteResponse(
        routeId: mapValueOfType<String>(json, r'routeId')!,
        name: mapValueOfType<String>(json, r'name')!,
        ownerName: mapValueOfType<String>(json, r'ownerName')!,
        audience: mapValueOfType<String>(json, r'audience')!,
        hiddenBy: mapValueOfType<String>(json, r'hiddenBy'),
        reportCount: mapValueOfType<int>(json, r'reportCount')!,
        reasons: json[r'reasons'] is Iterable
            ? (json[r'reasons'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ReportedRouteResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportedRouteResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportedRouteResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportedRouteResponse> mapFromJson(dynamic json) {
    final map = <String, ReportedRouteResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportedRouteResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportedRouteResponse-objects as value to a dart map
  static Map<String, List<ReportedRouteResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportedRouteResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportedRouteResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'routeId',
    'name',
    'ownerName',
    'audience',
    'hiddenBy',
    'reportCount',
    'reasons',
  };
}

