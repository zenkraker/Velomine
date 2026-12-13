//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class EventResponse {
  /// Returns a new [EventResponse] instance.
  EventResponse({
    required this.id,
    required this.name,
    required this.date,
    required this.kind,
    required this.distanceM,
    required this.elevationGainM,
    required this.notes,
    required this.rideId,
    required this.createdAt,
    required this.prepare,
    required this.routeId,
    required this.longestClimbM,
    required this.expectedTimeS,
    required this.expectedTimeSource,
    required this.preparationStart,
    required this.preparationWeeks,
    required this.preparationWeek,
    required this.shareDonePercent,
    required this.shareDoneSource,
    required this.steersPlan,
    this.aimWeeklyMinutes = const Optional.absent(),
    this.aimLongRideMinutes = const Optional.absent(),
  });

  final String id;

  final String name;

  final DateTime date;

  final String kind;

  final double? distanceM;

  final double? elevationGainM;

  final String? notes;

  final String? rideId;

  final DateTime createdAt;

  final bool prepare;

  final String? routeId;

  final double? longestClimbM;

  final double? expectedTimeS;

  final String? expectedTimeSource;

  final DateTime? preparationStart;

  final int? preparationWeeks;

  final int? preparationWeek;

  final int? shareDonePercent;

  final String? shareDoneSource;

  final bool steersPlan;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> aimWeeklyMinutes;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> aimLongRideMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is EventResponse &&
    other.id == id &&
    other.name == name &&
    other.date == date &&
    other.kind == kind &&
    other.distanceM == distanceM &&
    other.elevationGainM == elevationGainM &&
    other.notes == notes &&
    other.rideId == rideId &&
    other.createdAt == createdAt &&
    other.prepare == prepare &&
    other.routeId == routeId &&
    other.longestClimbM == longestClimbM &&
    other.expectedTimeS == expectedTimeS &&
    other.expectedTimeSource == expectedTimeSource &&
    other.preparationStart == preparationStart &&
    other.preparationWeeks == preparationWeeks &&
    other.preparationWeek == preparationWeek &&
    other.shareDonePercent == shareDonePercent &&
    other.shareDoneSource == shareDoneSource &&
    other.steersPlan == steersPlan &&
    other.aimWeeklyMinutes == aimWeeklyMinutes &&
    other.aimLongRideMinutes == aimLongRideMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (date.hashCode) +
    (kind.hashCode) +
    (distanceM == null ? 0 : distanceM!.hashCode) +
    (elevationGainM == null ? 0 : elevationGainM!.hashCode) +
    (notes == null ? 0 : notes!.hashCode) +
    (rideId == null ? 0 : rideId!.hashCode) +
    (createdAt.hashCode) +
    (prepare.hashCode) +
    (routeId == null ? 0 : routeId!.hashCode) +
    (longestClimbM == null ? 0 : longestClimbM!.hashCode) +
    (expectedTimeS == null ? 0 : expectedTimeS!.hashCode) +
    (expectedTimeSource == null ? 0 : expectedTimeSource!.hashCode) +
    (preparationStart == null ? 0 : preparationStart!.hashCode) +
    (preparationWeeks == null ? 0 : preparationWeeks!.hashCode) +
    (preparationWeek == null ? 0 : preparationWeek!.hashCode) +
    (shareDonePercent == null ? 0 : shareDonePercent!.hashCode) +
    (shareDoneSource == null ? 0 : shareDoneSource!.hashCode) +
    (steersPlan.hashCode) +
    (aimWeeklyMinutes == null ? 0 : aimWeeklyMinutes!.hashCode) +
    (aimLongRideMinutes == null ? 0 : aimLongRideMinutes!.hashCode);

  @override
  String toString() => 'EventResponse[id=$id, name=$name, date=$date, kind=$kind, distanceM=$distanceM, elevationGainM=$elevationGainM, notes=$notes, rideId=$rideId, createdAt=$createdAt, prepare=$prepare, routeId=$routeId, longestClimbM=$longestClimbM, expectedTimeS=$expectedTimeS, expectedTimeSource=$expectedTimeSource, preparationStart=$preparationStart, preparationWeeks=$preparationWeeks, preparationWeek=$preparationWeek, shareDonePercent=$shareDonePercent, shareDoneSource=$shareDoneSource, steersPlan=$steersPlan, aimWeeklyMinutes=$aimWeeklyMinutes, aimLongRideMinutes=$aimLongRideMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'date'] = _dateFormatter.format(this.date);
      json[r'kind'] = this.kind;
    if (this.distanceM != null) {
      json[r'distanceM'] = this.distanceM;
    } else {
      json[r'distanceM'] = null;
    }
    if (this.elevationGainM != null) {
      json[r'elevationGainM'] = this.elevationGainM;
    } else {
      json[r'elevationGainM'] = null;
    }
    if (this.notes != null) {
      json[r'notes'] = this.notes;
    } else {
      json[r'notes'] = null;
    }
    if (this.rideId != null) {
      json[r'rideId'] = this.rideId;
    } else {
      json[r'rideId'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
      json[r'prepare'] = this.prepare;
    if (this.routeId != null) {
      json[r'routeId'] = this.routeId;
    } else {
      json[r'routeId'] = null;
    }
    if (this.longestClimbM != null) {
      json[r'longestClimbM'] = this.longestClimbM;
    } else {
      json[r'longestClimbM'] = null;
    }
    if (this.expectedTimeS != null) {
      json[r'expectedTimeS'] = this.expectedTimeS;
    } else {
      json[r'expectedTimeS'] = null;
    }
    if (this.expectedTimeSource != null) {
      json[r'expectedTimeSource'] = this.expectedTimeSource;
    } else {
      json[r'expectedTimeSource'] = null;
    }
    if (this.preparationStart != null) {
      json[r'preparationStart'] = _dateFormatter.format(this.preparationStart!);
    } else {
      json[r'preparationStart'] = null;
    }
    if (this.preparationWeeks != null) {
      json[r'preparationWeeks'] = this.preparationWeeks;
    } else {
      json[r'preparationWeeks'] = null;
    }
    if (this.preparationWeek != null) {
      json[r'preparationWeek'] = this.preparationWeek;
    } else {
      json[r'preparationWeek'] = null;
    }
    if (this.shareDonePercent != null) {
      json[r'shareDonePercent'] = this.shareDonePercent;
    } else {
      json[r'shareDonePercent'] = null;
    }
    if (this.shareDoneSource != null) {
      json[r'shareDoneSource'] = this.shareDoneSource;
    } else {
      json[r'shareDoneSource'] = null;
    }
      json[r'steersPlan'] = this.steersPlan;
    if (this.aimWeeklyMinutes.isPresent) {
      final value = this.aimWeeklyMinutes.value;
      json[r'aimWeeklyMinutes'] = value;
    }
    if (this.aimLongRideMinutes.isPresent) {
      final value = this.aimLongRideMinutes.value;
      json[r'aimLongRideMinutes'] = value;
    }
    return json;
  }

  /// Clones this instance of [EventResponse] and returns a new one where some of the
  /// properties have changed.
  EventResponse copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? kind,
    double? distanceM,
    bool distanceMSetToNull = false,
    double? elevationGainM,
    bool elevationGainMSetToNull = false,
    String? notes,
    bool notesSetToNull = false,
    String? rideId,
    bool rideIdSetToNull = false,
    DateTime? createdAt,
    bool? prepare,
    String? routeId,
    bool routeIdSetToNull = false,
    double? longestClimbM,
    bool longestClimbMSetToNull = false,
    double? expectedTimeS,
    bool expectedTimeSSetToNull = false,
    String? expectedTimeSource,
    bool expectedTimeSourceSetToNull = false,
    DateTime? preparationStart,
    bool preparationStartSetToNull = false,
    int? preparationWeeks,
    bool preparationWeeksSetToNull = false,
    int? preparationWeek,
    bool preparationWeekSetToNull = false,
    int? shareDonePercent,
    bool shareDonePercentSetToNull = false,
    String? shareDoneSource,
    bool shareDoneSourceSetToNull = false,
    bool? steersPlan,
    Optional<int?>? aimWeeklyMinutes,
    Optional<int?>? aimLongRideMinutes,
  }) => EventResponse(
    id: id ?? this.id,
    name: name ?? this.name,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    distanceM: distanceMSetToNull ? null : distanceM ?? this.distanceM,
    elevationGainM: elevationGainMSetToNull ? null : elevationGainM ?? this.elevationGainM,
    notes: notesSetToNull ? null : notes ?? this.notes,
    rideId: rideIdSetToNull ? null : rideId ?? this.rideId,
    createdAt: createdAt ?? this.createdAt,
    prepare: prepare ?? this.prepare,
    routeId: routeIdSetToNull ? null : routeId ?? this.routeId,
    longestClimbM: longestClimbMSetToNull ? null : longestClimbM ?? this.longestClimbM,
    expectedTimeS: expectedTimeSSetToNull ? null : expectedTimeS ?? this.expectedTimeS,
    expectedTimeSource: expectedTimeSourceSetToNull ? null : expectedTimeSource ?? this.expectedTimeSource,
    preparationStart: preparationStartSetToNull ? null : preparationStart ?? this.preparationStart,
    preparationWeeks: preparationWeeksSetToNull ? null : preparationWeeks ?? this.preparationWeeks,
    preparationWeek: preparationWeekSetToNull ? null : preparationWeek ?? this.preparationWeek,
    shareDonePercent: shareDonePercentSetToNull ? null : shareDonePercent ?? this.shareDonePercent,
    shareDoneSource: shareDoneSourceSetToNull ? null : shareDoneSource ?? this.shareDoneSource,
    steersPlan: steersPlan ?? this.steersPlan,
    aimWeeklyMinutes: aimWeeklyMinutes ?? this.aimWeeklyMinutes,
    aimLongRideMinutes: aimLongRideMinutes ?? this.aimLongRideMinutes,
  );

  /// Returns a new [EventResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static EventResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "EventResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "EventResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'name'), 'Required key "EventResponse[name]" is missing from JSON.');
        assert(json[r'name'] != null, 'Required key "EventResponse[name]" has a null value in JSON.');
        assert(json.containsKey(r'date'), 'Required key "EventResponse[date]" is missing from JSON.');
        assert(json[r'date'] != null, 'Required key "EventResponse[date]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "EventResponse[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "EventResponse[kind]" has a null value in JSON.');
        assert(json.containsKey(r'distanceM'), 'Required key "EventResponse[distanceM]" is missing from JSON.');
        assert(json.containsKey(r'elevationGainM'), 'Required key "EventResponse[elevationGainM]" is missing from JSON.');
        assert(json.containsKey(r'notes'), 'Required key "EventResponse[notes]" is missing from JSON.');
        assert(json.containsKey(r'rideId'), 'Required key "EventResponse[rideId]" is missing from JSON.');
        assert(json.containsKey(r'createdAt'), 'Required key "EventResponse[createdAt]" is missing from JSON.');
        assert(json[r'createdAt'] != null, 'Required key "EventResponse[createdAt]" has a null value in JSON.');
        assert(json.containsKey(r'prepare'), 'Required key "EventResponse[prepare]" is missing from JSON.');
        assert(json[r'prepare'] != null, 'Required key "EventResponse[prepare]" has a null value in JSON.');
        assert(json.containsKey(r'routeId'), 'Required key "EventResponse[routeId]" is missing from JSON.');
        assert(json.containsKey(r'longestClimbM'), 'Required key "EventResponse[longestClimbM]" is missing from JSON.');
        assert(json.containsKey(r'expectedTimeS'), 'Required key "EventResponse[expectedTimeS]" is missing from JSON.');
        assert(json.containsKey(r'expectedTimeSource'), 'Required key "EventResponse[expectedTimeSource]" is missing from JSON.');
        assert(json.containsKey(r'preparationStart'), 'Required key "EventResponse[preparationStart]" is missing from JSON.');
        assert(json.containsKey(r'preparationWeeks'), 'Required key "EventResponse[preparationWeeks]" is missing from JSON.');
        assert(json.containsKey(r'preparationWeek'), 'Required key "EventResponse[preparationWeek]" is missing from JSON.');
        assert(json.containsKey(r'shareDonePercent'), 'Required key "EventResponse[shareDonePercent]" is missing from JSON.');
        assert(json.containsKey(r'shareDoneSource'), 'Required key "EventResponse[shareDoneSource]" is missing from JSON.');
        assert(json.containsKey(r'steersPlan'), 'Required key "EventResponse[steersPlan]" is missing from JSON.');
        assert(json[r'steersPlan'] != null, 'Required key "EventResponse[steersPlan]" has a null value in JSON.');
        return true;
      }());

      return EventResponse(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        date: mapDateTime(json, r'date', r'')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        distanceM: mapValueOfType<double>(json, r'distanceM'),
        elevationGainM: mapValueOfType<double>(json, r'elevationGainM'),
        notes: mapValueOfType<String>(json, r'notes'),
        rideId: mapValueOfType<String>(json, r'rideId'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
        prepare: mapValueOfType<bool>(json, r'prepare')!,
        routeId: mapValueOfType<String>(json, r'routeId'),
        longestClimbM: mapValueOfType<double>(json, r'longestClimbM'),
        expectedTimeS: mapValueOfType<double>(json, r'expectedTimeS'),
        expectedTimeSource: mapValueOfType<String>(json, r'expectedTimeSource'),
        preparationStart: mapDateTime(json, r'preparationStart', r''),
        preparationWeeks: mapValueOfType<int>(json, r'preparationWeeks'),
        preparationWeek: mapValueOfType<int>(json, r'preparationWeek'),
        shareDonePercent: mapValueOfType<int>(json, r'shareDonePercent'),
        shareDoneSource: mapValueOfType<String>(json, r'shareDoneSource'),
        steersPlan: mapValueOfType<bool>(json, r'steersPlan')!,
        aimWeeklyMinutes: json.containsKey(r'aimWeeklyMinutes') ? Optional.present(json[r'aimWeeklyMinutes'] == null ? null : int.parse('${json[r'aimWeeklyMinutes']}')) : const Optional.absent(),
        aimLongRideMinutes: json.containsKey(r'aimLongRideMinutes') ? Optional.present(json[r'aimLongRideMinutes'] == null ? null : int.parse('${json[r'aimLongRideMinutes']}')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<EventResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <EventResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = EventResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, EventResponse> mapFromJson(dynamic json) {
    final map = <String, EventResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = EventResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of EventResponse-objects as value to a dart map
  static Map<String, List<EventResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<EventResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = EventResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'date',
    'kind',
    'distanceM',
    'elevationGainM',
    'notes',
    'rideId',
    'createdAt',
    'prepare',
    'routeId',
    'longestClimbM',
    'expectedTimeS',
    'expectedTimeSource',
    'preparationStart',
    'preparationWeeks',
    'preparationWeek',
    'shareDonePercent',
    'shareDoneSource',
    'steersPlan',
  };
}

