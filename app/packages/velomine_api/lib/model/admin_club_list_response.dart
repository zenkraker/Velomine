//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class AdminClubListResponse {
  /// Returns a new [AdminClubListResponse] instance.
  AdminClubListResponse({
    this.clubs = const [],
    this.next = const Optional.absent(),
  });

  final List<AdminClubResponse> clubs;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> next;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AdminClubListResponse &&
    _deepEquality.equals(other.clubs, clubs) &&
    other.next == next;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (clubs.hashCode) +
    (next == null ? 0 : next!.hashCode);

  @override
  String toString() => 'AdminClubListResponse[clubs=$clubs, next=$next]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'clubs'] = this.clubs;
    if (this.next.isPresent) {
      final value = this.next.value;
      json[r'next'] = value;
    }
    return json;
  }

  /// Clones this instance of [AdminClubListResponse] and returns a new one where some of the
  /// properties have changed.
  AdminClubListResponse copyWith({
    List<AdminClubResponse>? clubs,
    Optional<String?>? next,
  }) => AdminClubListResponse(
    clubs: clubs ?? this.clubs,
    next: next ?? this.next,
  );

  /// Returns a new [AdminClubListResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AdminClubListResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'clubs'), 'Required key "AdminClubListResponse[clubs]" is missing from JSON.');
        assert(json[r'clubs'] != null, 'Required key "AdminClubListResponse[clubs]" has a null value in JSON.');
        return true;
      }());

      return AdminClubListResponse(
        clubs: AdminClubResponse.listFromJson(json[r'clubs']),
        next: json.containsKey(r'next') ? Optional.present(mapValueOfType<String>(json, r'next')) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<AdminClubListResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AdminClubListResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AdminClubListResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AdminClubListResponse> mapFromJson(dynamic json) {
    final map = <String, AdminClubListResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AdminClubListResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AdminClubListResponse-objects as value to a dart map
  static Map<String, List<AdminClubListResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AdminClubListResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AdminClubListResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'clubs',
  };
}

