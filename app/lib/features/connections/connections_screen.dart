import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import '../../core/confirm.dart';
import '../../core/failure.dart';
import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/tokens.dart';
import '../../core/widgets/app_text.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/inline_error.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/page_menu.dart';
import '../../core/widgets/page_scaffold.dart';
import '../../core/widgets/section_card.dart';
import '../auth/terms_screen.dart';
import 'connections_data.dart';
import 'connections_view_model.dart';

/// A service's own name, the same in every language. A service newer than this app shows the server's id for it.
String serviceName(String service) => switch (service) {
  'wahoo' => 'Wahoo',
  'hammerhead' => 'Hammerhead',
  'garmin' => 'Garmin',
  'coros' => 'COROS',
  _ => service,
};

/// The services Velomine can connect to. The server offers one once its operator has set it up.
const _built = ['wahoo', 'hammerhead', 'garmin'];

/// The services Velomine will connect to once they let it.
const _planned = ['coros'];

/// Where a rider lets Velomine fetch their activities from another service, sees how that goes, and ends it.
class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({super.key, this.result});

  /// How the approval went, when the browser comes back from the service: `connected`, `denied`, `failed`.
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

    final problem = switch (widget.result) {
      'denied' => l10n.connectionDenied,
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
        else if (state.connections case final offered?) ...[
          for (final connection in offered)
            _card(connection, busy: state.change.running),
          for (final service in _built)
            if (!offered.any((c) => c.service == service))
              _notYet(service, l10n.connectionNotSetUp),
          for (final service in _planned)
            _notYet(service, l10n.connectionComingSoon),
          // What each service learns and who is responsible for it. A self-hosted server has rules of its own.
          if (ref.watch(sessionViewModelProvider).serverInfo?.termsApply ==
              true)
            const LegalLinks(),
        ] else
          const LoadingState(),
      ],
    );
  }

  /// A service nobody can connect here yet: its name, with why under it.
  Widget _notYet(String service, String why) => SectionCard(
    key: Key('connection-$service'),
    title: serviceName(service),
    description: why,
    children: const [],
  );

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
          // Garmin has no way to ask for what was recorded before.
          AppText(
            service == 'garmin'
                ? l10n.connectionConsentNewOnly(name)
                : l10n.connectionConsent(name),
          ),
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
