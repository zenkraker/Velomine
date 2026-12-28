//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class AcceptTermsRequest {
  /// Returns a new [AcceptTermsRequest] instance.
  AcceptTermsRequest({
    required this.termsVersion,
    required this.accepted,
    required this.allowHealthData,
  });

  final int termsVersion;

  final bool accepted;

  final bool allowHealthData;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AcceptTermsRequest &&
    other.termsVersion == termsVersion &&
    other.accepted == accepted &&
    other.allowHealthData == allowHealthData;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (termsVersion.hashCode) +
    (accepted.hashCode) +
    (allowHealthData.hashCode);

  @override
  String toString() => 'AcceptTermsRequest[termsVersion=$termsVersion, accepted=$accepted, allowHealthData=$allowHealthData]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'termsVersion'] = this.termsVersion;
      json[r'accepted'] = this.accepted;
      json[r'allowHealthData'] = this.allowHealthData;
    return json;
  }

  /// Clones this instance of [AcceptTermsRequest] and returns a new one where some of the
  /// properties have changed.
  AcceptTermsRequest copyWith({
    int? termsVersion,
    bool? accepted,
    bool? allowHealthData,
  }) => AcceptTermsRequest(
    termsVersion: termsVersion ?? this.termsVersion,
    accepted: accepted ?? this.accepted,
    allowHealthData: allowHealthData ?? this.allowHealthData,
  );

  /// Returns a new [AcceptTermsRequest] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static AcceptTermsRequest? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'termsVersion'), 'Required key "AcceptTermsRequest[termsVersion]" is missing from JSON.');
        assert(json[r'termsVersion'] != null, 'Required key "AcceptTermsRequest[termsVersion]" has a null value in JSON.');
        assert(json.containsKey(r'accepted'), 'Required key "AcceptTermsRequest[accepted]" is missing from JSON.');
        assert(json[r'accepted'] != null, 'Required key "AcceptTermsRequest[accepted]" has a null value in JSON.');
        assert(json.containsKey(r'allowHealthData'), 'Required key "AcceptTermsRequest[allowHealthData]" is missing from JSON.');
        assert(json[r'allowHealthData'] != null, 'Required key "AcceptTermsRequest[allowHealthData]" has a null value in JSON.');
        return true;
      }());

      return AcceptTermsRequest(
        termsVersion: mapValueOfType<int>(json, r'termsVersion')!,
        accepted: mapValueOfType<bool>(json, r'accepted')!,
        allowHealthData: mapValueOfType<bool>(json, r'allowHealthData')!,
      );
    }
    return null;
  }

  static List<AcceptTermsRequest> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AcceptTermsRequest>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AcceptTermsRequest.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AcceptTermsRequest> mapFromJson(dynamic json) {
    final map = <String, AcceptTermsRequest>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = AcceptTermsRequest.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AcceptTermsRequest-objects as value to a dart map
  static Map<String, List<AcceptTermsRequest>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AcceptTermsRequest>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AcceptTermsRequest.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'termsVersion',
    'accepted',
    'allowHealthData',
  };
}

