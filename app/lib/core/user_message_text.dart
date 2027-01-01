import 'package:material_ui/material_ui.dart';

import 'widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'failure.dart';
import '../l10n/generated/app_localizations.dart';
import 'l10n.dart';
import 'messages_view_model.dart';
import 'user_message.dart';

/// The sentence for a [UserMessage] in the language on screen.
String userMessageText(AppLocalizations l10n, UserMessage message) =>
    switch (message) {
      FailureMessage(:final failure) => failureText(l10n, failure),
      SavedMessage() => l10n.saved,
      TemplateAppliedMessage() => l10n.templateApplied,
      CopiedMessage() => l10n.linkCopied,
      RequestSentMessage() => l10n.nearbyRequestSent,
      ReportSentMessage() => l10n.riderReportSent,
      RiderBlockedMessage() => l10n.riderBlockedMessage,
      PickedMessage() => l10n.routePickedMessage,
    };

/// Shows every message a ViewModel says, over whichever page is open. Put it once, around the app's pages.
class UserMessageHost extends ConsumerWidget {
  const UserMessageHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(messagesViewModelProvider, (_, messages) {
      if (messages.isEmpty) return;
      for (final message in messages) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: AppText(userMessageText(context.l10n, message))),
        );
      }
      ref.read(messagesViewModelProvider.notifier).clear();
    });
    return child;
  }
}
