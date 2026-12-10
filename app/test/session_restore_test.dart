import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(
    () async =>
        rider = await server.add('rider@example.com', name: 'Alex Rider'),
  );

  Future<MemoryTokenStore> savedToken(WidgetTester tester) async =>
      (await tester.given(() => server.signedIn(rider))) as MemoryTokenStore;

  testWidgets('SessionRestore_ShouldOpenAppWithoutPassword_WhenTokenIsSaved', (
    tester,
  ) async {
    final store = await savedToken(tester);

    await startApp(tester, server, session: server.session(tokenStore: store));

    expect(find.byKey(const Key('upload')), findsOneWidget);
    await openAccountMenu(tester);
    expect(find.text('Alex Rider'), findsOneWidget);
    expect(
      server.client.requests.where((r) => r == 'POST /api/v1/accounts/refresh'),
      hasLength(1),
    );
    expect(
      server.client.requests,
      isNot(contains('POST /api/v1/accounts/login')),
    );
  });

  testWidgets('SessionRestore_ShouldAskPassword_WhenRefused', (tester) async {
    final store = MemoryTokenStore('a-token-the-server-never-gave');

    await startApp(tester, server, session: server.session(tokenStore: store));

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('SessionRestore_ShouldKeepTokenAndOfferRetry_WhenUnreachable', (
    tester,
  ) async {
    final store = await savedToken(tester);
    final token = store.token;
    server.client.unreachable = true;

    await startApp(tester, server, session: server.session(tokenStore: store));

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(find.byKey(const Key('retry-session')), findsOneWidget);
    expect(store.token, token);

    // The retry path itself is covered in session_auth_test; keep this test on the screen and the kept token.
  });

  testWidgets('SessionRestore_ShouldClearToken_WhenSigningOut', (tester) async {
    final store = await savedToken(tester);

    await startApp(tester, server, session: server.session(tokenStore: store));
    await openAccount(tester, 'sign-out');

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(store.token, isNull);
  });
}
