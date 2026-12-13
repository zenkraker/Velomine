import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/geo.dart';
import '../../core/user_message.dart';

const routeSurfaceIds = ['road', 'gravel', 'mountain', 'mixed'];
const routeSortIds = ['newest', 'shortest', 'longest'];

/// The orders of the list beside the map: the server's ranking, or by distance. A route has no date there.
const routeSearchSortIds = ['best', 'shortest', 'longest'];

/// Which routes the Routes page lists: the member's own, or the ones other riders shared with them.
const routeScopeIds = ['mine', 'shared', 'search', 'picked'];

/// The member's routes, or the ones shared with them, with the order and the surface the member asked for.
class RoutesState {
  const RoutesState({
    this.routes = const [],
    this.scope = 'mine',
    this.sort = 'newest',
    this.surface,
    this.load = const CommandState.idle(),
    this.messages = const [],
  });

  final List<RouteSummaryResponse> routes;
  final String scope;
  final String sort;
  final String? surface;
  final CommandState<List<RouteSummaryResponse>> load;
  final List<UserMessage> messages;

  RoutesState copyWith({
    List<RouteSummaryResponse>? routes,
    String? scope,
    String? sort,
    String? surface,
    bool clearSurface = false,
    CommandState<List<RouteSummaryResponse>>? load,
    List<UserMessage>? messages,
  }) => RoutesState(
    routes: routes ?? this.routes,
    scope: scope ?? this.scope,
    sort: sort ?? this.sort,
    surface: clearSurface ? null : surface ?? this.surface,
    load: load ?? this.load,
    messages: messages ?? this.messages,
  );
}

