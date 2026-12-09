//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class StartClubRequest {
  /// Returns a new [StartClubRequest] instance.
  StartClubRequest({
    required this.name,
    this.latitude = const Optional.absent(),
    this.longitude = const Optional.absent(),
    required this.isDiscoverable,
    this.homeBase = const Optional.absent(),
    this.primaryDiscipline = const Optional.absent(),
    this.joinPolicy = const Optional.absent(),
  });

  final String name;

  /// Minimum value: -90
  /// Maximum value: 90
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> latitude;

  /// Minimum value: -180
  /// Maximum value: 180
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> longitude;

  final bool isDiscoverable;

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

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> joinPolicy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is StartClubRequest &&
    other.name == name &&
    other.latitude == latitude &&
    other.longitude == longitude &&
    other.isDiscoverable == isDiscoverable &&
    other.homeBase == homeBase &&
    other.primaryDiscipline == primaryDiscipline &&
    other.joinPolicy == joinPolicy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (name.hashCode) +
    (latitude == null ? 0 : latitude!.hashCode) +
    (longitude == null ? 0 : longitude!.hashCode) +
    (isDiscoverable.hashCode) +
    (homeBase == null ? 0 : homeBase!.hashCode) +
    (primaryDiscipline == null ? 0 : primaryDiscipline!.hashCode) +
    (joinPolicy == null ? 0 : joinPolicy!.hashCode);

  @override
  String toString() => 'StartClubRequest[name=$name, latitude=$latitude, longitude=$longitude, isDiscoverable=$isDiscoverable, homeBase=$homeBase, primaryDiscipline=$primaryDiscipline, joinPolicy=$joinPolicy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'name'] = this.name;
    if (this.latitude.isPresent) {
      final value = this.latitude.value;
      json[r'latitude'] = value;
    }
    if (this.longitude.isPresent) {
      final value = this.longitude.value;
      json[r'longitude'] = value;
    }
      json[r'isDiscoverable'] = this.isDiscoverable;
    if (this.homeBase.isPresent) {
      final value = this.homeBase.value;
      json[r'homeBase'] = value;
    }
    if (this.primaryDiscipline.isPresent) {
      final value = this.primaryDiscipline.value;
      json[r'primaryDiscipline'] = value;
    }
    if (this.joinPolicy.isPresent) {
      final value = this.joinPolicy.value;
      json[r'joinPolicy'] = value;
    }
    return json;
  }

  /// Clones this instance of [StartClubRequest] and returns a new one where some of the
  /// properties have changed.
  StartClubRequest copyWith({
    String? name,
    Optional<double?>? latitude,
    Optional<double?>? longitude,
    bool? isDiscoverable,
    Optional<String?>? homeBase,
    Optional<String?>? primaryDiscipline,
    Optional<String?>? joinPolicy,
  }) => StartClubRequest(
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isDiscoverable: isDiscoverable ?? this.isDiscoverable,
    homeBase: homeBase ?? this.homeBase,
    primaryDiscipline: primaryDiscipline ?? this.primaryDiscipline,
    joinPolicy: joinPolicy ?? this.joinPolicy,
  );

  /// Returns a new [StartClubRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static StartClubRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'name'), 'Required key "StartClubRequest[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "StartClubRequest[name]" has a null value in JSON.');
        assert(json.containsKey(r'isDiscoverable'), 'Required key "StartClubRequest[isDiscoverable]" is missing from JSON.');
        assert(json[r'isDiscoverable'] != null, 'Required key "StartClubRequest[isDiscoverable]" has a null value in JSON.');
        return true;
      }());

      return StartClubRequest(
        name: mapValueOfType<String>(json, r'name')!,
        latitude: json.containsKey(r'latitude') ? Optional.present(mapValueOfType<double>(json, r'latitude')) : const Optional.absent(),
        longitude: json.containsKey(r'longitude') ? Optional.present(mapValueOfType<double>(json, r'longitude')) : const Optional.absent(),
        isDiscoverable: mapValueOfType<bool>(json, r'isDiscoverable')!,
        homeBase: json.containsKey(r'homeBase') ? Optional.present(mapValueOfType<String>(json, r'homeBase')) : const Optional.absent(),
        primaryDiscipline: json.containsKey(r'primaryDiscipline') ? Optional.present(mapValueOfType<String>(json, r'primaryDiscipline')) : const Optional.absent(),
        joinPolicy: json.containsKey(r'joinPolicy') ? Optional.present(mapValueOfType<String>(json, r'joinPolicy')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<StartClubRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <StartClubRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = StartClubRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, StartClubRequest> mapFromJson(dynamic json) {
    final map = <String, StartClubRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = StartClubRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of StartClubRequest-objects as value to a dart map
  static Map<String, List<StartClubRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<StartClubRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = StartClubRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'name',
    'isDiscoverable',
  };
}

