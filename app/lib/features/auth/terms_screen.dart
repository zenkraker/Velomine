import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/hooks.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/kit_switch.dart';
import 'auth_page.dart';
import 'beta_notice.dart';
import 'terms_view_model.dart';

/// Asked once after signing in to the hosted service, and again when the terms change. Every way of signing up ends
/// here, single sign-on included, so nobody starts without having seen the documents.
class TermsScreen extends ConsumerWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(termsViewModelProvider);
    final model = ref.read(termsViewModelProvider.notifier);
    // A member who already allowed health data and is here for new terms is not asked again.
    final askHealth =
        ref.watch(sessionViewModelProvider).me?.healthDataAllowed != true;
    final failure = s.command.failure;
    return BetaNotice(
      child: AuthPage(
        title: l10n.termsTitle,
        caption: l10n.termsCaption,
        help: l10n.termsHelp,
        link: AuthLink(
          buttonKey: const Key('terms-sign-out'),
          onPressed: model.signOut,
          label: l10n.signOut,
        ),
        primaryLabel: l10n.termsContinue,
        primaryKey: const Key('terms-continue'),
        onPrimary: s.accepted && !s.command.running ? model.submit : null,
        children: [
          const LegalLinks(),
          KitCheckboxListTile(
            key: const Key('terms-accept'),
            value: s.accepted,
            onChanged: model.setAccepted,
            controlAffinity: ListTileControlAffinity.leading,
            title: AppText(l10n.termsAccept),
          ),
          if (askHealth)
            KitCheckboxListTile(
              key: const Key('terms-health'),
              value: s.allowHealthData,
              onChanged: model.setAllowHealthData,
              controlAffinity: ListTileControlAffinity.leading,
              title: AppText(l10n.healthConsentAllow),
              subtitle: AppText(l10n.healthConsentBody),
            ),
          if (failure != null)
            InlineError(
              failureText(l10n, failure),
              key: const Key('terms-error'),
            ),
        ],
      ),
    );
  }
}

/// The hosted service's documents, in the browser. Sign-up shows them too, before any personal detail is typed, but
/// not on a self-hosted server, whose operator has rules of their own.
class LegalLinks extends ConsumerWidget {
  const LegalLinks({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final open = ref.read(linkOpenerProvider);
    // The site has these two pages in Italian under /it/.
    final site = 'https://velomine.eu/${l10n.localeName == 'it' ? 'it/' : ''}';
    return Wrap(
      spacing: AppSpacing.sm,
      children: [
        TextButton(
          key: const Key('open-terms'),
          onPressed: () => open(Uri.parse('${site}terms/')),
          child: AppText(l10n.termsRead),
        ),
        TextButton(
          key: const Key('open-privacy'),
          onPressed: () => open(Uri.parse('${site}privacy/')),
          child: AppText(l10n.termsReadPrivacy),
        ),
      ],
    );
  }
}