/// The routes the rider picked with "Ride this", shared by every screen that offers the button.
class PickedRoutesState {
  const PickedRoutesState({
    this.routes = const [],
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<RouteSummaryResponse> routes;
  final CommandState<List<RouteSummaryResponse>> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  bool has(String routeId) => routes.any((route) => route.id == routeId);

  PickedRoutesState copyWith({
    List<RouteSummaryResponse>? routes,
    CommandState<List<RouteSummaryResponse>>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => PickedRoutesState(
    routes: routes ?? this.routes,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// The map search: where the map is, what the rider asked for exactly, and the routes the server found in view.
class RouteSearchState {
  const RouteSearchState({
    required this.center,
    required this.zoom,
    this.view,
    this.surface,
    this.maxDistanceM,
    this.maxTimeS,
    this.easy = false,
    this.sort = 'best',
    this.wishes = const [],
    this.conflicts = const [],
    this.unusable = const [],
    this.hits = const [],
    this.hasMore = false,
    this.selectedId,
    this.load = const CommandState.idle(),
    this.reading = const CommandState.idle(),
    this.messages = const [],
  });

  /// Where the map is centred and how far it is zoomed, so the view survives a rebuild.
  final LatLon center;
  final double zoom;

  /// What the map shows now; null until it is ready.
  final MapView? view;
  final String? surface;
  final double? maxDistanceM;
  final double? maxTimeS;

  /// Only routes the rider can ride at their easy effort.
  final bool easy;

  /// The order of the list beside the map: the server's ranking (`best`), or by distance.
  final String sort;

  /// The wishes the search applies (easy, steep, loop ...), read from the rider's sentence and kept or dropped by them.
  final List<String> wishes;

  /// Wishes that pull apart, as pairs the rider has not yet chosen between: neither applies until they do.
  final List<RouteIntentConflict> conflicts;

  /// What the rider asked for that the app cannot measure, named back to them; the rest of the sentence applies.
  final List<String> unusable;
  final List<RouteSearchHit> hits;
  final bool hasMore;
  final String? selectedId;
  final CommandState<RouteSearchResponse?> load;

  /// Reading the rider's sentence.
  final CommandState<RouteIntentsResponse?> reading;
  final List<UserMessage> messages;

  /// The hits in the order chosen; the server ranks them best first.
  List<RouteSearchHit> get sortedHits => switch (sort) {
    'shortest' => [...hits]..sort((a, b) => a.distanceM.compareTo(b.distanceM)),
    'longest' => [...hits]..sort((a, b) => b.distanceM.compareTo(a.distanceM)),
    _ => hits,
  };

  RouteSearchHit? get selected {
    for (final hit in hits) {
      if (hit.id == selectedId) return hit;
    }
    return null;
  }

  RouteSearchState copyWith({
    LatLon? center,
    double? zoom,
    MapView? view,
    String? surface,
    bool clearSurface = false,
    double? maxDistanceM,
    bool clearMaxDistance = false,
    double? maxTimeS,
    bool clearMaxTime = false,
    bool? easy,
    String? sort,
    List<String>? wishes,
    List<RouteIntentConflict>? conflicts,
    List<String>? unusable,
    List<RouteSearchHit>? hits,
    bool? hasMore,
    String? selectedId,
    bool clearSelected = false,
    CommandState<RouteSearchResponse?>? load,
    CommandState<RouteIntentsResponse?>? reading,
    List<UserMessage>? messages,
  }) => RouteSearchState(
    center: center ?? this.center,
    zoom: zoom ?? this.zoom,
    view: view ?? this.view,
    surface: clearSurface ? null : surface ?? this.surface,
    maxDistanceM: clearMaxDistance ? null : maxDistanceM ?? this.maxDistanceM,
    maxTimeS: clearMaxTime ? null : maxTimeS ?? this.maxTimeS,
    easy: easy ?? this.easy,
    sort: sort ?? this.sort,
    wishes: wishes ?? this.wishes,
    conflicts: conflicts ?? this.conflicts,
    unusable: unusable ?? this.unusable,
    hits: hits ?? this.hits,
    hasMore: hasMore ?? this.hasMore,
    selectedId: clearSelected ? null : selectedId ?? this.selectedId,
    load: load ?? this.load,
    reading: reading ?? this.reading,
    messages: messages ?? this.messages,
  );
}

/// The routes a moderator may act on: reported ones and the ones already hidden, within their own scope.
class RouteReportsState {
  const RouteReportsState({
    this.reports = const [],
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<ReportedRouteResponse> reports;
  final CommandState<List<ReportedRouteResponse>> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  RouteReportsState copyWith({
    List<ReportedRouteResponse>? reports,
    CommandState<List<ReportedRouteResponse>>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => RouteReportsState(
    reports: reports ?? this.reports,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// One route with its line.
class RouteDetailState {
  const RouteDetailState({
    this.detail,
    this.notFound = false,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final RouteDetailResponse? detail;
  final bool notFound;
  final CommandState<RouteDetailResponse?> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  RouteDetailState copyWith({
    RouteDetailResponse? detail,
    bool? notFound,
    CommandState<RouteDetailResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => RouteDetailState(
    detail: detail ?? this.detail,
    notFound: notFound ?? this.notFound,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// Adding a route: the member's rides to take a line from, or a GPX file, then the line as it will be stored.
class AddRouteState {
  const AddRouteState({
    this.rides = const [],
    this.ridesLoad = const CommandState.idle(),
    this.draft,
    this.draftForRideId,
    this.draftLoad = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<RideResponse> rides;
  final CommandState<List<RideResponse>> ridesLoad;

  /// The line as it will be stored, with the privacy rules already applied.
  final RouteDraftResponse? draft;
  final String? draftForRideId;
  final CommandState<RouteDraftResponse?> draftLoad;
  final CommandState<RouteDetailResponse?> action;
  final List<UserMessage> messages;

  AddRouteState copyWith({
    List<RideResponse>? rides,
    CommandState<List<RideResponse>>? ridesLoad,
    RouteDraftResponse? draft,
    String? draftForRideId,
    CommandState<RouteDraftResponse?>? draftLoad,
    CommandState<RouteDetailResponse?>? action,
    List<UserMessage>? messages,
  }) => AddRouteState(
    rides: rides ?? this.rides,
    ridesLoad: ridesLoad ?? this.ridesLoad,
    draft: draft ?? this.draft,
    draftForRideId: draftForRideId ?? this.draftForRideId,
    draftLoad: draftLoad ?? this.draftLoad,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// Changing a route's name, description and surface. The line never changes.
class RouteEditState {
  const RouteEditState({
    this.detail,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final RouteDetailResponse? detail;
  final CommandState<RouteDetailResponse?> load;
  final CommandState<RouteSummaryResponse?> action;
  final List<UserMessage> messages;

  RouteEditState copyWith({
    RouteDetailResponse? detail,
    CommandState<RouteDetailResponse?>? load,
    CommandState<RouteSummaryResponse?>? action,
    List<UserMessage>? messages,
  }) => RouteEditState(
    detail: detail ?? this.detail,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}
