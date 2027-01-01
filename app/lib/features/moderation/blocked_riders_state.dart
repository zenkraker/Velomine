import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The riders the member blocked; null until they are read.
class BlockedRidersState {
  const BlockedRidersState({
    this.riders,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
  });

  final List<BlockedRiderResponse>? riders;
  final CommandState<BlockedRidersResponse?> load;
  final VoidCommand action;

  BlockedRidersState copyWith({
    List<BlockedRiderResponse>? riders,
    CommandState<BlockedRidersResponse?>? load,
    VoidCommand? action,
  }) => BlockedRidersState(
    riders: riders ?? this.riders,
    load: load ?? this.load,
    action: action ?? this.action,
  );
}
