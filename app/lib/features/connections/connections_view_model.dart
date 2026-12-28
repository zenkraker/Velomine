import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/hooks.dart';
import '../../core/messages_view_model.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import 'connections_data.dart';
import 'connections_state.dart';

part 'connections_view_model.g.dart';

@riverpod
class ConnectionsViewModel extends _$ConnectionsViewModel {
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
    final openPage = ref.read(servicePageOpenerProvider);
    if (openPage == null) {
      final server = ref.read(sessionProvider).serverUrl;
      await ref.read(linkOpenerProvider)(
        Uri.parse('$server/profile/connections'),
      );
      return;
    }
    final result = await _change(
      () => ref.read(connectionsDataProvider).start(service),
    );
    if (result?.value case final page?) await openPage(Uri.parse(page.url));
  }

  Future<void> disconnect(String service) async {
    final result = await _change(
      () => ref.read(connectionsDataProvider).disconnect(service),
    );
    if (result != null) await load();
  }

  Future<Ok<T>?> _change<T>(Future<Result<T>> Function() call) => ref.run(
    state.change,
    (change) => state = state.copyWith(change: change),
    call,
  );
}
