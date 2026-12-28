import '../../core/widgets/kit_switch.dart';

import 'package:flutter/foundation.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/hooks.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/session.dart';
import '../../core/tokens.dart';
import '../../l10n/generated/app_localizations.dart';
import 'auth_page.dart';
import 'auth_view_models.dart';
import 'password_field.dart';
import '../../core/widgets/app_text_field.dart';

String authProblemText(AppLocalizations l10n, AuthProblem problem) =>
    switch (problem) {
      AuthProblem.wrongPassword => l10n.authWrongPassword,
      AuthProblem.wrongCode => l10n.authWrongCode,
      AuthProblem.notApproved => l10n.authNotApproved,
      AuthProblem.emailNotConfirmed => l10n.authEmailNotConfirmed,
      AuthProblem.lockedOut => l10n.authLockedOut,
      AuthProblem.signUpClosed => l10n.authSignUpClosed,
      AuthProblem.weakPassword => l10n.authWeakPassword,
      AuthProblem.emailTaken => l10n.authEmailTaken,
      AuthProblem.unavailable => l10n.authUnavailable,
    };

String ssoErrorText(AppLocalizations l10n, String code) => switch (code) {
  'not_approved' => l10n.authNotApproved,
  'email_not_confirmed' => l10n.authEmailNotConfirmed,
  'email_not_verified' => l10n.ssoEmailNotVerified,
  'no_account' => l10n.ssoNoAccount,
  'locked_out' => l10n.ssoLockedOut,
  'no_email' => l10n.ssoNoEmail,
  'unavailable' => l10n.authUnavailable,
  _ => l10n.ssoFailed,
};

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key, required this.startSso, this.onChangeServer});

  final SsoStarter startSso;
  final Future<void> Function()? onChangeServer;

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _staySignedIn = true;

  /// Set when the form was sent with a box empty: the box says so, and nothing is sent.
  bool _showEmpty = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _showEmpty = true);
      return;
    }
    setState(() => _showEmpty = false);
    // The browser only offers to save what was submitted while its login form was still there, so the
    // context is finished before this screen leaves the tree. On the phone it asks to save too.
    TextInput.finishAutofillContext();
    await ref
        .read(signInViewModelProvider.notifier)
        .signIn(_email.text.trim(), _password.text, rememberMe: _staySignedIn);
  }

  /// Sends the confirmation link again to the address typed, and says so.
  Future<void> _resendConfirmation() async {
    final problem = await ref
        .read(signInViewModelProvider.notifier)
        .resendConfirmation(_email.text.trim());
    if (!mounted) return;
    showResendResult(context, problem);
  }

  Future<void> _verifyCode() async {
    await ref
        .read(signInViewModelProvider.notifier)
        .verifyCode(_email.text.trim(), _password.text, _code.text);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final state = ref.watch(sessionViewModelProvider);
    final s = ref.watch(signInViewModelProvider);
    final sso = state.sso;
    final restoreProblem = state.restoreProblem;
    final ssoError = state.ssoError;
    final l10n = context.l10n;
    final message = s.problem != null
        ? authProblemText(l10n, s.problem!)
        : (ssoError == null ? null : ssoErrorText(l10n, ssoError));
    final failure = message == null
        ? null
        : s.problem == null
        ? AuthFailure(keyName: 'sign-in-error', message: message)
        : AuthFailure.problem(
            keyName: 'sign-in-error',
            message: message,
            problem: s.problem!,
            // The kit's `Email not confirmed` banner carries Resend.
            action: s.problem == AuthProblem.emailNotConfirmed
                ? TextButton(
                    key: const Key('resend-confirmation'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                    ),
                    onPressed: _resendConfirmation,
                    child: AppText(l10n.resendShort),
                  )
                : null,
          );
    return AuthPage(
      // The two-factor step is the kit's own screen: its eyebrow, its title and its sentence.
      title: s.needsCode ? l10n.twoFactorStepTitle : l10n.signInTitle,
      caption: s.needsCode ? l10n.twoFactorCaption : null,
      help: s.needsCode
          ? l10n.twoFactorHelp(_email.text.trim())
          : l10n.signInHelp,
      link: s.needsCode
          ? AuthLink(
              buttonKey: const Key('two-factor-back'),
              onPressed: s.command.running
                  ? null
                  : ref
                        .read(signInViewModelProvider.notifier)
                        .useAnotherAccount,
              label: l10n.backToSignIn,
            )
          : AuthLink(
              buttonKey: const Key('to-register'),
              onPressed: () => context.push('/register'),
              label: l10n.createAccount,
            ),
      trailing: [
        if (!s.needsCode &&
            (kIsWeb
                ? (sso?.enabled ?? false)
                : (sso?.appSsoEnabled ?? false))) ...[
          const AuthOr(),
          OutlinedButton.icon(
            key: const Key('sso'),
            onPressed: widget.startSso,
            icon: const Icon(Icons.key_outlined, size: AppIconSize.medium),
            label: AppText(
              l10n.continueWith(sso!.displayName ?? l10n.ssoGeneric),
            ),
          ),
        ],
      ],
      primaryBusyLabel: s.needsCode
          ? l10n.authBusyVerifying
          : l10n.authBusySigningIn,
      primaryLabel: s.needsCode ? l10n.twoFactorVerify : l10n.signIn,
      primaryKey: Key(s.needsCode ? 'two-factor-verify' : 'sign-in'),
      onPrimary: s.needsCode ? _verifyCode : _signIn,
      primaryBusy: s.command.running,
      children: [
        if (widget.onChangeServer != null) ...[
          // The kit shows the address bare, with a rule under the row.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                spacing: AppSpacing.sm,
                children: [
                  Icon(
                    Icons.dns_outlined,
                    size: AppLoading.errorIcon,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  Expanded(
                    child: AppText(
                      Uri.tryParse(session.serverUrl)?.authority ??
                          session.serverUrl,
                      key: const Key('server-address'),
                      overflow: TextOverflow.ellipsis,
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    key: const Key('change-server'),
                    onPressed: widget.onChangeServer,
                    child: AppText(l10n.change),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (s.needsCode) ...[
          AutofillGroup(
            child: AppTextField(
              fieldKey: const Key('two-factor-code'),
              controller: _code,
              label: l10n.twoFactorCode,
              hint: l10n.twoFactorCodeHint,
              helper: l10n.twoFactorRecoveryHint,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.oneTimeCode],
              onDone: (_) => _verifyCode(),
            ),
          ),
          ?failure,
        ] else ...[
          if (restoreProblem != null)
            AuthSessionRetry(
              message: authProblemText(l10n, restoreProblem),
              onRetry: ref.read(signInViewModelProvider.notifier).retryRestore,
            ),
          // One group, so the two boxes are one login form to the browser and to the phone's autofill
          // service; alone, each is its own context and a password manager cannot pair them.
          AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
            child: Column(
              spacing: AppSpacing.md,
              children: [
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
                  // `username` alone: on the web the hints become one `autocomplete` value, and
                  // several field names make it invalid, so the browser ignores it.
                  autofillHints: const [AutofillHints.username],
                ),
                PasswordField(
                  fieldKey: const Key('password'),
                  visibilityKey: const Key('password-visibility'),
                  controller: _password,
                  label: l10n.password,
                  hint: l10n.passwordSignInHint,
                  errorText: _showEmpty && _password.text.isEmpty
                      ? l10n.errorEnterPassword
                      : null,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _signIn(),
                ),
              ],
            ),
          ),
          // The kit puts the switch and "Forgot password?" on one row.
          Row(
            children: [
              Expanded(
                // The kit sets the label 8 from the switch; a list tile keeps 16 and wraps it on a phone.
                child: ListTileTheme.merge(
                  horizontalTitleGap: AppSpacing.sm,
                  minLeadingWidth: 0,
                  child: KitSwitchListTile(
                    key: const Key('stay-signed-in'),
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _staySignedIn,
                    onChanged: (value) => setState(() => _staySignedIn = value),
                    title: AppText(l10n.staySignedIn),
                  ),
                ),
              ),
              TextButton(
                key: const Key('forgot-password'),
                // The link sits at the row's end: less padding, so the switch keeps its room on a phone.
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                ),
                onPressed: () => context.push('/forgot-password'),
                child: AppText(l10n.forgotPassword),
              ),
            ],
          ),
          ?failure,
        ],
      ],
    );
  }
}
