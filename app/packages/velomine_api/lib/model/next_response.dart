//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class NextResponse {
  /// Returns a new [NextResponse] instance.
  NextResponse({
    required this.day,
    required this.training,
    this.clubActivities = const [],
    this.routes = const [],
    this.events = const [],
  });

  final DateTime day;

  final NextTrainingItem? training;

  final List<NextClubActivityItem> clubActivities;

  final List<NextRouteItem> routes;

  final List<NextEventItem> events;

  @override
  bool operator ==(Object other) => identical(this, other) || other is NextResponse &&
    other.day == day &&
    other.training == training &&
    _deepEquality.equals(other.clubActivities, clubActivities) &&
    _deepEquality.equals(other.routes, routes) &&
    _deepEquality.equals(other.events, events);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (day.hashCode) +
    (training == null ? 0 : training!.hashCode) +
    (clubActivities.hashCode) +
    (routes.hashCode) +
    (events.hashCode);

  @override
  String toString() => 'NextResponse[day=$day, training=$training, clubActivities=$clubActivities, routes=$routes, events=$events]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'day'] = _dateFormatter.format(this.day);
    if (this.training != null) {
      json[r'training'] = this.training;
    } else {
      json[r'training'] = null;
    }
      json[r'clubActivities'] = this.clubActivities;
      json[r'routes'] = this.routes;
      json[r'events'] = this.events;
    return json;
  }

  /// Clones this instance of [NextResponse] and returns a new one where some of the
  /// properties have changed.
  NextResponse copyWith({
    DateTime? day,
    NextTrainingItem? training,
    bool trainingSetToNull = false,
    List<NextClubActivityItem>? clubActivities,
    List<NextRouteItem>? routes,
    List<NextEventItem>? events,
  }) => NextResponse(
    day: day ?? this.day,
    training: trainingSetToNull ? null : training ?? this.training,
    clubActivities: clubActivities ?? this.clubActivities,
    routes: routes ?? this.routes,
    events: events ?? this.events,
  );

  /// Returns a new [NextResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static NextResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'day'), 'Required key "NextResponse[day]" is missing from JSON.');
        assert(json[r'day'] != null, 'Required key "NextResponse[day]" has a null value in JSON.');
        assert(json.containsKey(r'training'), 'Required key "NextResponse[training]" is missing from JSON.');
        assert(json.containsKey(r'clubActivities'), 'Required key "NextResponse[clubActivities]" is missing from JSON.');
        assert(json[r'clubActivities'] != null, 'Required key "NextResponse[clubActivities]" has a null value in JSON.');
        assert(json.containsKey(r'routes'), 'Required key "NextResponse[routes]" is missing from JSON.');
        assert(json[r'routes'] != null, 'Required key "NextResponse[routes]" has a null value in JSON.');
        assert(json.containsKey(r'events'), 'Required key "NextResponse[events]" is missing from JSON.');
        assert(json[r'events'] != null, 'Required key "NextResponse[events]" has a null value in JSON.');
        return true;
      }());

      return NextResponse(
        day: mapDateTime(json, r'day', r'')!,
        training: NextTrainingItem.fromJson(json[r'training']),
        clubActivities: NextClubActivityItem.listFromJson(json[r'clubActivities']),
        routes: NextRouteItem.listFromJson(json[r'routes']),
        events: NextEventItem.listFromJson(json[r'events']),
      );
    }
    return null;
  }

  static List<NextResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <NextResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = NextResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, NextResponse> mapFromJson(dynamic json) {
    final map = <String, NextResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = NextResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of NextResponse-objects as value to a dart map
  static Map<String, List<NextResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<NextResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = NextResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'day',
    'training',
    'clubActivities',
    'routes',
    'events',
  };
}

