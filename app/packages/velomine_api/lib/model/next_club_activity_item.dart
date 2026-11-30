//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NextClubActivityItem {
  /// Returns a new [NextClubActivityItem] instance.
  NextClubActivityItem({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.meetingName,
    required this.pace,
    required this.routeId,
    required this.routeName,
  });

  final String id;

  final String title;

  final DateTime startsAt;

  final String meetingName;

  final String pace;

  final String? routeId;

  final String? routeName;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextClubActivityItem &&
    other.id == id &&
    other.title == title &&
    other.startsAt == startsAt &&
    other.meetingName == meetingName &&
    other.pace == pace &&
    other.routeId == routeId &&
    other.routeName == routeName;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (title.hashCode) +
    (startsAt.hashCode) +
    (meetingName.hashCode) +
    (pace.hashCode) +
    (routeId == null ? 0 : routeId!.hashCode) +
    (routeName == null ? 0 : routeName!.hashCode);

  @override
  String toString() => 'NextClubActivityItem[id=$id, title=$title, startsAt=$startsAt, meetingName=$meetingName, pace=$pace, routeId=$routeId, routeName=$routeName]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'title'] = this.title;
      json[r'startsAt'] = this.startsAt.toUtc().toIso8601String();
      json[r'meetingName'] = this.meetingName;
      json[r'pace'] = this.pace;
    if (this.routeId != null) {
      json[r'routeId'] = this.routeId;
    } else {
      json[r'routeId'] = null;
    }
    if (this.routeName != null) {
      json[r'routeName'] = this.routeName;
    } else {
      json[r'routeName'] = null;
    }
    return json;
  }

  /// Clones this instance of [NextClubActivityItem] and returns a new one where some of the
  /// properties have changed.
  NextClubActivityItem copyWith({
    String? id,
    String? title,
    DateTime? startsAt,
    String? meetingName,
    String? pace,
    String? routeId,
    bool routeIdSetToNull = false,
    String? routeName,
    bool routeNameSetToNull = false,
  }) => NextClubActivityItem(
    id: id ?? this.id,
    title: title ?? this.title,
    startsAt: startsAt ?? this.startsAt,
    meetingName: meetingName ?? this.meetingName,
    pace: pace ?? this.pace,
    routeId: routeIdSetToNull ? null : routeId ?? this.routeId,
    routeName: routeNameSetToNull ? null : routeName ?? this.routeName,
  );

  /// Returns a new [NextClubActivityItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextClubActivityItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "NextClubActivityItem[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "NextClubActivityItem[id]" has a null value in JSON.');
        assert(json.containsKey(r'title'), 'Required key "NextClubActivityItem[title]" is missing from JSON.');
        assert(json[r'title'] != null, 'Required key "NextClubActivityItem[title]" has a null value in JSON.');
        assert(json.containsKey(r'startsAt'), 'Required key "NextClubActivityItem[startsAt]" is missing from JSON.');
        assert(json[r'startsAt'] != null, 'Required key "NextClubActivityItem[startsAt]" has a null value in JSON.');
        assert(json.containsKey(r'meetingName'), 'Required key "NextClubActivityItem[meetingName]" is missing from JSON.');
        assert(json[r'meetingName'] != null, 'Required key "NextClubActivityItem[meetingName]" has a null value in JSON.');
        assert(json.containsKey(r'pace'), 'Required key "NextClubActivityItem[pace]" is missing from JSON.');
        assert(json[r'pace'] != null, 'Required key "NextClubActivityItem[pace]" has a null value in JSON.');
        assert(json.containsKey(r'routeId'), 'Required key "NextClubActivityItem[routeId]" is missing from JSON.');
        assert(json.containsKey(r'routeName'), 'Required key "NextClubActivityItem[routeName]" is missing from JSON.');
        return true;
      }());

      return NextClubActivityItem(
        id: mapValueOfType<String>(json, r'id')!,
        title: mapValueOfType<String>(json, r'title')!,
        startsAt: mapDateTime(json, r'startsAt', r'')!,
        meetingName: mapValueOfType<String>(json, r'meetingName')!,
        pace: mapValueOfType<String>(json, r'pace')!,
        routeId: mapValueOfType<String>(json, r'routeId'),
        routeName: mapValueOfType<String>(json, r'routeName'),
      );
    }
    return null;
  }

  static List<NextClubActivityItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextClubActivityItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextClubActivityItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextClubActivityItem> mapFromJson(dynamic json) {
    final map = <String, NextClubActivityItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextClubActivityItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextClubActivityItem-objects as value to a dart map
  static Map<String, List<NextClubActivityItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextClubActivityItem>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextClubActivityItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'title',
    'startsAt',
    'meetingName',
    'pace',
    'routeId',
    'routeName',
  };
}

