//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NearbyClubResponse {
  /// Returns a new [NearbyClubResponse] instance.
  NearbyClubResponse({
    required this.id,
    required this.name,
    required this.memberCount,
    required this.distanceKm,
    required this.homeBase,
    required this.discipline,
    required this.ridesPerWeek,
    required this.joinPolicy,
  });

  final String id;

  final String name;

  final int memberCount;

  final double distanceKm;

  final String? homeBase;

  final String? discipline;

  final double ridesPerWeek;

  final String joinPolicy;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NearbyClubResponse &&
    other.id == id &&
    other.name == name &&
    other.memberCount == memberCount &&
    other.distanceKm == distanceKm &&
    other.homeBase == homeBase &&
    other.discipline == discipline &&
    other.ridesPerWeek == ridesPerWeek &&
    other.joinPolicy == joinPolicy;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (memberCount.hashCode) +
    (distanceKm.hashCode) +
    (homeBase == null ? 0 : homeBase!.hashCode) +
    (discipline == null ? 0 : discipline!.hashCode) +
    (ridesPerWeek.hashCode) +
    (joinPolicy.hashCode);

  @override
  String toString() => 'NearbyClubResponse[id=$id, name=$name, memberCount=$memberCount, distanceKm=$distanceKm, homeBase=$homeBase, discipline=$discipline, ridesPerWeek=$ridesPerWeek, joinPolicy=$joinPolicy]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'memberCount'] = this.memberCount;
      json[r'distanceKm'] = this.distanceKm;
    if (this.homeBase != null) {
      json[r'homeBase'] = this.homeBase;
    } else {
      json[r'homeBase'] = null;
    }
    if (this.discipline != null) {
      json[r'discipline'] = this.discipline;
    } else {
      json[r'discipline'] = null;
    }
      json[r'ridesPerWeek'] = this.ridesPerWeek;
      json[r'joinPolicy'] = this.joinPolicy;
    return json;
  }

  /// Clones this instance of [NearbyClubResponse] and returns a new one where some of the
  /// properties have changed.
  NearbyClubResponse copyWith({
    String? id,
    String? name,
    int? memberCount,
    double? distanceKm,
    String? homeBase,
    bool homeBaseSetToNull = false,
    String? discipline,
    bool disciplineSetToNull = false,
    double? ridesPerWeek,
    String? joinPolicy,
  }) => NearbyClubResponse(
    id: id ?? this.id,
    name: name ?? this.name,
    memberCount: memberCount ?? this.memberCount,
    distanceKm: distanceKm ?? this.distanceKm,
    homeBase: homeBaseSetToNull ? null : homeBase ?? this.homeBase,
    discipline: disciplineSetToNull ? null : discipline ?? this.discipline,
    ridesPerWeek: ridesPerWeek ?? this.ridesPerWeek,
    joinPolicy: joinPolicy ?? this.joinPolicy,
  );

  /// Returns a new [NearbyClubResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NearbyClubResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "NearbyClubResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "NearbyClubResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "NearbyClubResponse[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "NearbyClubResponse[name]" has a null value in JSON.');
        assert(json.containsKey(r'memberCount'), 'Required key "NearbyClubResponse[memberCount]" is missing from JSON.');
        assert(json[r'memberCount'] != null, 'Required key "NearbyClubResponse[memberCount]" has a null value in JSON.');
        assert(json.containsKey(r'distanceKm'), 'Required key "NearbyClubResponse[distanceKm]" is missing from JSON.');
        assert(json[r'distanceKm'] != null, 'Required key "NearbyClubResponse[distanceKm]" has a null value in JSON.');
        assert(json.containsKey(r'homeBase'), 'Required key "NearbyClubResponse[homeBase]" is missing from JSON.');
        assert(json.containsKey(r'discipline'), 'Required key "NearbyClubResponse[discipline]" is missing from JSON.');
        assert(json.containsKey(r'ridesPerWeek'), 'Required key "NearbyClubResponse[ridesPerWeek]" is missing from JSON.');
        assert(json[r'ridesPerWeek'] != null, 'Required key "NearbyClubResponse[ridesPerWeek]" has a null value in JSON.');
        assert(json.containsKey(r'joinPolicy'), 'Required key "NearbyClubResponse[joinPolicy]" is missing from JSON.');
        assert(json[r'joinPolicy'] != null, 'Required key "NearbyClubResponse[joinPolicy]" has a null value in JSON.');
        return true;
      }());

      return NearbyClubResponse(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        memberCount: mapValueOfType<int>(json, r'memberCount')!,
        distanceKm: mapValueOfType<double>(json, r'distanceKm')!,
        homeBase: mapValueOfType<String>(json, r'homeBase'),
        discipline: mapValueOfType<String>(json, r'discipline'),
        ridesPerWeek: mapValueOfType<double>(json, r'ridesPerWeek')!,
        joinPolicy: mapValueOfType<String>(json, r'joinPolicy')!,
      );
    }
    return null;
  }

  static List<NearbyClubResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NearbyClubResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NearbyClubResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NearbyClubResponse> mapFromJson(dynamic json) {
    final map = <String, NearbyClubResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NearbyClubResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NearbyClubResponse-objects as value to a dart map
  static Map<String, List<NearbyClubResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NearbyClubResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NearbyClubResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'memberCount',
    'distanceKm',
    'homeBase',
    'discipline',
    'ridesPerWeek',
    'joinPolicy',
  };
}

