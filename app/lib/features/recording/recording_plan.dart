/// What the rider starts from Next: the ride type the plan sets and, for a route, the route the activity follows.
/// Training and club activities carry no route; only "Ride this" sets [followedRouteId].
class RecordingPlan {
  const RecordingPlan({required this.rideType, this.followedRouteId});

  final String rideType;

  final String? followedRouteId;
}
