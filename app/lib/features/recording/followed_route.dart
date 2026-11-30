import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/geo.dart';
import '../routes/routes_data.dart';

part 'followed_route.g.dart';

/// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
/// so the card shows no map rather than a wrong one.
@riverpod
Future<List<LatLon>> followedRouteLine(Ref ref, String routeId) async {
  final route = (await ref.watch(routesDataProvider).route(routeId))
      .valueOrNull;
  if (route == null) return const [];
  return [
    for (var i = 0; i < route.latitude.length; i++)
      (lat: route.latitude[i], lon: route.longitude[i]),
  ];
}
