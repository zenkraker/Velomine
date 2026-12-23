import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/app_sso.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The phone's single sign-on against the real server and the real provider (Dex). Only the phone's browser tab, the
/// AppAuth plugin, is replaced: it hands over the tokens Dex gave for the same sign-in.
void main() {
  late RealServer server;
  useRealServer((found) => server = found);

  Future<void> tapSso(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('sso')));
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('sso')));
  }

  testWidgets('SsoApp_ShouldOfferSingleSignOn_WhenSignInScreenIsShown', (
    tester,
  ) async {
    await startApp(tester, server);
    expect(find.byKey(const Key('sso')), findsOneWidget);
  });

  testWidgets('SsoApp_ShouldSignMemberIn_WhenTheProviderReturnsAToken', (
    tester,
  ) async {
    final tokens = await tester.given(() => server.ssoTokens('rider@sso.test'));
    final appSso = FakeAppSso(
      AppSsoResult.success(
        idToken: tokens.idToken,
        accessToken: tokens.accessToken,
      ),
    );
    final session = server.session(appSso: appSso);
    await startApp(
      tester,
      server,
      session: session,
      startSso: session.signInWithSso,
    );

    await tapSso(tester);

    // The provider the server names for the phone.
    expect(appSso.calls, 1);
    expect(appSso.lastConfig?.authority, 'http://dex:5556/dex');
    expect(appSso.lastConfig?.clientId, 'velomine-app');
    expect(appSso.lastConfig?.redirectUri, 'com.velomine.app:/sso-callback');
    expect(appSso.lastConfig?.scopes, ['openid', 'profile', 'email']);
    expect(session.me?.email, 'rider@sso.test');
    expect(server.client.requests, contains('POST /api/v1/accounts/sso/token'));
    expect(find.byKey(const Key('account-menu')), findsOneWidget);
  });

  testWidgets('SsoApp_ShouldShowTheReason_WhenTheServerRefusesTheAccount', (
    tester,
  ) async {
    // Dex has not verified this address, so the server will not make an account for it.
    final tokens = await tester.given(
      () => server.ssoTokens('unverified@sso.test'),
    );
    final appSso = FakeAppSso(
      AppSsoResult.success(
        idToken: tokens.idToken,
        accessToken: tokens.accessToken,
      ),
    );
    final session = server.session(appSso: appSso);
    await startApp(
      tester,
      server,
      session: session,
      startSso: session.signInWithSso,
    );

    await tapSso(tester);

    expect(session.me, isNull);
    expect(find.byKey(const Key('sso')), findsOneWidget);
    expect(
      find.text('Your sign-in provider has not verified your email address.'),
      findsOneWidget,
    );
  });

  testWidgets('SsoApp_ShouldStayOnSignIn_WhenTheMemberCannotBeRead', (
    tester,
  ) async {
    final tokens = await tester.given(() => server.ssoTokens('rider@sso.test'));
    final session = server.session(
      appSso: FakeAppSso(
        AppSsoResult.success(
          idToken: tokens.idToken,
          accessToken: tokens.accessToken,
        ),
      ),
    );
    await startApp(
      tester,
      server,
      session: session,
      startSso: session.signInWithSso,
    );
    server.client.broken.add('/api/v1/accounts/me');

    await tapSso(tester);

    expect(session.me, isNull);
    expect(find.byKey(const Key('sso')), findsOneWidget);
    expect(find.text('Could not reach the server. Try again.'), findsOneWidget);
  });

  testWidgets('SsoApp_ShouldStayOnSignIn_WhenTheProviderIsCancelled', (
    tester,
  ) async {
    final appSso = FakeAppSso(const AppSsoResult.cancelled());
    final session = server.session(appSso: appSso);
    await startApp(
      tester,
      server,
      session: session,
      startSso: session.signInWithSso,
    );

    await tapSso(tester);

    expect(session.me, isNull);
    expect(session.ssoError, isNull);
    expect(
      server.client.requests,
      isNot(contains('POST /api/v1/accounts/sso/token')),
    );
  });

  testWidgets('SsoApp_ShouldShowTheWebReason_WhenTheBrowserReturnsOne', (
    tester,
  ) async {
    await startApp(
      tester,
      server,
      session: server.session(ssoError: 'not_approved'),
    );
    expect(
      find.text('Your account is waiting for an admin to approve it.'),
      findsOneWidget,
    );
  });
}
