import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/messages_view_model.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import 'supporter_data.dart';
import 'supporter_state.dart';

part 'supporter_view_model.g.dart';

/// The member's supporter licence. Kept alive for the session; a sign-out
/// rebuilds it empty, so the next account never sees the last one's badge.
@Riverpod(keepAlive: true)
class SupporterViewModel extends _$SupporterViewModel {
  /// Set before the first await, so a load started from [build] and one started
  /// by a screen asking again are not both asked of the server.
  bool _loading = false;

  @override
  SupporterState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const SupporterState();
    }
    Future.microtask(load);
    return const SupporterState();
  }

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(supporterDataProvider).status();
    _loading = false;
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        available: value?.available ?? false,
        riderLicence: value?.rider,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Activates a key. True once the licence is held, so the view can celebrate;
  /// a refused key stays in [SupporterState.activate] for the screen to word.
  Future<bool> activate(String key) async {
    if (state.activate.running) return false;
    state = state.copyWith(activate: state.activate.start());
    final result = await ref.read(supporterDataProvider).activate(key);
    if (!ref.mounted) return false;

    state = switch (result) {
      Ok(:final value) => state.copyWith(
        activate: state.activate.finish(result),
        available: value?.available ?? state.available,
        riderLicence: value?.rider ?? state.riderLicence,
      ),
      Failed() => state.copyWith(activate: state.activate.finish(result)),
    };
    return result is Ok;
  }

  /// Shows or hides the badge. The licence stays either way.
  Future<void> setHidden(bool hidden) async {
    final result = await ref.run(
      state.hidden,
      (command) => state = state.copyWith(hidden: command),
      () => ref.read(supporterDataProvider).setHidden(hidden),
      saved: true,
    );
    if (result?.value case final licence?) {
      state = state.copyWith(riderLicence: licence);
    }
  }
}
