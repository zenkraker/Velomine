import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/kit_switch.dart';
import 'package:velomine/home_shell.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found, false, false, true);

  setUp(() async => rider = await server.add('terms@example.com'));

  Future<MeResponse> me(WidgetTester tester) => tester.given(
    () async => (await AccountsApi(await server.as(rider)).getMe())!,
  );

  Future<void> open(WidgetTester tester, {List<Uri>? opened}) async {
    tester.view.physicalSize = const Size(1000, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      openLink: (uri) async => opened?.add(uri),
    );
  }

  testWidgets(
    'TermsScreen_ShouldKeepTheAppClosedWithNothingTicked_WhenTermsAreNew',
    (tester) async {
      final opened = <Uri>[];
      await open(tester, opened: opened);

      expect(find.byType(HomeShell), findsNothing);
      // Consent needs an act of the member's: no box starts ticked, and the button waits for the terms.
      expect(
        tester
            .widgetList<KitCheckboxListTile>(find.byType(KitCheckboxListTile))
            .map((box) => box.value),
        [false, false],
      );
      await tapAndSettle(tester, find.byKey(const Key('terms-continue')));
      expect((await me(tester)).termsRequired, isTrue);

      await tapAndSettle(tester, find.byKey(const Key('open-terms')));
      await tapAndSettle(tester, find.byKey(const Key('open-privacy')));
      expect(opened.map((u) => '$u'), [
        'https://velomine.eu/terms/',
        'https://velomine.eu/privacy/',
      ]);
      await atWidths(tester, [390, 1300], (_) async {
        expect(find.byKey(const Key('terms-continue')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'TermsScreen_ShouldOpenTheAppWithoutHealthData_WhenOnlyTheTermsAreAccepted',
    (tester) async {
      await open(tester);

      await tapAndSettle(tester, find.byKey(const Key('terms-accept')));
      await tapAndSettle(tester, find.byKey(const Key('terms-continue')));

      expect(find.byType(HomeShell), findsOneWidget);
      final now = await me(tester);
      expect(now.termsRequired, isFalse);
      expect(now.healthDataAllowed, isFalse);
    },
  );

  testWidgets(
    'ProfileScreen_ShouldWithdrawAndGiveBackHealthConsent_WhenTheRiderConfirms',
    (tester) async {
      await tester.given(
        () async => AccountsApi(await server.as(rider)).acceptTerms(
          AcceptTermsRequest(
            termsVersion: 1,
            accepted: true,
            allowHealthData: true,
          ),
        ),
      );
      await open(tester);
      await openAccount(tester, 'profile');

      final withdraw = find.byKey(const Key('profile-health-withdraw'));
      await tester.ensureVisible(withdraw);
      await tapAndSettle(tester, withdraw);
      // Nothing is deleted before the member has read what goes.
      expect((await me(tester)).healthDataAllowed, isTrue);
      await tapAndSettle(
        tester,
        find.byKey(const Key('health-withdraw-confirm')),
      );
      expect((await me(tester)).healthDataAllowed, isFalse);

      final allow = find.byKey(const Key('profile-health-allow'));
      await tester.ensureVisible(allow);
      await tapAndSettle(tester, allow);
      await tapAndSettle(tester, find.byKey(const Key('health-allow-confirm')));
      expect((await me(tester)).healthDataAllowed, isTrue);
    },
  );
}
