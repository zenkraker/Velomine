import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'club_data.dart';
import 'club_state.dart';

part 'club_view_model.g.dart';

/// The signed-in account's club and the changes to it. Kept alive for the
/// session; a sign-out rebuilds it empty, and the router reads it for redirects.
@Riverpod(keepAlive: true)
class ClubViewModel extends _$ClubViewModel {
  int _loadGeneration = 0;

  @override
  ClubState build() {
    final userId = ref.watch(signedInUserIdProvider);
    if (userId == null) return const ClubState();
    Future.microtask(refresh);
    return const ClubState();
  }

  Future<void> refresh() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(clubDataProvider).myClub();
    if (!ref.mounted || generation != _loadGeneration) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        club: value?.club,
        canStartClub: value?.canStartClub ?? false,
        loaded: true,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Takes the club a screen has just created, so every other screen shows it without asking again.
  void adopt(MyClubResponse response) => state = state.copyWith(
    club: response.club,
    canStartClub: response.canStartClub,
    loaded: true,
  );

  /// Joins a club found by browsing whose policy is open.
  Future<bool> joinOpen(String clubId) =>
      _join(() => ref.read(clubDataProvider).joinOpen(clubId));

  /// Returns whether the code was accepted.
  Future<bool> join(String code) =>
      _join(() => ref.read(clubDataProvider).join(code));

  /// The join screen shows a refusal inline from [ClubState.action], so it is not said as a message too.
  Future<bool> _join(Future<Result<MyClubResponse?>> Function() call) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Ok(:final value)) {
      state = state.copyWith(club: value?.club, loaded: true);
    }
    return result.isOk;
  }

  Future<bool> leave() async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(clubDataProvider).leave(),
    );
    if (result == null) return false;
    state = ClubState(loaded: true, action: state.action);
    return true;
  }

  Future<bool> rotateCode() =>
      _run(() => ref.read(clubDataProvider).rotateCode());

  /// Saves where the club meets and whether riders nearby may find it. Null
  /// coordinates clear the point. Both callers have a Save button, so no badge.
  Future<bool> setLocation(
    double? latitude,
    double? longitude, {
    required bool isDiscoverable,
  }) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref
          .read(clubDataProvider)
          .setLocation(latitude, longitude, isDiscoverable: isDiscoverable),
    );
    if (result == null) return false;
    state = state.copyWith(club: result.value?.club, loaded: true);
    return true;
  }

  Future<bool> setRole(String userId, String role) =>
      _run(() => ref.read(clubDataProvider).setRole(userId, role));

  /// The join code went to the clipboard.
  void copied() => ref.say(const CopiedMessage());

  /// Runs a mutation that changes the club, then reads the club again.
  Future<bool> _run(Future<Result<Object?>> Function() call) async {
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
