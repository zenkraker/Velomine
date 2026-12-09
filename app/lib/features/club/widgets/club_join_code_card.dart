import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_text.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/widgets/section_card.dart';

/// The club's join code and the link to copy. A new code, which ends the old one, is in the page's `⋯` menu.
class ClubJoinCodeCard extends StatelessWidget {
  const ClubJoinCodeCard({super.key, required this.code, required this.onCopy});

  final String code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SectionCard(
      title: l10n.clubJoinCode,
      children: [
        AppText(
          code,
          key: const Key('join-code-value'),
          token: TextToken.stat,
          selectable: true,
        ),
        AppText(l10n.clubJoinCodeHelp, token: TextToken.caption),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            key: const Key('copy-join-link'),
            onPressed: onCopy,
            icon: const Icon(Icons.link),
            label: AppText(l10n.clubCopy),
          ),
        ),
      ],
    );
  }
}
