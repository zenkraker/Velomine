//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class TrainingBuiltFor {
  /// Returns a new [TrainingBuiltFor] instance.
  TrainingBuiltFor({
    required this.goal,
    this.goalKinds = const [],
    required this.eventId,
    required this.eventName,
    required this.eventDate,
    required this.eventWeek,
    required this.eventWeeks,
    this.eventShareDonePercent = const Optional.absent(),
  });

  final String goal;

  final List<String> goalKinds;

  final String? eventId;

  final String? eventName;

  final DateTime? eventDate;

  final int? eventWeek;

  final int? eventWeeks;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> eventShareDonePercent;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TrainingBuiltFor &&
    other.goal == goal &&
    _deepEquality.equals(other.goalKinds, goalKinds) &&
    other.eventId == eventId &&
    other.eventName == eventName &&
    other.eventDate == eventDate &&
    other.eventWeek == eventWeek &&
    other.eventWeeks == eventWeeks &&
    other.eventShareDonePercent == eventShareDonePercent;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (goal.hashCode) +
    (goalKinds.hashCode) +
    (eventId == null ? 0 : eventId!.hashCode) +
    (eventName == null ? 0 : eventName!.hashCode) +
    (eventDate == null ? 0 : eventDate!.hashCode) +
    (eventWeek == null ? 0 : eventWeek!.hashCode) +
    (eventWeeks == null ? 0 : eventWeeks!.hashCode) +
    (eventShareDonePercent == null ? 0 : eventShareDonePercent!.hashCode);

  @override
  String toString() => 'TrainingBuiltFor[goal=$goal, goalKinds=$goalKinds, eventId=$eventId, eventName=$eventName, eventDate=$eventDate, eventWeek=$eventWeek, eventWeeks=$eventWeeks, eventShareDonePercent=$eventShareDonePercent]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'goal'] = this.goal;
      json[r'goalKinds'] = this.goalKinds;
    if (this.eventId != null) {
      json[r'eventId'] = this.eventId;
    } else {
      json[r'eventId'] = null;
    }
    if (this.eventName != null) {
      json[r'eventName'] = this.eventName;
    } else {
      json[r'eventName'] = null;
    }
    if (this.eventDate != null) {
      json[r'eventDate'] = _dateFormatter.format(this.eventDate!);
    } else {
      json[r'eventDate'] = null;
    }
    if (this.eventWeek != null) {
      json[r'eventWeek'] = this.eventWeek;
    } else {
      json[r'eventWeek'] = null;
    }
    if (this.eventWeeks != null) {
      json[r'eventWeeks'] = this.eventWeeks;
    } else {
      json[r'eventWeeks'] = null;
    }
    if (this.eventShareDonePercent.isPresent) {
      final value = this.eventShareDonePercent.value;
      json[r'eventShareDonePercent'] = value;
    }
    return json;
  }

  /// Clones this instance of [TrainingBuiltFor] and returns a new one where some of the
  /// properties have changed.
  TrainingBuiltFor copyWith({
    String? goal,
    List<String>? goalKinds,
    String? eventId,
    bool eventIdSetToNull = false,
    String? eventName,
    bool eventNameSetToNull = false,
    DateTime? eventDate,
    bool eventDateSetToNull = false,
    int? eventWeek,
    bool eventWeekSetToNull = false,
    int? eventWeeks,
    bool eventWeeksSetToNull = false,
    Optional<int?>? eventShareDonePercent,
  }) => TrainingBuiltFor(
    goal: goal ?? this.goal,
    goalKinds: goalKinds ?? this.goalKinds,
    eventId: eventIdSetToNull ? null : eventId ?? this.eventId,
    eventName: eventNameSetToNull ? null : eventName ?? this.eventName,
    eventDate: eventDateSetToNull ? null : eventDate ?? this.eventDate,
    eventWeek: eventWeekSetToNull ? null : eventWeek ?? this.eventWeek,
    eventWeeks: eventWeeksSetToNull ? null : eventWeeks ?? this.eventWeeks,
    eventShareDonePercent: eventShareDonePercent ?? this.eventShareDonePercent,
  );

  /// Returns a new [TrainingBuiltFor] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TrainingBuiltFor? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'goal'), 'Required key "TrainingBuiltFor[goal]" is missing from JSON.');
        assert(json[r'goal'] != null, 'Required key "TrainingBuiltFor[goal]" has a null value in JSON.');
        assert(json.containsKey(r'goalKinds'), 'Required key "TrainingBuiltFor[goalKinds]" is missing from JSON.');
        assert(json[r'goalKinds'] != null, 'Required key "TrainingBuiltFor[goalKinds]" has a null value in JSON.');
        assert(json.containsKey(r'eventId'), 'Required key "TrainingBuiltFor[eventId]" is missing from JSON.');
        assert(json.containsKey(r'eventName'), 'Required key "TrainingBuiltFor[eventName]" is missing from JSON.');
        assert(json.containsKey(r'eventDate'), 'Required key "TrainingBuiltFor[eventDate]" is missing from JSON.');
        assert(json.containsKey(r'eventWeek'), 'Required key "TrainingBuiltFor[eventWeek]" is missing from JSON.');
        assert(json.containsKey(r'eventWeeks'), 'Required key "TrainingBuiltFor[eventWeeks]" is missing from JSON.');
        return true;
      }());

      return TrainingBuiltFor(
        goal: mapValueOfType<String>(json, r'goal')!,
        goalKinds: json[r'goalKinds'] is Iterable
            ? (json[r'goalKinds'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        eventId: mapValueOfType<String>(json, r'eventId'),
        eventName: mapValueOfType<String>(json, r'eventName'),
        eventDate: mapDateTime(json, r'eventDate', r''),
        eventWeek: mapValueOfType<int>(json, r'eventWeek'),
        eventWeeks: mapValueOfType<int>(json, r'eventWeeks'),
        eventShareDonePercent: json.containsKey(r'eventShareDonePercent') ? Optional.present(json[r'eventShareDonePercent'] == null ? null : int.parse('${json[r'eventShareDonePercent']}')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<TrainingBuiltFor> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrainingBuiltFor>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrainingBuiltFor.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TrainingBuiltFor> mapFromJson(dynamic json) {
    final map = <String, TrainingBuiltFor>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TrainingBuiltFor.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TrainingBuiltFor-objects as value to a dart map
  static Map<String, List<TrainingBuiltFor>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TrainingBuiltFor>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TrainingBuiltFor.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'goal',
    'goalKinds',
    'eventId',
    'eventName',
    'eventDate',
    'eventWeek',
    'eventWeeks',
  };
}

