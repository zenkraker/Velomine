//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class UpdateClubDetailsRequest {
  /// Returns a new [UpdateClubDetailsRequest] instance.
  UpdateClubDetailsRequest({
    this.homeBase = const Optional.absent(),
    this.primaryDiscipline = const Optional.absent(),
    required this.joinPolicy,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> homeBase;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> primaryDiscipline;

  final String joinPolicy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is UpdateClubDetailsRequest &&
    other.homeBase == homeBase &&
    other.primaryDiscipline == primaryDiscipline &&
    other.joinPolicy == joinPolicy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (homeBase == null ? 0 : homeBase!.hashCode) +
    (primaryDiscipline == null ? 0 : primaryDiscipline!.hashCode) +
    (joinPolicy.hashCode);

  @override
  String toString() => 'UpdateClubDetailsRequest[homeBase=$homeBase, primaryDiscipline=$primaryDiscipline, joinPolicy=$joinPolicy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.homeBase.isPresent) {
      final value = this.homeBase.value;
      json[r'homeBase'] = value;
    }
    if (this.primaryDiscipline.isPresent) {
      final value = this.primaryDiscipline.value;
      json[r'primaryDiscipline'] = value;
    }
      json[r'joinPolicy'] = this.joinPolicy;
    return json;
  }

  /// Clones this instance of [UpdateClubDetailsRequest] and returns a new one where some of the
  /// properties have changed.
  UpdateClubDetailsRequest copyWith({
    Optional<String?>? homeBase,
    Optional<String?>? primaryDiscipline,
    String? joinPolicy,
  }) => UpdateClubDetailsRequest(
    homeBase: homeBase ?? this.homeBase,
    primaryDiscipline: primaryDiscipline ?? this.primaryDiscipline,
    joinPolicy: joinPolicy ?? this.joinPolicy,
  );

  /// Returns a new [UpdateClubDetailsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static UpdateClubDetailsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'joinPolicy'), 'Required key "UpdateClubDetailsRequest[joinPolicy]" is missing from JSON.');
        assert(json[r'joinPolicy'] != null, 'Required key "UpdateClubDetailsRequest[joinPolicy]" has a null value in JSON.');
        return true;
      }());

      return UpdateClubDetailsRequest(
        homeBase: json.containsKey(r'homeBase') ? Optional.present(mapValueOfType<String>(json, r'homeBase')) : const Optional.absent(),
        primaryDiscipline: json.containsKey(r'primaryDiscipline') ? Optional.present(mapValueOfType<String>(json, r'primaryDiscipline')) : const Optional.absent(),
        joinPolicy: mapValueOfType<String>(json, r'joinPolicy')!,
      );
    }
    return null;
  }

  static List<UpdateClubDetailsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <UpdateClubDetailsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = UpdateClubDetailsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, UpdateClubDetailsRequest> mapFromJson(dynamic json) {
    final map = <String, UpdateClubDetailsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = UpdateClubDetailsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of UpdateClubDetailsRequest-objects as value to a dart map
  static Map<String, List<UpdateClubDetailsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<UpdateClubDetailsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = UpdateClubDetailsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'joinPolicy',
  };
}

