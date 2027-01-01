import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/command.dart';
import 'auth_data.dart';

part 'android_test_view_model.g.dart';

/// Becoming a tester of the Android app, from the beta notice. Completed once the address is sent.
@riverpod
class AndroidTestViewModel extends _$AndroidTestViewModel {
  @override
  VoidCommand build() => const CommandState.idle();

  Future<void> join(String email) async {
    if (state.running) return;
    state = state.start();
    final result = await ref.read(authDataProvider).joinAndroidTest(email);
    if (ref.mounted) state = state.finish(result);
  }
}
