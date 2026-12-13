//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class GoalChipResponse {
  /// Returns a new [GoalChipResponse] instance.
  GoalChipResponse({
    required this.kind,
    required this.goalId,
    required this.currentTarget,
    required this.newTarget,
  });

  final String kind;

  final String? goalId;

  final double? currentTarget;

  final double? newTarget;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GoalChipResponse &&
    other.kind == kind &&
    other.goalId == goalId &&
    other.currentTarget == currentTarget &&
    other.newTarget == newTarget;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (goalId == null ? 0 : goalId!.hashCode) +
    (currentTarget == null ? 0 : currentTarget!.hashCode) +
    (newTarget == null ? 0 : newTarget!.hashCode);

  @override
  String toString() => 'GoalChipResponse[kind=$kind, goalId=$goalId, currentTarget=$currentTarget, newTarget=$newTarget]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    if (this.goalId != null) {
      json[r'goalId'] = this.goalId;
    } else {
      json[r'goalId'] = null;
    }
    if (this.currentTarget != null) {
      json[r'currentTarget'] = this.currentTarget;
    } else {
      json[r'currentTarget'] = null;
    }
    if (this.newTarget != null) {
      json[r'newTarget'] = this.newTarget;
    } else {
      json[r'newTarget'] = null;
    }
    return json;
  }

  /// Clones this instance of [GoalChipResponse] and returns a new one where some of the
  /// properties have changed.
  GoalChipResponse copyWith({
    String? kind,
    String? goalId,
    bool goalIdSetToNull = false,
    double? currentTarget,
    bool currentTargetSetToNull = false,
    double? newTarget,
    bool newTargetSetToNull = false,
  }) => GoalChipResponse(
    kind: kind ?? this.kind,
    goalId: goalIdSetToNull ? null : goalId ?? this.goalId,
    currentTarget: currentTargetSetToNull ? null : currentTarget ?? this.currentTarget,
    newTarget: newTargetSetToNull ? null : newTarget ?? this.newTarget,
  );

  /// Returns a new [GoalChipResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GoalChipResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'kind'), 'Required key "GoalChipResponse[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "GoalChipResponse[kind]" has a null value in JSON.');
        assert(json.containsKey(r'goalId'), 'Required key "GoalChipResponse[goalId]" is missing from JSON.');
        assert(json.containsKey(r'currentTarget'), 'Required key "GoalChipResponse[currentTarget]" is missing from JSON.');
        assert(json.containsKey(r'newTarget'), 'Required key "GoalChipResponse[newTarget]" is missing from JSON.');
        return true;
      }());

      return GoalChipResponse(
        kind: mapValueOfType<String>(json, r'kind')!,
        goalId: mapValueOfType<String>(json, r'goalId'),
        currentTarget: mapValueOfType<double>(json, r'currentTarget'),
        newTarget: mapValueOfType<double>(json, r'newTarget'),
      );
    }
    return null;
  }

  static List<GoalChipResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GoalChipResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GoalChipResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GoalChipResponse> mapFromJson(dynamic json) {
    final map = <String, GoalChipResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GoalChipResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GoalChipResponse-objects as value to a dart map
  static Map<String, List<GoalChipResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GoalChipResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GoalChipResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
    'goalId',
    'currentTarget',
    'newTarget',
  };
}

