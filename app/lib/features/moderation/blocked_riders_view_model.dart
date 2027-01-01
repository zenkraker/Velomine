import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/messages_view_model.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import '../routes/routes_view_model.dart';
import 'blocked_riders_state.dart';
import 'moderation_data.dart';

part 'blocked_riders_view_model.g.dart';

/// Blocks, unblocks and reports riders. Kept alive, because a block starts on a page that closes once it is done.
@Riverpod(keepAlive: true)
class BlockedRidersViewModel extends _$BlockedRidersViewModel {
  @override
  BlockedRidersState build() {
    ref.watch(signedInUserIdProvider);
    return const BlockedRidersState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(moderationDataProvider).blocked();
    if (!ref.mounted) return;
    state = state.copyWith(
      load: state.load.finish(result),
      riders: result.valueOrNull?.riders,
    );
  }

  Future<bool> block(String id) async {
    final done = await _change(
      () => ref.read(moderationDataProvider).block(id),
    );
    if (done) ref.say(const RiderBlockedMessage());
    return done;
  }

  Future<bool> unblock(String id) =>
      _change(() => ref.read(moderationDataProvider).unblock(id));

  Future<bool> report(String id, String reason) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      () => ref.read(moderationDataProvider).report(id, reason),
    );
    if (result == null) return false;
    ref.say(const ReportSentMessage());
    return true;
  }

  /// A block changes which shared routes the member sees, so the lists are read again.
  Future<bool> _change(Future<Result<void>> Function() call) async {
    final result = await ref.run(
      state.action,
      (action) => state = state.copyWith(action: action),
      call,
    );
    if (result == null) return false;
    ref.invalidate(routesViewModelProvider);
    ref.invalidate(clubRoutesViewModelProvider);
    await load();
    return true;
  }
}
