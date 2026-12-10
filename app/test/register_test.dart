import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  // One test turns on approval for the whole server.
  useRealServer((found) => server = found, true);

  Future<void> openRegister(WidgetTester tester) async {
    await startApp(tester, server);
    await tester.ensureVisible(find.byKey(const Key('to-register')));
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('to-register')));
  }

  /// Signs up as a new member from the form, and returns the address used.
  Future<String> register(
    WidgetTester tester, {
    String? email,
    String password = 'Rider-pass-123',
  }) async {
    email ??= RealServer.unique('new@example.com');
    await openRegister(tester);
    await tester.enterText(find.byKey(const Key('email')), email);
    await tester.enterText(find.byKey(const Key('name')), 'New Rider');
    await tester.enterText(find.byKey(const Key('password')), password);
    await tapAndSettle(tester, find.byKey(const Key('register')));
    return email.trim();
  }

  Future<UserSummary> account(WidgetTester tester, String email) =>
      tester.given(() async {
        final users = [
          ...(await AccountsApi(await server.admin()).listUsers(false))!,
          ...(await AccountsApi(await server.admin()).listUsers(true))!,
        ];
        return users.firstWhere((u) => u.email == email);
      });

  testWidgets('RegisterScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await openRegister(tester);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('register')), findsOneWidget);
    });
  });

  testWidgets(
    'RegisterScreen_ShouldOfferANewPasswordToPasswordManagers_WhenTheFormOpens',
    (tester) async {
      await openRegister(tester);
      TextField field(String key) =>
          tester.widget<TextField>(find.byKey(Key(key)));

      expect(field('email').autofillHints, [AutofillHints.username]);
      // new, not password: that is what makes the manager offer to generate a strong one.
      expect(field('password').autofillHints, [AutofillHints.newPassword]);
    },
  );

  testWidgets(
    'RegisterScreen_ShouldSubmitTheSaveToPasswordManagers_WhenRegistering',
    (tester) async {
      final textInput = tester.testTextInput..log.clear();

      await register(tester);

      final saves = textInput.log.where(
        (call) => call.method == 'TextInput.finishAutofillContext',
      );
      expect(saves, isNotEmpty);
      expect(saves.first.arguments, isTrue);
    },
  );

  testWidgets('RegisterScreen_ShouldSayApprovalNeeded_WhenServerRequiresIt', (
    tester,
  ) async {
    await tester.given(
      () async => AdminApi(await server.admin()).updateSettings(
        UpdateSettingsRequest(signUpEnabled: true, requireAdminApproval: true),
      ),
    );

    final email = await register(tester);

    expect(find.byKey(const Key('registered')), findsOneWidget);
    expect(find.textContaining('approve your access'), findsOneWidget);
    expect((await account(tester, email)).isApproved, isFalse);
  });

  testWidgets(
    'RegisterScreen_ShouldSayTheAccountIsReady_WhenNoApprovalIsRequired',
    (tester) async {
      final email = await register(tester);

      expect(find.byKey(const Key('registered')), findsOneWidget);
      expect(find.textContaining('ready'), findsOneWidget);
      expect((await account(tester, email)).isApproved, isTrue);
    },
  );

  testWidgets('RegisterScreen_ShouldExplainWeakPassword_WhenPasswordIsShort', (
    tester,
  ) async {
    await register(tester, password: 'short');

    expect(find.byKey(const Key('register-error')), findsOneWidget);
    expect(find.textContaining('at least 10 characters'), findsWidgets);
    expect(find.byKey(const Key('registered')), findsNothing);
  });

  testWidgets('RegisterScreen_ShouldExplainEmailTaken_WhenEmailIsUsed', (
    tester,
  ) async {
    final taken = await tester.given(() => server.add('new@example.com'));

    await register(tester, email: taken.email);

    expect(find.textContaining('already exists'), findsOneWidget);
  });

  testWidgets('RegisterScreen_ShouldStoreTrimmedFields_WhenTheyHaveSpaces', (
    tester,
  ) async {
    final email = RealServer.unique('new@example.com');

    await register(tester, email: '  $email  ', password: '  Rider-pass-123  ');

    expect(find.byKey(const Key('registered')), findsOneWidget);
    // The member signs in with what they meant, without the spaces.
    final tokens = await tester.given(
      () => server.login(TestAccount('', email, 'Rider-pass-123', '')),
    );
    expect(tokens.accessToken, isNotEmpty);
  });
}
