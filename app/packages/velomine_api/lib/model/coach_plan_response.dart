//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class CoachPlanResponse {
  /// Returns a new [CoachPlanResponse] instance.
  CoachPlanResponse({
    required this.goal,
    required this.hoursPerWeek,
    required this.start,
    required this.end,
    this.sessions = const [],
    required this.planOn,
    required this.builtFor,
    this.longTermGoals = const [],
    this.values = const [],
  });

  final String goal;

  final int hoursPerWeek;

  final DateTime start;

  final DateTime end;

  final List<CoachPlanSession> sessions;

  final bool planOn;

  final TrainingBuiltFor? builtFor;

  final List<LongTermGoalResponse> longTermGoals;

  final List<GoalResponse> values;

  @override
  bool operator ==(Object other) => identical(this, other) || other is CoachPlanResponse &&
    other.goal == goal &&
    other.hoursPerWeek == hoursPerWeek &&
    other.start == start &&
    other.end == end &&
    _deepEquality.equals(other.sessions, sessions) &&
    other.planOn == planOn &&
    other.builtFor == builtFor &&
    _deepEquality.equals(other.longTermGoals, longTermGoals) &&
    _deepEquality.equals(other.values, values);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (goal.hashCode) +
    (hoursPerWeek.hashCode) +
    (start.hashCode) +
    (end.hashCode) +
    (sessions.hashCode) +
    (planOn.hashCode) +
    (builtFor == null ? 0 : builtFor!.hashCode) +
    (longTermGoals.hashCode) +
    (values.hashCode);

  @override
  String toString() => 'CoachPlanResponse[goal=$goal, hoursPerWeek=$hoursPerWeek, start=$start, end=$end, sessions=$sessions, planOn=$planOn, builtFor=$builtFor, longTermGoals=$longTermGoals, values=$values]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'goal'] = this.goal;
      json[r'hoursPerWeek'] = this.hoursPerWeek;
      json[r'start'] = _dateFormatter.format(this.start);
      json[r'end'] = _dateFormatter.format(this.end);
      json[r'sessions'] = this.sessions;
      json[r'planOn'] = this.planOn;
    if (this.builtFor != null) {
      json[r'builtFor'] = this.builtFor;
    } else {
      json[r'builtFor'] = null;
    }
      json[r'longTermGoals'] = this.longTermGoals;
      json[r'values'] = this.values;
    return json;
  }

  /// Clones this instance of [CoachPlanResponse] and returns a new one where some of the
  /// properties have changed.
  CoachPlanResponse copyWith({
    String? goal,
    int? hoursPerWeek,
    DateTime? start,
    DateTime? end,
    List<CoachPlanSession>? sessions,
    bool? planOn,
    TrainingBuiltFor? builtFor,
    bool builtForSetToNull = false,
    List<LongTermGoalResponse>? longTermGoals,
    List<GoalResponse>? values,
  }) => CoachPlanResponse(
    goal: goal ?? this.goal,
    hoursPerWeek: hoursPerWeek ?? this.hoursPerWeek,
    start: start ?? this.start,
    end: end ?? this.end,
    sessions: sessions ?? this.sessions,
    planOn: planOn ?? this.planOn,
    builtFor: builtForSetToNull ? null : builtFor ?? this.builtFor,
    longTermGoals: longTermGoals ?? this.longTermGoals,
    values: values ?? this.values,
  );

  /// Returns a new [CoachPlanResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static CoachPlanResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'goal'), 'Required key "CoachPlanResponse[goal]" is missing from JSON.');
        assert(json[r'goal'] != null, 'Required key "CoachPlanResponse[goal]" has a null value in JSON.');
        assert(json.containsKey(r'hoursPerWeek'), 'Required key "CoachPlanResponse[hoursPerWeek]" is missing from JSON.');
        assert(json[r'hoursPerWeek'] != null, 'Required key "CoachPlanResponse[hoursPerWeek]" has a null value in JSON.');
        assert(json.containsKey(r'start'), 'Required key "CoachPlanResponse[start]" is missing from JSON.');
        assert(json[r'start'] != null, 'Required key "CoachPlanResponse[start]" has a null value in JSON.');
        assert(json.containsKey(r'end'), 'Required key "CoachPlanResponse[end]" is missing from JSON.');
        assert(json[r'end'] != null, 'Required key "CoachPlanResponse[end]" has a null value in JSON.');
        assert(json.containsKey(r'sessions'), 'Required key "CoachPlanResponse[sessions]" is missing from JSON.');
        assert(json[r'sessions'] != null, 'Required key "CoachPlanResponse[sessions]" has a null value in JSON.');
        assert(json.containsKey(r'planOn'), 'Required key "CoachPlanResponse[planOn]" is missing from JSON.');
        assert(json[r'planOn'] != null, 'Required key "CoachPlanResponse[planOn]" has a null value in JSON.');
        assert(json.containsKey(r'builtFor'), 'Required key "CoachPlanResponse[builtFor]" is missing from JSON.');
        assert(json.containsKey(r'longTermGoals'), 'Required key "CoachPlanResponse[longTermGoals]" is missing from JSON.');
        assert(json[r'longTermGoals'] != null, 'Required key "CoachPlanResponse[longTermGoals]" has a null value in JSON.');
        assert(json.containsKey(r'values'), 'Required key "CoachPlanResponse[values]" is missing from JSON.');
        assert(json[r'values'] != null, 'Required key "CoachPlanResponse[values]" has a null value in JSON.');
        return true;
      }());

      return CoachPlanResponse(
        goal: mapValueOfType<String>(json, r'goal')!,
        hoursPerWeek: mapValueOfType<int>(json, r'hoursPerWeek')!,
        start: mapDateTime(json, r'start', r'')!,
        end: mapDateTime(json, r'end', r'')!,
        sessions: CoachPlanSession.listFromJson(json[r'sessions']),
        planOn: mapValueOfType<bool>(json, r'planOn')!,
        builtFor: TrainingBuiltFor.fromJson(json[r'builtFor']),
        longTermGoals: LongTermGoalResponse.listFromJson(json[r'longTermGoals']),
        values: GoalResponse.listFromJson(json[r'values']),
      );
    }
    return null;
  }

  static List<CoachPlanResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <CoachPlanResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = CoachPlanResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, CoachPlanResponse> mapFromJson(dynamic json) {
    final map = <String, CoachPlanResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = CoachPlanResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of CoachPlanResponse-objects as value to a dart map
  static Map<String, List<CoachPlanResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<CoachPlanResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = CoachPlanResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'goal',
    'hoursPerWeek',
    'start',
    'end',
    'sessions',
    'planOn',
    'builtFor',
    'longTermGoals',
    'values',
  };
}

