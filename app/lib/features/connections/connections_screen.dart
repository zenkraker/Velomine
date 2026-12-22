import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/user_message_text.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import 'connections_data.dart';
import 'connections_view_model.dart';

/// A service's own name, the same in every language. A service newer than this app shows the server's id for it.
String serviceName(String service) => switch (service) {
  'wahoo' => 'Wahoo',
  _ => service,
};

/// Where a rider lets Velomine fetch their activities from another service, sees how that goes, and ends it.
class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key, this.result});

  /// How the approval went, when the browser comes back from the service: `connected`, `denied`, `expired`, `failed`.
  final String? result;

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // On a phone the rider connects in the browser and comes back here.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(connectionsViewModelProvider.notifier).load(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _disconnect(String service) async {
    final l10n = context.l10n;
    final name = serviceName(service);
    final sure = await confirmDestructive(
      context,
      title: l10n.connectionDisconnectTitle(name),
      body: l10n.connectionDisconnectBody(name),
      action: l10n.connectionDisconnect,
      key: const Key('connection-disconnect-confirm'),
    );
    if (!sure || !mounted) return;
    await ref.read(connectionsViewModelProvider.notifier).disconnect(service);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(connectionsViewModelProvider);
    final notifier = ref.read(connectionsViewModelProvider.notifier);
    listenUserMessages(
      ref,
      context,
      connectionsViewModelProvider.select((s) => s.messages),
      notifier.messageShown,
    );

    final problem = switch (widget.result) {
      'denied' => l10n.connectionDenied,
      'expired' => l10n.connectionExpired,
      'failed' => l10n.connectionFailed,
      _ => null,
    };
    return PageScaffold(
      title: l10n.connectionsTitle,
      parent: l10n.profileTitle,
      subtitle: l10n.connectionsIntro,
      maxWidth: AppLayout.contentNarrow,
      children: [
        if (problem != null)
          InlineError(
            problem,
            key: const Key('connection-problem'),
            showIcon: true,
          ),
        if (state.load.failure case final failure?)
          ErrorState(
            message: failureText(l10n, failure),
            actionKey: const Key('connections-error'),
            onRetry: notifier.load,
          )
        else if (state.connections.isNotEmpty)
          for (final connection in state.connections)
            _card(connection, busy: state.change.running)
        else if (state.load.completed)
          EmptyState(icon: Icons.link_off, message: l10n.connectionsNone)
        else
          const LoadingState(),
      ],
    );
  }

  Widget _card(ConnectionResponse connection, {required bool busy}) {
    final l10n = context.l10n;
    final service = connection.service;
    final name = serviceName(service);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final reconnect = connection.error == 'reconnect';
    final connect = Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton(
        key: Key('connect-$service'),
        onPressed: busy
            ? null
            : () => ref
                  .read(connectionsViewModelProvider.notifier)
                  .connect(service),
        child: AppText(
          reconnect ? l10n.connectionReconnect : l10n.connectionConnect(name),
        ),
      ),
    );
    final onPhone = ref.watch(servicePageOpenerProvider) == null;
    return SectionCard(
      key: Key('connection-$service'),
      title: name,
      menu: !connection.connected
          ? null
          : PageMenu(
              buttonKey: Key('connection-menu-$service'),
              ghost: true,
              entries: [
                PageMenuEntry(
                  key: Key('disconnect-$service'),
                  label: l10n.connectionDisconnect,
                  icon: Icons.link_off,
                  destructive: true,
                  onSelected: () => _disconnect(service),
                ),
              ],
            ),
      children: [
        if (!connection.connected) ...[
          AppText(l10n.connectionConsent(name)),
          AppText(
            l10n.connectionSharing,
            token: TextToken.caption,
            color: muted,
          ),
        ] else if (reconnect)
          InlineError(l10n.connectionNeedsReconnect(name))
        else ...[
          AppText(
            connection.importing
                ? l10n.connectionImporting
                : l10n.connectionOn(name),
          ),
          if (connection.error != null)
            InlineError(l10n.connectionUnavailable(name)),
          if (connection.lastSyncAt case final at?)
            AppText(
              l10n.connectionLastSync(relativeTime(l10n, at)),
              token: TextToken.caption,
              color: muted,
            ),
        ],
        if (!connection.connected || reconnect) ...[
          connect,
          if (onPhone)
            AppText(
              l10n.connectionInBrowser,
              token: TextToken.caption,
              color: muted,
            ),
        ],
      ],
    );
  }
}
