//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class GoalSentenceRequest {
  /// Returns a new [GoalSentenceRequest] instance.
  GoalSentenceRequest({
    required this.text,
  });

  final String text;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GoalSentenceRequest &&
    other.text == text;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (text.hashCode);

  @override
  String toString() => 'GoalSentenceRequest[text=$text]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'text'] = this.text;
    return json;
  }

  /// Clones this instance of [GoalSentenceRequest] and returns a new one where some of the
  /// properties have changed.
  GoalSentenceRequest copyWith({
    String? text,
  }) => GoalSentenceRequest(
    text: text ?? this.text,
  );

  /// Returns a new [GoalSentenceRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GoalSentenceRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'text'), 'Required key "GoalSentenceRequest[text]" is missing from JSON.');
        assert(json[r'text'] != null, 'Required key "GoalSentenceRequest[text]" has a null value in JSON.');
        return true;
      }());

      return GoalSentenceRequest(
        text: mapValueOfType<String>(json, r'text')!,
      );
    }
    return null;
  }

  static List<GoalSentenceRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GoalSentenceRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GoalSentenceRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GoalSentenceRequest> mapFromJson(dynamic json) {
    final map = <String, GoalSentenceRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GoalSentenceRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GoalSentenceRequest-objects as value to a dart map
  static Map<String, List<GoalSentenceRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GoalSentenceRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GoalSentenceRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'text',
  };
}

