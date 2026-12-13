//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class TrainingPlanUsed {
  /// Returns a new [TrainingPlanUsed] instance.
  TrainingPlanUsed({
    required this.ftp,
    required this.weightKg,
    required this.thresholdHeartRate,
    required this.maxHeartRate,
  });

  final PlanInput ftp;

  final PlanInput weightKg;

  final PlanInput thresholdHeartRate;

  final PlanInput maxHeartRate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TrainingPlanUsed &&
    other.ftp == ftp &&
    other.weightKg == weightKg &&
    other.thresholdHeartRate == thresholdHeartRate &&
    other.maxHeartRate == maxHeartRate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (ftp.hashCode) +
    (weightKg.hashCode) +
    (thresholdHeartRate.hashCode) +
    (maxHeartRate.hashCode);

  @override
  String toString() => 'TrainingPlanUsed[ftp=$ftp, weightKg=$weightKg, thresholdHeartRate=$thresholdHeartRate, maxHeartRate=$maxHeartRate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'ftp'] = this.ftp;
      json[r'weightKg'] = this.weightKg;
      json[r'thresholdHeartRate'] = this.thresholdHeartRate;
      json[r'maxHeartRate'] = this.maxHeartRate;
    return json;
  }

  /// Clones this instance of [TrainingPlanUsed] and returns a new one where some of the
  /// properties have changed.
  TrainingPlanUsed copyWith({
    PlanInput? ftp,
    PlanInput? weightKg,
    PlanInput? thresholdHeartRate,
    PlanInput? maxHeartRate,
  }) => TrainingPlanUsed(
    ftp: ftp ?? this.ftp,
    weightKg: weightKg ?? this.weightKg,
    thresholdHeartRate: thresholdHeartRate ?? this.thresholdHeartRate,
    maxHeartRate: maxHeartRate ?? this.maxHeartRate,
  );

  /// Returns a new [TrainingPlanUsed] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TrainingPlanUsed? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'ftp'), 'Required key "TrainingPlanUsed[ftp]" is missing from JSON.');
        assert(json[r'ftp'] != null, 'Required key "TrainingPlanUsed[ftp]" has a null value in JSON.');
        assert(json.containsKey(r'weightKg'), 'Required key "TrainingPlanUsed[weightKg]" is missing from JSON.');
        assert(json[r'weightKg'] != null, 'Required key "TrainingPlanUsed[weightKg]" has a null value in JSON.');
        assert(json.containsKey(r'thresholdHeartRate'), 'Required key "TrainingPlanUsed[thresholdHeartRate]" is missing from JSON.');
        assert(json[r'thresholdHeartRate'] != null, 'Required key "TrainingPlanUsed[thresholdHeartRate]" has a null value in JSON.');
        assert(json.containsKey(r'maxHeartRate'), 'Required key "TrainingPlanUsed[maxHeartRate]" is missing from JSON.');
        assert(json[r'maxHeartRate'] != null, 'Required key "TrainingPlanUsed[maxHeartRate]" has a null value in JSON.');
        return true;
      }());

      return TrainingPlanUsed(
        ftp: PlanInput.fromJson(json[r'ftp'])!,
        weightKg: PlanInput.fromJson(json[r'weightKg'])!,
        thresholdHeartRate: PlanInput.fromJson(json[r'thresholdHeartRate'])!,
        maxHeartRate: PlanInput.fromJson(json[r'maxHeartRate'])!,
      );
    }
    return null;
  }

  static List<TrainingPlanUsed> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TrainingPlanUsed>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TrainingPlanUsed.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TrainingPlanUsed> mapFromJson(dynamic json) {
    final map = <String, TrainingPlanUsed>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TrainingPlanUsed.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TrainingPlanUsed-objects as value to a dart map
  static Map<String, List<TrainingPlanUsed>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TrainingPlanUsed>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TrainingPlanUsed.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'ftp',
    'weightKg',
    'thresholdHeartRate',
    'maxHeartRate',
  };
}

