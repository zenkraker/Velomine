import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/failure.dart';
import '../../core/geo.dart';
import '../../core/home_location.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'routes_data.dart';
import 'routes_state.dart';
import '../../core/timing.dart';

part 'routes_view_model.g.dart';

/// The routes the rider picked with "Ride this": one list for the Picked filter, the count beside it and every
/// button that says "Ride this" or "Picked". Kept for the session, so a pick made anywhere shows everywhere.
@Riverpod(keepAlive: true)
class PickedRoutesViewModel extends _$PickedRoutesViewModel {
  @override
  PickedRoutesState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const PickedRoutesState();
    }
    Future.microtask(refresh);
    return const PickedRoutesState();
  }

  Future<void> refresh() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(routesDataProvider).picked();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        routes: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Picks the route; true when it is now picked. [announce] adds the message that says so, for a screen that does not
  /// open the recorder.
  Future<bool> pick(String id, {bool announce = false}) async {
    final ok = await _change(() => ref.read(routesDataProvider).pick(id));
    if (ok && announce && ref.mounted) {
      ref.say(const PickedMessage());
    }
    return ok;
  }

  Future<bool> unpick(String id) =>
      _change(() => ref.read(routesDataProvider).unpick(id));

  Future<bool> _change(Future<Result<void>> Function() call) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      call,
    );
    if (result == null) return false;
    await refresh();
    return true;
  }
}

/// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
/// when a screen needs it and is rebuilt empty when the account changes.
@riverpod
class RoutesViewModel extends _$RoutesViewModel {
  @override
  RoutesState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const RoutesState();
    // A pick or a removed pick changes the Picked list at once, whichever screen made it.
    ref.listen(pickedRoutesViewModelProvider, (was, picked) {
      if (state.scope == 'picked' && was?.routes != picked.routes) {
        state = state.copyWith(routes: _arranged(picked.routes));
      }
    });
    Future.microtask(refresh);
    return const RoutesState();
  }

  Future<void> refresh() async {
    // The map search is its own view model: this one keeps no list for it.
    if (state.scope == 'search') return;
    state = state.copyWith(load: state.load.start());
    final data = ref.read(routesDataProvider);
    final scope = state.scope;
    final result = switch (scope) {
      'mine' => (await data.mine()).map(_arranged),
      'picked' => (await data.picked()).map(_arranged),
      _ => await data.list(sort: state.sort, surface: state.surface),
    };
    // A newer choice of scope has its own load coming: this one is out of date.
    if (!ref.mounted || scope != state.scope) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        routes: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// The member's own list and the picked one have no server-side order or filter, and are short: the surface and the order are applied here.
  List<RouteSummaryResponse> _arranged(List<RouteSummaryResponse> routes) {
    final surface = state.surface;
    final kept = [
      for (final route in routes)
        if (surface == null || route.surface == surface) route,
    ];
    switch (state.sort) {
      case 'shortest':
        kept.sort((a, b) => a.distanceM.compareTo(b.distanceM));
      case 'longest':
        kept.sort((a, b) => b.distanceM.compareTo(a.distanceM));
    }
    return kept;
  }

  void setScope(String scope) {
    if (scope == state.scope) return;
    state = state.copyWith(scope: scope, routes: const []);
    refresh();
  }

  void setSort(String sort) {
    if (sort == state.sort) return;
    state = state.copyWith(sort: sort);
    refresh();
  }

  void setSurface(String? surface) {
    if (surface == state.surface) return;
    state = state.copyWith(surface: surface, clearSurface: surface == null);
    refresh();
  }
}

/// The routes the club shares, whoever added them, newest first: the club page's card. A route shared with everyone on
/// the server is not one of the club's.
@riverpod
class ClubRoutesViewModel extends _$ClubRoutesViewModel {
  @override
  RoutesState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const RoutesState();
    Future.microtask(refresh);
    return const RoutesState();
  }

  Future<void> refresh() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(routesDataProvider).list();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        routes: [
          for (final route in value)
            if (route.audience == 'club') route,
        ],
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }
}

/// The map search of the routes the member may see. Moving or zooming the map asks again once it has been still for a
/// moment; changing a control asks at once. The server answers at most fifty routes, nearest the middle first.
@riverpod
class RouteSearchViewModel extends _$RouteSearchViewModel {
  static const _still = AppTiming.mapStill;

  Timer? _timer;
  int _generation = 0;
  static const _continent = (lat: 50.0, lon: 10.0);

  @override
  RouteSearchState build() {
    ref.onDispose(() => _timer?.cancel());
    // The rider's saved place when there is one, else the continent: they pan from there.
    final home = ref.read(homeLocationViewModelProvider);
    if (home == null) _loadHome();
    return RouteSearchState(
      center: home == null
          ? _continent
          : (lat: home.latitude, lon: home.longitude),
      zoom: home == null ? 4 : 11,
    );
  }

