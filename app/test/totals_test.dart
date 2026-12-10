import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  // The server's climbing for each ride; its smoothing is tested on the server.
  late double lastWeekClimb, thisWeekClimb;
  useRealServer((found) => server = found);

  // The account's zone is UTC, and its weeks start on Monday.
  final now = DateTime.now().toUtc();
  final monday = DateTime.utc(now.year, now.month, now.day - (now.weekday - 1));
  final lastMonday = monday.subtract(const Duration(days: 7));

  setUp(() async {
    rider = await server.add('rider@example.com');
    // Last week: an hour at 10 m/s, 36.0 km.
    lastWeekClimb = (await server.upload(
      rider,
      file: gpxRide(
        start: lastMonday.add(const Duration(hours: 7)),
        seconds: 3601,
        speed: 10,
        climb: 0.1,
      ),
    )).elevationGainM!;
    // This week: 20 minutes at 8 m/s, 9.6 km.
    thisWeekClimb = (await server.upload(
      rider,
      file: gpxRide(start: monday, seconds: 1201, climb: 0.1),
    )).elevationGainM!;
  });

  Future<void> openTotals(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/totals');
  }

  testWidgets('TotalsScreen_ShouldShowThisWeekFirst_WhenShowingTotals', (
    tester,
  ) async {
    await openTotals(tester);

    final thisWeek = find.byKey(const Key('total-0'));
    for (final value in [
      'This week',
      '9.6 km',
      '1',
      '${thisWeekClimb.round()} m',
    ]) {
      expect(
        find.descendant(of: thisWeek, matching: find.text(value)),
        findsOneWidget,
        reason: value,
      );
    }
    final lastWeek = find.byKey(const Key('total-1'));
    for (final value in ['36.0 km', '${lastWeekClimb.round()} m']) {
      expect(
        find.descendant(of: lastWeek, matching: find.text(value)),
        findsOneWidget,
        reason: value,
      );
    }
  });

  testWidgets(
    'TotalsScreen_ShouldSwitchMeasureAndDrawTheAverage_WhenMeasureChanges',
    (tester) async {
      await openTotals(tester);

      expect(find.text('Distance per week'), findsOneWidget);
      // The mean of the twelve weeks the server sends, empty ones included: 45.6 km / 12 = 3.8 km.
      expect(find.text('Average 3.8 km'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(r'Distance per week\. This week: 9\.6 km\.'),
        ),
        findsOneWidget,
      );

      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byKey(const Key('totals-measure')),
          matching: find.text('Climbing'),
        ),
      );

      final average = ((lastWeekClimb + thisWeekClimb) / 12).round();
      expect(find.text('Average $average m'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(
            'Climbing per week\\. This week: ${thisWeekClimb.round()} m\\.',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('TotalsScreen_ShouldAskMonthlyTotals_WhenSwitchingPeriods', (
    tester,
  ) async {
    await openTotals(tester);

    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('totals-period')),
        matching: find.text('Months'),
      ),
    );

    expect(find.text('Distance per month'), findsOneWidget);
    // Last Monday's ride counts in this month only when this week started in it.
    final thisMonth = lastMonday.month == now.month ? '45.6 km' : '9.6 km';
    expect(
      find.descendant(
        of: find.byKey(const Key('total-0')),
        matching: find.text(thisMonth),
      ),
      findsOneWidget,
    );
  });

  testWidgets('TotalsScreen_ShouldShowAllPeriods_WhenShowEarlierIsPressed', (
    tester,
  ) async {
    await openTotals(tester);

    // The server sends twelve weeks; the table shows eight until asked.
    await tester.scrollUntilVisible(
      find.byKey(const Key('totals-more')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('total-7')), findsOneWidget);
    expect(find.byKey(const Key('total-8')), findsNothing);

    await tapAndSettle(tester, find.byKey(const Key('totals-more')));

    expect(find.byKey(const Key('total-11')), findsOneWidget);
    expect(find.byKey(const Key('totals-more')), findsNothing);
  });

  testWidgets(
    'TotalsScreen_ShouldListPeriodsAsTwoLineRows_WhenAPhoneShowsTheTable',
    (tester) async {
      await openTotals(tester, size: const Size(390, 2400));

      // The phone row: distance and the count of activities on the right, no table header.
      expect(
        find.descendant(
          of: find.byKey(const Key('total-0')),
          matching: find.textContaining('activit'),
        ),
        findsOneWidget,
      );
      expect(find.text('Moving time'), findsNothing);
    },
  );

  testWidgets(
    'TotalsScreen_ShouldSpreadTheTableOverTheCard_WhenTheWindowIsWide',
    (tester) async {
      await openTotals(tester, size: const Size(1300, 2400));
      final table = find.byKey(const Key('totals-table'));
      final card = tester.getRect(table);
      final climbing = tester.getRect(
        find.descendant(of: table, matching: find.text('Climbing')),
      );
      // The last column ends at the card's padding, not a third of the way across.
      expect(climbing.right, greaterThan(card.right - 80));
    },
  );

  // 390 and 1300 are the two tests above; an overflow fails any of them.
  testWidgets('TotalsScreen_ShouldNotOverflow_WhenWidthIs600And820', (
    tester,
  ) async {
    await openTotals(tester, size: const Size(600, 2400));

    await atWidths(tester, [600, 820], (_) async {
      expect(find.byKey(const Key('total-0')), findsOneWidget);
    });
  });

  testWidgets('TotalsScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openTotals(tester, size: const Size(390, 2800));

    expect(find.byKey(const Key('total-0')), findsOneWidget);
  });
}
