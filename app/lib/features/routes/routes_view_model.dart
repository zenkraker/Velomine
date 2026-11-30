import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'routes_data.dart';
import 'routes_state.dart';

part 'routes_view_model.g.dart';

/// The Routes page: the member's own routes, or the ones other riders shared with them. Route-scoped: it reloads
/// when a screen needs it and is rebuilt empty when the account changes.
@riverpod
class RoutesViewModel extends _$RoutesViewModel {
  @override
  RoutesState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const RoutesState();
    Future.microtask(refresh);
    return const RoutesState();
  }

  Future<void> refresh() async {
    state = state.copyWith(load: state.load.start());
    final data = ref.read(routesDataProvider);
    final scope = state.scope;
    final result = scope == 'mine'
        ? (await data.mine()).map(_arranged)
        : await data.list(sort: state.sort, surface: state.surface);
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

  /// The member's own list has no server-side order or filter, and is short: the surface and the order are applied here.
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

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );
}

/// The reported and hidden routes a moderator looks after: a club's admin for the club's routes, the server's admin
/// for the routes shared with everyone.
@riverpod
class RouteReportsViewModel extends _$RouteReportsViewModel {
  int _messageId = 0;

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
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      state = state.copyWith(
        messages: [...state.messages, FailureMessage(_messageId++, failure)],
      );
    }
    await refresh();
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );
}

/// One route with its line, and what its owner may do with it.
@riverpod
class RouteDetailViewModel extends _$RouteDetailViewModel {
  int _messageId = 0;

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
  Future<bool> setAudience(String audience) => _changeAndMark(
    () => ref.read(routesDataProvider).setAudience(id, audience),
  );

  /// A change the "Saved." badge confirms; a failure hides it.
  Future<bool> _changeAndMark(Future<Result<void>> Function() call) async {
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    final ok = await _change(call);
    if (ok) {
      mark.show();
    } else {
      mark.hide();
    }
    return ok;
  }

  /// Reports the route to the moderators of its audience. The route itself does not change.
  Future<bool> report(String reason) =>
      _change(() => ref.read(routesDataProvider).report(id, reason));

  /// A moderator hides the route from the people it was shared with; the owner keeps it.
  Future<bool> hide() => _change(() => ref.read(routesDataProvider).hide(id));

  Future<bool> delete() async {
    final result = await _run(() => ref.read(routesDataProvider).delete(id));
    return result?.isOk ?? false;
  }

  Future<bool> save({
    required String name,
    required String surface,
    String? description,
  }) async {
    final result = await _run(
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
    return result?.isOk ?? false;
  }

  /// "Ride this": lists the route on the rider's Next page.
  Future<bool> rideThis() =>
      _change(() => ref.read(routesDataProvider).pick(id));

  /// The GPX address, for the view to hand to the system browser.
  Future<String?> download() async {
    final result = await ref.read(routesDataProvider).downloadLink(id);
    if (!ref.mounted) return null;
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull?.path;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  Future<bool> _change(Future<Result<void>> Function() call) async =>
      (await _run(call))?.isOk ?? false;

  /// Runs a mutation, reloads the route and keeps a failure for the view to show.
  Future<Result<void>?> _run(Future<Result<void>> Function() call) async {
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return result;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) _fail(failure);
    await load();
    return result;
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}

/// Adding a route from one of the member's rides or from a GPX file.
@riverpod
class AddRouteViewModel extends _$AddRouteViewModel {
  int _messageId = 0;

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
      _fail(failure);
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
    final request = CreateRouteRequest(
      name: name,
      surface: surface,
      audience: Optional.present(audience),
      description: description == null || description.trim().isEmpty
          ? const Optional.absent()
          : Optional.present(description.trim()),
      rideId: state.draftForRideId == null
          ? const Optional.absent()
          : Optional.present(state.draftForRideId),
      latitude: state.draftForRideId != null
          ? const Optional.absent()
          : Optional.present(draft.latitude),
      longitude: state.draftForRideId != null
          ? const Optional.absent()
          : Optional.present(draft.longitude),
      elevation: state.draftForRideId != null || draft.elevation == null
          ? const Optional.absent()
          : Optional.present(draft.elevation),
    );
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(routesDataProvider).create(request);
    if (!ref.mounted) return null;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull?.id;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}

/// Editing a route's details; the server returns the route's summary.
@riverpod
class RouteEditViewModel extends _$RouteEditViewModel {
  int _messageId = 0;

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
    state = state.copyWith(action: state.action.start());
    final result = await ref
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
        );
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      state = state.copyWith(
        messages: [...state.messages, FailureMessage(_messageId++, failure)],
      );
      return false;
    }
    return true;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );
}
