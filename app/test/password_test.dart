import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/features/auth/reset_password_screen.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'app_harness.dart';
import 'real_server.dart';

import 'package:velomine/core/l10n.dart';
import 'package:velomine_api/api.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<void> openForgot(WidgetTester tester) async {
    await startApp(tester, server);
    // The link follows the fields, so on the default window it sits below the fold.
    await tester.ensureVisible(find.byKey(const Key('forgot-password')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('forgot-password')));
  }

  /// The reset page as the link an admin made for [rider] opens it, or with [token] instead of the link's.
  Future<void> pumpReset(WidgetTester tester, {String? token}) async {
    final link = Uri.parse(
      (await tester.given(
        () async =>
            AdminApi(await server.admin()).createPasswordResetLink(rider.id),
      ))!.link,
    );
    final session = server.session();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sessionProvider.overrideWith((ref) => session)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ResetPasswordScreen(
            token: token ?? link.queryParameters['token']!,
            email: link.queryParameters['email'],
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> submitReset(WidgetTester tester, String confirm) async {
    await tester.enterText(
      find.byKey(const Key('reset-password')),
      'New-password-1',
    );
    await tester.enterText(find.byKey(const Key('reset-confirm')), confirm);
    await tapAndSettle(tester, find.byKey(const Key('reset-submit')));
  }

  testWidgets(
    'ForgotPasswordScreen_ShouldExplainTheAdminRoute_WhenEmailIsNotSetUp',
    (tester) async {
      await openForgot(tester);

      await tester.enterText(
        find.byKey(const Key('forgot-email')),
        rider.email,
      );
      await tapAndSettle(tester, find.byKey(const Key('forgot-submit')));

      // The test server has no email, so only an admin can make the member a link.
      expect(find.byKey(const Key('forgot-error')), findsOneWidget);
      expect(find.textContaining('club admin'), findsOneWidget);
    },
  );

  testWidgets(
    'ResetPasswordScreen_ShouldRejectMismatchedPasswords_WhenSubmitting',
    (tester) async {
      await pumpReset(tester);

      await submitReset(tester, 'Other-password-1');

      expect(find.text('Passwords do not match.'), findsOneWidget);
      expect(
        server.client.requests,
        isNot(contains('POST /api/v1/accounts/password/reset')),
      );
    },
  );

  testWidgets(
    'ResetPasswordScreen_ShouldChangeThePassword_WhenTheTokenIsGood',
    (tester) async {
      await pumpReset(tester);

      await submitReset(tester, 'New-password-1');

      expect(find.byKey(const Key('reset-done')), findsOneWidget);
      // The new password signs in.
      await tester.given(
        () => server.login(
          TestAccount(rider.id, rider.email, 'New-password-1', rider.name),
        ),
      );
    },
  );

  testWidgets(
    'ResetPasswordScreen_ShouldExplainAnInvalidLink_WhenTheTokenIsBad',
    (tester) async {
      await pumpReset(tester, token: 'bad');

      await submitReset(tester, 'New-password-1');

      expect(find.textContaining('not valid or has expired'), findsOneWidget);
      expect(find.byKey(const Key('reset-done')), findsNothing);
    },
  );

  testWidgets(
    'ForgotPasswordScreen_ShouldOfferTheWayBack_WhenNothingHasBeenSent',
    (tester) async {
      await openForgot(tester);

      final back = find.byKey(const Key('forgot-back'));
      await tester.ensureVisible(back);
      await tapAndSettle(tester, back);
      expect(find.byKey(const Key('sign-in')), findsOneWidget);
    },
  );

  testWidgets('ForgotPasswordScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await openForgot(tester);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('forgot-submit')), findsOneWidget);
    });
  });

  testWidgets('ResetPasswordScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await pumpReset(tester);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('reset-submit')), findsOneWidget);
    });
  });
}
