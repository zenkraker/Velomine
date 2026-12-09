import '../../core/command.dart';
import '../../core/location_service.dart';
import '../../core/user_message.dart';

import 'package:velomine_api/api.dart';

/// Where the position shown on the nearby page came from.
enum NearbyOrigin { device, saved, none }

/// Clubs within reach, the one open ask, and how the position was found.
class NearbyClubsState {
  const NearbyClubsState({
    this.clubs = const [],
    this.request,
    this.position,
    this.origin = NearbyOrigin.none,
    this.locating = false,
    this.askedDevice = false,
    this.search = '',
    this.discipline,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<NearbyClubResponse> clubs;
  final PendingJoinRequestResponse? request;
  final GeoPoint? position;
  final NearbyOrigin origin;

  /// The device lookup is in flight.
  final bool locating;

  /// The device could not help and the rider has not picked a point yet.
  final bool askedDevice;

  /// The widest reach the server allows: the page shows every club within it, nearest first.
  static const radiusKm = 200;

  /// What the rider typed in the search field, and the discipline chip chosen (null is All).
  final String search;
  final String? discipline;

  final CommandState<NearbyClubsResponse?> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  bool get isFiltered => search.trim().isNotEmpty || discipline != null;

  bool get usingSavedPoint => origin == NearbyOrigin.saved && position != null;

  NearbyClubsState copyWith({
    List<NearbyClubResponse>? clubs,
    PendingJoinRequestResponse? request,
    bool clearRequest = false,
    GeoPoint? position,
    NearbyOrigin? origin,
    bool? locating,
    bool? askedDevice,
    String? search,
    String? discipline,
    bool clearDiscipline = false,
    CommandState<NearbyClubsResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => NearbyClubsState(
    clubs: clubs ?? this.clubs,
    request: clearRequest ? null : (request ?? this.request),
    position: position ?? this.position,
    origin: origin ?? this.origin,
    locating: locating ?? this.locating,
    askedDevice: askedDevice ?? this.askedDevice,
    search: search ?? this.search,
    discipline: clearDiscipline ? null : (discipline ?? this.discipline),
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}
