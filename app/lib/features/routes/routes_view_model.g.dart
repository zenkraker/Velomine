// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routes_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The routes the rider picked with "Ride this": one list for the Picked filter, the count beside it and every
/// button that says "Ride this" or "Picked". Kept for the session, so a pick made anywhere shows everywhere.

@ProviderFor(PickedRoutesViewModel)
final pickedRoutesViewModelProvider = PickedRoutesViewModelProvider._();

/// The routes the rider picked with "Ride this": one list for the Picked filter, the count beside it and every
/// button that says "Ride this" or "Picked". Kept for the session, so a pick made anywhere shows everywhere.
final class PickedRoutesViewModelProvider
    extends $NotifierProvider<PickedRoutesViewModel, PickedRoutesState> {
  /// The routes the rider picked with "Ride this": one list for the Picked filter, the count beside it and every
  /// button that says "Ride this" or "Picked". Kept for the session, so a pick made anywhere shows everywhere.
  PickedRoutesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickedRoutesViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickedRoutesViewModelHash();

  @$internal
  @override
  PickedRoutesViewModel create() => PickedRoutesViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PickedRoutesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PickedRoutesState>(value),
    );
  }
}

String _$pickedRoutesViewModelHash() =>
    r'aff69d6b016ab8e76ffccd5973c881be41563994';

/// The routes the rider picked with "Ride this": one list for the Picked filter, the count beside it and every
/// button that says "Ride this" or "Picked". Kept for the session, so a pick made anywhere shows everywhere.

abstract class _$PickedRoutesViewModel extends $Notifier<PickedRoutesState> {
  PickedRoutesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PickedRoutesState, PickedRoutesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PickedRoutesState, PickedRoutesState>,
              PickedRoutesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
/// when a screen needs it and is rebuilt empty when the account changes.

@ProviderFor(RoutesViewModel)
final routesViewModelProvider = RoutesViewModelProvider._();

/// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
/// when a screen needs it and is rebuilt empty when the account changes.
final class RoutesViewModelProvider
    extends $NotifierProvider<RoutesViewModel, RoutesState> {
  /// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
  /// when a screen needs it and is rebuilt empty when the account changes.
  RoutesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routesViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routesViewModelHash();

  @$internal
  @override
  RoutesViewModel create() => RoutesViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutesState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutesState>(value),
    );
  }
}

String _$routesViewModelHash() => r'b01e7713cb21a95f53d37efaadd77e6aa1dba9fc';

/// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
/// when a screen needs it and is rebuilt empty when the account changes.

abstract class _$RoutesViewModel extends $Notifier<RoutesState> {
  RoutesState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RoutesState, RoutesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RoutesState, RoutesState>,
              RoutesState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The map search of the routes the member may see. Moving or zooming the map asks again once it has been still for a
/// moment; changing a control asks at once. The server answers at most fifty routes, nearest the middle first.

@ProviderFor(RouteSearchViewModel)
final routeSearchViewModelProvider = RouteSearchViewModelProvider._();

/// The map search of the routes the member may see. Moving or zooming the map asks again once it has been still for a
/// moment; changing a control asks at once. The server answers at most fifty routes, nearest the middle first.
final class RouteSearchViewModelProvider
    extends $NotifierProvider<RouteSearchViewModel, RouteSearchState> {
  /// The map search of the routes the member may see. Moving or zooming the map asks again once it has been still for a
  /// moment; changing a control asks at once. The server answers at most fifty routes, nearest the middle first.
  RouteSearchViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeSearchViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeSearchViewModelHash();

  @$internal
  @override
  RouteSearchViewModel create() => RouteSearchViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteSearchState>(value),
    );
  }
}

String _$routeSearchViewModelHash() =>
    r'076e9897132f0cdf2bb23d7af5b4748d8d58ba5f';

/// The map search of the routes the member may see. Moving or zooming the map asks again once it has been still for a
/// moment; changing a control asks at once. The server answers at most fifty routes, nearest the middle first.

abstract class _$RouteSearchViewModel extends $Notifier<RouteSearchState> {
  RouteSearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RouteSearchState, RouteSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RouteSearchState, RouteSearchState>,
              RouteSearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
/// for the routes shared with everyone.

@ProviderFor(RouteReportsViewModel)
final routeReportsViewModelProvider = RouteReportsViewModelProvider._();

/// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
/// for the routes shared with everyone.
final class RouteReportsViewModelProvider
    extends $NotifierProvider<RouteReportsViewModel, RouteReportsState> {
  /// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
  /// for the routes shared with everyone.
  RouteReportsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routeReportsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routeReportsViewModelHash();

  @$internal
  @override
  RouteReportsViewModel create() => RouteReportsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteReportsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteReportsState>(value),
    );
  }
}

