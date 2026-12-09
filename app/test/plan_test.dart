import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;
  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com', name: 'Ada'));
  });

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'ConditionScreen_ShouldShowTheAthleteNumbersAndZones_WhenOpened',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/condition');

      expect(find.text('My Condition'), findsWidgets);
      expect(find.text('Plan'), findsWidgets);
      expect(find.byKey(const Key('profile-ftp')), findsOneWidget);
      expect(find.byKey(const Key('profile-weight')), findsOneWidget);
      expect(find.byKey(const Key('profile-max-hr')), findsOneWidget);
      expect(find.byKey(const Key('profile-threshold-hr')), findsOneWidget);
      // What the kit keeps on Profile stays there.
      expect(find.byKey(const Key('profile-name')), findsNothing);
      expect(find.byKey(const Key('profile-first-day')), findsNothing);
    },
  );

  testWidgets(
    'PlanSwitcher_ShouldListTrainingGoalsAndMyCondition_WhenOnAPhone',
    (tester) async {
      phone(tester);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/goals');

      await tester.tap(find.byKey(PageSectionSwitcher.triggerKey));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('plan-tab-goals')), findsOneWidget);
      expect(find.byKey(const Key('plan-tab-condition')), findsOneWidget);
      // Training is always a page of Plan (a landing while the member's own plan is off).
      expect(find.byKey(const Key('plan-tab-training')), findsOneWidget);
      expect(find.byKey(const Key('plan-tab-athletes')), findsNothing);
    },
  );

  testWidgets('HomeShell_ShouldLightPlan_WhenMyConditionIsOpenOnAPhone', (
    tester,
  ) async {
    phone(tester);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/condition');

    expect(find.byIcon(Icons.calendar_today), findsOneWidget);
  });

  testWidgets('HomeShell_ShouldLightNoTab_WhenTheWorkshopIsOpenOnAPhone', (
    tester,
  ) async {
    phone(tester);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/bikes');

    expect(find.byIcon(Icons.calendar_today), findsNothing);
    expect(find.byIcon(Icons.directions_bike), findsNothing);
    expect(find.byKey(const Key('tab-workshop')), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldOpenTheWorkshop_WhenTheRowIsTappedOnAPhone',
    (tester) async {
      phone(tester);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/profile');

      await tester.tap(find.byKey(const Key('profile-my-bikes')));
      await tester.pumpAndSettle();

      expect(find.text('Workshop'), findsWidgets);
      expect(find.byKey(const Key('profile-my-bikes')), findsNothing);
    },
  );
}
