//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class GoalSentenceResponse {
  /// Returns a new [GoalSentenceResponse] instance.
  GoalSentenceResponse({
    this.chips = const [],
    this.conflicts = const [],
    this.couldNotUse = const [],
    required this.full,
  });

  final List<GoalChipResponse> chips;

  final List<String> conflicts;

  final List<String> couldNotUse;

  final bool full;

  @override
  bool operator ==(Object other) => identical(this, other) || other is GoalSentenceResponse &&
    _deepEquality.equals(other.chips, chips) &&
    _deepEquality.equals(other.conflicts, conflicts) &&
    _deepEquality.equals(other.couldNotUse, couldNotUse) &&
    other.full == full;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (chips.hashCode) +
    (conflicts.hashCode) +
    (couldNotUse.hashCode) +
    (full.hashCode);

  @override
  String toString() => 'GoalSentenceResponse[chips=$chips, conflicts=$conflicts, couldNotUse=$couldNotUse, full=$full]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'chips'] = this.chips;
      json[r'conflicts'] = this.conflicts;
      json[r'couldNotUse'] = this.couldNotUse;
      json[r'full'] = this.full;
    return json;
  }

  /// Clones this instance of [GoalSentenceResponse] and returns a new one where some of the
  /// properties have changed.
  GoalSentenceResponse copyWith({
    List<GoalChipResponse>? chips,
    List<String>? conflicts,
    List<String>? couldNotUse,
    bool? full,
  }) => GoalSentenceResponse(
    chips: chips ?? this.chips,
    conflicts: conflicts ?? this.conflicts,
    couldNotUse: couldNotUse ?? this.couldNotUse,
    full: full ?? this.full,
  );

  /// Returns a new [GoalSentenceResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static GoalSentenceResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'chips'), 'Required key "GoalSentenceResponse[chips]" is missing from JSON.');
        assert(json[r'chips'] != null, 'Required key "GoalSentenceResponse[chips]" has a null value in JSON.');
        assert(json.containsKey(r'conflicts'), 'Required key "GoalSentenceResponse[conflicts]" is missing from JSON.');
        assert(json[r'conflicts'] != null, 'Required key "GoalSentenceResponse[conflicts]" has a null value in JSON.');
        assert(json.containsKey(r'couldNotUse'), 'Required key "GoalSentenceResponse[couldNotUse]" is missing from JSON.');
        assert(json[r'couldNotUse'] != null, 'Required key "GoalSentenceResponse[couldNotUse]" has a null value in JSON.');
        assert(json.containsKey(r'full'), 'Required key "GoalSentenceResponse[full]" is missing from JSON.');
        assert(json[r'full'] != null, 'Required key "GoalSentenceResponse[full]" has a null value in JSON.');
        return true;
      }());

      return GoalSentenceResponse(
        chips: GoalChipResponse.listFromJson(json[r'chips']),
        conflicts: json[r'conflicts'] is Iterable
            ? (json[r'conflicts'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        couldNotUse: json[r'couldNotUse'] is Iterable
            ? (json[r'couldNotUse'] as Iterable).cast<String>().toList(growable: false)
            : const [],
        full: mapValueOfType<bool>(json, r'full')!,
      );
    }
    return null;
  }

  static List<GoalSentenceResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <GoalSentenceResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = GoalSentenceResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, GoalSentenceResponse> mapFromJson(dynamic json) {
    final map = <String, GoalSentenceResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = GoalSentenceResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of GoalSentenceResponse-objects as value to a dart map
  static Map<String, List<GoalSentenceResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<GoalSentenceResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = GoalSentenceResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'chips',
    'conflicts',
    'couldNotUse',
    'full',
  };
}

