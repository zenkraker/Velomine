import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/features/connections/connections_data.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// Opens the page from Profile. [browser] is the web app, which goes to the service itself; without it, a phone.
  Future<List<Uri>> openConnections(
    WidgetTester tester, {
    bool browser = true,
    Size size = const Size(1000, 2400),
  }) async {
    final opened = <Uri>[];
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      openLink: (uri) async => opened.add(uri),
      overrides: [
        if (browser)
          servicePageOpenerProvider.overrideWithValue(
            (uri) async => opened.add(uri),
          ),
      ],
    );
    await openAccount(tester, 'profile');
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('profile-connections')));
    await tapAndSettle(tester, find.byKey(const Key('profile-connections')));
    return opened;
  }

  /// A connection as an approval leaves it; only Wahoo itself could make one through the API.
  Future<void> connected(WidgetTester tester, {String? error}) => tester.given(
    () => server.sql(
      'INSERT INTO connections.connections (id, user_id, service, external_user_id, access_token, refresh_token, '
      'access_token_expires_at, connected_at, last_sync_at, error, history_done) '
      "SELECT gen_random_uuid(), id, 'wahoo', '1', 'x', 'x', now(), now(), now(), "
      "${error == null ? 'NULL' : "'$error'"}, true FROM accounts.users WHERE email = '${rider.email}'",
    ),
  );

  testWidgets(
    'ConnectionsScreen_ShouldOpenWahoosOwnPage_WhenTheRiderConnectsInTheBrowser',
    (tester) async {
      final opened = await openConnections(tester);

      // What is being agreed to is on the page before the button.
      expect(
        find.textContaining('It never sees your password'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('connect-wahoo')));

      expect(opened.single.host, 'api.wahooligan.com');
      expect(opened.single.queryParameters['client_id'], 'velomine-test');
    },
  );

  testWidgets(
    'ConnectionsScreen_ShouldSayWhyAndOfferNoButton_WhenAServiceCannotBeConnectedYet',
    (tester) async {
      await openConnections(tester);

      // Only Wahoo has its keys on this server.
      for (final (service, why) in [
        ('hammerhead', 'Not available on this server yet'),
        ('garmin', 'Not available on this server yet'),
        ('coros', 'Coming soon'),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(Key('connection-$service')),
            matching: find.text(why),
          ),
          findsOneWidget,
        );
        expect(find.byKey(Key('connect-$service')), findsNothing);
      }
      expect(find.byKey(const Key('connect-wahoo')), findsOneWidget);
    },
  );

  testWidgets(
    'ConnectionsScreen_ShouldOpenTheWebApp_WhenTheRiderConnectsOnAPhone',
    (tester) async {
      final opened = await openConnections(tester, browser: false);

      await tapAndSettle(tester, find.byKey(const Key('connect-wahoo')));

      expect('${opened.single}', '${server.url}/profile/connections');
    },
  );

  testWidgets(
    'ConnectionsScreen_ShouldForgetTheConnection_WhenTheRiderConfirmsDisconnect',
    (tester) async {
      await connected(tester);
      await openConnections(tester);
      expect(find.text('Last checked: now'), findsOneWidget);
      expect(find.byKey(const Key('connect-wahoo')), findsNothing);

      await tapAndSettle(
        tester,
        find.byKey(const Key('connection-menu-wahoo')),
      );
      await tapAndSettle(tester, find.byKey(const Key('disconnect-wahoo')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('connection-disconnect-confirm')),
      );

      expect(find.byKey(const Key('connect-wahoo')), findsOneWidget);
    },
  );

  testWidgets(
    'ConnectionsScreen_ShouldAskToConnectAgain_WhenWahooWithdrewTheAccess',
    (tester) async {
      await connected(tester, error: 'reconnect');
      await openConnections(tester, size: const Size(390, 4000));

      await atWidths(tester, [390, 1300], (_) async {
        expect(find.text('Connect again'), findsOneWidget);
      });
    },
  );

  testWidgets('ConnectionsScreen_ShouldSayWhy_WhenTheRiderSaidNoAtWahoo', (
    tester,
  ) async {
    await startApp(
      tester,
      server,
      as: rider,
      onRouter: (router) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => router.go('/profile/connections?result=denied'),
      ),
    );
    await settle(tester);

    expect(find.byKey(const Key('connection-problem')), findsOneWidget);
  });
}
