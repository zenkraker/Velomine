import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/kit_icon_button.dart';
import 'package:velomine/core/widgets/loading_state.dart';
import 'package:velomine/features/notifications/notifications_screen.dart';
import 'package:velomine/features/notifications/notifications_text.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  late String ready, failed, hidden, route;
  useRealServer((found) => server = found);

  // Three real events, newest first: an admin hid Rider's public route (unread), a broken file could not be read
  // (unread), and a ride was read (already seen).
  setUp(() async {
    rider = await server.add('rider@example.com');
    final notifications = NotificationsApi(await server.as(rider));
    await server.upload(rider, name: 'morning.gpx');
    ready = (await notifications.listNotifications())!.notifications.single.id;
    await notifications.markNotificationRead(ready);
    await server.upload(
      rider,
      file: utf8.encode('<gpx>not a ride'),
      name: 'broken.gpx',
    );
    route = (await RoutesApi(await server.as(rider)).createRoute(
      CreateRouteRequest(
        name: 'Lake loop',
        surface: 'road',
        audience: const Optional.present('everyone'),
        latitude: Optional.present([
          for (var i = 0; i < 20; i++) 46 + i * 0.001,
        ]),
        longitude: Optional.present([for (var i = 0; i < 20; i++) 11.0]),
        elevation: const Optional.present(null),
      ),
    ))!.id;
    await RoutesApi(await server.admin()).hideRoute(route);
    final all = (await notifications.listNotifications())!.notifications;
    failed = all.singleWhere((n) => n.type == 'ride_failed').id;
    hidden = all.singleWhere((n) => n.type == 'route_hidden').id;
  });

  Finder badge(String count) => find.descendant(
    of: find.byKey(const Key('open-notifications')),
    matching: find.text(count),
  );

  Future<void> openNotifications(
    WidgetTester tester, {
    Size size = const Size(1000, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await tapAndSettle(tester, find.byKey(const Key('open-notifications')));
  }

  testWidgets('NotificationsScreen_ShouldShowUnreadCount_WhenSomeAreUnread', (
    tester,
  ) async {
    await startApp(tester, server, as: rider);

    expect(badge('2'), findsOneWidget);
  });

  testWidgets(
    'NotificationsScreen_ShouldShowUnreadFirstThenReadByArea_WhenOpened',
    (tester) async {
      await openNotifications(tester);

      final unread = find.byKey(const Key('notification-group-unread'));
      final rides = find.byKey(const Key('notification-group-rides'));
      Finder row(Finder group, String id) => find.descendant(
        of: group,
        matching: find.byKey(Key('notification-$id')),
      );
      expect(row(unread, hidden), findsOneWidget);
      expect(row(unread, failed), findsOneWidget);
      expect(row(rides, ready), findsOneWidget);
      expect(row(unread, ready), findsNothing);
      // Newest first, and the unread group above every area.
      expect(
        tester.getTopLeft(row(unread, hidden)).dy,
        lessThan(tester.getTopLeft(row(unread, failed)).dy),
      );
      expect(
        tester.getTopLeft(unread).dy,
        lessThan(tester.getTopLeft(rides).dy),
      );
      expect(
        find.text(
          'Lake loop: an admin hid this route from the people you shared it with. It is still yours.',
        ),
        findsOneWidget,
      );
      expect(find.text('broken.gpx could not be read.'), findsOneWidget);
      expect(find.text('Your activity Morning ride is ready.'), findsOneWidget);
      expect(find.byKey(const Key('no-notifications')), findsNothing);
    },
  );

  test('NotificationText_ShouldNameTheDay_WhenTheActivityHasNoName', () {
    String text(String language) => notificationText(
      lookupAppLocalizations(Locale(language)),
      NotificationResponse(
        id: 'n',
        type: 'ride_ready',
        subject: '2026-12-27',
        rideId: null,
        bikeId: null,
        componentId: null,
        aboutUserId: null,
        plannedRideId: null,
        isRead: false,
        createdAt: DateTime.utc(2026, 12, 27),
      ),
    );

    expect(text('en'), 'Your activity of December 27, 2026 is ready.');
    expect(text('it'), 'La tua attività è pronta: 27 dicembre 2026.');
  });

  testWidgets(
    'NotificationsScreen_ShouldSayAnAdminShowedARoute_WhenItArrives',
    (tester) async {
      await tester.given(
        () async => RoutesApi(await server.admin()).showRoute(route),
      );
      await openNotifications(tester);

      expect(
        find.text('Lake loop: an admin showed this route again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('NotificationsScreen_ShouldMarkReadAndOpenTarget_WhenTapped', (
    tester,
  ) async {
    await openNotifications(tester);

    await tapAndSettle(tester, find.text('broken.gpx could not be read.'));

    final unread = await tester.given(
      () async => (await NotificationsApi(
        await server.as(rider),
      ).listNotifications())!.unreadCount,
    );
    expect(unread, 1);
    // The ride that could not be read, with the reason.
    expect(find.byKey(const Key('ride-failed')), findsOneWidget);
  });

  testWidgets(
    'NotificationsScreen_ShouldClearTheCountAndGroupByArea_WhenMarkingAllRead',
    (tester) async {
      await openNotifications(tester);

      await tapAndSettle(
        tester,
        find.byKey(const Key('notifications-read-all')),
      );

      final left = await tester.given(
        () async => (await NotificationsApi(
          await server.as(rider),
        ).listNotifications())!.unreadCount,
      );
      expect(left, 0);
      expect(badge('2'), findsNothing);
      // The page's one action keeps its place, with nothing left to do.
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const Key('notifications-read-all')),
            )
            .onPressed,
        isNull,
      );
      // With nothing unread, each area has its own card holding its rows.
      expect(find.byKey(const Key('notification-group-unread')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('notification-group-rides')),
          matching: find.byKey(Key('notification-$failed')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('notification-group-account')),
          matching: find.byKey(Key('notification-$hidden')),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('NotificationsScreen_ShouldShowEmptyMessage_WhenThereAreNone', (
    tester,
  ) async {
    rider = await tester.given(() => server.add('quiet@example.com'));
    await openNotifications(tester);

    expect(find.byKey(const Key('no-notifications')), findsOneWidget);
  });

  testWidgets('NotificationsScreen_ShouldShowALoadingState_WhenFirstOpened', (
    tester,
  ) async {
    // The app reads the notifications once at start for the count; that first answer is held.
    final gate = server.client.delayNext('/api/v1/notifications');
    await startApp(tester, server, as: rider, wait: false);
    // Not settle: it would wait for the held answer.
    while (find.byKey(const Key('open-notifications')).evaluate().isEmpty) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.tap(find.byKey(const Key('open-notifications')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // The first frame is a loading state, not a blank page and not "nothing here".
    expect(
      find.descendant(
        of: find.byType(NotificationsScreen),
        matching: find.byType(LoadingState),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('no-notifications')), findsNothing);
    gate.complete();
    await settle(tester);
  });

  testWidgets('HomeShell_ShouldHighlightTheBell_WhenNotificationsAreOpen', (
    tester,
  ) async {
    await openNotifications(tester, size: const Size(390, 844));
    bool bellSelected() => tester
        .widget<KitIconButton>(find.byKey(const Key('open-notifications')))
        .selected;

    expect(bellSelected(), isTrue);
    await goTo(tester, '/home/activities');
    expect(bellSelected(), isFalse);
  });

  testWidgets(
    'NotificationsScreen_ShouldNotOverflow_WhenWidthIs390_600And1300',
    (tester) async {
      await openNotifications(tester, size: const Size(390, 2000));

      await atWidths(tester, [390, 600, 1300], (_) async {
        expect(find.byKey(Key('notification-$hidden')), findsOneWidget);
        // The header, and its one action, show at every width.
        expect(find.byKey(const Key('notifications-read-all')), findsOneWidget);
      }, 2000);
    },
  );
}
