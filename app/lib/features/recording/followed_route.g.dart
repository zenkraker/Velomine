// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'followed_route.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
/// so the card shows no map rather than a wrong one.

@ProviderFor(followedRouteLine)
final followedRouteLineProvider = FollowedRouteLineFamily._();

/// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
/// so the card shows no map rather than a wrong one.

final class FollowedRouteLineProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LatLon>>,
          List<LatLon>,
          FutureOr<List<LatLon>>
        >
    with $FutureModifier<List<LatLon>>, $FutureProvider<List<LatLon>> {
  /// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
  /// so the card shows no map rather than a wrong one.
  FollowedRouteLineProvider._({
    required FollowedRouteLineFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'followedRouteLineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$followedRouteLineHash();

  @override
  String toString() {
    return r'followedRouteLineProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<LatLon>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LatLon>> create(Ref ref) {
    final argument = this.argument as String;
    return followedRouteLine(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is FollowedRouteLineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$followedRouteLineHash() => r'122c4f11a5e2db626d90db0a7e1ed010d92b7b21';

/// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
/// so the card shows no map rather than a wrong one.

final class FollowedRouteLineFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<LatLon>>, String> {
  FollowedRouteLineFamily._()
    : super(
        retry: null,
        name: r'followedRouteLineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The line of the route an activity follows, for the live map. Empty when the route is gone or no longer visible,
  /// so the card shows no map rather than a wrong one.

  FollowedRouteLineProvider call(String routeId) =>
      FollowedRouteLineProvider._(argument: routeId, from: this);

  @override
  String toString() => r'followedRouteLineProvider';
}
