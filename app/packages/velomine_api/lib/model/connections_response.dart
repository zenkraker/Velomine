//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ConnectionsResponse {
  /// Returns a new [ConnectionsResponse] instance.
  ConnectionsResponse({
    this.connections = const [],
  });

  final List<ConnectionResponse> connections;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ConnectionsResponse &&
    _deepEquality.equals(other.connections, connections);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (connections.hashCode);

  @override
  String toString() => 'ConnectionsResponse[connections=$connections]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'connections'] = this.connections;
    return json;
  }

  /// Clones this instance of [ConnectionsResponse] and returns a new one where some of the
  /// properties have changed.
  ConnectionsResponse copyWith({
    List<ConnectionResponse>? connections,
  }) => ConnectionsResponse(
    connections: connections ?? this.connections,
  );

  /// Returns a new [ConnectionsResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ConnectionsResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'connections'), 'Required key "ConnectionsResponse[connections]" is missing from JSON.');
        assert(json[r'connections'] != null, 'Required key "ConnectionsResponse[connections]" has a null value in JSON.');
        return true;
      }());

      return ConnectionsResponse(
        connections: ConnectionResponse.listFromJson(json[r'connections']),
      );
    }
    return null;
  }

  static List<ConnectionsResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ConnectionsResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ConnectionsResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ConnectionsResponse> mapFromJson(dynamic json) {
    final map = <String, ConnectionsResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ConnectionsResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ConnectionsResponse-objects as value to a dart map
  static Map<String, List<ConnectionsResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ConnectionsResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ConnectionsResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'connections',
  };
}

