import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n.dart';
import '../../core/widgets/loading_state.dart';
import 'auth_page.dart';
import 'verify_email_view_model.dart';

/// Opens the link from the confirmation email: the token is in the link's query string, which Flutter web keeps
/// (it drops a `#fragment`). The screen says what happened and sends a person to sign in either way.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.email, this.token});

  final String? email;
  final String? token;

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  @override
  void initState() {
    super.initState();
    // A command, not a read: the view model owns the call and the screen renders what comes back.
    Future.microtask(
      () => ref
          .read(verifyEmailViewModelProvider.notifier)
          .verify(email: widget.email, token: widget.token),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(verifyEmailViewModelProvider);
    final canResend = widget.email?.isNotEmpty == true;
    final confirmed = s.confirmed;
    final resendable = confirmed == false && canResend;
    return AuthPage(
      title: confirmed == true
          ? l10n.verifyEmailReadyTitle
          : l10n.verifyEmailTitle,
      caption: l10n.verifyEmailCaption,
      help: confirmed == true ? l10n.verifyEmailReadySubtitle : null,
      // An expired link offers a new one; the link at the start always leads back to sign-in.
      link: resendable
          ? AuthLink(
              buttonKey: const Key('verify-back'),
              onPressed: () => context.go('/sign-in'),
              label: l10n.backToSignIn,
            )
          : null,
      primaryLabel: switch (confirmed) {
        null => null,
        true => l10n.verifyEmailContinue,
        false => resendable ? l10n.verifyEmailSendAgain : l10n.goToSignIn,
      },
      primaryKey: Key(resendable ? 'verify-send-again' : 'verify-to-sign-in'),
      onPrimary: resendable
          ? (s.resent || s.command.running
                ? null
                : () => ref
                      .read(verifyEmailViewModelProvider.notifier)
                      .sendAgain(widget.email))
          : () => context.go('/sign-in'),
      children: [
        if (confirmed == null) ...[
          const LoadingState(key: Key('verify-loading')),
          AppText(l10n.verifyEmailWorking, textAlign: TextAlign.center),
        ] else ...[
          AuthOutcome(
            key: const Key('verify-result'),
            icon: confirmed ? Icons.check_circle_outline : Icons.error_outline,
            tone: confirmed ? AuthTone.accent : AuthTone.danger,
            heading: confirmed
                ? l10n.verifyEmailReadyHeading
                : l10n.verifyEmailInvalid,
            detail: confirmed ? l10n.verifyEmailReadyDetail : null,
          ),
          if (resendable && s.resent)
            AuthBanner(
              key: const Key('verify-resent'),
              tone: AuthTone.muted,
              icon: Icons.mark_email_unread_outlined,
              message: l10n.verifyEmailResent,
            ),
        ],
      ],
    );
  }
}
