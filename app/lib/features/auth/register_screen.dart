import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_state.dart';
import 'auth_view_models.dart';
import 'password_field.dart';
import 'sign_in_screen.dart';
import 'terms_screen.dart';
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

  /// Set when the form was sent with a box empty: the box says so, and nothing is sent.
  bool _showEmpty = false;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_name.text.trim().isEmpty ||
        _email.text.trim().isEmpty ||
        _password.text.isEmpty) {
      setState(() => _showEmpty = true);
      return;
    }
    setState(() => _showEmpty = false);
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
    showResendResult(context, problem);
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
      link: created
          ? null
          : AuthLink(
              onPressed: () => context.go('/sign-in'),
              label: l10n.haveAccount,
            ),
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
                // The kit's "Check your email" outcome carries Resend at the end of the row.
                action: s.outcome == RegisterOutcome.needsConfirmation
                    ? TextButton(
                        key: const Key('resend-verification'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 36),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                        ),
                        onPressed: s.command.running ? null : _resend,
                        child: AppText(l10n.resendShort),
                      )
                    : null,
                message: s.outcome == RegisterOutcome.needsConfirmation
                    ? l10n.registeredCheckEmail(s.email!)
                    : s.outcome == RegisterOutcome.pendingApproval
                    ? l10n.registeredPending
                    : l10n.registeredReady,
              ),
            ]
          : [
              // One group, so the manager sees an address, a name and a new password that belong together
              // and offers to generate the password and to save it once the form is sent.
              AutofillGroup(
                onDisposeAction: AutofillContextAction.cancel,
                child: Column(
                  spacing: AppSpacing.lg,
                  children: [
                    AppTextField(
                      fieldKey: const Key('name'),
                      controller: _name,
                      label: l10n.name,
                      hint: l10n.nameHint,
                      errorText: _showEmpty && _name.text.trim().isEmpty
                          ? l10n.errorEnterName
                          : null,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                    ),
                    AppTextField(
                      fieldKey: const Key('email'),
                      controller: _email,
                      label: l10n.email,
                      hint: l10n.emailHint,
                      errorText: _showEmpty && _email.text.trim().isEmpty
                          ? l10n.errorEnterEmail
                          : null,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // `username` alone, as on sign-in: on the web several field names make the
                      // `autocomplete` value invalid and the browser ignores it.
                      autofillHints: const [AutofillHints.username],
                    ),
                    PasswordField(
                      fieldKey: const Key('password'),
                      visibilityKey: const Key('password-visibility'),
                      controller: _password,
                      label: l10n.password,
                      hint: l10n.passwordNewHint,
                      helperText: l10n.passwordHint,
                      errorText: _showEmpty && _password.text.isEmpty
                          ? l10n.errorEnterPassword
                          : null,
                      // A new password, so the manager offers to generate a strong one.
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _register(),
                    ),
                  ],
                ),
              ),
              if (ref.watch(sessionViewModelProvider).serverInfo?.termsApply ==
                  true)
                const LegalLinks(),
              if (s.problem != null)
                AuthFailure.problem(
                  keyName: 'register-error',
                  message: authProblemText(l10n, s.problem!),
                  problem: s.problem!,
                ),
            ],
    );
  }
}
