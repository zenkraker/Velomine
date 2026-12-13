//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class TrainingWeekSession {
  /// Returns a new [TrainingWeekSession] instance.
  TrainingWeekSession({
    required this.id,
    required this.localDate,
    required this.minutes,
    required this.state,
    required this.skipReason,
    required this.rideId,
    required this.recipe,
    required this.technicalName,
    required this.englishName,
    required this.italianName,
    required this.englishLine,
    required this.italianLine,
    this.blocks = const [],
    this.notes = const [],
    required this.heartRateEstimated,
    this.move = const [],
    required this.easyReason,
    required this.easyMovedTo,
    required this.canMakeEasy,
    this.result = const Optional.absent(),
    this.movedFrom = const Optional.absent(),
    this.aboutDistanceM = const Optional.absent(),
    this.aboutClimbingM = const Optional.absent(),
    this.effort = const Optional.absent(),
    this.flatAlternative = const Optional.absent(),
    this.rideName = const Optional.absent(),
    this.rideDistanceM = const Optional.absent(),
    this.rideClimbingM = const Optional.absent(),
    this.riddenMinutes = const Optional.absent(),
  });

  final String id;

  final DateTime localDate;

  final int minutes;

  final String state;

  final String? skipReason;

  final String? rideId;

  final String recipe;

  final String technicalName;

  final String englishName;

  final String italianName;

  final String englishLine;

  final String italianLine;

  final List<BlockTarget> blocks;

  final List<SessionNote> notes;

  final bool heartRateEstimated;

  final List<MoveDay> move;

  final String? easyReason;

  final DateTime? easyMovedTo;

  final bool canMakeEasy;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<SessionResult?> result;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<DateTime?> movedFrom;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> aboutDistanceM;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> aboutClimbingM;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<SessionEffort?> effort;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<FlatAlternative?> flatAlternative;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> rideName;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> rideDistanceM;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> rideClimbingM;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> riddenMinutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TrainingWeekSession &&
    other.id == id &&
    other.localDate == localDate &&
    other.minutes == minutes &&
    other.state == state &&
    other.skipReason == skipReason &&
    other.rideId == rideId &&
    other.recipe == recipe &&
    other.technicalName == technicalName &&
    other.englishName == englishName &&
    other.italianName == italianName &&
    other.englishLine == englishLine &&
    other.italianLine == italianLine &&
    _deepEquality.equals(other.blocks, blocks) &&
    _deepEquality.equals(other.notes, notes) &&
    other.heartRateEstimated == heartRateEstimated &&
    _deepEquality.equals(other.move, move) &&
    other.easyReason == easyReason &&
    other.easyMovedTo == easyMovedTo &&
    other.canMakeEasy == canMakeEasy &&
    other.result == result &&
    other.movedFrom == movedFrom &&
    other.aboutDistanceM == aboutDistanceM &&
    other.aboutClimbingM == aboutClimbingM &&
    other.effort == effort &&
    other.flatAlternative == flatAlternative &&
    other.rideName == rideName &&
    other.rideDistanceM == rideDistanceM &&
    other.rideClimbingM == rideClimbingM &&
    other.riddenMinutes == riddenMinutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (localDate.hashCode) +
    (minutes.hashCode) +
    (state.hashCode) +
    (skipReason == null ? 0 : skipReason!.hashCode) +
    (rideId == null ? 0 : rideId!.hashCode) +
    (recipe.hashCode) +
    (technicalName.hashCode) +
    (englishName.hashCode) +
    (italianName.hashCode) +
    (englishLine.hashCode) +
    (italianLine.hashCode) +
    (blocks.hashCode) +
    (notes.hashCode) +
    (heartRateEstimated.hashCode) +
    (move.hashCode) +
    (easyReason == null ? 0 : easyReason!.hashCode) +
    (easyMovedTo == null ? 0 : easyMovedTo!.hashCode) +
    (canMakeEasy.hashCode) +
    (result == null ? 0 : result!.hashCode) +
    (movedFrom == null ? 0 : movedFrom!.hashCode) +
    (aboutDistanceM == null ? 0 : aboutDistanceM!.hashCode) +
    (aboutClimbingM == null ? 0 : aboutClimbingM!.hashCode) +
    (effort == null ? 0 : effort!.hashCode) +
    (flatAlternative == null ? 0 : flatAlternative!.hashCode) +
    (rideName == null ? 0 : rideName!.hashCode) +
    (rideDistanceM == null ? 0 : rideDistanceM!.hashCode) +
    (rideClimbingM == null ? 0 : rideClimbingM!.hashCode) +
    (riddenMinutes == null ? 0 : riddenMinutes!.hashCode);

  @override
  String toString() => 'TrainingWeekSession[id=$id, localDate=$localDate, minutes=$minutes, state=$state, skipReason=$skipReason, rideId=$rideId, recipe=$recipe, technicalName=$technicalName, englishName=$englishName, italianName=$italianName, englishLine=$englishLine, italianLine=$italianLine, blocks=$blocks, notes=$notes, heartRateEstimated=$heartRateEstimated, move=$move, easyReason=$easyReason, easyMovedTo=$easyMovedTo, canMakeEasy=$canMakeEasy, result=$result, movedFrom=$movedFrom, aboutDistanceM=$aboutDistanceM, aboutClimbingM=$aboutClimbingM, effort=$effort, flatAlternative=$flatAlternative, rideName=$rideName, rideDistanceM=$rideDistanceM, rideClimbingM=$rideClimbingM, riddenMinutes=$riddenMinutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'localDate'] = _dateFormatter.format(this.localDate);
      json[r'minutes'] = this.minutes;
      json[r'state'] = this.state;
    if (this.skipReason != null) {
      json[r'skipReason'] = this.skipReason;
    } else {
      json[r'skipReason'] = null;
    }
    if (this.rideId != null) {
      json[r'rideId'] = this.rideId;
    } else {
      json[r'rideId'] = null;
    }
      json[r'recipe'] = this.recipe;
      json[r'technicalName'] = this.technicalName;
      json[r'englishName'] = this.englishName;
      json[r'italianName'] = this.italianName;
      json[r'englishLine'] = this.englishLine;
      json[r'italianLine'] = this.italianLine;
      json[r'blocks'] = this.blocks;
      json[r'notes'] = this.notes;
      json[r'heartRateEstimated'] = this.heartRateEstimated;
      json[r'move'] = this.move;
    if (this.easyReason != null) {
      json[r'easyReason'] = this.easyReason;
    } else {
      json[r'easyReason'] = null;
    }
    if (this.easyMovedTo != null) {
      json[r'easyMovedTo'] = _dateFormatter.format(this.easyMovedTo!);
    } else {
      json[r'easyMovedTo'] = null;
    }
      json[r'canMakeEasy'] = this.canMakeEasy;
    if (this.result.isPresent) {
      final value = this.result.value;
      json[r'result'] = value;
    }
    if (this.movedFrom.isPresent) {
      final value = this.movedFrom.value;
      json[r'movedFrom'] = value == null ? null : _dateFormatter.format(value);
    }
    if (this.aboutDistanceM.isPresent) {
      final value = this.aboutDistanceM.value;
      json[r'aboutDistanceM'] = value;
    }
    if (this.aboutClimbingM.isPresent) {
      final value = this.aboutClimbingM.value;
      json[r'aboutClimbingM'] = value;
    }
    if (this.effort.isPresent) {
      final value = this.effort.value;
      json[r'effort'] = value;
    }
    if (this.flatAlternative.isPresent) {
      final value = this.flatAlternative.value;
      json[r'flatAlternative'] = value;
    }
    if (this.rideName.isPresent) {
      final value = this.rideName.value;
      json[r'rideName'] = value;
    }
    if (this.rideDistanceM.isPresent) {
      final value = this.rideDistanceM.value;
      json[r'rideDistanceM'] = value;
    }
    if (this.rideClimbingM.isPresent) {
      final value = this.rideClimbingM.value;
      json[r'rideClimbingM'] = value;
    }
    if (this.riddenMinutes.isPresent) {
      final value = this.riddenMinutes.value;
      json[r'riddenMinutes'] = value;
    }
    return json;
  }

  /// Clones this instance of [TrainingWeekSession] and returns a new one where some of the
  /// properties have changed.
  TrainingWeekSession copyWith({
    String? id,
    DateTime? localDate,
    int? minutes,
    String? state,
    String? skipReason,
    bool skipReasonSetToNull = false,
    String? rideId,
    bool rideIdSetToNull = false,
    String? recipe,
    String? technicalName,
    String? englishName,
    String? italianName,
    String? englishLine,
    String? italianLine,
    List<BlockTarget>? blocks,
    List<SessionNote>? notes,
    bool? heartRateEstimated,
    List<MoveDay>? move,
    String? easyReason,
    bool easyReasonSetToNull = false,
    DateTime? easyMovedTo,
    bool easyMovedToSetToNull = false,
    bool? canMakeEasy,
    Optional<SessionResult?>? result,
    Optional<DateTime?>? movedFrom,
    Optional<double?>? aboutDistanceM,
    Optional<double?>? aboutClimbingM,
    Optional<SessionEffort?>? effort,
    Optional<FlatAlternative?>? flatAlternative,
    Optional<String?>? rideName,
    Optional<double?>? rideDistanceM,
    Optional<double?>? rideClimbingM,
    Optional<int?>? riddenMinutes,
  }) => TrainingWeekSession(
    id: id ?? this.id,
    localDate: localDate ?? this.localDate,
    minutes: minutes ?? this.minutes,
    state: state ?? this.state,
    skipReason: skipReasonSetToNull ? null : skipReason ?? this.skipReason,
    rideId: rideIdSetToNull ? null : rideId ?? this.rideId,
    recipe: recipe ?? this.recipe,
    technicalName: technicalName ?? this.technicalName,
    englishName: englishName ?? this.englishName,
    italianName: italianName ?? this.italianName,
    englishLine: englishLine ?? this.englishLine,
    italianLine: italianLine ?? this.italianLine,
    blocks: blocks ?? this.blocks,
    notes: notes ?? this.notes,
    heartRateEstimated: heartRateEstimated ?? this.heartRateEstimated,
    move: move ?? this.move,
    easyReason: easyReasonSetToNull ? null : easyReason ?? this.easyReason,
    easyMovedTo: easyMovedToSetToNull ? null : easyMovedTo ?? this.easyMovedTo,
    canMakeEasy: canMakeEasy ?? this.canMakeEasy,
    result: result ?? this.result,
    movedFrom: movedFrom ?? this.movedFrom,
    aboutDistanceM: aboutDistanceM ?? this.aboutDistanceM,
    aboutClimbingM: aboutClimbingM ?? this.aboutClimbingM,
    effort: effort ?? this.effort,
    flatAlternative: flatAlternative ?? this.flatAlternative,
    rideName: rideName ?? this.rideName,
    rideDistanceM: rideDistanceM ?? this.rideDistanceM,
    rideClimbingM: rideClimbingM ?? this.rideClimbingM,
    riddenMinutes: riddenMinutes ?? this.riddenMinutes,
  );

  /// Returns a new [TrainingWeekSession] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TrainingWeekSession? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "TrainingWeekSession[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "TrainingWeekSession[id]" has a null value in JSON.');
        assert(json.containsKey(r'localDate'), 'Required key "TrainingWeekSession[localDate]" is missing from JSON.');
        assert(json[r'localDate'] != null, 'Required key "TrainingWeekSession[localDate]" has a null value in JSON.');
        assert(json.containsKey(r'minutes'), 'Required key "TrainingWeekSession[minutes]" is missing from JSON.');
        assert(json[r'minutes'] != null, 'Required key "TrainingWeekSession[minutes]" has a null value in JSON.');
        assert(json.containsKey(r'state'), 'Required key "TrainingWeekSession[state]" is missing from JSON.');
        assert(json[r'state'] != null, 'Required key "TrainingWeekSession[state]" has a null value in JSON.');
        assert(json.containsKey(r'skipReason'), 'Required key "TrainingWeekSession[skipReason]" is missing from JSON.');
        assert(json.containsKey(r'rideId'), 'Required key "TrainingWeekSession[rideId]" is missing from JSON.');
        assert(json.containsKey(r'recipe'), 'Required key "TrainingWeekSession[recipe]" is missing from JSON.');
        assert(json[r'recipe'] != null, 'Required key "TrainingWeekSession[recipe]" has a null value in JSON.');
        assert(json.containsKey(r'technicalName'), 'Required key "TrainingWeekSession[technicalName]" is missing from JSON.');
        assert(json[r'technicalName'] != null, 'Required key "TrainingWeekSession[technicalName]" has a null value in JSON.');
        assert(json.containsKey(r'englishName'), 'Required key "TrainingWeekSession[englishName]" is missing from JSON.');
        assert(json[r'englishName'] != null, 'Required key "TrainingWeekSession[englishName]" has a null value in JSON.');
        assert(json.containsKey(r'italianName'), 'Required key "TrainingWeekSession[italianName]" is missing from JSON.');
        assert(json[r'italianName'] != null, 'Required key "TrainingWeekSession[italianName]" has a null value in JSON.');
        assert(json.containsKey(r'englishLine'), 'Required key "TrainingWeekSession[englishLine]" is missing from JSON.');
        assert(json[r'englishLine'] != null, 'Required key "TrainingWeekSession[englishLine]" has a null value in JSON.');
        assert(json.containsKey(r'italianLine'), 'Required key "TrainingWeekSession[italianLine]" is missing from JSON.');
        assert(json[r'italianLine'] != null, 'Required key "TrainingWeekSession[italianLine]" has a null value in JSON.');
        assert(json.containsKey(r'blocks'), 'Required key "TrainingWeekSession[blocks]" is missing from JSON.');
        assert(json[r'blocks'] != null, 'Required key "TrainingWeekSession[blocks]" has a null value in JSON.');
        assert(json.containsKey(r'notes'), 'Required key "TrainingWeekSession[notes]" is missing from JSON.');
        assert(json[r'notes'] != null, 'Required key "TrainingWeekSession[notes]" has a null value in JSON.');
        assert(json.containsKey(r'heartRateEstimated'), 'Required key "TrainingWeekSession[heartRateEstimated]" is missing from JSON.');
        assert(json[r'heartRateEstimated'] != null, 'Required key "TrainingWeekSession[heartRateEstimated]" has a null value in JSON.');
        assert(json.containsKey(r'move'), 'Required key "TrainingWeekSession[move]" is missing from JSON.');
        assert(json[r'move'] != null, 'Required key "TrainingWeekSession[move]" has a null value in JSON.');
        assert(json.containsKey(r'easyReason'), 'Required key "TrainingWeekSession[easyReason]" is missing from JSON.');
        assert(json.containsKey(r'easyMovedTo'), 'Required key "TrainingWeekSession[easyMovedTo]" is missing from JSON.');
        assert(json.containsKey(r'canMakeEasy'), 'Required key "TrainingWeekSession[canMakeEasy]" is missing from JSON.');
        assert(json[r'canMakeEasy'] != null, 'Required key "TrainingWeekSession[canMakeEasy]" has a null value in JSON.');
        return true;
      }());

      return TrainingWeekSession(
        id: mapValueOfType<String>(json, r'id')!,
        localDate: mapDateTime(json, r'localDate', r'')!,
        minutes: mapValueOfType<int>(json, r'minutes')!,
        state: mapValueOfType<String>(json, r'state')!,
        skipReason: mapValueOfType<String>(json, r'skipReason'),
        rideId: mapValueOfType<String>(json, r'rideId'),
        recipe: mapValueOfType<String>(json, r'recipe')!,
        technicalName: mapValueOfType<String>(json, r'technicalName')!,
        englishName: mapValueOfType<String>(json, r'englishName')!,
        italianName: mapValueOfType<String>(json, r'italianName')!,
        englishLine: mapValueOfType<String>(json, r'englishLine')!,
        italianLine: mapValueOfType<String>(json, r'italianLine')!,
        blocks: BlockTarget.listFromJson(json[r'blocks']),
        notes: SessionNote.listFromJson(json[r'notes']),
        heartRateEstimated: mapValueOfType<bool>(json, r'heartRateEstimated')!,
        move: MoveDay.listFromJson(json[r'move']),
        easyReason: mapValueOfType<String>(json, r'easyReason'),
        easyMovedTo: mapDateTime(json, r'easyMovedTo', r''),
        canMakeEasy: mapValueOfType<bool>(json, r'canMakeEasy')!,
        result: json.containsKey(r'result') ? Optional.present(SessionResult.fromJson(json[r'result'])) : const Optional.absent(),
        movedFrom: json.containsKey(r'movedFrom') ? Optional.present(mapDateTime(json, r'movedFrom', r'')) : const Optional.absent(),
        aboutDistanceM: json.containsKey(r'aboutDistanceM') ? Optional.present(mapValueOfType<double>(json, r'aboutDistanceM')) : const Optional.absent(),
        aboutClimbingM: json.containsKey(r'aboutClimbingM') ? Optional.present(mapValueOfType<double>(json, r'aboutClimbingM')) : const Optional.absent(),
        effort: json.containsKey(r'effort') ? Optional.present(SessionEffort.fromJson(json[r'effort'])) : const Optional.absent(),
        flatAlternative: json.containsKey(r'flatAlternative') ? Optional.present(FlatAlternative.fromJson(json[r'flatAlternative'])) : const Optional.absent(),
        rideName: json.containsKey(r'rideName') ? Optional.present(mapValueOfType<String>(json, r'rideName')) : const Optional.absent(),
        rideDistanceM: json.containsKey(r'rideDistanceM') ? Optional.present(mapValueOfType<double>(json, r'rideDistanceM')) : const Optional.absent(),
        rideClimbingM: json.containsKey(r'rideClimbingM') ? Optional.present(mapValueOfType<double>(json, r'rideClimbingM')) : const Optional.absent(),
        riddenMinutes: json.containsKey(r'riddenMinutes') ? Optional.present(json[r'riddenMinutes'] == null ? null : int.parse('${json[r'riddenMinutes']}')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<TrainingWeekSession> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrainingWeekSession>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrainingWeekSession.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TrainingWeekSession> mapFromJson(dynamic json) {
    final map = <String, TrainingWeekSession>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TrainingWeekSession.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TrainingWeekSession-objects as value to a dart map
  static Map<String, List<TrainingWeekSession>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TrainingWeekSession>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TrainingWeekSession.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'localDate',
    'minutes',
    'state',
    'skipReason',
    'rideId',
    'recipe',
    'technicalName',
    'englishName',
    'italianName',
    'englishLine',
    'italianLine',
    'blocks',
    'notes',
    'heartRateEstimated',
    'move',
    'easyReason',
    'easyMovedTo',
    'canMakeEasy',
  };
}

