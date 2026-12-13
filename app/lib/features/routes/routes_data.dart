import 'package:file_selector/file_selector.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/geo.dart';
import '../../core/result.dart';

part 'routes_data.g.dart';

/// The request that adds a draft as a route. A ride's draft goes by its [rideId], and the server reads the line from the
/// ride again; a file's draft goes as the line it was read into. Absent fields are left to the server's own defaults.
CreateRouteRequest requestFromDraft(
  RouteDraftResponse draft, {
  required String name,
  required String surface,
  String? rideId,
  String? audience,
  String? description,
}) => CreateRouteRequest(
  name: name,
  surface: surface,
  audience: audience == null
      ? const Optional.absent()
      : Optional.present(audience),
  description: description == null || description.trim().isEmpty
      ? const Optional.absent()
      : Optional.present(description.trim()),
  rideId: rideId == null ? const Optional.absent() : Optional.present(rideId),
  latitude: rideId != null
      ? const Optional.absent()
      : Optional.present(draft.latitude),
  longitude: rideId != null
      ? const Optional.absent()
      : Optional.present(draft.longitude),
  elevation: rideId != null || draft.elevation == null
      ? const Optional.absent()
      : Optional.present(draft.elevation),
);

/// The route library endpoints as values: the ViewModels never see an exception.
class RoutesData {
  RoutesData(this._api, this._rides);

  final RoutesApi _api;
  final RidesApi _rides;

  Future<Result<List<RouteSummaryResponse>>> list({
    String? sort,
    String? surface,
  }) async =>
      (await _api
              .listRoutes(sort: sort, surface: surface)
              .guard(FailureAction.loadRoutes))
          .map((page) => page?.routes ?? const <RouteSummaryResponse>[]);

  /// The routes the member picked with "Ride this", the latest pick first.
  Future<Result<List<RouteSummaryResponse>>> picked() async =>
      (await _api.listRoutes(picked: true).guard(FailureAction.loadRoutes))
          .map((page) => page?.routes ?? const <RouteSummaryResponse>[]);

  Future<Result<List<RouteSummaryResponse>>> mine() async =>
      (await _api.listMyRoutes().guard(FailureAction.loadRoutes))
          .map((page) => page?.routes ?? const <RouteSummaryResponse>[]);

  /// The routes the member may see whose start is in [view], with their own estimate of each. The server limits the
  /// answer to fifty and ranks it by how near the middle of the view each starts.
  Future<Result<RouteSearchResponse?>> search({
    required MapView view,
    String? surface,
    double? maxDistanceM,
    double? maxTimeS,
    bool easy = false,
    List<String> wishes = const [],
  }) => _api
      .searchRoutes(
        view.south,
        view.north,
        view.west,
        view.east,
        maxDistanceM: maxDistanceM,
        maxTimeS: maxTimeS,
        surface: surface,
        easy: easy ? true : null,
        intents: wishes.isEmpty ? null : wishes.join(','),
      )
      .guard(FailureAction.searchRoutes);

  /// What a typed sentence means: the wishes in it, the ones that pull apart and the ones the app cannot measure. The
  /// sentence goes in the body of a request to this server and is kept nowhere.
  Future<Result<RouteIntentsResponse?>> intents(String text) => _api
      .readRouteIntents(RouteIntentsRequest(text: text))
      .guard(FailureAction.readRouteIntents);

  Future<Result<RouteDetailResponse?>> route(String id) =>
      _api.getRoute(id).guard(FailureAction.loadRoute);

  Future<Result<RouteDetailResponse?>> create(CreateRouteRequest request) =>
      _api.createRoute(request).guard(FailureAction.addRoute);

  Future<Result<RouteSummaryResponse?>> update(
    String id,
    UpdateRouteRequest request,
  ) => _api.updateRoute(id, request).guard(FailureAction.saveRoute);

  /// Who may see the route: only_me, club or everyone. Only_me withdraws it; the route stays with its owner.
  Future<Result<RouteSummaryResponse?>> setAudience(
    String id,
    String audience,
  ) => _api
      .setRouteAudience(id, SetRouteAudienceRequest(audience: audience))
      .guard(FailureAction.saveRoute);

  /// Tells the moderators of the route's audience what is wrong with it. Reporting twice changes nothing.
  Future<Result<void>> report(String id, String reason) => _api
      .reportRoute(id, ReportRouteRequest(reason: reason))
      .guard(FailureAction.reportRoute);

  /// The reported and hidden routes in the member's moderation scope; empty for a member who moderates nothing.
  Future<Result<List<ReportedRouteResponse>>> reports() async =>
      (await _api.listRouteReports().guard(FailureAction.loadRouteReports))
          .map((page) => page?.routes ?? const <ReportedRouteResponse>[]);

  /// "Ride this": picks the route, which lists it on Home and in the recorder.
  Future<Result<void>> pick(String id) =>
      _api.pickRoute(id).guard(FailureAction.pickRoute);

  /// Takes the route off the rider's picks.
  Future<Result<void>> unpick(String id) =>
      _api.unpickRoute(id).guard(FailureAction.unpickRoute);

  Future<Result<void>> hide(String id) =>
      _api.hideRoute(id).guard(FailureAction.moderateRoute);

  Future<Result<void>> show(String id) =>
      _api.showRoute(id).guard(FailureAction.moderateRoute);

  Future<Result<void>> delete(String id) =>
      _api.deleteRoute(id).guard(FailureAction.deleteRoute);

  Future<Result<RouteDownloadLinkResponse?>> downloadLink(String id) =>
      _api.createRouteDownloadLink(id).guard(FailureAction.loadRoute);

  /// The member's own ride as the people they share it with will see it, privacy rules applied.
  Future<Result<RouteDraftResponse?>> rideDraft(String rideId) =>
      _rides.routesGetRideRouteDraft(rideId).guard(FailureAction.addRoute);

  Future<Result<RouteDraftResponse?>> gpxDraft(XFile file) => (() async {
    final upload = MultipartFile.fromBytes(
      'file',
      await file.readAsBytes(),
      filename: file.name,
    );
    return await _api.readGpxRouteDraft(upload);
  })().guard(FailureAction.addRoute);

  /// A GPX file as a route of the rider's own: read into a line, then added under the file's own name, for the rider only.
  Future<Result<RouteDetailResponse?>> addFromGpx(XFile file) async {
    final draft = await gpxDraft(file);
    if (draft case Failed(:final failure)) return Failed(failure);
    final line = draft.valueOrNull!;
    final name =
        line.name ??
        file.name.replaceFirst(RegExp(r'\.gpx$', caseSensitive: false), '');
    return create(requestFromDraft(line, name: name, surface: 'road'));
  }

  Future<Result<List<RideResponse>>> readyRides() async =>
      (await _rides.listRides().guard(FailureAction.loadRides)).map(
        (page) => [
          for (final ride in page?.rides ?? const <RideResponse>[])
            // A ride in a virtual world has no place on Earth to make a route from.
            if (ride.status == 'ready' && ride.environment != 'virtual') ride,
        ],
      );
}

@Riverpod(keepAlive: true)
RoutesData routesData(Ref ref) {
  final session = ref.watch(sessionProvider);
  return RoutesData(session.routes, session.rides);
}
