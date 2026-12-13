//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class FlatAlternative {
  /// Returns a new [FlatAlternative] instance.
  FlatAlternative({
    required this.reps,
    required this.minutes,
    required this.wattsLow,
    required this.wattsHigh,
    required this.heartRateLow,
    required this.heartRateHigh,
    required this.words,
  });

  final int reps;

  final int minutes;

  final int? wattsLow;

  final int? wattsHigh;

  final int? heartRateLow;

  final int? heartRateHigh;

  final String? words;

  @override
  bool operator ==(Object other) => identical(this, other) || other is FlatAlternative &&
    other.reps == reps &&
    other.minutes == minutes &&
    other.wattsLow == wattsLow &&
    other.wattsHigh == wattsHigh &&
    other.heartRateLow == heartRateLow &&
    other.heartRateHigh == heartRateHigh &&
    other.words == words;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (reps.hashCode) +
    (minutes.hashCode) +
    (wattsLow == null ? 0 : wattsLow!.hashCode) +
    (wattsHigh == null ? 0 : wattsHigh!.hashCode) +
    (heartRateLow == null ? 0 : heartRateLow!.hashCode) +
    (heartRateHigh == null ? 0 : heartRateHigh!.hashCode) +
    (words == null ? 0 : words!.hashCode);

  @override
  String toString() => 'FlatAlternative[reps=$reps, minutes=$minutes, wattsLow=$wattsLow, wattsHigh=$wattsHigh, heartRateLow=$heartRateLow, heartRateHigh=$heartRateHigh, words=$words]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'reps'] = this.reps;
      json[r'minutes'] = this.minutes;
    if (this.wattsLow != null) {
      json[r'wattsLow'] = this.wattsLow;
    } else {
      json[r'wattsLow'] = null;
    }
    if (this.wattsHigh != null) {
      json[r'wattsHigh'] = this.wattsHigh;
    } else {
      json[r'wattsHigh'] = null;
    }
    if (this.heartRateLow != null) {
      json[r'heartRateLow'] = this.heartRateLow;
    } else {
      json[r'heartRateLow'] = null;
    }
    if (this.heartRateHigh != null) {
      json[r'heartRateHigh'] = this.heartRateHigh;
    } else {
      json[r'heartRateHigh'] = null;
    }
    if (this.words != null) {
      json[r'words'] = this.words;
    } else {
      json[r'words'] = null;
    }
    return json;
  }

  /// Clones this instance of [FlatAlternative] and returns a new one where some of the
  /// properties have changed.
  FlatAlternative copyWith({
    int? reps,
    int? minutes,
    int? wattsLow,
    bool wattsLowSetToNull = false,
    int? wattsHigh,
    bool wattsHighSetToNull = false,
    int? heartRateLow,
    bool heartRateLowSetToNull = false,
    int? heartRateHigh,
    bool heartRateHighSetToNull = false,
    String? words,
    bool wordsSetToNull = false,
  }) => FlatAlternative(
    reps: reps ?? this.reps,
    minutes: minutes ?? this.minutes,
    wattsLow: wattsLowSetToNull ? null : wattsLow ?? this.wattsLow,
    wattsHigh: wattsHighSetToNull ? null : wattsHigh ?? this.wattsHigh,
    heartRateLow: heartRateLowSetToNull ? null : heartRateLow ?? this.heartRateLow,
    heartRateHigh: heartRateHighSetToNull ? null : heartRateHigh ?? this.heartRateHigh,
    words: wordsSetToNull ? null : words ?? this.words,
  );

  /// Returns a new [FlatAlternative] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static FlatAlternative? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'reps'), 'Required key "FlatAlternative[reps]" is missing from JSON.');
        assert(json[r'reps'] != null, 'Required key "FlatAlternative[reps]" has a null value in JSON.');
        assert(json.containsKey(r'minutes'), 'Required key "FlatAlternative[minutes]" is missing from JSON.');
        assert(json[r'minutes'] != null, 'Required key "FlatAlternative[minutes]" has a null value in JSON.');
        assert(json.containsKey(r'wattsLow'), 'Required key "FlatAlternative[wattsLow]" is missing from JSON.');
        assert(json.containsKey(r'wattsHigh'), 'Required key "FlatAlternative[wattsHigh]" is missing from JSON.');
        assert(json.containsKey(r'heartRateLow'), 'Required key "FlatAlternative[heartRateLow]" is missing from JSON.');
        assert(json.containsKey(r'heartRateHigh'), 'Required key "FlatAlternative[heartRateHigh]" is missing from JSON.');
        assert(json.containsKey(r'words'), 'Required key "FlatAlternative[words]" is missing from JSON.');
        return true;
      }());

      return FlatAlternative(
        reps: mapValueOfType<int>(json, r'reps')!,
        minutes: mapValueOfType<int>(json, r'minutes')!,
        wattsLow: mapValueOfType<int>(json, r'wattsLow'),
        wattsHigh: mapValueOfType<int>(json, r'wattsHigh'),
        heartRateLow: mapValueOfType<int>(json, r'heartRateLow'),
        heartRateHigh: mapValueOfType<int>(json, r'heartRateHigh'),
        words: mapValueOfType<String>(json, r'words'),
      );
    }
    return null;
  }

  static List<FlatAlternative> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <FlatAlternative>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = FlatAlternative.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, FlatAlternative> mapFromJson(dynamic json) {
    final map = <String, FlatAlternative>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = FlatAlternative.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of FlatAlternative-objects as value to a dart map
  static Map<String, List<FlatAlternative>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<FlatAlternative>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = FlatAlternative.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'reps',
    'minutes',
    'wattsLow',
    'wattsHigh',
    'heartRateLow',
    'heartRateHigh',
    'words',
  };
}

