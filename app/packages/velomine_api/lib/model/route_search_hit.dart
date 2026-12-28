//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RouteSearchHit {
  /// Returns a new [RouteSearchHit] instance.
  RouteSearchHit({
    required this.id,
    required this.name,
    required this.surface,
    required this.distanceM,
    required this.climbingM,
    required this.ownerName,
    required this.isMine,
    required this.audience,
    required this.startLatitude,
    required this.startLongitude,
    this.latitude = const [],
    this.longitude = const [],
    required this.estimatedTimeS,
    required this.effortWatts,
    required this.isReferenceEstimate,
    required this.isEasy,
    this.estimateSource = const Optional.absent(),
  });

  final String id;

  final String name;

  final String surface;

  final double distanceM;

  final double? climbingM;

  final String ownerName;

  final bool isMine;

  final String audience;

  final double startLatitude;

  final double startLongitude;

  final List<double> latitude;

  final List<double> longitude;

  final double? estimatedTimeS;

  final int effortWatts;

  final bool isReferenceEstimate;

  final bool? isEasy;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> estimateSource;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RouteSearchHit &&
    other.id == id &&
    other.name == name &&
    other.surface == surface &&
    other.distanceM == distanceM &&
    other.climbingM == climbingM &&
    other.ownerName == ownerName &&
    other.isMine == isMine &&
    other.audience == audience &&
    other.startLatitude == startLatitude &&
    other.startLongitude == startLongitude &&
    _deepEquality.equals(other.latitude, latitude) &&
    _deepEquality.equals(other.longitude, longitude) &&
    other.estimatedTimeS == estimatedTimeS &&
    other.effortWatts == effortWatts &&
    other.isReferenceEstimate == isReferenceEstimate &&
    other.isEasy == isEasy &&
    other.estimateSource == estimateSource;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (surface.hashCode) +
    (distanceM.hashCode) +
    (climbingM == null ? 0 : climbingM!.hashCode) +
    (ownerName.hashCode) +
    (isMine.hashCode) +
    (audience.hashCode) +
    (startLatitude.hashCode) +
    (startLongitude.hashCode) +
    (latitude.hashCode) +
    (longitude.hashCode) +
    (estimatedTimeS == null ? 0 : estimatedTimeS!.hashCode) +
    (effortWatts.hashCode) +
    (isReferenceEstimate.hashCode) +
    (isEasy == null ? 0 : isEasy!.hashCode) +
    (estimateSource == null ? 0 : estimateSource!.hashCode);

  @override
  String toString() => 'RouteSearchHit[id=$id, name=$name, surface=$surface, distanceM=$distanceM, climbingM=$climbingM, ownerName=$ownerName, isMine=$isMine, audience=$audience, startLatitude=$startLatitude, startLongitude=$startLongitude, latitude=$latitude, longitude=$longitude, estimatedTimeS=$estimatedTimeS, effortWatts=$effortWatts, isReferenceEstimate=$isReferenceEstimate, isEasy=$isEasy, estimateSource=$estimateSource]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'surface'] = this.surface;
      json[r'distanceM'] = this.distanceM;
    if (this.climbingM != null) {
      json[r'climbingM'] = this.climbingM;
    } else {
      json[r'climbingM'] = null;
    }
      json[r'ownerName'] = this.ownerName;
      json[r'isMine'] = this.isMine;
      json[r'audience'] = this.audience;
      json[r'startLatitude'] = this.startLatitude;
      json[r'startLongitude'] = this.startLongitude;
      json[r'latitude'] = this.latitude;
      json[r'longitude'] = this.longitude;
    if (this.estimatedTimeS != null) {
      json[r'estimatedTimeS'] = this.estimatedTimeS;
    } else {
      json[r'estimatedTimeS'] = null;
    }
      json[r'effortWatts'] = this.effortWatts;
      json[r'isReferenceEstimate'] = this.isReferenceEstimate;
    if (this.isEasy != null) {
      json[r'isEasy'] = this.isEasy;
    } else {
      json[r'isEasy'] = null;
    }
    if (this.estimateSource.isPresent) {
      final value = this.estimateSource.value;
      json[r'estimateSource'] = value;
    }
    return json;
  }

  /// Clones this instance of [RouteSearchHit] and returns a new one where some of the
  /// properties have changed.
  RouteSearchHit copyWith({
    String? id,
    String? name,
    String? surface,
    double? distanceM,
    double? climbingM,
    bool climbingMSetToNull = false,
    String? ownerName,
    bool? isMine,
    String? audience,
    double? startLatitude,
    double? startLongitude,
    List<double>? latitude,
    List<double>? longitude,
    double? estimatedTimeS,
    bool estimatedTimeSSetToNull = false,
    int? effortWatts,
    bool? isReferenceEstimate,
    bool? isEasy,
    bool isEasySetToNull = false,
    Optional<String?>? estimateSource,
  }) => RouteSearchHit(
    id: id ?? this.id,
    name: name ?? this.name,
    surface: surface ?? this.surface,
    distanceM: distanceM ?? this.distanceM,
    climbingM: climbingMSetToNull ? null : climbingM ?? this.climbingM,
    ownerName: ownerName ?? this.ownerName,
    isMine: isMine ?? this.isMine,
    audience: audience ?? this.audience,
    startLatitude: startLatitude ?? this.startLatitude,
    startLongitude: startLongitude ?? this.startLongitude,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    estimatedTimeS: estimatedTimeSSetToNull ? null : estimatedTimeS ?? this.estimatedTimeS,
    effortWatts: effortWatts ?? this.effortWatts,
    isReferenceEstimate: isReferenceEstimate ?? this.isReferenceEstimate,
    isEasy: isEasySetToNull ? null : isEasy ?? this.isEasy,
    estimateSource: estimateSource ?? this.estimateSource,
  );

  /// Returns a new [RouteSearchHit] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RouteSearchHit? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "RouteSearchHit[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RouteSearchHit[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "RouteSearchHit[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "RouteSearchHit[name]" has a null value in JSON.');
        assert(json.containsKey(r'surface'), 'Required key "RouteSearchHit[surface]" is missing from JSON.');
        assert(json[r'surface'] != null, 'Required key "RouteSearchHit[surface]" has a null value in JSON.');
        assert(json.containsKey(r'distanceM'), 'Required key "RouteSearchHit[distanceM]" is missing from JSON.');
        assert(json[r'distanceM'] != null, 'Required key "RouteSearchHit[distanceM]" has a null value in JSON.');
        assert(json.containsKey(r'climbingM'), 'Required key "RouteSearchHit[climbingM]" is missing from JSON.');
        assert(json.containsKey(r'ownerName'), 'Required key "RouteSearchHit[ownerName]" is missing from JSON.');
        assert(json[r'ownerName'] != null, 'Required key "RouteSearchHit[ownerName]" has a null value in JSON.');
        assert(json.containsKey(r'isMine'), 'Required key "RouteSearchHit[isMine]" is missing from JSON.');
        assert(json[r'isMine'] != null, 'Required key "RouteSearchHit[isMine]" has a null value in JSON.');
        assert(json.containsKey(r'audience'), 'Required key "RouteSearchHit[audience]" is missing from JSON.');
        assert(json[r'audience'] != null, 'Required key "RouteSearchHit[audience]" has a null value in JSON.');
        assert(json.containsKey(r'startLatitude'), 'Required key "RouteSearchHit[startLatitude]" is missing from JSON.');
        assert(json[r'startLatitude'] != null, 'Required key "RouteSearchHit[startLatitude]" has a null value in JSON.');
        assert(json.containsKey(r'startLongitude'), 'Required key "RouteSearchHit[startLongitude]" is missing from JSON.');
        assert(json[r'startLongitude'] != null, 'Required key "RouteSearchHit[startLongitude]" has a null value in JSON.');
        assert(json.containsKey(r'latitude'), 'Required key "RouteSearchHit[latitude]" is missing from JSON.');
        assert(json[r'latitude'] != null, 'Required key "RouteSearchHit[latitude]" has a null value in JSON.');
        assert(json.containsKey(r'longitude'), 'Required key "RouteSearchHit[longitude]" is missing from JSON.');
        assert(json[r'longitude'] != null, 'Required key "RouteSearchHit[longitude]" has a null value in JSON.');
        assert(json.containsKey(r'estimatedTimeS'), 'Required key "RouteSearchHit[estimatedTimeS]" is missing from JSON.');
        assert(json.containsKey(r'effortWatts'), 'Required key "RouteSearchHit[effortWatts]" is missing from JSON.');
        assert(json[r'effortWatts'] != null, 'Required key "RouteSearchHit[effortWatts]" has a null value in JSON.');
        assert(json.containsKey(r'isReferenceEstimate'), 'Required key "RouteSearchHit[isReferenceEstimate]" is missing from JSON.');
        assert(json[r'isReferenceEstimate'] != null, 'Required key "RouteSearchHit[isReferenceEstimate]" has a null value in JSON.');
        assert(json.containsKey(r'isEasy'), 'Required key "RouteSearchHit[isEasy]" is missing from JSON.');
        return true;
      }());

      return RouteSearchHit(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        surface: mapValueOfType<String>(json, r'surface')!,
        distanceM: mapValueOfType<double>(json, r'distanceM')!,
        climbingM: mapValueOfType<double>(json, r'climbingM'),
        ownerName: mapValueOfType<String>(json, r'ownerName')!,
        isMine: mapValueOfType<bool>(json, r'isMine')!,
        audience: mapValueOfType<String>(json, r'audience')!,
        startLatitude: mapValueOfType<double>(json, r'startLatitude')!,
        startLongitude: mapValueOfType<double>(json, r'startLongitude')!,
        latitude: json[r'latitude'] is Iterable
            ? (json[r'latitude'] as Iterable).map((e) => (e as num).toDouble()).toList(growable: false)
            : const [],
        longitude: json[r'longitude'] is Iterable
            ? (json[r'longitude'] as Iterable).map((e) => (e as num).toDouble()).toList(growable: false)
            : const [],
        estimatedTimeS: mapValueOfType<double>(json, r'estimatedTimeS'),
        effortWatts: mapValueOfType<int>(json, r'effortWatts')!,
        isReferenceEstimate: mapValueOfType<bool>(json, r'isReferenceEstimate')!,
        isEasy: mapValueOfType<bool>(json, r'isEasy'),
        estimateSource: json.containsKey(r'estimateSource') ? Optional.present(mapValueOfType<String>(json, r'estimateSource')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<RouteSearchHit> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RouteSearchHit>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RouteSearchHit.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RouteSearchHit> mapFromJson(dynamic json) {
    final map = <String, RouteSearchHit>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RouteSearchHit.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RouteSearchHit-objects as value to a dart map
  static Map<String, List<RouteSearchHit>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RouteSearchHit>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RouteSearchHit.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'surface',
    'distanceM',
    'climbingM',
    'ownerName',
    'isMine',
    'audience',
    'startLatitude',
    'startLongitude',
    'latitude',
    'longitude',
    'estimatedTimeS',
    'effortWatts',
    'isReferenceEstimate',
    'isEasy',
  };
}

