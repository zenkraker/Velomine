import 'package:flutter/services.dart';

import '../../core/widgets/kit_icon_button.dart';
import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/avatar.dart';
import '../../core/widgets/badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_scaffold.dart';
import 'club_members_view_model.dart';
import 'club_view_model.dart';
import 'widgets/club_labels.dart';

/// Everyone in the club, as a page of its own: the roster with the owner's way to change a role, and the
/// invite prompt that says where new riders come from.
class ClubMembersScreen extends ConsumerWidget {
  const ClubMembersScreen({super.key, required this.serverUrl});

  final String serverUrl;

  Future<void> _changeRole(
    BuildContext context,
    WidgetRef ref,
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
                    title: AppText(l10n.clubMakeCoach),
                  ),
                  RadioListTile<String>(
                    key: const Key('member-role-member'),
                    value: 'member',
                    title: AppText(l10n.clubMakeMember),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (role != null) {
      await ref
          .read(clubMembersViewModelProvider.notifier)
          .setRole(member.userId, role);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(clubMembersViewModelProvider);
    listenUserMessages(
      ref,
      context,
      clubViewModelProvider.select((s) => s.messages),
      ref.read(clubViewModelProvider.notifier).messageShown,
    );
    final club = s.club;
    if (club == null) {
      return const PageScaffold(children: [LoadingState.rows()]);
    }
    final owner = club.myRole == 'owner';
    final code = owner ? club.joinCode : null;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return PageScaffold(
      parent: l10n.navClub,
      title: l10n.clubMembers,
      subtitle: '${club.name} · ${l10n.clubMemberCount(club.members.length)}',
      primaryAction: code == null
          ? null
          : FilledButton.icon(
              key: const Key('copy-invite'),
              onPressed: () {
                Clipboard.setData(
                  ClipboardData(text: '$serverUrl/join?code=$code'),
                );
                ref.read(clubMembersViewModelProvider.notifier).copied();
              },
              icon: const Icon(Icons.link),
              label: AppText(
                MediaQuery.sizeOf(context).width >= AppBreakpoint.compactWidth
                    ? l10n.clubCopyInviteLink
                    : l10n.clubCopyInvite,
              ),
            ),
      children: [
        AppCard(
          key: const Key('club-members-card'),
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(l10n.clubRoster, token: TextToken.cardTitle),
                    AppText(
                      l10n.clubRosterActive(club.members.length),
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
              if (club.members.isEmpty)
                EmptyState(
                  key: const Key('club-members-empty'),
                  message: l10n.clubMembersEmpty,
                  framed: false,
                )
              else
                for (final member in club.members) ...[
                  const Divider(height: AppSpacing.xs),
                  ListTile(
                    key: Key('member-${member.userId}'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                      vertical: AppSpacing.xs,
                    ),
                    leading: Avatar(member.displayName),
                    title: Row(
                      spacing: AppSpacing.sm,
                      children: [
                        Flexible(
                          child: AppText(
                            member.displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        AppBadge(clubRoleName(l10n, member.role)),
                      ],
                    ),
                    subtitle: AppText(
                      l10n.clubMemberJoined(
                        DateFormat.yMMMd(locale)
                            .format(member.joinedAt.toLocal()),
                      ),
                      token: TextToken.caption,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    trailing: owner && member.role != 'owner'
                        ? KitIconButton(
                            key: Key('member-menu-${member.userId}'),
                            framed: false,
                            tooltip: l10n.changeRoles,
                            // The `⋯` of every row's actions.
                            icon: Icons.more_horiz,
                            onPressed: s.busy
                                ? null
                                : () => _changeRole(context, ref, member),
                          )
                        : null,
                  ),
                ],
            ],
          ),
        ),
        if (code != null)
          AppCard(
            key: const Key('club-growing'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                AppText(l10n.clubGrowingTitle, token: TextToken.cardTitle),
                AppText.rich(
                  token: TextToken.body,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  TextSpan(
                    children: [
                      TextSpan(text: l10n.clubGrowingBefore),
                      AppSpan(
                        context,
                        text: code,
                        token: TextToken.body,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      TextSpan(text: l10n.clubGrowingAfter),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
