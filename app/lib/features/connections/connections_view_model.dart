import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/failure.dart';
import '../../core/hooks.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/user_message.dart';
import 'connections_data.dart';
import 'connections_state.dart';

part 'connections_view_model.g.dart';

@riverpod
class ConnectionsViewModel extends _$ConnectionsViewModel {
  int _messageId = 0;

  @override
  ConnectionsState build() {
    if (ref.watch(signedInUserIdProvider) == null) {
      return const ConnectionsState();
    }
    Future.microtask(load);
    return const ConnectionsState();
  }

  Future<void> load() async {
    if (!ref.mounted || state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(connectionsDataProvider).load();
    if (!ref.mounted) return;
    state = state.copyWith(
      load: state.load.finish(result),
      connections: switch (result) {
        Ok(:final value) => value?.connections,
        Failed() => null,
      },
    );
  }

  /// Opens the page where the rider approves: the service's own in the browser, or this server's web app on a phone.
  Future<void> connect(String service) async {
    if (state.change.running) return;
    final openPage = ref.read(servicePageOpenerProvider);
    if (openPage == null) {
      final server = ref.read(sessionProvider).serverUrl;
      await ref.read(linkOpenerProvider)(
        Uri.parse('$server/profile/connections'),
      );
      return;
    }
    state = state.copyWith(change: state.change.start());
    final result = await ref.read(connectionsDataProvider).start(service);
    if (!ref.mounted) return;
    _finish(result);
    if (result case Ok(value: final page?)) await openPage(Uri.parse(page.url));
  }

  Future<void> disconnect(String service) async {
    if (state.change.running) return;
    state = state.copyWith(change: state.change.start());
    final result = await ref.read(connectionsDataProvider).disconnect(service);
    if (!ref.mounted) return;
    _finish(result);
    if (result.isOk) await load();
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _finish<T>(Result<T> result) => state = state.copyWith(
    change: state.change.finish(result),
    messages: switch (result) {
      Ok() => null,
      Failed(:final Failure failure) => [
        ...state.messages,
        FailureMessage(_messageId++, failure),
      ],
    },
  );
}
