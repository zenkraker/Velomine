import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/app_text_field.dart';
import 'android_test_view_model.dart';
import 'auth_page.dart';

/// Opens [BetaDialog] over the terms page, which every new account on the cloud passes once, single sign-on included.
/// It is the only place in the app that talks about the beta.
class BetaNotice extends StatefulWidget {
  const BetaNotice({super.key, required this.child});

  final Widget child;

  @override
  State<BetaNotice> createState() => _BetaNoticeState();
}

class _BetaNoticeState extends State<BetaNotice> {
  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PopScope(canPop: false, child: BetaDialog()),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// What a beta means for the rider, and a field to offer to test the Android app. The words match velomine.eu.
class BetaDialog extends ConsumerStatefulWidget {
  const BetaDialog({super.key});

  @override
  ConsumerState<BetaDialog> createState() => _BetaDialogState();
}

class _BetaDialogState extends ConsumerState<BetaDialog> {
  final _email = TextEditingController();

  /// Set when the button was pressed with no address in the field.
  bool _showEmpty = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _join() {
    final email = _email.text.trim();
    setState(() => _showEmpty = email.isEmpty);
    if (email.isNotEmpty) {
      ref.read(androidTestViewModelProvider.notifier).join(email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final join = ref.watch(androidTestViewModelProvider);
    final failure = join.failure;
    return AlertDialog(
      key: const Key('beta-notice'),
      scrollable: true,
      icon: const Icon(Icons.construction, size: AppSpacing.xxl),
      title: AppText(
        l10n.betaTitle,
        token: TextToken.pageTitle,
        textAlign: TextAlign.center,
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          AppText(l10n.betaBody),
          const Divider(),
          AppText(l10n.betaTestTitle, token: TextToken.cardTitle),
          AppText(l10n.betaTestBody),
          if (join.completed)
            AuthBanner(
              key: const Key('beta-test-sent'),
              message: l10n.betaTestSent,
              tone: AuthTone.accent,
              icon: Icons.check_circle_outline,
            )
          else ...[
            AppTextField(
              fieldKey: const Key('beta-test-email'),
              controller: _email,
              label: l10n.betaTestEmail,
              hint: l10n.emailHint,
              errorText: _showEmpty
                  ? l10n.errorEnterEmail
                  : failure == null
                  ? null
                  : failureText(l10n, failure),
              enabled: !join.running,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.done,
              onDone: (_) => _join(),
            ),
            OutlinedButton(
              key: const Key('beta-test-join'),
              onPressed: join.running ? null : _join,
              child: AppText(l10n.betaTestJoin),
            ),
          ],
        ],
      ),
      // Outside the text, so it stays on screen however small the phone is.
      actions: [
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            key: const Key('beta-accept'),
            onPressed: () => Navigator.of(context).pop(),
            child: AppText(l10n.betaAccept),
          ),
        ),
      ],
    );
  }
}
