import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import 'auth_page.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth_state.dart';
import 'auth_view_models.dart';
import 'password_field.dart';

String resetProblemText(AppLocalizations l10n, ResetProblem problem) =>
    switch (problem) {
      ResetProblem.invalidLink => l10n.resetPasswordInvalid,
      ResetProblem.tooShort => l10n.passwordTooShort,
      ResetProblem.mismatch => l10n.passwordsDoNotMatch,
      ResetProblem.tooMany => l10n.forgotPasswordTooMany,
      ResetProblem.failed => l10n.passwordChangeFailed,
    };

/// The page the one-time email link opens. The token and email come from the link's query string, which Flutter web
/// keeps (it drops a `#fragment`); the reset call carries them in its body.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.token,
    required this.email,
  });

  final String? token;
  final String? email;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _reset() => ref
      .read(resetPasswordViewModelProvider.notifier)
      .reset(
        token: widget.token,
        email: widget.email,
        password: _password.text,
        confirm: _confirm.text,
      );

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(resetPasswordViewModelProvider);
    final l10n = context.l10n;
    return AuthPage(
      title: l10n.resetPasswordTitle,
      caption: l10n.resetPasswordCaption,
      help: s.done
          ? null
          : (widget.email?.isNotEmpty == true
                ? l10n.resetPasswordHelpFor(widget.email!)
                : l10n.resetPasswordHelp),
      link: AuthLink(
        buttonKey: const Key('reset-back'),
        onPressed: () => context.go('/sign-in'),
        label: l10n.backToSignIn,
      ),
      primaryLabel: s.done ? l10n.goToSignIn : l10n.setNewPassword,
      primaryKey: Key(s.done ? 'reset-to-sign-in' : 'reset-submit'),
      onPrimary: s.done ? () => context.go('/sign-in') : _reset,
      primaryBusy: !s.done && s.command.running,
      primaryBusyLabel: l10n.authBusyUpdating,
      children: [
        if (s.done) ...[
          AuthBanner(
            key: const Key('reset-done'),
            tone: AuthTone.accent,
            icon: Icons.check_circle_outline,
            message: l10n.resetPasswordDone,
          ),
        ] else ...[
          PasswordField(
            fieldKey: const Key('reset-password'),
            visibilityKey: const Key('reset-password-visibility'),
            controller: _password,
            label: l10n.newPassword,
            hint: l10n.passwordNewHint,
            helperText: l10n.passwordHint,
            errorText: s.problem == ResetProblem.tooShort
                ? l10n.passwordTooShort
                : null,
            autofillHints: const [AutofillHints.newPassword],
          ),
          PasswordField(
            fieldKey: const Key('reset-confirm'),
            visibilityKey: const Key('reset-confirm-visibility'),
            controller: _confirm,
            label: l10n.confirmPassword,
            hint: l10n.passwordConfirmHint,
            errorText: s.problem == ResetProblem.mismatch
                ? l10n.passwordsDoNotMatch
                : null,
            autofillHints: const [AutofillHints.newPassword],
            onSubmitted: (_) => _reset(),
          ),
          if (s.problem case final problem?
              when problem != ResetProblem.tooShort &&
                  problem != ResetProblem.mismatch) ...[
            AuthFailure(
              keyName: 'reset-error',
              message: resetProblemText(l10n, s.problem!),
              tone: s.problem == ResetProblem.tooMany
                  ? AuthTone.signal
                  : AuthTone.danger,
              icon: s.problem == ResetProblem.tooMany
                  ? Icons.speed
                  : Icons.error_outline,
            ),
          ],
        ],
      ],
    );
  }
}
