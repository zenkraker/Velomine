import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../../core/l10n.dart';
import '../../../core/theme.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/badge.dart';
import 'club_labels.dart';

/// The top of the club page: the club's name, the person's role and how many ride here — the handful of
/// facts the rest of the page builds on.
class ClubHeroCard extends StatelessWidget {
  const ClubHeroCard({super.key, required this.club, this.onOpenMembers});

  final ClubResponse club;

  /// Opens the roster; null (a rider cannot see it) leaves the count as plain text.
  final VoidCallback? onOpenMembers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      key: const Key('club-hero'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                club.name,
                key: const Key('club-hero-name'),
                style: text.titleMedium,
              ),
              Text(
                clubCaption(l10n, club),
                key: const Key('club-hero-caption'),
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppBadge(
                clubRoleName(l10n, club.myRole),
                key: const Key('club-role'),
                tone: club.myRole == 'owner'
                    ? AppBadgeTone.good
                    : AppBadgeTone.neutral,
              ),
              if (onOpenMembers == null)
                Text(
                  l10n.clubMemberCount(club.members.length),
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                )
              else
                InkWell(
                  key: const Key('club-open-members'),
                  onTap: onOpenMembers,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpacing.xs,
                    children: [
                      Text(
                        l10n.clubMemberCount(club.members.length),
                        style: text.bodySmall?.copyWith(
                          color: VelomineColors.of(context).accentStrong,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward,
                        size: AppIconSize.small,
                        color: VelomineColors.of(context).accentStrong,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
