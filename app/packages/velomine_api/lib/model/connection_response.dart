//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class ConnectionResponse {
  /// Returns a new [ConnectionResponse] instance.
  ConnectionResponse({
    required this.service,
    required this.connected,
    required this.connectedAt,
    required this.lastSyncAt,
    required this.error,
    required this.importing,
  });

  final String service;

  final bool connected;

  final DateTime? connectedAt;

  final DateTime? lastSyncAt;

  final String? error;

  final bool importing;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ConnectionResponse &&
    other.service == service &&
    other.connected == connected &&
    other.connectedAt == connectedAt &&
    other.lastSyncAt == lastSyncAt &&
    other.error == error &&
    other.importing == importing;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (service.hashCode) +
    (connected.hashCode) +
    (connectedAt == null ? 0 : connectedAt!.hashCode) +
    (lastSyncAt == null ? 0 : lastSyncAt!.hashCode) +
    (error == null ? 0 : error!.hashCode) +
    (importing.hashCode);

  @override
  String toString() => 'ConnectionResponse[service=$service, connected=$connected, connectedAt=$connectedAt, lastSyncAt=$lastSyncAt, error=$error, importing=$importing]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'service'] = this.service;
      json[r'connected'] = this.connected;
    if (this.connectedAt != null) {
      json[r'connectedAt'] = this.connectedAt!.toUtc().toIso8601String();
    } else {
      json[r'connectedAt'] = null;
    }
    if (this.lastSyncAt != null) {
      json[r'lastSyncAt'] = this.lastSyncAt!.toUtc().toIso8601String();
    } else {
      json[r'lastSyncAt'] = null;
    }
    if (this.error != null) {
      json[r'error'] = this.error;
    } else {
      json[r'error'] = null;
    }
      json[r'importing'] = this.importing;
    return json;
  }

  /// Clones this instance of [ConnectionResponse] and returns a new one where some of the
  /// properties have changed.
  ConnectionResponse copyWith({
    String? service,
    bool? connected,
    DateTime? connectedAt,
    bool connectedAtSetToNull = false,
    DateTime? lastSyncAt,
    bool lastSyncAtSetToNull = false,
    String? error,
    bool errorSetToNull = false,
    bool? importing,
  }) => ConnectionResponse(
    service: service ?? this.service,
    connected: connected ?? this.connected,
    connectedAt: connectedAtSetToNull ? null : connectedAt ?? this.connectedAt,
    lastSyncAt: lastSyncAtSetToNull ? null : lastSyncAt ?? this.lastSyncAt,
    error: errorSetToNull ? null : error ?? this.error,
    importing: importing ?? this.importing,
  );

  /// Returns a new [ConnectionResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static ConnectionResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'service'), 'Required key "ConnectionResponse[service]" is missing from JSON.');
        assert(json[r'service'] != null, 'Required key "ConnectionResponse[service]" has a null value in JSON.');
        assert(json.containsKey(r'connected'), 'Required key "ConnectionResponse[connected]" is missing from JSON.');
        assert(json[r'connected'] != null, 'Required key "ConnectionResponse[connected]" has a null value in JSON.');
        assert(json.containsKey(r'connectedAt'), 'Required key "ConnectionResponse[connectedAt]" is missing from JSON.');
        assert(json.containsKey(r'lastSyncAt'), 'Required key "ConnectionResponse[lastSyncAt]" is missing from JSON.');
        assert(json.containsKey(r'error'), 'Required key "ConnectionResponse[error]" is missing from JSON.');
        assert(json.containsKey(r'importing'), 'Required key "ConnectionResponse[importing]" is missing from JSON.');
        assert(json[r'importing'] != null, 'Required key "ConnectionResponse[importing]" has a null value in JSON.');
        return true;
      }());

      return ConnectionResponse(
        service: mapValueOfType<String>(json, r'service')!,
        connected: mapValueOfType<bool>(json, r'connected')!,
        connectedAt: mapDateTime(json, r'connectedAt', r''),
        lastSyncAt: mapDateTime(json, r'lastSyncAt', r''),
        error: mapValueOfType<String>(json, r'error'),
        importing: mapValueOfType<bool>(json, r'importing')!,
      );
    }
    return null;
  }

  static List<ConnectionResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ConnectionResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ConnectionResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ConnectionResponse> mapFromJson(dynamic json) {
    final map = <String, ConnectionResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = ConnectionResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ConnectionResponse-objects as value to a dart map
  static Map<String, List<ConnectionResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ConnectionResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ConnectionResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'service',
    'connected',
    'connectedAt',
    'lastSyncAt',
    'error',
    'importing',
  };
}

