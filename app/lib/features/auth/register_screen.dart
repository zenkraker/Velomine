import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_state.dart';
import 'auth_view_models.dart';
import 'password_field.dart';
import 'sign_in_screen.dart';
import '../../core/tokens.dart';
import '../auth/auth_page.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _email = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() {
    // The manager is told the form is done before this screen swaps to the "created" view, so the
    // password it just saw is the one it offers to save.
    TextInput.finishAutofillContext();
    return ref
        .read(registerViewModelProvider.notifier)
        .register(_email.text.trim(), _name.text.trim(), _password.text);
  }

  /// Sends the confirmation link again and says so, in place.
  Future<void> _resend() async {
    final problem = await ref.read(registerViewModelProvider.notifier).resend();
    if (!mounted) return;
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (problem) {
          null => l10n.resendVerificationSent,
          ResendProblem.emailNotSetUp => l10n.resendVerificationUnavailable,
          ResendProblem.tooMany => l10n.resendVerificationTooMany,
          ResendProblem.failed => l10n.authUnavailable,
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(registerViewModelProvider);
    final created = s.outcome != null;
    final l10n = context.l10n;
    return AuthPage(
      title: l10n.createAccount,
      caption: l10n.registerCaption,
      // The mock-up draws one sentence on what an account is for, between the title and the form.
      help: l10n.registerHelp,
      primaryLabel: created ? l10n.backToSignIn : l10n.createAccountAction,
      primaryKey: created ? null : const Key('register'),
      onPrimary: created ? () => context.go('/sign-in') : _register,
      primaryBusy: !created && s.command.running,
      primaryBusyLabel: l10n.authBusyCreating,
      children: created
          ? [
              AuthBanner(
                key: const Key('registered'),
                tone: switch (s.outcome!) {
                  RegisterOutcome.pendingApproval => AuthTone.warning,
                  RegisterOutcome.needsConfirmation => AuthTone.muted,
                  RegisterOutcome.created => AuthTone.accent,
                },
                icon: switch (s.outcome!) {
                  RegisterOutcome.pendingApproval => Icons.hourglass_top,
                  RegisterOutcome.needsConfirmation =>
                    Icons.mark_email_unread_outlined,
                  RegisterOutcome.created => Icons.check_circle_outline,
                },
                message: s.outcome == RegisterOutcome.needsConfirmation
                    ? l10n.registeredCheckEmail(s.email!)
                    : s.outcome == RegisterOutcome.pendingApproval
                    ? l10n.registeredPending
                    : l10n.registeredReady,
              ),
              if (s.outcome == RegisterOutcome.needsConfirmation)
                AuthLink(
                  buttonKey: const Key('resend-verification'),
                  onPressed: s.command.running ? null : _resend,
                  label: l10n.resendVerification,
                ),
            ]
          : [
              // One group, so the manager sees an address, a name and a new password that belong together
              // and offers to generate the password and to save it once the form is sent.
              AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: Column(
                  children: [
                    AppTextField(
                      fieldKey: const Key('name'),
                      controller: _name,
                      label: l10n.name,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      fieldKey: const Key('email'),
                      controller: _email,
                      label: l10n.email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // `username` alone, as on sign-in: on the web several field names make the
                      // `autocomplete` value invalid and the browser ignores it.
                      autofillHints: const [AutofillHints.username],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      fieldKey: const Key('password'),
                      visibilityKey: const Key('password-visibility'),
                      controller: _password,
                      label: l10n.password,
                      helperText: l10n.passwordHint,
                      // A new password, so the manager offers to generate a strong one.
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _register(),
                    ),
                  ],
                ),
              ),
              if (s.problem != null) ...[
                const SizedBox(height: AppSpacing.md),
                AuthFailure.problem(
                  keyName: 'register-error',
                  message: authProblemText(l10n, s.problem!),
                  problem: s.problem!,
                ),
              ],
              AuthLink(
                onPressed: () => context.go('/sign-in'),
                label: l10n.haveAccount,
              ),
            ],
    );
  }
}