  /// The saved place is read from the device only when a page first needs it, which may be this one: once it is
  /// there, the map goes to it, unless the rider has already moved the map.
  Future<void> _loadHome() async {
    final userId = ref.read(signedInUserIdProvider);
    if (userId == null) return;
    await ref.read(homeLocationViewModelProvider.notifier).load(userId);
    final home = ref.read(homeLocationViewModelProvider);
    if (!ref.mounted || home == null || state.center != _continent) return;
    state = state.copyWith(
      center: (lat: home.latitude, lon: home.longitude),
      zoom: 11,
    );
  }

  void moved(LatLon center, double zoom) =>
      state = state.copyWith(center: center, zoom: zoom);

  /// The map shows another part of the Earth: ask when it has stopped.
  void viewChanged(MapView view) {
    state = state.copyWith(view: view);
    _timer?.cancel();
    _timer = Timer(_still, search);
  }

  void setSurface(String? surface) =>
      _change(state.copyWith(surface: surface, clearSurface: surface == null));

  void setMaxDistance(double? metres) => _change(
    state.copyWith(maxDistanceM: metres, clearMaxDistance: metres == null),
  );

  void setMaxTime(double? seconds) =>
      _change(state.copyWith(maxTimeS: seconds, clearMaxTime: seconds == null));

  void setSort(String sort) => state = state.copyWith(sort: sort);

  void setEasy(bool easy) => _change(state.copyWith(easy: easy));

  /// Reads what the rider typed. Wishes that pull apart wait for the rider to pick one; the others apply at once, and what
  /// the app cannot measure is named back to them. An empty sentence clears the wishes.
  Future<void> interpret(String text) async {
    final sentence = text.trim();
    if (sentence.isEmpty) {
      clearWishes();
      return;
    }
    state = state.copyWith(reading: state.reading.start());
    final result = await ref.read(routesDataProvider).intents(sentence);
    if (!ref.mounted) return;
    switch (result) {
      case Ok(:final value):
        final reading = value!;
        final apart = {
          for (final c in reading.conflicts) ...[c.a, c.b],
        };
        _change(
          state.copyWith(
            reading: state.reading.finish(result),
            wishes: [
              for (final wish in reading.intents)
                if (!apart.contains(wish)) wish,
            ],
            conflicts: reading.conflicts,
            unusable: reading.unusable,
          ),
        );
      case Failed(:final failure):
        state = state.copyWith(reading: state.reading.finish(result));
        ref.fail(failure);
    }
  }

  /// The rider picked one of two wishes that pull apart: it applies, the other is dropped.
  void chooseWish(RouteIntentConflict conflict, String chosen) => _change(
    state.copyWith(
      wishes: [...state.wishes, chosen],
      conflicts: [
        for (final c in state.conflicts)
          if (c != conflict) c,
      ],
    ),
  );

  void removeWish(String wish) => _change(
    state.copyWith(
      wishes: [
        for (final w in state.wishes)
          if (w != wish) w,
      ],
    ),
  );

  void clearWishes() => _change(
    state.copyWith(wishes: const [], conflicts: const [], unusable: const []),
  );

  void select(String? id) =>
      state = state.copyWith(selectedId: id, clearSelected: id == null);

  void _change(RouteSearchState next) {
    state = next;
    _timer?.cancel();
    search();
  }

  Future<void> search() async {
    final view = state.view;
    if (view == null) return;
    final generation = ++_generation;
    state = state.copyWith(load: state.load.start());
    final result = await ref
        .read(routesDataProvider)
        .search(
          view: view,
          surface: state.surface,
          maxDistanceM: state.maxDistanceM,
          maxTimeS: state.maxTimeS,
          easy: state.easy,
          wishes: state.wishes,
        );
    // A later search replaced this one while it ran.
    if (!ref.mounted || generation != _generation) return;
    switch (result) {
      case Ok(:final value):
        final found = value?.routes ?? const <RouteSearchHit>[];
        state = state.copyWith(
          load: state.load.finish(result),
          hits: found,
          hasMore: value?.hasMore ?? false,
          // A route that left the view is no longer the one in hand.
          clearSelected: !found.any((hit) => hit.id == state.selectedId),
        );
      case Failed(:final failure):
        state = state.copyWith(load: state.load.finish(result));
        ref.fail(failure);
    }
  }
}

/// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
/// for the routes shared with everyone.
@riverpod
class RouteReportsViewModel extends _$RouteReportsViewModel {
  @override
  RouteReportsState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const RouteReportsState();
    }
    Future.microtask(refresh);
    return const RouteReportsState();
  }

  Future<void> refresh() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(routesDataProvider).reports();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        reports: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  Future<void> hide(String id) =>
      _moderate(() => ref.read(routesDataProvider).hide(id));

  Future<void> show(String id) =>
      _moderate(() => ref.read(routesDataProvider).show(id));

  Future<void> _moderate(Future<Result<void>> Function() call) async {
    await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      call,
    );
    if (ref.mounted) await refresh();
  }
}

/// One route with its line, and what its owner may do with it.
@riverpod
class RouteDetailViewModel extends _$RouteDetailViewModel {
  @override
  RouteDetailState build(String id) {
    Future.microtask(load);
    return const RouteDetailState();
  }

