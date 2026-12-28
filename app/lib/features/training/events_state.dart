import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The rider's races and other events, next first, and the routes one can be attached to.
class EventsState {
  const EventsState({
    this.events = const [],
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.routes = const [],
    this.routesLoad = const CommandState.idle(),
    this.importing = const CommandState.idle(),
  });

  final List<EventResponse> events;
  final CommandState<List<EventResponse>> load;
  final VoidCommand action;

  /// The routes the rider may see, for the form's picker.
  final List<RouteSummaryResponse> routes;
  final CommandState<List<RouteSummaryResponse>> routesLoad;

  /// Turning a GPX file into a route to attach.
  final CommandState<RouteDetailResponse?> importing;
  EventsState copyWith({
    List<EventResponse>? events,
    CommandState<List<EventResponse>>? load,
    VoidCommand? action,
    List<RouteSummaryResponse>? routes,
    CommandState<List<RouteSummaryResponse>>? routesLoad,
    CommandState<RouteDetailResponse?>? importing,
  }) => EventsState(
    events: events ?? this.events,
    load: load ?? this.load,
    action: action ?? this.action,
    routes: routes ?? this.routes,
    routesLoad: routesLoad ?? this.routesLoad,
    importing: importing ?? this.importing,
  );
}
