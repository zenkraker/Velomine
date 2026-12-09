import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/widgets/bottom_action_bar.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import 'supporter_celebration_screen.dart';
import 'supporter_view_model.dart';

/// Where the licence key is pasted. A refused key shows its sentence and a
/// retry inline; on success the screen shows the celebration, whose "Continue"
/// ends back on the profile with the badge on.
class SupporterActivationScreen extends ConsumerStatefulWidget {
  const SupporterActivationScreen({
    super.key,
    required this.onDone,
    required this.onCelebrated,
  });

  /// Leaves the activation for the profile.
  final VoidCallback onDone;

  /// Called once the celebration is over, so the profile shows the badge.
  final VoidCallback onCelebrated;

  @override
  ConsumerState<SupporterActivationScreen> createState() =>
      _SupporterActivationScreenState();
}

class _SupporterActivationScreenState
    extends ConsumerState<SupporterActivationScreen> {
  final _key = TextEditingController();

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    final activated = await ref
        .read(supporterViewModelProvider.notifier)
        .activate(_key.text);
    if (!activated || !mounted) return;
    final licence = ref.read(supporterViewModelProvider).riderLicence;
    if (licence == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SupporterCelebrationScreen(
          licence: licence,
          onContinue: () => Navigator.of(context).pop(),
        ),
      ),
    );
    if (!mounted) return;
    widget.onCelebrated();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = ref.watch(supporterViewModelProvider);
    final failure = s.activate.failure;
    final loadFailure = s.load.failure;
    // A key the server does not know is the field's problem; the rest is about the account or the server.
    final keyInvalid =
        failure != null && !const {403, 409, 503}.contains(failure.code);
    return PageScaffold(
      key: const Key('supporter-activation'),
      title: l10n.supporterBecome,
      parent: l10n.profileTitle,
      subtitle: l10n.supporterKeyHelp,
      maxWidth: AppLayout.contentNarrow,
      bottomAction: ValueListenableBuilder(
        valueListenable: _key,
        builder: (context, value, _) => BottomActionBar.button(
          buttonKey: const Key('supporter-activate'),
          label: l10n.supporterActivate,
          busy: s.activate.running,
          onPressed: s.activate.running || value.text.trim().isEmpty
              ? null
              : _activate,
        ),
      ),
      children: [
        if (loadFailure != null)
          ErrorState(
            message: failureText(l10n, loadFailure),
            actionKey: const Key('supporter-activation-load-error'),
            onRetry: s.load.running
                ? null
                : ref.read(supporterViewModelProvider.notifier).load,
          ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                fieldKey: const Key('supporter-key'),
                controller: _key,
                label: l10n.supporterKey,
                maxLines: 3,
                errorText: keyInvalid ? l10n.supporterKeyInvalid : null,
              ),
              if (failure != null && !keyInvalid)
                InlineError(switch (failure.code) {
                  403 => l10n.supporterClubOwnerOnly,
                  409 => l10n.supporterAlreadyActivated,
                  _ => l10n.supporterUnavailable,
                }, key: const Key('supporter-activate-error')),
            ],
          ),
        ),
      ],
    );
  }
}
