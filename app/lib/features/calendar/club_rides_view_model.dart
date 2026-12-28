import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import '../home/home_view_model.dart';
import '../routes/routes_data.dart';
import 'club_rides_data.dart';
import 'club_rides_state.dart';

part 'club_rides_view_model.g.dart';

/// The club's rides, route-scoped so a screen inside the club reloads them when it opens.
@riverpod
class ClubRidesViewModel extends _$ClubRidesViewModel {
  @override
  ClubRidesState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const ClubRidesState();
    }
    Future.microtask(refresh);
    return const ClubRidesState();
  }

  Future<void> refresh() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(clubRidesDataProvider).list();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        upcoming: value?.upcoming ?? const [],
        past: value?.past ?? const [],
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }
}

/// A ride was planned, changed, cancelled, joined or left: the club list and Home (today's club activities) still on the stack
/// under this screen read their rides again, so the change shows without a reload.
void _listsChanged(Ref ref) => ref
  ..invalidate(clubRidesViewModelProvider)
  ..invalidate(homeViewModelProvider);

/// One club ride, saying "I'm in" and taking it back.
@riverpod
class ClubRideDetailViewModel extends _$ClubRideDetailViewModel {
  @override
  ClubRideDetailState build(String id) {
    Future.microtask(load);
    return const ClubRideDetailState();
  }

  Future<void> load() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(clubRidesDataProvider).ride(id);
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

  /// Says "I'm in"; a full, cancelled or started ride leaves a failure with the reason.
  Future<bool> join() =>
      _change(() => ref.read(clubRidesDataProvider).join(id));

  Future<bool> leave() async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () async =>
          (await ref.read(clubRidesDataProvider).leave(id)).map((_) => null),
    );
    if (result == null) return false;
    _listsChanged(ref);
    await load();
    return true;
  }

  Future<bool> cancel() =>
      _change(() => ref.read(clubRidesDataProvider).cancel(id));

  Future<bool> _change(
    Future<Result<ClubRideDetailResponse?>> Function() call,
  ) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      call,
    );
    if (result == null) return false;
    state = state.copyWith(detail: result.value);
    _listsChanged(ref);
    return true;
  }
}

/// Plans a ride, or changes one: the club's routes and, when editing, the ride as it is now.
@riverpod
class PlanRideViewModel extends _$PlanRideViewModel {
  @override
  PlanRideState build(String id) {
    Future.microtask(load);
    return const PlanRideState();
  }

  bool get _editing => id.isNotEmpty;

  Future<void> load() async {
    state = state.copyWith(load: state.load.start());
    final data = ref.read(clubRidesDataProvider);
    final routes = await ref.read(routesDataProvider).list();
    ClubRideDetailResponse? detail;
    Failure? failure = routes.failureOrNull;
    if (_editing) {
      final result = await data.ride(id);
      detail = result.valueOrNull;
      failure = failure ?? result.failureOrNull;
    }
    if (!ref.mounted) return;
    state = PlanRideState(
      detail: detail,
      routes: routes.valueOrNull ?? const [],
      load: failure == null
          ? state.load.finish(const Ok(null))
          : state.load.finish(Failed(failure)),
    );
  }

  /// Plans or saves the ride; the id comes back when the server accepted it.
  Future<String?> save({
    required String title,
    required DateTime startsAt,
    required int utcOffsetMinutes,
    required String meetingName,
    required double latitude,
    required double longitude,
    required String pace,
    required bool noDrop,
    String? routeId,
    String? notes,
    int? maxRiders,
  }) async {
    final data = ref.read(clubRidesDataProvider);
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => _editing
          ? data.update(
              id,
              UpdateClubRideRequest(
                title: title,
                startsAt: startsAt,
                utcOffsetMinutes: utcOffsetMinutes,
                meetingName: meetingName,
                latitude: latitude,
                longitude: longitude,
                pace: pace,
                noDrop: Optional.present(noDrop),
                routeId: routeId == null
                    ? const Optional.absent()
                    : Optional.present(routeId),
                notes: notes == null || notes.trim().isEmpty
                    ? const Optional.absent()
                    : Optional.present(notes.trim()),
                maxRiders: maxRiders == null
                    ? const Optional.absent()
                    : Optional.present(maxRiders),
              ),
            )
          : data.plan(
              PlanClubRideRequest(
                title: title,
                startsAt: startsAt,
                utcOffsetMinutes: utcOffsetMinutes,
                meetingName: meetingName,
                latitude: latitude,
                longitude: longitude,
                pace: pace,
                noDrop: Optional.present(noDrop),
                routeId: routeId == null
                    ? const Optional.absent()
                    : Optional.present(routeId),
                notes: notes == null || notes.trim().isEmpty
                    ? const Optional.absent()
                    : Optional.present(notes.trim()),
                maxRiders: maxRiders == null
                    ? const Optional.absent()
                    : Optional.present(maxRiders),
              ),
            ),
    );
    if (result == null) return null;
    _listsChanged(ref);
    return result.value?.ride.id;
  }
}

/// The member's private calendar address.
@riverpod
class CalendarFeedViewModel extends _$CalendarFeedViewModel {
  @override
  CalendarFeedState build() {
    Future.microtask(load);
    return const CalendarFeedState();
  }

  Future<void> load() async {
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(clubRidesDataProvider).feedStatus();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        active: value?.active ?? false,
        createdAt: value?.createdAt,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Makes a new address, which stops the old one; this is the only time it is shown.
  Future<bool> create() async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(clubRidesDataProvider).createFeed(),
    );
    if (result == null) return false;
    state = state.copyWith(
      active: true,
      address: result.value?.url,
      createdAt: result.value?.createdAt,
    );
    return true;
  }

  Future<bool> stop() async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(clubRidesDataProvider).deleteFeed(),
    );
    if (result == null) return false;
    state = state.copyWith(active: false, clearAddress: true, createdAt: null);
    return true;
  }

  /// The address went to the clipboard.
  void copied() => ref.say(const CopiedMessage());
}
