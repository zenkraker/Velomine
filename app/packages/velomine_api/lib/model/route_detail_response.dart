//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteDetailResponse {
  /// Returns a new [RouteDetailResponse] instance.
  RouteDetailResponse({
    required this.id,
    required this.name,
    required this.description,
    required this.surface,
    required this.distanceM,
    required this.climbingM,
    required this.ownerId,
    required this.ownerName,
    required this.createdAt,
    required this.isMine,
    required this.isShared,
    required this.audience,
    required this.hiddenBy,
    this.latitude = const [],
    this.longitude = const [],
    this.elevation = const [],
    required this.clubRideCount,
    required this.estimatedTimeS,
    required this.estimateEffortPercent,
    required this.estimateRiderKg,
    required this.isLoop,
    this.riderTimeS = const Optional.absent(),
    this.riderTimeSource = const Optional.absent(),
  });

  final String id;

  final String name;

  final String? description;

  final String surface;

  final double distanceM;

  final double? climbingM;

  final String ownerId;

  final String ownerName;

  final DateTime createdAt;

  final bool isMine;

  final bool isShared;

  final String audience;

  final String? hiddenBy;

  final List<double> latitude;

  final List<double> longitude;

  final List<double>? elevation;

  final int clubRideCount;

  final double? estimatedTimeS;

  final int estimateEffortPercent;

  final int estimateRiderKg;

  final bool? isLoop;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> riderTimeS;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> riderTimeSource;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteDetailResponse &&
    other.id == id &&
    other.name == name &&
    other.description == description &&
    other.surface == surface &&
    other.distanceM == distanceM &&
    other.climbingM == climbingM &&
    other.ownerId == ownerId &&
    other.ownerName == ownerName &&
    other.createdAt == createdAt &&
    other.isMine == isMine &&
    other.isShared == isShared &&
    other.audience == audience &&
    other.hiddenBy == hiddenBy &&
    _deepEquality.equals(other.latitude, latitude) &&
    _deepEquality.equals(other.longitude, longitude) &&
    _deepEquality.equals(other.elevation, elevation) &&
    other.clubRideCount == clubRideCount &&
    other.estimatedTimeS == estimatedTimeS &&
    other.estimateEffortPercent == estimateEffortPercent &&
    other.estimateRiderKg == estimateRiderKg &&
    other.isLoop == isLoop &&
    other.riderTimeS == riderTimeS &&
    other.riderTimeSource == riderTimeSource;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (surface.hashCode) +
    (distanceM.hashCode) +
    (climbingM == null ? 0 : climbingM!.hashCode) +
    (ownerId.hashCode) +
    (ownerName.hashCode) +
    (createdAt.hashCode) +
    (isMine.hashCode) +
    (isShared.hashCode) +
    (audience.hashCode) +
    (hiddenBy == null ? 0 : hiddenBy!.hashCode) +
    (latitude.hashCode) +
    (longitude.hashCode) +
    (elevation == null ? 0 : elevation!.hashCode) +
    (clubRideCount.hashCode) +
    (estimatedTimeS == null ? 0 : estimatedTimeS!.hashCode) +
    (estimateEffortPercent.hashCode) +
    (estimateRiderKg.hashCode) +
    (isLoop == null ? 0 : isLoop!.hashCode) +
    (riderTimeS == null ? 0 : riderTimeS!.hashCode) +
    (riderTimeSource == null ? 0 : riderTimeSource!.hashCode);

  @override
  String toString() => 'RouteDetailResponse[id=$id, name=$name, description=$description, surface=$surface, distanceM=$distanceM, climbingM=$climbingM, ownerId=$ownerId, ownerName=$ownerName, createdAt=$createdAt, isMine=$isMine, isShared=$isShared, audience=$audience, hiddenBy=$hiddenBy, latitude=$latitude, longitude=$longitude, elevation=$elevation, clubRideCount=$clubRideCount, estimatedTimeS=$estimatedTimeS, estimateEffortPercent=$estimateEffortPercent, estimateRiderKg=$estimateRiderKg, isLoop=$isLoop, riderTimeS=$riderTimeS, riderTimeSource=$riderTimeSource]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
      json[r'surface'] = this.surface;
      json[r'distanceM'] = this.distanceM;
    if (this.climbingM != null) {
      json[r'climbingM'] = this.climbingM;
    } else {
      json[r'climbingM'] = null;
    }
      json[r'ownerId'] = this.ownerId;
      json[r'ownerName'] = this.ownerName;
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'isMine'] = this.isMine;
      json[r'isShared'] = this.isShared;
      json[r'audience'] = this.audience;
    if (this.hiddenBy != null) {
      json[r'hiddenBy'] = this.hiddenBy;
    } else {
      json[r'hiddenBy'] = null;
    }
      json[r'latitude'] = this.latitude;
      json[r'longitude'] = this.longitude;
    if (this.elevation != null) {
      json[r'elevation'] = this.elevation;
    } else {
      json[r'elevation'] = null;
    }
      json[r'clubRideCount'] = this.clubRideCount;
    if (this.estimatedTimeS != null) {
      json[r'estimatedTimeS'] = this.estimatedTimeS;
    } else {
      json[r'estimatedTimeS'] = null;
    }
      json[r'estimateEffortPercent'] = this.estimateEffortPercent;
      json[r'estimateRiderKg'] = this.estimateRiderKg;
    if (this.isLoop != null) {
      json[r'isLoop'] = this.isLoop;
    } else {
      json[r'isLoop'] = null;
    }
    if (this.riderTimeS.isPresent) {
      final value = this.riderTimeS.value;
      json[r'riderTimeS'] = value;
    }
    if (this.riderTimeSource.isPresent) {
      final value = this.riderTimeSource.value;
      json[r'riderTimeSource'] = value;
    }
    return json;
  }

  /// Clones this instance of [RouteDetailResponse] and returns a new one where some of the
  /// properties have changed.
  RouteDetailResponse copyWith({
    String? id,
    String? name,
    String? description,
    bool descriptionSetToNull = false,
    String? surface,
    double? distanceM,
    double? climbingM,
    bool climbingMSetToNull = false,
    String? ownerId,
    String? ownerName,
    DateTime? createdAt,
    bool? isMine,
    bool? isShared,
    String? audience,
    String? hiddenBy,
    bool hiddenBySetToNull = false,
    List<double>? latitude,
    List<double>? longitude,
    List<double>? elevation,
    bool elevationSetToNull = false,
    int? clubRideCount,
    double? estimatedTimeS,
    bool estimatedTimeSSetToNull = false,
    int? estimateEffortPercent,
    int? estimateRiderKg,
    bool? isLoop,
    bool isLoopSetToNull = false,
    Optional<double?>? riderTimeS,
    Optional<String?>? riderTimeSource,
  }) => RouteDetailResponse(
    id: id ?? this.id,
    name: name ?? this.name,
    description: descriptionSetToNull ? null : description ?? this.description,
    surface: surface ?? this.surface,
    distanceM: distanceM ?? this.distanceM,
    climbingM: climbingMSetToNull ? null : climbingM ?? this.climbingM,
    ownerId: ownerId ?? this.ownerId,
    ownerName: ownerName ?? this.ownerName,
    createdAt: createdAt ?? this.createdAt,
    isMine: isMine ?? this.isMine,
    isShared: isShared ?? this.isShared,
    audience: audience ?? this.audience,
    hiddenBy: hiddenBySetToNull ? null : hiddenBy ?? this.hiddenBy,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    elevation: elevationSetToNull ? null : elevation ?? this.elevation,
    clubRideCount: clubRideCount ?? this.clubRideCount,
    estimatedTimeS: estimatedTimeSSetToNull ? null : estimatedTimeS ?? this.estimatedTimeS,
    estimateEffortPercent: estimateEffortPercent ?? this.estimateEffortPercent,
    estimateRiderKg: estimateRiderKg ?? this.estimateRiderKg,
    isLoop: isLoopSetToNull ? null : isLoop ?? this.isLoop,
    riderTimeS: riderTimeS ?? this.riderTimeS,
    riderTimeSource: riderTimeSource ?? this.riderTimeSource,
  );

  /// Returns a new [RouteDetailResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteDetailResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "RouteDetailResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RouteDetailResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RouteDetailResponse[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RouteDetailResponse[name]" has a null value in JSON.');
        assert(json.containsKey(r'description'), 'Required key "RouteDetailResponse[description]" is missing from JSON.');
        assert(json.containsKey(r'surface'), 'Required key "RouteDetailResponse[surface]" is missing from JSON.');
        assert(json[r'surface'] != null, 'Required key "RouteDetailResponse[surface]" has a null value in JSON.');
        assert(json.containsKey(r'distanceM'), 'Required key "RouteDetailResponse[distanceM]" is missing from JSON.');
        assert(json[r'distanceM'] != null, 'Required key "RouteDetailResponse[distanceM]" has a null value in JSON.');
        assert(json.containsKey(r'climbingM'), 'Required key "RouteDetailResponse[climbingM]" is missing from JSON.');
        assert(json.containsKey(r'ownerId'), 'Required key "RouteDetailResponse[ownerId]" is missing from JSON.');
        assert(json[r'ownerId'] != null, 'Required key "RouteDetailResponse[ownerId]" has a null value in JSON.');
        assert(json.containsKey(r'ownerName'), 'Required key "RouteDetailResponse[ownerName]" is missing from JSON.');
        assert(json[r'ownerName'] != null, 'Required key "RouteDetailResponse[ownerName]" has a null value in JSON.');
        assert(json.containsKey(r'createdAt'), 'Required key "RouteDetailResponse[createdAt]" is missing from JSON.');
        assert(json[r'createdAt'] != null, 'Required key "RouteDetailResponse[createdAt]" has a null value in JSON.');
        assert(json.containsKey(r'isMine'), 'Required key "RouteDetailResponse[isMine]" is missing from JSON.');
        assert(json[r'isMine'] != null, 'Required key "RouteDetailResponse[isMine]" has a null value in JSON.');
        assert(json.containsKey(r'isShared'), 'Required key "RouteDetailResponse[isShared]" is missing from JSON.');
        assert(json[r'isShared'] != null, 'Required key "RouteDetailResponse[isShared]" has a null value in JSON.');
        assert(json.containsKey(r'audience'), 'Required key "RouteDetailResponse[audience]" is missing from JSON.');
        assert(json[r'audience'] != null, 'Required key "RouteDetailResponse[audience]" has a null value in JSON.');
        assert(json.containsKey(r'hiddenBy'), 'Required key "RouteDetailResponse[hiddenBy]" is missing from JSON.');
        assert(json.containsKey(r'latitude'), 'Required key "RouteDetailResponse[latitude]" is missing from JSON.');
        assert(json[r'latitude'] != null, 'Required key "RouteDetailResponse[latitude]" has a null value in JSON.');
        assert(json.containsKey(r'longitude'), 'Required key "RouteDetailResponse[longitude]" is missing from JSON.');
        assert(json[r'longitude'] != null, 'Required key "RouteDetailResponse[longitude]" has a null value in JSON.');
        assert(json.containsKey(r'elevation'), 'Required key "RouteDetailResponse[elevation]" is missing from JSON.');
        assert(json.containsKey(r'clubRideCount'), 'Required key "RouteDetailResponse[clubRideCount]" is missing from JSON.');
        assert(json[r'clubRideCount'] != null, 'Required key "RouteDetailResponse[clubRideCount]" has a null value in JSON.');
        assert(json.containsKey(r'estimatedTimeS'), 'Required key "RouteDetailResponse[estimatedTimeS]" is missing from JSON.');
        assert(json.containsKey(r'estimateEffortPercent'), 'Required key "RouteDetailResponse[estimateEffortPercent]" is missing from JSON.');
        assert(json[r'estimateEffortPercent'] != null, 'Required key "RouteDetailResponse[estimateEffortPercent]" has a null value in JSON.');
        assert(json.containsKey(r'estimateRiderKg'), 'Required key "RouteDetailResponse[estimateRiderKg]" is missing from JSON.');
        assert(json[r'estimateRiderKg'] != null, 'Required key "RouteDetailResponse[estimateRiderKg]" has a null value in JSON.');
        assert(json.containsKey(r'isLoop'), 'Required key "RouteDetailResponse[isLoop]" is missing from JSON.');
        return true;
      }());

      return RouteDetailResponse(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        description: mapValueOfType<String>(json, r'description'),
        surface: mapValueOfType<String>(json, r'surface')!,
        distanceM: mapValueOfType<double>(json, r'distanceM')!,
        climbingM: mapValueOfType<double>(json, r'climbingM'),
        ownerId: mapValueOfType<String>(json, r'ownerId')!,
        ownerName: mapValueOfType<String>(json, r'ownerName')!,
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        isMine: mapValueOfType<bool>(json, r'isMine')!,
        isShared: mapValueOfType<bool>(json, r'isShared')!,
        audience: mapValueOfType<String>(json, r'audience')!,
        hiddenBy: mapValueOfType<String>(json, r'hiddenBy'),
        latitude: json[r'latitude'] is Iterable
            ? (json[r'latitude'] as Iterable).map((e) => (e as num).toDouble()).toList(growable: false)
            : const [],
        longitude: json[r'longitude'] is Iterable
            ? (json[r'longitude'] as Iterable).map((e) => (e as num).toDouble()).toList(growable: false)
            : const [],
        elevation: json[r'elevation'] is Iterable
            ? (json[r'elevation'] as Iterable).map((e) => (e as num).toDouble()).toList(growable: false)
            : const [],
        clubRideCount: mapValueOfType<int>(json, r'clubRideCount')!,
        estimatedTimeS: mapValueOfType<double>(json, r'estimatedTimeS'),
        estimateEffortPercent: mapValueOfType<int>(json, r'estimateEffortPercent')!,
        estimateRiderKg: mapValueOfType<int>(json, r'estimateRiderKg')!,
        isLoop: mapValueOfType<bool>(json, r'isLoop'),
        riderTimeS: json.containsKey(r'riderTimeS') ? Optional.present(mapValueOfType<double>(json, r'riderTimeS')) : const Optional.absent(),
        riderTimeSource: json.containsKey(r'riderTimeSource') ? Optional.present(mapValueOfType<String>(json, r'riderTimeSource')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<RouteDetailResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteDetailResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteDetailResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteDetailResponse> mapFromJson(dynamic json) {
    final map = <String, RouteDetailResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteDetailResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteDetailResponse-objects as value to a dart map
  static Map<String, List<RouteDetailResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteDetailResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteDetailResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'description',
    'surface',
    'distanceM',
    'climbingM',
    'ownerId',
    'ownerName',
    'createdAt',
    'isMine',
    'isShared',
    'audience',
    'hiddenBy',
    'latitude',
    'longitude',
    'elevation',
    'clubRideCount',
    'estimatedTimeS',
    'estimateEffortPercent',
    'estimateRiderKg',
    'isLoop',
  };
}

