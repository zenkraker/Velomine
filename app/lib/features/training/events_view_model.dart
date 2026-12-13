import 'package:file_selector/file_selector.dart' show XFile;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/user_message.dart';
import '../routes/routes_data.dart';
import 'events_data.dart';
import 'events_state.dart';
import 'training_view_model.dart';

part 'events_view_model.g.dart';

/// The events the rider is training for. A change reloads the list, so the Events page, Home, a ride's page and
/// Training agree, and it asks Training to read the plan again: a prepared event steers it.
@Riverpod(keepAlive: true)
class EventsViewModel extends _$EventsViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;

  @override
  EventsState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const EventsState();
    Future.microtask(load);
    return const EventsState();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(eventsDataProvider).list();
    if (!ref.mounted || generation != _loadGeneration) return;
    state = state.copyWith(
      load: state.load.finish(result),
      events: result.valueOrNull ?? const [],
    );
  }

  /// The routes the rider may attach, read when the form opens: their own and the ones shared with them.
  Future<void> loadRoutes() async {
    state = state.copyWith(routesLoad: state.routesLoad.start());
    final data = ref.read(routesDataProvider);
    final (mine, shared) = await (data.mine(), data.list()).wait;
    if (!ref.mounted) return;
    final failure = mine.failureOrNull ?? shared.failureOrNull;
    final own = mine.valueOrNull ?? const <RouteSummaryResponse>[];
    final routes = [
      ...own,
      for (final route in shared.valueOrNull ?? const <RouteSummaryResponse>[])
        if (!own.any((o) => o.id == route.id)) route,
    ];
    state = state.copyWith(
      routesLoad: state.routesLoad.finish(
        failure == null ? Ok(routes) : Failed(failure),
      ),
      routes: failure == null ? routes : state.routes,
    );
  }

  /// A GPX file as a route of the rider's own, to attach; null with a message when it could not be read.
  Future<RouteDetailResponse?> importGpx(XFile file) async {
    if (state.importing.running) return null;
    state = state.copyWith(importing: state.importing.start());
    final result = await ref.read(routesDataProvider).addFromGpx(file);
    if (!ref.mounted) return null;
    state = state.copyWith(importing: state.importing.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull;
  }

  Future<void> add(EventRequest event) =>
      _run(() => ref.read(eventsDataProvider).add(event));

  Future<void> update(String id, UpdateEventRequest event) =>
      _run(() => ref.read(eventsDataProvider).update(id, event));

  /// Switches *Prepare for this event* on or off. A change writes the whole event, so what it already has is sent back as it
  /// is; the route and the typed time are left out and stay. The switch is a choice on an existing event, so it saves itself.
  Future<void> setPrepare(EventResponse event, bool prepare) => _run(
    () => ref
        .read(eventsDataProvider)
        .update(
          event.id,
          UpdateEventRequest(
            name: event.name,
            date: event.date,
            kind: Optional.present(event.kind),
            distanceM: Optional.present(event.distanceM),
            elevationGainM: Optional.present(event.elevationGainM),
            notes: Optional.present(event.notes),
            prepare: Optional.present(prepare),
          ),
        ),
    mark: true,
  );

  Future<void> delete(String id) =>
      _run(() => ref.read(eventsDataProvider).delete(id));

  /// The ride that was this event, or null to unlink it.
  Future<void> linkRide(String id, String? rideId) =>
      _run(() => ref.read(eventsDataProvider).setRide(id, rideId));

  Future<void> unlinkRide(String id) => linkRide(id, null);

  /// The rides of one day, for the picker that links an event's ride; null with a message when they cannot be read,
  /// so the picker never opens saying the day is empty.
  Future<List<RideResponse>?> ridesOn(DateTime day) async {
    final result = await ref.read(eventsDataProvider).ridesOn(day);
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull ?? const [];
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  Future<void> _run(
    Future<Result<Object?>> Function() call, {
    bool mark = false,
  }) async {
    if (state.action.running) return;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return;
    }
    await load();
    if (!ref.mounted) return;
    if (mark) ref.read(savedMarkViewModelProvider.notifier).show();
    await ref.read(trainingViewModelProvider.notifier).refresh();
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}
