import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import '../recording/recorder.dart';
import '../recording/recording_providers.dart';
import '../routes/routes_data.dart';
import 'next_data.dart';
import 'next_state.dart';

part 'next_view_model.g.dart';

/// The Next page: today's plan from the server, and whether this device can start a recording from it.
@riverpod
class NextViewModel extends _$NextViewModel {
  @override
  NextState build() {
    final Recorder? recorder = ref.watch(recorderProvider);
    Future.microtask(load);
    return NextState(
      // The recorder is Android-only: iOS has a Recorder object too, but it answers "unsupported".
      canRecord:
          recorder != null && defaultTargetPlatform == TargetPlatform.android,
    );
  }

  Future<void> load() async {
    state = state.copyWith(loading: true, clearFailure: true);
    final result = await ref.read(nextDataProvider).next();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(loading: false, next: value),
      Failed(:final failure) => state.copyWith(
        loading: false,
        failure: failure,
      ),
    };
  }

  /// Takes a route off the Next page and reads the plan again.
  Future<void> removeRoute(String id) async {
    final result = await ref.read(routesDataProvider).unpick(id);
    if (!ref.mounted) return;
    if (result case Failed(:final failure)) {
      state = state.copyWith(failure: failure);
      return;
    }
    await load();
  }

  /// The GPX address of a route, for the view to hand to the system browser.
  Future<String?> downloadPath(String id) async {
    final result = await ref.read(routesDataProvider).downloadLink(id);
    if (!ref.mounted) return null;
    if (result case Failed(:final failure)) {
      state = state.copyWith(failure: failure);
      return null;
    }
    return result.valueOrNull?.path;
  }
}
