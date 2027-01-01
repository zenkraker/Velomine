import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/confirm.dart';
import '../../core/l10n.dart';
import '../../core/widgets/form_sheet.dart';
import '../../core/widgets/page_menu.dart';
import 'blocked_riders_view_model.dart';
import 'report_sheet.dart';

/// "Report Anna" and "Block Anna", for the `⋯` menu of anything another rider made or is listed in. Never offer them
/// for the member's own. [onBlocked] leaves a page the block has just taken away.
List<PageMenuEntry> riderActions(
  BuildContext context,
  WidgetRef ref, {
  required String id,
  required String name,
  VoidCallback? onBlocked,
}) {
  final l10n = context.l10n;
  final notifier = ref.read(blockedRidersViewModelProvider.notifier);
  return [
    PageMenuEntry(
      key: Key('report-rider-$id'),
      icon: Icons.outlined_flag,
      label: l10n.riderReport(name),
      onSelected: () => scheduleMicrotask(() {
        if (!context.mounted) return;
        showSheet<void>(
          context,
          builder: (_) => ReportSheet(
            title: l10n.riderReport(name),
            help: l10n.riderReportHelp(name),
            reasonLabel: l10n.riderReportReason,
            send: (reason) => notifier.report(id, reason),
          ),
        );
      }),
    ),
    PageMenuEntry(
      key: Key('block-rider-$id'),
      icon: Icons.block,
      label: l10n.riderBlock(name),
      destructive: true,
      onSelected: () => scheduleMicrotask(() async {
        if (!context.mounted) return;
        final sure = await confirmDestructive(
          context,
          title: l10n.riderBlock(name),
          body: l10n.riderBlockBody(name),
          action: l10n.riderBlockAction,
          key: const Key('confirm-block-rider'),
        );
        if (sure && await notifier.block(id) && context.mounted) {
          onBlocked?.call();
        }
      }),
    ),
  ];
}
