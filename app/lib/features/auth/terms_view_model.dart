import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/command.dart';
import 'auth_data.dart';

part 'terms_view_model.g.dart';

/// The hosted service's terms, with the health data consent asked apart from them. Neither box starts ticked.
class TermsState {
  const TermsState({
    this.command = const CommandState.idle(),
    this.accepted = false,
    this.allowHealthData = false,
  });

  final VoidCommand command;
  final bool accepted;
  final bool allowHealthData;

  TermsState copyWith({
    VoidCommand? command,
    bool? accepted,
    bool? allowHealthData,
  }) => TermsState(
    command: command ?? this.command,
    accepted: accepted ?? this.accepted,
    allowHealthData: allowHealthData ?? this.allowHealthData,
  );
}

@riverpod
class TermsViewModel extends _$TermsViewModel {
  @override
  TermsState build() => const TermsState();

  void setAccepted(bool value) => state = state.copyWith(accepted: value);

  void setAllowHealthData(bool value) =>
      state = state.copyWith(allowHealthData: value);

  /// The session takes the server's answer, and the router then leaves the page.
  Future<void> submit() async {
    if (state.command.running || !state.accepted) return;
    state = state.copyWith(command: state.command.start());
    final result = await ref
        .read(authDataProvider)
        .acceptTerms(allowHealthData: state.allowHealthData);
    if (!ref.mounted) return;
    state = state.copyWith(command: state.command.finish(result));
  }

  Future<void> signOut() => ref.read(authDataProvider).signOut();
}
