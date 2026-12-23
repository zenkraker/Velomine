import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/result.dart';
import '../club/club_view_model.dart';
import 'sharing_data.dart';
import 'sharing_state.dart';

part 'sharing_view_model.g.dart';

/// The member's choices for what the club may see. Loaded when a club is known,
/// and emptied when the club is left or the account changes.
@Riverpod(keepAlive: true)
class SharingViewModel extends _$SharingViewModel {
  @override
  SharingState build() {
    final clubId = ref.watch(clubViewModelProvider.select((s) => s.club?.id));
    if (clubId == null) return const SharingState();
    Future.microtask(load);
    return const SharingState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(sharingDataProvider).load();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        rides: value.sharing?.rides ?? state.rides,
        analytics: value.sharing?.analytics ?? state.analytics,
        routes: value.sharing?.routes ?? state.routes,
        wellbeing: value.sharing?.wellbeing ?? state.wellbeing,
        views: value.views?.views ?? const [],
        loaded: true,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Saves one change, keeping the other choices as they are. Routes are a map
  /// on shared rides: turning rides off turns them off too.
  Future<void> choose({
    String? rides,
    String? analytics,
    String? routes,
    String? wellbeing,
  }) async {
    if (state.save.running) return;
    final nextRides = rides ?? state.rides;
    final nextAnalytics = analytics ?? state.analytics;
    final nextRoutes = nextRides == 'none' ? 'none' : (routes ?? state.routes);
    final nextWellbeing = wellbeing ?? state.wellbeing;

    final result = await ref.run(
      state.save,
      (save) => state = state.copyWith(save: save),
      () => ref
          .read(sharingDataProvider)
          .update(
            UpdateSharingRequest(
              rides: nextRides,
              analytics: nextAnalytics,
              routes: nextRoutes,
              wellbeing: nextWellbeing,
            ),
          ),
      saved: true,
    );
    if (result == null) return;
    state = state.copyWith(
      rides: nextRides,
      analytics: nextAnalytics,
      routes: nextRoutes,
      wellbeing: nextWellbeing,
      loaded: true,
    );
  }
}
