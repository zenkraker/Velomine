//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class AddLongTermGoalRequest {
  /// Returns a new [AddLongTermGoalRequest] instance.
  AddLongTermGoalRequest({
    required this.kind,
    this.target = const Optional.absent(),
  });

  final String kind;

  /// Minimum value: 0
  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> target;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AddLongTermGoalRequest &&
    other.kind == kind &&
    other.target == target;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (kind.hashCode) +
    (target == null ? 0 : target!.hashCode);

  @override
  String toString() => 'AddLongTermGoalRequest[kind=$kind, target=$target]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'kind'] = this.kind;
    if (this.target.isPresent) {
      final value = this.target.value;
      json[r'target'] = value;
    }
    return json;
  }

  /// Clones this instance of [AddLongTermGoalRequest] and returns a new one where some of the
  /// properties have changed.
  AddLongTermGoalRequest copyWith({
    String? kind,
    Optional<double?>? target,
  }) => AddLongTermGoalRequest(
    kind: kind ?? this.kind,
    target: target ?? this.target,
  );

  /// Returns a new [AddLongTermGoalRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AddLongTermGoalRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'kind'), 'Required key "AddLongTermGoalRequest[kind]" is missing from JSON.');
        assert(json[r'kind'] != null, 'Required key "AddLongTermGoalRequest[kind]" has a null value in JSON.');
        return true;
      }());

      return AddLongTermGoalRequest(
        kind: mapValueOfType<String>(json, r'kind')!,
        target: json.containsKey(r'target') ? Optional.present(mapValueOfType<double>(json, r'target')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<AddLongTermGoalRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AddLongTermGoalRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AddLongTermGoalRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AddLongTermGoalRequest> mapFromJson(dynamic json) {
    final map = <String, AddLongTermGoalRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AddLongTermGoalRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AddLongTermGoalRequest-objects as value to a dart map
  static Map<String, List<AddLongTermGoalRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AddLongTermGoalRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AddLongTermGoalRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'kind',
  };
}

