import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The services this server offers and the rider's connection to each.
class ConnectionsState {
  const ConnectionsState({
    this.connections,
    this.load = const CommandState.idle(),
    this.change = const CommandState.idle(),
  });

  /// Null until the server answers. Empty when the operator set up no service.
  final List<ConnectionResponse>? connections;
  final CommandState<ConnectionsResponse?> load;

  /// Connecting or disconnecting.
  final VoidCommand change;

  ConnectionsState copyWith({
    List<ConnectionResponse>? connections,
    CommandState<ConnectionsResponse?>? load,
    VoidCommand? change,
  }) => ConnectionsState(
    connections: connections ?? this.connections,
    load: load ?? this.load,
    change: change ?? this.change,
  );
}
