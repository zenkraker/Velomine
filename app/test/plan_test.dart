import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);
  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets(
    'MyConditionScreen_ShouldShowTheNumbersAsFieldsOfPlan_WhenOpened',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: rider);

      await goTo(tester, '/condition');

      expect(find.text('My Condition'), findsWidgets);
      expect(find.text('Plan'), findsWidgets);
      expect(find.byKey(const Key('condition-ftp')), findsOneWidget);
      expect(find.byKey(const Key('condition-weight')), findsOneWidget);
      expect(find.byKey(const Key('condition-max-hr')), findsOneWidget);
      expect(find.byKey(const Key('condition-threshold-hr')), findsOneWidget);
      expect(find.byKey(const Key('condition-birth-year')), findsOneWidget);
      // What the kit keeps on Profile stays there.
      expect(find.byKey(const Key('profile-name')), findsNothing);
      expect(find.byKey(const Key('profile-first-day')), findsNothing);
    },
  );

  testWidgets('PlanSwitcher_ShouldListTrainingAndMyCondition_WhenOnAPhone', (
    tester,
  ) async {
    phone(tester);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/condition');

    await tapAndSettle(tester, find.byKey(PageSectionSwitcher.triggerKey));

    expect(find.byKey(const Key('plan-tab-goals')), findsNothing);
    expect(find.byKey(const Key('plan-tab-condition')), findsOneWidget);
    // Training is always a page of Plan (a landing while the member's own plan is off).
    expect(find.byKey(const Key('plan-tab-training')), findsOneWidget);
    expect(find.byKey(const Key('plan-tab-athletes')), findsNothing);
  });

  testWidgets('HomeShell_ShouldLightPlan_WhenMyConditionIsOpenOnAPhone', (
    tester,
  ) async {
    phone(tester);
    await startApp(tester, server, as: rider);

    await goTo(tester, '/condition');

    expect(find.byIcon(Icons.calendar_today), findsOneWidget);
  });

  testWidgets('HomeShell_ShouldLightNoTab_WhenTheWorkshopIsOpenOnAPhone', (
    tester,
  ) async {
    phone(tester);
    await startApp(tester, server, as: rider);

    await goTo(tester, '/bikes');

    expect(find.byIcon(Icons.calendar_today), findsNothing);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(find.byKey(const Key('tab-workshop')), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldOpenTheWorkshop_WhenTheRowIsTappedOnAPhone',
    (tester) async {
      phone(tester);
      await startApp(tester, server, as: rider);
      await goTo(tester, '/profile');

      await tapAndSettle(tester, find.byKey(const Key('profile-my-bikes')));

      expect(find.text('Workshop'), findsWidgets);
      expect(find.byKey(const Key('profile-my-bikes')), findsNothing);
    },
  );
}
