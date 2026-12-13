//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class LongTermGoalResponse {
  /// Returns a new [LongTermGoalResponse] instance.
  LongTermGoalResponse({
    required this.id,
    required this.kind,
    required this.measure,
    required this.startValue,
    required this.targetValue,
    required this.currentValue,
    required this.percent,
    required this.suggestedTarget,
    required this.trend90Days,
    required this.createdAt,
  });

  final String id;

  final String kind;

  final String measure;

  final double? startValue;

  final double? targetValue;

  final double? currentValue;

  final int? percent;

  final double? suggestedTarget;

  final double? trend90Days;

  final DateTime createdAt;

  @override
  bool operator ==(Object other) => identical(this, other) || other is LongTermGoalResponse &&
    other.id == id &&
    other.kind == kind &&
    other.measure == measure &&
    other.startValue == startValue &&
    other.targetValue == targetValue &&
    other.currentValue == currentValue &&
    other.percent == percent &&
    other.suggestedTarget == suggestedTarget &&
    other.trend90Days == trend90Days &&
    other.createdAt == createdAt;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (kind.hashCode) +
    (measure.hashCode) +
    (startValue == null ? 0 : startValue!.hashCode) +
    (targetValue == null ? 0 : targetValue!.hashCode) +
    (currentValue == null ? 0 : currentValue!.hashCode) +
    (percent == null ? 0 : percent!.hashCode) +
    (suggestedTarget == null ? 0 : suggestedTarget!.hashCode) +
    (trend90Days == null ? 0 : trend90Days!.hashCode) +
    (createdAt.hashCode);

  @override
  String toString() => 'LongTermGoalResponse[id=$id, kind=$kind, measure=$measure, startValue=$startValue, targetValue=$targetValue, currentValue=$currentValue, percent=$percent, suggestedTarget=$suggestedTarget, trend90Days=$trend90Days, createdAt=$createdAt]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'kind'] = this.kind;
      json[r'measure'] = this.measure;
    if (this.startValue != null) {
      json[r'startValue'] = this.startValue;
    } else {
      json[r'startValue'] = null;
    }
    if (this.targetValue != null) {
      json[r'targetValue'] = this.targetValue;
    } else {
      json[r'targetValue'] = null;
    }
    if (this.currentValue != null) {
      json[r'currentValue'] = this.currentValue;
    } else {
      json[r'currentValue'] = null;
    }
    if (this.percent != null) {
      json[r'percent'] = this.percent;
    } else {
      json[r'percent'] = null;
    }
    if (this.suggestedTarget != null) {
      json[r'suggestedTarget'] = this.suggestedTarget;
    } else {
      json[r'suggestedTarget'] = null;
    }
    if (this.trend90Days != null) {
      json[r'trend90Days'] = this.trend90Days;
    } else {
      json[r'trend90Days'] = null;
    }
      json[r'createdAt'] = this.createdAt.toUtc().toIso8601String();
    return json;
  }

  /// Clones this instance of [LongTermGoalResponse] and returns a new one where some of the
  /// properties have changed.
  LongTermGoalResponse copyWith({
    String? id,
    String? kind,
    String? measure,
    double? startValue,
    bool startValueSetToNull = false,
    double? targetValue,
    bool targetValueSetToNull = false,
    double? currentValue,
    bool currentValueSetToNull = false,
    int? percent,
    bool percentSetToNull = false,
    double? suggestedTarget,
    bool suggestedTargetSetToNull = false,
    double? trend90Days,
    bool trend90DaysSetToNull = false,
    DateTime? createdAt,
  }) => LongTermGoalResponse(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    measure: measure ?? this.measure,
    startValue: startValueSetToNull ? null : startValue ?? this.startValue,
    targetValue: targetValueSetToNull ? null : targetValue ?? this.targetValue,
    currentValue: currentValueSetToNull ? null : currentValue ?? this.currentValue,
    percent: percentSetToNull ? null : percent ?? this.percent,
    suggestedTarget: suggestedTargetSetToNull ? null : suggestedTarget ?? this.suggestedTarget,
    trend90Days: trend90DaysSetToNull ? null : trend90Days ?? this.trend90Days,
    createdAt: createdAt ?? this.createdAt,
  );

  /// Returns a new [LongTermGoalResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static LongTermGoalResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "LongTermGoalResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "LongTermGoalResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'kind'), 'Required key "LongTermGoalResponse[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "LongTermGoalResponse[kind]" has a null value in JSON.');
        assert(json.containsKey(r'measure'), 'Required key "LongTermGoalResponse[measure]" is missing from JSON.');
        assert(json[r'measure'] != null, 'Required key "LongTermGoalResponse[measure]" has a null value in JSON.');
        assert(json.containsKey(r'startValue'), 'Required key "LongTermGoalResponse[startValue]" is missing from JSON.');
        assert(json.containsKey(r'targetValue'), 'Required key "LongTermGoalResponse[targetValue]" is missing from JSON.');
        assert(json.containsKey(r'currentValue'), 'Required key "LongTermGoalResponse[currentValue]" is missing from JSON.');
        assert(json.containsKey(r'percent'), 'Required key "LongTermGoalResponse[percent]" is missing from JSON.');
        assert(json.containsKey(r'suggestedTarget'), 'Required key "LongTermGoalResponse[suggestedTarget]" is missing from JSON.');
        assert(json.containsKey(r'trend90Days'), 'Required key "LongTermGoalResponse[trend90Days]" is missing from JSON.');
        assert(json.containsKey(r'createdAt'), 'Required key "LongTermGoalResponse[createdAt]" is missing from JSON.');
        assert(json[r'createdAt'] != null, 'Required key "LongTermGoalResponse[createdAt]" has a null value in JSON.');
        return true;
      }());

      return LongTermGoalResponse(
        id: mapValueOfType<String>(json, r'id')!,
        kind: mapValueOfType<String>(json, r'kind')!,
        measure: mapValueOfType<String>(json, r'measure')!,
        startValue: mapValueOfType<double>(json, r'startValue'),
        targetValue: mapValueOfType<double>(json, r'targetValue'),
        currentValue: mapValueOfType<double>(json, r'currentValue'),
        percent: mapValueOfType<int>(json, r'percent'),
        suggestedTarget: mapValueOfType<double>(json, r'suggestedTarget'),
        trend90Days: mapValueOfType<double>(json, r'trend90Days'),
        createdAt: mapDateTime(json, r'createdAt', r'')!,
      );
    }
    return null;
  }

  static List<LongTermGoalResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <LongTermGoalResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = LongTermGoalResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, LongTermGoalResponse> mapFromJson(dynamic json) {
    final map = <String, LongTermGoalResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = LongTermGoalResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of LongTermGoalResponse-objects as value to a dart map
  static Map<String, List<LongTermGoalResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<LongTermGoalResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = LongTermGoalResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'kind',
    'measure',
    'startValue',
    'targetValue',
    'currentValue',
    'percent',
    'suggestedTarget',
    'trend90Days',
    'createdAt',
  };
}

