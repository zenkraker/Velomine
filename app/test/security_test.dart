import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/token_store.dart';
import 'package:velomine/core/user_message_text.dart';
import 'package:velomine/features/profile/two_factor_screen.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'app_harness.dart';
import 'real_server.dart';

import 'package:velomine/core/l10n.dart';
import 'package:velomine_api/api.dart';

void main() {
  test('GroupedKey_ShouldSplitTheKeyInFours_WhenItIsShown', () {
    expect(groupedKey('ABCDEFGHIJKLMNOPQR'), 'ABCD EFGH IJKL MNOP QR');
    expect(groupedKey('ABCD'), 'ABCD');
    expect(groupedKey(''), '');
  });

  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// Turns on [rider]'s second factor through the API, as an earlier visit to the setup page would have.
  Future<String> withSecondFactor(WidgetTester tester) =>
      tester.given(() async {
        final accounts = AccountsApi(await server.as(rider));
        final key = (await accounts.startTwoFactorEnrollment())!.key;
        await accounts.enableTwoFactor(
          EnableTwoFactorRequest(
            password: rider.password,
            code: await RealServer.authenticatorCode(key),
          ),
        );
        return rider.authenticatorKey = key;
      });

  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('password')), password);
    // The button follows the fields, so on a short window it is below the fold.
    await tester.ensureVisible(find.byKey(const Key('sign-in')));
    await tapAndSettle(tester, find.byKey(const Key('sign-in')));
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    TokenStore? signedIn,
    Size size = const Size(1000, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = server.session(
      tokenStore: signedIn ?? await tester.given(() => server.signedIn(rider)),
    );
    await tester.runAsync(session.restore);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWith((ref) => session)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // The app's messages show over every page, as in app.dart.
          builder: (_, child) => UserMessageHost(child: child!),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets(
    'SignInScreen_ShouldAskForTheCode_WhenTheAccountHasASecondFactor',
    (tester) async {
      final key = await withSecondFactor(tester);
      await startApp(tester, server);

      await signIn(tester, rider.email, rider.password);

      expect(find.byKey(const Key('two-factor-code')), findsOneWidget);
      expect(find.byKey(const Key('sign-in')), findsNothing);

      await tester.enterText(
        find.byKey(const Key('two-factor-code')),
        '000000',
      );
      await tester.ensureVisible(find.byKey(const Key('two-factor-verify')));
      await tapAndSettle(tester, find.byKey(const Key('two-factor-verify')));
      expect(find.textContaining('didn’t match'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('two-factor-code')),
        await tester.given(() => RealServer.authenticatorCode(key)),
      );
      await tester.ensureVisible(find.byKey(const Key('two-factor-verify')));
      await tapAndSettle(tester, find.byKey(const Key('two-factor-verify')));

      expect(find.byKey(const Key('upload')), findsOneWidget);
    },
  );

  testWidgets('SignInScreen_ShouldGoBackToThePassword_WhenTheMemberAsks', (
    tester,
  ) async {
    // A phone, the screen the signed-out pages are drawn for: the two-factor step must fit there
    // without a scroll, so its way back is reachable with one tap.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await withSecondFactor(tester);
    await startApp(tester, server);
    await signIn(tester, rider.email, rider.password);

    await tapAndSettle(tester, find.byKey(const Key('two-factor-back')));

    expect(find.byKey(const Key('email')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldSayTwoFactorIsOn_WhenItIsEnabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await withSecondFactor(tester);
    await startApp(tester, server, as: rider);

    await openAccount(tester, 'profile');

    expect(find.text('Two-factor sign-in is on.'), findsOneWidget);
  });

  /// Starts the setup on the page and copies its key, as the member would to paste it in their authenticator.
  Future<String> copyTheKey(WidgetTester tester) async {
    final copied = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tapAndSettle(tester, find.byKey(const Key('two-factor-start')));
    await tapAndSettle(tester, find.byKey(const Key('two-factor-key-copy')));
    return copied.single;
  }

  testWidgets(
    'TwoFactorScreen_ShouldShowAndCopyTheKey_WhenTheMemberStartsSetup',
    (tester) async {
      await pumpScreen(tester, const TwoFactorScreen());
      expect(find.text('Set up an authenticator'), findsOneWidget);

      final key = await copyTheKey(tester);

      // The copy is the server's key as typed; the page shows it in groups of four to read it off.
      expect(key, matches(r'^[A-Z2-7]{16,}$'));
      expect(find.text(groupedKey(key)), findsOneWidget);
      expect(find.text('Copied'), findsOneWidget);
    },
  );

  testWidgets(
    'TwoFactorScreen_ShouldShowTheRecoveryCodesInTheirOwnCard_WhenTurnedOn',
    (tester) async {
      await pumpScreen(tester, const TwoFactorScreen());
      final key = await copyTheKey(tester);

      await tester.enterText(
        find.byKey(const Key('two-factor-password')),
        rider.password,
      );
      await tester.enterText(
        find.byKey(const Key('two-factor-code')),
        await tester.given(() => RealServer.authenticatorCode(key)),
      );
      // The "Copied" note covers the button until it goes.
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      await tester.ensureVisible(find.byKey(const Key('two-factor-enable')));
      await tapAndSettle(tester, find.byKey(const Key('two-factor-enable')));

      // The server's ten codes are a card of their own, and the state stays on the setup card.
      expect(find.text('Recovery codes'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('recovery-'),
        ),
        findsNWidgets(10),
      );
      expect(find.text('Two-factor sign-in is on.'), findsOneWidget);
    },
  );

  testWidgets(
    'TwoFactorScreen_ShouldShowNoSetup_WhenTheAccountSignsInWithSingleSignOn',
    (tester) async {
      // No password: the account signs in with single sign-on, which is already a second step.
      await pumpScreen(
        tester,
        const TwoFactorScreen(),
        signedIn: await tester.given(
          () => server.signedInWithSso('rider@sso.test'),
        ),
      );

      expect(
        find.text(
          'This account signs in with single sign-on, so it already has a second step.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('two-factor-start')), findsNothing);
    },
  );

  testWidgets('TwoFactorScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const TwoFactorScreen(),
      size: const Size(390, 1600),
    );

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('two-factor-start')), findsOneWidget);
    }, 1600);
  });
}
