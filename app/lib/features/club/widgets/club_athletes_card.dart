import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_text.dart';

import '../../../core/l10n.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_card.dart';

/// The coach's way to the athletes who share their data.
class ClubAthletesCard extends StatelessWidget {
  const ClubAthletesCard({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClubLinkCard(
      tileKey: const Key('open-athletes'),
      icon: Icons.group,
      title: l10n.athletesTitle,
      help: l10n.clubAthletesHelp,
      onOpen: onOpen,
    );
  }
}

/// A card that is one row linking to a full page: the Athletes, or what the member shares.
class ClubLinkCard extends StatelessWidget {
  const ClubLinkCard({
    super.key,
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.help,
    required this.onOpen,
  });

  final Key tileKey;
  final IconData icon;
  final String title;
  final String help;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      // The design says each card links to its full page, so the row itself opens it: a labelled
      // button in the trailing took the whole tile at half width.
      child: ListTile(
        key: tileKey,
        leading: Icon(icon),
        title: AppText(title),
        // The kit's wide card says what the page holds; the phone card is the bare row.
        subtitle: MediaQuery.sizeOf(context).width < AppBreakpoint.compactWidth
            ? null
            : AppText(help),
        trailing: const Icon(Icons.chevron_right),
        onTap: onOpen,
      ),
    );
  }
}
