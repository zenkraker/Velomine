//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ReportedRiderResponse {
  /// Returns a new [ReportedRiderResponse] instance.
  ReportedRiderResponse({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.isLockedOut,
    this.reasons = const [],
  });

  final String userId;

  final String displayName;

  final String email;

  final bool isLockedOut;

  final List<String> reasons;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportedRiderResponse &&
    other.userId == userId &&
    other.displayName == displayName &&
    other.email == email &&
    other.isLockedOut == isLockedOut &&
    _deepEquality.equals(other.reasons, reasons);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (userId.hashCode) +
    (displayName.hashCode) +
    (email.hashCode) +
    (isLockedOut.hashCode) +
    (reasons.hashCode);

  @override
  String toString() => 'ReportedRiderResponse[userId=$userId, displayName=$displayName, email=$email, isLockedOut=$isLockedOut, reasons=$reasons]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'userId'] = this.userId;
      json[r'displayName'] = this.displayName;
      json[r'email'] = this.email;
      json[r'isLockedOut'] = this.isLockedOut;
      json[r'reasons'] = this.reasons;
    return json;
  }

  /// Clones this instance of [ReportedRiderResponse] and returns a new one where some of the
  /// properties have changed.
  ReportedRiderResponse copyWith({
    String? userId,
    String? displayName,
    String? email,
    bool? isLockedOut,
    List<String>? reasons,
  }) => ReportedRiderResponse(
    userId: userId ?? this.userId,
    displayName: displayName ?? this.displayName,
    email: email ?? this.email,
    isLockedOut: isLockedOut ?? this.isLockedOut,
    reasons: reasons ?? this.reasons,
  );

  /// Returns a new [ReportedRiderResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ReportedRiderResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'userId'), 'Required key "ReportedRiderResponse[userId]" is missing from JSON.');
        assert(json[r'userId'] != null, 'Required key "ReportedRiderResponse[userId]" has a null value in JSON.');
        assert(json.containsKey(r'displayName'), 'Required key "ReportedRiderResponse[displayName]" is missing from JSON.');
        assert(json[r'displayName'] != null, 'Required key "ReportedRiderResponse[displayName]" has a null value in JSON.');
        assert(json.containsKey(r'email'), 'Required key "ReportedRiderResponse[email]" is missing from JSON.');
        assert(json[r'email'] != null, 'Required key "ReportedRiderResponse[email]" has a null value in JSON.');
        assert(json.containsKey(r'isLockedOut'), 'Required key "ReportedRiderResponse[isLockedOut]" is missing from JSON.');
        assert(json[r'isLockedOut'] != null, 'Required key "ReportedRiderResponse[isLockedOut]" has a null value in JSON.');
        assert(json.containsKey(r'reasons'), 'Required key "ReportedRiderResponse[reasons]" is missing from JSON.');
        assert(json[r'reasons'] != null, 'Required key "ReportedRiderResponse[reasons]" has a null value in JSON.');
        return true;
      }());

      return ReportedRiderResponse(
        userId: mapValueOfType<String>(json, r'userId')!,
        displayName: mapValueOfType<String>(json, r'displayName')!,
        email: mapValueOfType<String>(json, r'email')!,
        isLockedOut: mapValueOfType<bool>(json, r'isLockedOut')!,
        reasons: json[r'reasons'] is Iterable
            ? (json[r'reasons'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<ReportedRiderResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportedRiderResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportedRiderResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportedRiderResponse> mapFromJson(dynamic json) {
    final map = <String, ReportedRiderResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ReportedRiderResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportedRiderResponse-objects as value to a dart map
  static Map<String, List<ReportedRiderResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportedRiderResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportedRiderResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'userId',
    'displayName',
    'email',
    'isLockedOut',
    'reasons',
  };
}

