//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NextTrainingItem {
  /// Returns a new [NextTrainingItem] instance.
  NextTrainingItem({
    required this.sessionId,
    required this.englishName,
    required this.italianName,
    required this.minutes,
  });

  final String sessionId;

  final String englishName;

  final String italianName;

  final int minutes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextTrainingItem &&
    other.sessionId == sessionId &&
    other.englishName == englishName &&
    other.italianName == italianName &&
    other.minutes == minutes;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (sessionId.hashCode) +
    (englishName.hashCode) +
    (italianName.hashCode) +
    (minutes.hashCode);

  @override
  String toString() => 'NextTrainingItem[sessionId=$sessionId, englishName=$englishName, italianName=$italianName, minutes=$minutes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'sessionId'] = this.sessionId;
      json[r'englishName'] = this.englishName;
      json[r'italianName'] = this.italianName;
      json[r'minutes'] = this.minutes;
    return json;
  }

  /// Clones this instance of [NextTrainingItem] and returns a new one where some of the
  /// properties have changed.
  NextTrainingItem copyWith({
    String? sessionId,
    String? englishName,
    String? italianName,
    int? minutes,
  }) => NextTrainingItem(
    sessionId: sessionId ?? this.sessionId,
    englishName: englishName ?? this.englishName,
    italianName: italianName ?? this.italianName,
    minutes: minutes ?? this.minutes,
  );

  /// Returns a new [NextTrainingItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextTrainingItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'sessionId'), 'Required key "NextTrainingItem[sessionId]" is missing from JSON.');
        assert(json[r'sessionId'] != null, 'Required key "NextTrainingItem[sessionId]" has a null value in JSON.');
        assert(json.containsKey(r'englishName'), 'Required key "NextTrainingItem[englishName]" is missing from JSON.');
        assert(json[r'englishName'] != null, 'Required key "NextTrainingItem[englishName]" has a null value in JSON.');
        assert(json.containsKey(r'italianName'), 'Required key "NextTrainingItem[italianName]" is missing from JSON.');
        assert(json[r'italianName'] != null, 'Required key "NextTrainingItem[italianName]" has a null value in JSON.');
        assert(json.containsKey(r'minutes'), 'Required key "NextTrainingItem[minutes]" is missing from JSON.');
        assert(json[r'minutes'] != null, 'Required key "NextTrainingItem[minutes]" has a null value in JSON.');
        return true;
      }());

      return NextTrainingItem(
        sessionId: mapValueOfType<String>(json, r'sessionId')!,
        englishName: mapValueOfType<String>(json, r'englishName')!,
        italianName: mapValueOfType<String>(json, r'italianName')!,
        minutes: mapValueOfType<int>(json, r'minutes')!,
      );
    }
    return null;
  }

  static List<NextTrainingItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextTrainingItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextTrainingItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextTrainingItem> mapFromJson(dynamic json) {
    final map = <String, NextTrainingItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextTrainingItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextTrainingItem-objects as value to a dart map
  static Map<String, List<NextTrainingItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextTrainingItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextTrainingItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'sessionId',
    'englishName',
    'italianName',
    'minutes',
  };
}