  Future<void> load() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(routesDataProvider).route(id);
    if (!ref.mounted) return;
    if (result case Failed(:final failure)
        when failure.kind == FailureKind.missing) {
      state = state.copyWith(
        load: state.load.finish(const Ok(null)),
        notFound: true,
      );
      return;
    }
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        detail: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Who may see the route: only_me withdraws it, club shares it with the member's club, everyone with the server.
  /// The route stays the member's own in every case.
  Future<bool> setAudience(String audience) => _change(
    () => ref.read(routesDataProvider).setAudience(id, audience),
    saved: true,
  );

  /// Reports the route to the moderators of its audience. The route itself does not change.
  Future<bool> report(String reason) =>
      _change(() => ref.read(routesDataProvider).report(id, reason));

  /// A moderator hides the route from the people it was shared with; the owner keeps it.
  Future<bool> hide() => _change(() => ref.read(routesDataProvider).hide(id));

  Future<bool> delete() =>
      _change(() => ref.read(routesDataProvider).delete(id));

  Future<bool> save({
    required String name,
    required String surface,
    String? description,
  }) => _change(
    () => ref
        .read(routesDataProvider)
        .update(
          id,
          UpdateRouteRequest(
            name: name,
            surface: surface,
            description: description == null || description.trim().isEmpty
                ? const Optional.absent()
                : Optional.present(description.trim()),
          ),
        ),
  );

  /// The GPX address, for the view to hand to the system browser.
  Future<String?> download() async {
    final result = await ref.read(routesDataProvider).downloadLink(id);
    if (!ref.mounted) return null;
    if (result case Failed(:final failure)) {
      ref.fail(failure);
      return null;
    }
    return result.valueOrNull?.path;
  }

  /// Runs a mutation and reads the route again, also after a failure: it may have changed on the server.
  Future<bool> _change(
    Future<Result<void>> Function() call, {
    bool saved = false,
  }) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      call,
      saved: saved,
    );
    if (!ref.mounted) return false;
    await load();
    return result != null;
  }
}

/// Adding a route from one of the member's rides or from a GPX file.
@riverpod
class AddRouteViewModel extends _$AddRouteViewModel {
  @override
  AddRouteState build() {
    Future.microtask(loadRides);
    return const AddRouteState();
  }

  Future<void> loadRides() async {
    state = state.copyWith(ridesLoad: state.ridesLoad.start());
    final result = await ref.read(routesDataProvider).readyRides();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        ridesLoad: state.ridesLoad.finish(result),
        rides: value,
      ),
      Failed() => state.copyWith(ridesLoad: state.ridesLoad.finish(result)),
    };
  }

  /// Reads one of the member's rides through the privacy rules and shows the line.
  Future<bool> fromRide(String rideId) async {
    state = state.copyWith(draftLoad: state.draftLoad.start());
    final result = await ref.read(routesDataProvider).rideDraft(rideId);
    if (!ref.mounted) return false;
    return _draft(result, rideId, null);
  }

  /// Reads a GPX file into a line; the file's own name becomes the suggestion.
  Future<bool> fromFile(XFile file) async {
    state = state.copyWith(draftLoad: state.draftLoad.start());
    final result = await ref.read(routesDataProvider).gpxDraft(file);
    if (!ref.mounted) return false;
    return _draft(result, null, result.valueOrNull?.name);
  }

  bool _draft(
    Result<RouteDraftResponse?> result,
    String? rideId,
    String? name,
  ) {
    state = state.copyWith(draftLoad: state.draftLoad.finish(result));
    if (result case Failed(:final failure)) {
      ref.fail(failure);
      return false;
    }
    state = state.copyWith(draft: result.valueOrNull, draftForRideId: rideId);
    return true;
  }

  /// Adds the line the member is looking at. The server measures it again.
  Future<String?> save({
    required String name,
    required String surface,
    String audience = 'only_me',
    String? description,
  }) async {
    final draft = state.draft;
    if (draft == null || state.action.running) return null;
    final request = requestFromDraft(
      draft,
      name: name,
      surface: surface,
      rideId: state.draftForRideId,
      audience: audience,
      description: description,
    );
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(routesDataProvider).create(request),
    );
    if (result == null) return null;
    return result.valueOrNull?.id;
  }
}

/// Editing a route's details; the server returns the route's summary.
@riverpod
class RouteEditViewModel extends _$RouteEditViewModel {
  @override
  RouteEditState build(String id) {
    Future.microtask(load);
    return const RouteEditState();
  }

  Future<void> load() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(routesDataProvider).route(id);
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        detail: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  Future<bool> save({
    required String name,
    required String surface,
    String? description,
  }) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref
          .read(routesDataProvider)
          .update(
            id,
            UpdateRouteRequest(
              name: name,
              surface: surface,
              description: description == null || description.trim().isEmpty
                  ? const Optional.absent()
                  : Optional.present(description.trim()),
            ),
          ),
    );
    if (result == null) return false;
    return true;
  }
}
