import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import 'privacy_data.dart';
import 'privacy_state.dart';

part 'privacy_view_model.g.dart';

/// The member's privacy choices. Route-scoped, so leaving the screen drops
/// them; a sign-out or account change rebuilds it empty.
@riverpod
class PrivacyViewModel extends _$PrivacyViewModel {
  @override
  PrivacyState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const PrivacyState();
    Future.microtask(load);
    return const PrivacyState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(privacyDataProvider).load();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        privacy: value ?? state.privacy,
        loaded: true,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Saves both trims in one request, so a half-saved screen cannot leave the
  /// member believing the start or the end is hidden when it is not. Returns
  /// whether the server took it.
  Future<bool> saveSettings({
    required int trimStartM,
    required int trimEndM,
  }) async {
    final result = await ref.run(
      state.save,
      (save) => state = state.copyWith(save: save),
      () => ref
          .read(privacyDataProvider)
          .save(
            UpdatePrivacyRequest(trimStartM: trimStartM, trimEndM: trimEndM),
          ),
    );
    if (result == null) return false;
    if (result.value case final privacy?) {
      state = state.copyWith(privacy: privacy);
    }
    return true;
  }

  /// Returns whether the server took the place.
  Future<bool> addZone({
    required String name,
    required double latitude,
    required double longitude,
    required int radiusM,
  }) => _changeZones(
    () => ref
        .read(privacyDataProvider)
        .addZone(
          CreatePrivacyZoneRequest(
            name: name,
            latitude: latitude,
            longitude: longitude,
            radiusM: radiusM,
          ),
        ),
  );

  Future<void> deleteZone(String id) =>
      _changeZones(() => ref.read(privacyDataProvider).deleteZone(id));

  Future<bool> _changeZones(Future<Result<Object?>> Function() call) async {
    final result = await ref.run(
      state.save,
      (save) => state = state.copyWith(save: save),
      call,
    );
    if (result == null) return false;
    await load();
    return true;
  }
}
