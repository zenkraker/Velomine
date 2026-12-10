import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/page_section_switcher.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  // One ride, so every page has something of its own to show.
  setUp(() async {
    rider = await server.add('rider@example.com');
    await server.upload(rider);
  });

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
  }

  testWidgets('ProgressSidebar_ShouldListTheFivePages_WhenExpanded', (
    tester,
  ) async {
    await start(tester, size: const Size(1300, 1000));
    await goTo(tester, '/progress');

    // The Progress section opens by itself on its page and lists every sub-page.
    for (final key in [
      'nav-overview',
      'nav-fitness',
      'nav-power',
      'nav-totals',
      'nav-wellbeing',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
  });

  testWidgets(
    'ProgressSwitcher_ShouldListAllFivePages_WhenThePhoneOpensTheTitle',
    (tester) async {
      await start(tester, size: const Size(390, 844));
      await goTo(tester, '/progress');

      // The five pages hide behind the title until it is tapped.
      expect(find.byKey(const Key('progress-tab-fitness')), findsNothing);
      await tapAndSettle(tester, find.byKey(PageSectionSwitcher.triggerKey));

      for (final key in [
        'progress-tab-overview',
        'progress-tab-fitness',
        'progress-tab-power',
        'progress-tab-totals',
        'progress-tab-wellbeing',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      // Each entry is a 48 dp target.
      expect(
        tester.getSize(find.byKey(const Key('progress-tab-power'))).height,
        greaterThanOrEqualTo(48),
      );
    },
  );

  testWidgets(
    'ProgressSwitcher_ShouldOpenTheSubPageAndNameIt_WhenAPhoneChoosesAnEntry',
    (tester) async {
      await start(tester, size: const Size(390, 844));
      await goTo(tester, '/progress');

      await tapAndSettle(tester, find.byKey(PageSectionSwitcher.triggerKey));
      await tapAndSettle(tester, find.byKey(const Key('progress-tab-fitness')));

      expect(find.byKey(const Key('fitness-chart')), findsOneWidget);
      // The title is now the page on screen.
      expect(
        find.descendant(
          of: find.byKey(PageSectionSwitcher.triggerKey),
          matching: find.text('Fitness'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'FitnessScreen_ShouldOpenTheSportFilter_WhenItsMenuEntryIsChosen',
    (tester) async {
      await start(tester);
      await goTo(tester, '/progress/fitness');

      // The guideline gives Fitness a `⋯` menu; the sport filter is its one entry.
      await tapAndSettle(tester, find.byKey(const Key('fitness-actions')));
      await tapAndSettle(tester, find.byKey(const Key('fitness-filter')));

      expect(find.byType(BottomSheet), findsOneWidget);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byKey(const Key('progress-filter-gravel')),
        ),
      );

      expect(
        server.client.sent.where(
          (uri) =>
              uri.path == '/api/v1/analytics/training' &&
              uri.queryParameters['discipline'] == 'gravel',
        ),
        isNotEmpty,
      );
    },
  );

  testWidgets('ProgressPages_ShouldOpenEverySubPage_WhenItsAddressIsUsed', (
    tester,
  ) async {
    await start(tester, size: const Size(390, 2400));
    for (final (path, key) in [
      ('/progress', 'metric-form'),
      ('/progress/fitness', 'fitness-chart'),
      ('/progress/power', 'power-curve-card'),
      ('/progress/totals', 'total-0'),
      ('/progress/wellbeing', 'wellbeing-consent-card'),
    ]) {
      await goTo(tester, path);
      expect(find.byKey(Key(key)), findsOneWidget, reason: path);
    }
  });

  testWidgets('ProgressPages_ShouldGoToTheOverview_WhenThePhoneGoesBack', (
    tester,
  ) async {
    await start(tester, size: const Size(390, 844));
    await goTo(tester, '/progress/power');

    // The sub-page is a destination of Progress: back leads to the overview, not to Rides or out of
    // the app.
    await tapAndSettle(tester, find.byType(BackButton));

    expect(find.byKey(const Key('progress-period')), findsOneWidget);
  });
}
