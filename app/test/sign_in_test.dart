import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), password);
    // The button follows the fields, so on a short window it is below the fold.
    await tester.ensureVisible(find.byKey(const Key('sign-in')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('sign-in')));
  }

  testWidgets('SignInScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await startApp(tester, server);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('sign-in')), findsOneWidget);
    });
  });

  testWidgets('SignInScreen_ShouldKeepSignInReachable_WhenTheKeyboardIsOpen', (
    tester,
  ) async {
    await startApp(tester, server);
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await settle(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await settle(tester);

    final button = find.byKey(const Key('sign-in'));
    await tester.ensureVisible(button);
    await settle(tester);
    final bottom = tester.getBottomLeft(button).dy;
    // 1400 high less the 300 the keyboard covers.
    expect(bottom, lessThanOrEqualTo(1100));
    expect(bottom, greaterThan(0));
  });

  testWidgets('App_ShouldOpenTheLinkOnce_WhenAVisitorSignsIn', (tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late GoRouter router;
    final session = server.session();
    await startApp(
      tester,
      server,
      session: session,
      onRouter: (created) => router = created,
    );
    String page() => router.state.uri.toString();

    router.go('/routes?scope=shared');
    await settle(tester);
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    await signIn(tester, rider.email, rider.password);
    expect(page(), '/routes?scope=shared');

    // The next person on this phone starts at Home, not on the page the last one left.
    await tester.runAsync(session.signOut);
    await settle(tester);
    await signIn(tester, rider.email, rider.password);
    expect(page(), '/home');
  });

  testWidgets('App_ShouldGoBackToSignIn_WhenAnApiCallAnswers401', (
    tester,
  ) async {
    server.client.unauthorized.add('/api/v1/rides');

    await startApp(tester, server, as: rider);

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
  });

  testWidgets('SignInScreen_ShouldExplainSsoError_WhenVisitorIsSentBack', (
    tester,
  ) async {
    await startApp(
      tester,
      server,
      session: server.session(ssoError: 'not_approved'),
    );

    expect(find.textContaining('waiting for an admin'), findsOneWidget);
  });

  testWidgets('SignInScreen_ShouldShowServerAndAllowChange_WhenOnAPhone', (
    tester,
  ) async {
    var changed = false;
    await startApp(tester, server, onChangeServer: () async => changed = true);

    // The screen names the server by its host and port.
    expect(
      find.descendant(
        of: find.byKey(const Key('server-address')),
        matching: find.text(Uri.parse(server.url).authority),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('change-server')));
    expect(changed, isTrue);
  });

  testWidgets(
    'SignInScreen_ShouldSubmitTheSaveToPasswordManagers_WhenSigningIn',
    (tester) async {
      await startApp(tester, server);
      final textInput = tester.testTextInput..log.clear();

      await signIn(tester, rider.email, rider.password);

      // Before the screen leaves, so the browser still sees the form it just saved.
      final saves = textInput.log.where(
        (call) => call.method == 'TextInput.finishAutofillContext',
      );
      expect(saves, isNotEmpty);
      expect(saves.first.arguments, isTrue);
    },
  );

  testWidgets('SignInScreen_ShouldExplainWrongPassword_WhenSignInFails', (
    tester,
  ) async {
    await startApp(tester, server);

    await signIn(tester, rider.email, 'Not-the-password-1');

    expect(find.textContaining('incorrect'), findsOneWidget);
    expect(find.byKey(const Key('upload')), findsNothing);
  });

  testWidgets(
    'SignInScreen_ShouldIgnoreSpacesAroundCredentials_WhenSigningIn',
    (tester) async {
      await startApp(tester, server);

      await signIn(tester, '  ${rider.email}  ', '  ${rider.password}  ');

      expect(find.byKey(const Key('upload')), findsOneWidget);
      expect(find.byKey(const Key('sign-in-error')), findsNothing);
    },
  );

  testWidgets('SignInScreen_ShouldKeepTheSession_WhenStaySignedInIsLeftOn', (
    tester,
  ) async {
    final store = MemoryTokenStore();
    await startApp(tester, server, session: server.session(tokenStore: store));

    await signIn(tester, rider.email, rider.password);

    // The phone keeps the refresh token for the next start.
    expect(store.token, isNotNull);
  });

  testWidgets('SignInScreen_ShouldNotKeepTheSession_WhenTheSwitchIsTapped', (
    tester,
  ) async {
    final store = MemoryTokenStore();
    await startApp(tester, server, session: server.session(tokenStore: store));
    await tester.tap(find.byKey(const Key('stay-signed-in')));
    await tester.pump();

    await signIn(tester, rider.email, rider.password);

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('SignInScreen_ShouldTellToWait_WhenAccountIsNotApproved', (
    tester,
  ) async {
    // Approval is a server setting; this account waits for it as one registered while it was on.
    await tester.given(
      () => server.sql(
        "update accounts.users set is_approved = false where id = '${rider.id}'",
      ),
    );
    await startApp(tester, server);

    await signIn(tester, rider.email, rider.password);

    expect(find.textContaining('waiting for an admin'), findsOneWidget);
  });

  testWidgets(
    'SignInScreen_ShouldOpenHomeAndSendToken_WhenSigningInWithToken',
    (tester) async {
      // Ten minutes at 8 m/s: 4.8 km.
      await tester.given(() => server.upload(rider));
      await startApp(tester, server);

      await signIn(tester, rider.email, rider.password);

      expect(find.byKey(const Key('account-menu')), findsOneWidget);
      expect(find.textContaining('4.8 km'), findsOneWidget);
      expect(
        server.client.requests,
        containsAllInOrder([
          'POST /api/v1/accounts/login',
          'GET /api/v1/accounts/me',
          'GET /api/v1/rides',
        ]),
      );
    },
  );

  testWidgets('SignInScreen_ShouldReturnToSignInForm_WhenSigningOut', (
    tester,
  ) async {
    await startApp(tester, server, as: rider);

    await openAccount(tester, 'sign-out');

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(server.client.requests, contains('POST /api/v1/accounts/logout'));
  });
}
