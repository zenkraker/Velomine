import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import 'auth_page.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth_state.dart';
import 'auth_view_models.dart';

String forgotProblemText(AppLocalizations l10n, ForgotProblem problem) =>
    switch (problem) {
      ForgotProblem.missingEmail => l10n.errorEnterEmail,
      ForgotProblem.emailNotSetUp => l10n.forgotPasswordUnavailable,
      ForgotProblem.tooMany => l10n.forgotPasswordTooMany,
      ForgotProblem.failed => l10n.forgotPasswordFailed,
    };

/// Asks for the email address and always says the same thing: the answer must not reveal who is registered.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() => ref
      .read(forgotPasswordViewModelProvider.notifier)
      .send(_email.text.trim());

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(forgotPasswordViewModelProvider);
    final l10n = context.l10n;
    return AuthPage(
      title: l10n.forgotPasswordTitle,
      caption: l10n.forgotPasswordCaption,
      help: l10n.forgotPasswordHelp,
      link: AuthLink(
        buttonKey: const Key('forgot-back'),
        onPressed: () => context.go('/sign-in'),
        label: l10n.backToSignIn,
      ),
      primaryLabel: l10n.sendResetLink,
      primaryKey: const Key('forgot-submit'),
      onPrimary: _send,
      primaryBusy: s.command.running,
      primaryBusyLabel: l10n.authBusySending,
      children: [
        AppTextField(
          fieldKey: const Key('forgot-email'),
          controller: _email,
          label: l10n.email,
          hint: l10n.emailHint,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          errorText: s.problem == ForgotProblem.missingEmail
              ? l10n.errorEnterEmail
              : null,
          onDone: (_) => _send(),
        ),
        if (s.sent) ...[
          AuthBanner(
            key: const Key('forgot-sent'),
            tone: AuthTone.muted,
            icon: Icons.info_outline,
            message: l10n.forgotPasswordSent(_email.text.trim()),
          ),
        ] else if (s.problem != null &&
            s.problem != ForgotProblem.missingEmail) ...[
          AuthFailure(
            keyName: 'forgot-error',
            message: forgotProblemText(l10n, s.problem!),
            tone: s.problem == ForgotProblem.tooMany
                ? AuthTone.signal
                : AuthTone.danger,
            icon: s.problem == ForgotProblem.tooMany
                ? Icons.speed
                : Icons.error_outline,
          ),
        ],
      ],
    );
  }
}