String _$routeReportsViewModelHash() =>
    r'b967de8cf3c9008677cdf6baa445d400d8ef0d04';

/// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
/// for the routes shared with everyone.

abstract class _$RouteReportsViewModel extends $Notifier<RouteReportsState> {
  RouteReportsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RouteReportsState, RouteReportsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RouteReportsState, RouteReportsState>,
              RouteReportsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// One route with its line, and what its owner may do with it.

@ProviderFor(RouteDetailViewModel)
final routeDetailViewModelProvider = RouteDetailViewModelFamily._();

/// One route with its line, and what its owner may do with it.
final class RouteDetailViewModelProvider
    extends $NotifierProvider<RouteDetailViewModel, RouteDetailState> {
  /// One route with its line, and what its owner may do with it.
  RouteDetailViewModelProvider._({
    required RouteDetailViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routeDetailViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeDetailViewModelHash();

  @override
  String toString() {
    return r'routeDetailViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RouteDetailViewModel create() => RouteDetailViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteDetailState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteDetailState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RouteDetailViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeDetailViewModelHash() =>
    r'100a32c618d4325437280813386687b1c2209df2';

/// One route with its line, and what its owner may do with it.

final class RouteDetailViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          RouteDetailViewModel,
          RouteDetailState,
          RouteDetailState,
          RouteDetailState,
          String
        > {
  RouteDetailViewModelFamily._()
    : super(
        retry: null,
        name: r'routeDetailViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One route with its line, and what its owner may do with it.

  RouteDetailViewModelProvider call(String id) =>
      RouteDetailViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'routeDetailViewModelProvider';
}

/// One route with its line, and what its owner may do with it.

abstract class _$RouteDetailViewModel extends $Notifier<RouteDetailState> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  RouteDetailState build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RouteDetailState, RouteDetailState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RouteDetailState, RouteDetailState>,
              RouteDetailState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Adding a route from one of the member's rides or from a GPX file.

@ProviderFor(AddRouteViewModel)
final addRouteViewModelProvider = AddRouteViewModelProvider._();

/// Adding a route from one of the member's rides or from a GPX file.
final class AddRouteViewModelProvider
    extends $NotifierProvider<AddRouteViewModel, AddRouteState> {
  /// Adding a route from one of the member's rides or from a GPX file.
  AddRouteViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addRouteViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addRouteViewModelHash();

  @$internal
  @override
  AddRouteViewModel create() => AddRouteViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddRouteState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddRouteState>(value),
    );
  }
}

String _$addRouteViewModelHash() => r'df22f2465c93c63d5d18d38223d59dcb1f53ebde';

/// Adding a route from one of the member's rides or from a GPX file.

abstract class _$AddRouteViewModel extends $Notifier<AddRouteState> {
  AddRouteState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddRouteState, AddRouteState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddRouteState, AddRouteState>,
              AddRouteState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Editing a route's details; the server returns the route's summary.

@ProviderFor(RouteEditViewModel)
final routeEditViewModelProvider = RouteEditViewModelFamily._();

/// Editing a route's details; the server returns the route's summary.
final class RouteEditViewModelProvider
    extends $NotifierProvider<RouteEditViewModel, RouteEditState> {
  /// Editing a route's details; the server returns the route's summary.
  RouteEditViewModelProvider._({
    required RouteEditViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'routeEditViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$routeEditViewModelHash();

  @override
  String toString() {
    return r'routeEditViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RouteEditViewModel create() => RouteEditViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RouteEditState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RouteEditState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RouteEditViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$routeEditViewModelHash() =>
    r'70efa1c058c3cd2644c7161139ab0656d52529cb';

/// Editing a route's details; the server returns the route's summary.

final class RouteEditViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          RouteEditViewModel,
          RouteEditState,
          RouteEditState,
          RouteEditState,
          String
        > {
  RouteEditViewModelFamily._()
    : super(
        retry: null,
        name: r'routeEditViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Editing a route's details; the server returns the route's summary.

  RouteEditViewModelProvider call(String id) =>
      RouteEditViewModelProvider._(argument: id, from: this);

  @override
  String toString() => r'routeEditViewModelProvider';
}

/// Editing a route's details; the server returns the route's summary.

abstract class _$RouteEditViewModel extends $Notifier<RouteEditState> {
  late final _$args = ref.$arg as String;
  String get id => _$args;

  RouteEditState build(String id);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RouteEditState, RouteEditState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RouteEditState, RouteEditState>,
              RouteEditState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
