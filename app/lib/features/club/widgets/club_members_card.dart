import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../../core/l10n.dart';
import '../../../core/tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/badge.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/form_sheet.dart';
import 'club_labels.dart';

/// Everyone in the club, with the owner's way to change a role.
class ClubMembersCard extends StatefulWidget {
  const ClubMembersCard({
    super.key,
    required this.members,
    required this.owner,
    required this.onSetRole,
  });

  final List<ClubMemberResponse> members;
  final bool owner;
  final void Function(String userId, String role) onSetRole;

  @override
  State<ClubMembersCard> createState() => _ClubMembersCardState();
}

class _ClubMembersCardState extends State<ClubMembersCard> {
  /// The rows a card shows before the roster is opened: the design's four.
  static const _previewCount = 4;

  bool _expanded = false;

  Future<void> _changeRole(
    BuildContext context,
    ClubMemberResponse member,
  ) async {
    final l10n = context.l10n;
    var chosen = member.role;
    final role = await showSheet<String>(
      context,
      // Save stays off until the choice differs from the role they have.
      builder: (sheet) => StatefulBuilder(
        builder: (_, setSheet) => FormSheet(
          title: member.displayName,
          saveKey: const Key('member-role-save'),
          onSave: chosen == member.role
              ? null
              : () => Navigator.pop(sheet, chosen),
          children: [
            RadioGroup<String>(
              groupValue: chosen,
              onChanged: (role) => setSheet(() => chosen = role ?? chosen),
              child: Column(
                children: [
                  RadioListTile<String>(
                    key: const Key('member-role-coach'),
                    value: 'coach',
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.clubMakeCoach),
                  ),
                  RadioListTile<String>(
                    key: const Key('member-role-member'),
                    value: 'member',
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.clubMakeMember),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (role != null) widget.onSetRole(member.userId, role);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final members = widget.members;
    final shown = _expanded ? members : members.take(_previewCount);
    return AppCard(
      key: const Key('club-members-card'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.sm,
            ),
            child: Text(l10n.clubMembers, style: text.titleMedium),
          ),
          if (members.isEmpty)
            EmptyState(
              key: const Key('club-members-empty'),
              message: l10n.clubMembersEmpty,
              framed: false,
            )
          else
            for (final member in shown)
              ListTile(
                key: Key('member-${member.userId}'),
                leading: Avatar(member.displayName),
                title: Text(member.displayName),
                // The role sits under the name, as the design draws it. In the trailing it took the
                // whole tile at half width, and the tile overflowed (`ListTile`'s own rule).
                // The day they joined sits under the badge, as the design draws it.
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    AppBadge(clubRoleName(l10n, member.role)),
                    Text(
                      l10n.clubMemberJoined(
                        DateFormat.yMMMd(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(member.joinedAt.toLocal()),
                      ),
                      style: text.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xs,
                  children: [
                    if (widget.owner && member.role != 'owner')
                      IconButton(
                        key: Key('member-menu-${member.userId}'),
                        tooltip: l10n.changeRoles,
                        icon: const Icon(Icons.more_vert),
                        onPressed: () => _changeRole(context, member),
                      ),
                  ],
                ),
              ),
          if (members.length > _previewCount && !_expanded)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: TextButton(
                  key: const Key('show-all-members'),
                  onPressed: () => setState(() => _expanded = true),
                  child: Text(l10n.clubMembersShowAll(members.length)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
