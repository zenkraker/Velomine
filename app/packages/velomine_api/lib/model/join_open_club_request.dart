//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class JoinOpenClubRequest {
  /// Returns a new [JoinOpenClubRequest] instance.
  JoinOpenClubRequest({
    required this.clubId,
  });

  final String clubId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is JoinOpenClubRequest &&
    other.clubId == clubId;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (clubId.hashCode);

  @override
  String toString() => 'JoinOpenClubRequest[clubId=$clubId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'clubId'] = this.clubId;
    return json;
  }

  /// Clones this instance of [JoinOpenClubRequest] and returns a new one where some of the
  /// properties have changed.
  JoinOpenClubRequest copyWith({
    String? clubId,
  }) => JoinOpenClubRequest(
    clubId: clubId ?? this.clubId,
  );

  /// Returns a new [JoinOpenClubRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static JoinOpenClubRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'clubId'), 'Required key "JoinOpenClubRequest[clubId]" is missing from JSON.');
        assert(json[r'clubId'] != null, 'Required key "JoinOpenClubRequest[clubId]" has a null value in JSON.');
        return true;
      }());

      return JoinOpenClubRequest(
        clubId: mapValueOfType<String>(json, r'clubId')!,
      );
    }
    return null;
  }

  static List<JoinOpenClubRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <JoinOpenClubRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = JoinOpenClubRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, JoinOpenClubRequest> mapFromJson(dynamic json) {
    final map = <String, JoinOpenClubRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = JoinOpenClubRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of JoinOpenClubRequest-objects as value to a dart map
  static Map<String, List<JoinOpenClubRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<JoinOpenClubRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = JoinOpenClubRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'clubId',
  };
}

