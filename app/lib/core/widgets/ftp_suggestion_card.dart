import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_text.dart';

import 'app_card.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../l10n/generated/app_localizations.dart';

/// An FTP a ride suggests, with the effort behind it and the two answers: use it, or let it go.
/// The ride's page and the progress page show the same card; [effortWatts] is null on a ride, whose own
/// page already says how long it was.
class FtpSuggestionCard extends StatelessWidget {
  const FtpSuggestionCard({
    super.key,
    required this.watts,
    required this.method,
    required this.suggestionId,
    this.effortWatts,
    this.busy = false,
    this.compact = false,
    this.onAccept,
    this.onDismiss,
  });

  final int watts;

  /// `20min`, `30min` or `60min`: the effort the number came from.
  final String method;

  /// The suggestion to accept or dismiss; null when there is nothing to answer.
  final String? suggestionId;

  /// The ride's best for that effort: the suggestion's own number, which the server carries on the ride.
  final int? effortWatts;
  final bool busy;

  /// One line, "New FTP 268 W" with Use, as an activity's own page draws it; the way to let it go is the progress
  /// page's card.
  final bool compact;

  /// Null where there is nothing to adopt.
  final void Function(String suggestionId)? onAccept;
  final void Function(String suggestionId)? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shown = '$watts';
    if (compact) {
      return AppCard(
        key: const Key('ftp-suggestion'),
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Icon(
              Icons.bolt,
              size: AppIconSize.medium,
              color: VelomineColors.of(context).accentStrong,
            ),
            Expanded(
              child: AppText(
                l10n.ftpSuggestionNew(shown),
                token: TextToken.bodyStrong,
              ),
            ),
            if (suggestionId case final id? when onAccept != null)
              FilledButton(
                key: const Key('ftp-suggestion-use'),
                onPressed: busy ? null : () => onAccept!(id),
                child: AppText(l10n.ftpSuggestionUseShort),
              ),
          ],
        ),
      );
    }
    return AppCard(
      key: const Key('ftp-suggestion'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          AppText(l10n.ftpSuggestionTitle(shown), token: TextToken.cardTitle),
          AppText(
            ftpSuggestionSourceText(l10n, method, effortWatts),
            token: TextToken.body,
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (suggestionId case final id?) ...[
                if (onAccept != null)
                  FilledButton(
                    key: const Key('ftp-suggestion-use'),
                    onPressed: busy ? null : () => onAccept!(id),
                    child: AppText(l10n.ftpSuggestionUse(shown)),
                  ),
                TextButton(
                  key: const Key('ftp-suggestion-dismiss'),
                  onPressed: busy ? null : () => onDismiss?.call(id),
                  child: AppText(l10n.ftpSuggestionDismiss),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Where the suggested number came from, in words: the effort it was worked out from.
String ftpSuggestionSourceText(
  AppLocalizations l10n,
  String method,
  int? effortWatts,
) {
  final effort = '${effortWatts ?? '–'}';
  return switch (method) {
    '30min' => l10n.ftpSuggestionMethod30(effort),
    '60min' => l10n.ftpSuggestionMethod60,
    _ => l10n.ftpSuggestionMethod20(effort),
  };
}
