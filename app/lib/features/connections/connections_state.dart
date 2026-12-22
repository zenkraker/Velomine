import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';

/// The services this server offers and the rider's connection to each.
class ConnectionsState {
  const ConnectionsState({
    this.connections = const [],
    this.load = const CommandState.idle(),
    this.change = const CommandState.idle(),
    this.messages = const [],
  });

  /// Empty when the operator set up no service.
  final List<ConnectionResponse> connections;
  final CommandState<ConnectionsResponse?> load;

  /// Connecting or disconnecting.
  final VoidCommand change;
  final List<UserMessage> messages;

  ConnectionsState copyWith({
    List<ConnectionResponse>? connections,
    CommandState<ConnectionsResponse?>? load,
    VoidCommand? change,
    List<UserMessage>? messages,
  }) => ConnectionsState(
    connections: connections ?? this.connections,
    load: load ?? this.load,
    change: change ?? this.change,
    messages: messages ?? this.messages,
  );
}
