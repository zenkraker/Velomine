import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/command.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';

part 'two_factor_view_model.g.dart';

/// What the two-factor screen has loaded and what it is doing.
class TwoFactorScreenState {
  const TwoFactorScreenState({
    this.load = const CommandState.idle(),
    this.start = const CommandState.idle(),
    this.enable = const CommandState.idle(),
    this.disable = const CommandState.idle(),
    this.regenerate = const CommandState.idle(),
  });

  final CommandState<TwoFactorState?> load;
  final CommandState<TwoFactorSetup?> start;
  final CommandState<RecoveryCodesResponse?> enable;
  final VoidCommand disable;
  final CommandState<RecoveryCodesResponse?> regenerate;

  TwoFactorScreenState copyWith({
    CommandState<TwoFactorState?>? load,
    CommandState<TwoFactorSetup?>? start,
    CommandState<RecoveryCodesResponse?>? enable,
    VoidCommand? disable,
    CommandState<RecoveryCodesResponse?>? regenerate,
  }) => TwoFactorScreenState(
    load: load ?? this.load,
    start: start ?? this.start,
    enable: enable ?? this.enable,
    disable: disable ?? this.disable,
    regenerate: regenerate ?? this.regenerate,
  );
}

/// The member's second factor. Route-scoped: it holds one visit, not the session.
@riverpod
class TwoFactorViewModel extends _$TwoFactorViewModel {
  @override
  TwoFactorScreenState build() {
    Future.microtask(load);
    return const TwoFactorScreenState();
  }

  Future<void> load() => ref.run(
    state.load,
    (load) => state = state.copyWith(load: load),
    () => ref
        .read(sessionProvider)
        .accounts
        .getTwoFactor()
        .guard(FailureAction.loadSecurity),
  );

  Future<void> start() => ref.run(
    state.start,
    (start) => state = state.copyWith(start: start),
    () => ref
        .read(sessionProvider)
        .accounts
        .startTwoFactorEnrollment()
        .guard(FailureAction.changeSecurity),
  );

  Future<void> enable({required String password, required String code}) async {
    await ref.run(
      state.enable,
      (enable) => state = state.copyWith(enable: enable),
      () => ref
          .read(sessionProvider)
          .accounts
          .enableTwoFactor(
            EnableTwoFactorRequest(password: password, code: code.trim()),
          )
          .guard(FailureAction.changeSecurity),
    );
    if (ref.mounted) await load();
  }

  Future<void> disable(String password) async {
    await ref.run(
      state.disable,
      (disable) => state = state.copyWith(disable: disable),
      () => ref
          .read(sessionProvider)
          .accounts
          .disableTwoFactor(PasswordConfirmation(password: password))
          .guard(FailureAction.changeSecurity),
    );
    if (!ref.mounted) return;
    state = state.copyWith(
      enable: const CommandState.idle(),
      regenerate: const CommandState.idle(),
    );
    await load();
  }

  Future<void> regenerate(String password) => ref.run(
    state.regenerate,
    (regenerate) => state = state.copyWith(regenerate: regenerate),
    () => ref
        .read(sessionProvider)
        .accounts
        .regenerateRecoveryCodes(PasswordConfirmation(password: password))
        .guard(FailureAction.changeSecurity),
  );

  /// The key went to the clipboard.
  void copied() => ref.say(const CopiedMessage());
}
