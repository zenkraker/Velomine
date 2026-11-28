import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../recording/recording_providers.dart';
import 'next_state.dart';

part 'next_view_model.g.dart';

/// The Next page: today only whether the phone's recorder is there. The web and iOS answer no recorder.
@riverpod
class NextViewModel extends _$NextViewModel {
  @override
  NextState build() =>
      NextState(canRecord: ref.watch(recorderProvider) != null);
}
