import 'dart:async';

import '../../core/theme.dart';
import '../../core/widgets/app_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/confirm.dart';
import '../../core/l10n.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import 'club_rides_view_model.dart';

/// The member's private calendar address: shown once, replaceable, and stopped when they leave the club.
class CalendarFeedScreen extends ConsumerWidget {
  const CalendarFeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final s = ref.watch(calendarFeedViewModelProvider);
    final notifier = ref.read(calendarFeedViewModelProvider.notifier);

    listenUserMessages(
      ref,
      context,
      calendarFeedViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    final busy = s.action.running;
    // Until the status has arrived there is nothing to act on: neither the address nor the fact that
    // there is none.
    final loaded = !s.load.running && !s.load.idle;
    return PageScaffold(
      title: l10n.calendarTitle,
      parent: l10n.clubCalendarCaption,
      subtitle: l10n.calendarHelp,
      maxWidth: AppLayout.contentNarrow,
      // The one action that makes the address is the page's main action; replace and stop live in the
      // menu once there is one.
      primaryAction: !loaded || (s.active && s.address != null)
          ? null
          : FilledButton.icon(
              key: const Key('create-calendar-address'),
              onPressed: busy ? null : notifier.create,
              icon: const Icon(Icons.add_link),
              label: AppText(l10n.calendarCreate),
            ),
      menu: s.active
          ? PageMenu(
              buttonKey: const Key('calendar-actions'),
              entries: [
                PageMenuEntry(
                  key: const Key('replace-calendar-address'),
                  icon: Icons.refresh,
                  label: l10n.calendarReplace,
                  onSelected: busy
                      ? () {}
                      : () => scheduleMicrotask(() async {
                          if (!context.mounted) return;
                          if (await confirmDestructive(
                            context,
                            title: l10n.calendarReplaceConfirmTitle,
                            body: l10n.calendarReplaceConfirmBody,
                            action: l10n.calendarReplace,
                            key: const Key('confirm-replace-calendar'),
                          )) {
                            await notifier.create();
                          }
                        }),
                ),
                PageMenuEntry(
                  key: const Key('stop-calendar-address'),
                  icon: Icons.link_off,
                  label: l10n.calendarDelete,
                  destructive: true,
                  onSelected: busy
                      ? () {}
                      : () => scheduleMicrotask(() async {
                          if (!context.mounted) return;
                          if (await confirmDestructive(
                            context,
                            title: l10n.calendarDeleteConfirmTitle,
                            body: l10n.calendarDeleteConfirmBody,
                            action: l10n.calendarDelete,
                            key: const Key('confirm-stop-calendar'),
                          )) {
                            await notifier.stop();
                          }
                        }),
                ),
              ],
            )
          : null,
      children: [
        SectionCard(
          key: const Key('calendar-address-card'),
          title: l10n.calendarAddressTitle,
          children: [
            if (s.load.running)
              const LoadingState()
            else if (s.load.failure case final failure?)
              ErrorState(
                message: failureText(l10n, failure),
                actionKey: const Key('calendar-feed-error'),
              )
            else if (s.address != null) ...[
              AppText(
                s.address!,
                key: const Key('calendar-address'),
                token: TextToken.body,
                selectable: true,
              ),
              AppText(l10n.calendarShownOnce, token: TextToken.caption),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  key: const Key('copy-calendar-address'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: s.address!));
                    notifier.copied();
                  },
                  icon: const Icon(Icons.copy),
                  label: AppText(l10n.calendarCopy),
                ),
              ),
            ] else
              AppText(
                s.active
                    ? [
                        l10n.calendarActive,
                        if (s.createdAt != null) dateTime(s.createdAt),
                      ].join(' · ')
                    : l10n.calendarInactive,
                key: const Key('calendar-status'),
              ),
          ],
        ),
      ],
    );
  }
}
