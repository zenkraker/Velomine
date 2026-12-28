import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/messages_view_model.dart';

import 'package:velomine_api/api.dart';

import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import 'notifications_data.dart';
import 'notifications_state.dart';
import '../../core/timing.dart';

part 'notifications_view_model.g.dart';

/// How often the bell is refreshed while signed in. A server notification has no
/// push channel, so this is the one place a timer is allowed.
final notificationPollIntervalProvider = Provider<Duration>(
  (ref) => AppTiming.notificationPoll,
);

/// The member's notifications and unread count. Kept alive while signed in so the
/// bell has news without opening the screen; a sign-out rebuilds it empty.
@Riverpod(keepAlive: true)
class NotificationsViewModel extends _$NotificationsViewModel {
  Timer? _timer;

  @override
  NotificationsState build() {
    final userId = ref.watch(signedInUserIdProvider);
    _timer?.cancel();
    _timer = null;
    ref.onDispose(() => _timer?.cancel());

    if (userId == null) return const NotificationsState();

    _timer = Timer.periodic(
      ref.watch(notificationPollIntervalProvider),
      (_) => refresh(),
    );
    Future.microtask(refresh);
    return const NotificationsState();
  }

  Future<void> refresh() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(notificationsDataProvider).list();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        items: value?.notifications ?? const [],
        unread: value?.unreadCount ?? 0,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  Future<void> markRead(NotificationResponse n) async {
    if (n.isRead) return;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    final result = await ref.read(notificationsDataProvider).markRead(n.id);
    if (!ref.mounted) return;
    if (result case Failed(:final failure)) {
      mark.hide();
      ref.fail(failure);
      return;
    }
    mark.show();
    state = state.copyWith(
      items: [
        for (final item in state.items)
          item.id == n.id ? item.copyWith(isRead: true) : item,
      ],
      unread: state.unread > 0 ? state.unread - 1 : 0,
    );
  }

  Future<void> markAllRead() async {
    final result = await ref.run(
      state.markAll,
      (markAll) => state = state.copyWith(markAll: markAll),
      () => ref.read(notificationsDataProvider).markAllRead(),
      saved: true,
    );
    if (result == null) return;
    state = state.copyWith(
      items: [for (final item in state.items) item.copyWith(isRead: true)],
      unread: 0,
    );
  }
}
