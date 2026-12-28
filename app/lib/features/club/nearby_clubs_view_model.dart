import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/messages_view_model.dart';
import '../../core/home_location.dart';
import '../../core/location_service.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'club_data.dart';
import 'nearby_clubs_state.dart';
import '../../core/timing.dart';

part 'nearby_clubs_view_model.g.dart';

/// Clubs within reach of the rider and the one open join request.
///
/// The position flow lives here: the device first, then the point saved on this
/// phone. The screen only navigates to the map picker and hands back a point.
@Riverpod(keepAlive: true)
class NearbyClubsViewModel extends _$NearbyClubsViewModel {
  @override
  NearbyClubsState build() {
    final userId = ref.watch(signedInUserIdProvider);
    if (userId == null) return const NearbyClubsState();
    Future.microtask(_loadRequest);
    return const NearbyClubsState();
  }

  /// The open ask, without needing a position: the club tab shows it too.
  Future<void> _loadRequest() async {
    final result = await ref.read(clubDataProvider).myJoinRequest();
    if (!ref.mounted) return;
    if (result case Ok(:final value)) {
      state = state.copyWith(request: value?.request);
    }
  }

  /// Finds a position for the page: the device first, then the saved point.
  Future<void> start() async {
    if (state.locating) return;
    state = state.copyWith(locating: true, askedDevice: false);

    final device = await ref.read(locationServiceProvider).current();
    if (!ref.mounted) return;
    if (device != null) {
      await usePoint(device);
      return;
    }

    final saved = await _savedPoint();
    if (!ref.mounted) return;
    if (saved != null) {
      await usePoint(saved, fromSaved: true);
      return;
    }

    state = state.copyWith(
      locating: false,
      askedDevice: true,
      origin: NearbyOrigin.none,
    );
  }

  /// Uses a point the rider picked on the map and saves it as the fallback.
  Future<void> useSavedPoint(GeoPoint point) async {
    final userId = ref.read(signedInUserIdProvider);
    final home = ref.read(homeLocationViewModelProvider.notifier);
    if (userId != null) {
      await home.load(userId);
      await home.save(point);
    }
    if (!ref.mounted) return;
    await usePoint(point, fromSaved: true);
  }

  Future<void> usePoint(GeoPoint point, {bool fromSaved = false}) async {
    state = state.copyWith(
      position: point,
      locating: false,
      askedDevice: false,
      origin: fromSaved ? NearbyOrigin.saved : NearbyOrigin.device,
    );
    await refresh();
  }

  Future<void> refresh() async {
    if (state.position == null || state.load.running) return;
    // A search or a chip changed while the request ran: ask again with what is on screen now.
    String? asked;
    do {
      final position = state.position!;
      asked = '${state.search}|${state.discipline}';
      state = state.copyWith(load: state.load.start());
      final result = await ref
          .read(clubDataProvider)
          .nearby(
            position,
            NearbyClubsState.radiusKm,
            search: state.search,
            discipline: state.discipline,
          );
      if (!ref.mounted) return;
      state = state.copyWith(
        load: state.load.finish(result),
        clubs: result.isOk ? result.valueOrNull?.clubs ?? const [] : null,
      );
    } while (asked != '${state.search}|${state.discipline}');
    final mine = await ref.read(clubDataProvider).myJoinRequest();
    if (!ref.mounted) return;
    if (mine case Ok(:final value)) {
      state = state.copyWith(request: value?.request);
    }
  }

  /// Filters by the club's name. The server does the matching, after a short pause so typing is not a request per key.
  Future<void> setSearch(String text) async {
    state = state.copyWith(search: text);
    await Future<void>.delayed(AppTiming.clubSearchDebounce);
    if (!ref.mounted || state.search != text) return;
    await refresh();
  }

  /// null is All.
  Future<void> setDiscipline(String? discipline) async {
    if (discipline == state.discipline) return;
    state = state.copyWith(
      discipline: discipline,
      clearDiscipline: discipline == null,
    );
    await refresh();
  }

  Future<bool> askToJoin(String clubId, String? note) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(clubDataProvider).requestToJoin(clubId, note),
    );
    if (result == null) return false;
    state = state.copyWith(request: result.value?.request);
    ref.say(const RequestSentMessage());
    return true;
  }

  Future<bool> cancelRequest() async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(clubDataProvider).cancelJoinRequest(),
    );
    if (result == null) return false;
    state = state.copyWith(clearRequest: true);
    return true;
  }

  Future<GeoPoint?> _savedPoint() async {
    final userId = ref.read(signedInUserIdProvider);
    if (userId == null) return null;
    final home = ref.read(homeLocationViewModelProvider.notifier);
    await home.load(userId);
    return ref.read(homeLocationViewModelProvider);
  }
}
