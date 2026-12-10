import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/card_link.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// Rides at 8 m/s of [points] seconds each, so (points - 1) × 8 m, [daysAgo] days back from today's midnight UTC and
  /// an hour apart.
  Future<void> rides(
    WidgetTester tester,
    List<int> points, {
    int daysAgo = 0,
  }) => tester.given(() async {
    final now = DateTime.now().toUtc();
    final midnight = DateTime.utc(now.year, now.month, now.day - daysAgo);
    for (final (i, seconds) in points.indexed) {
      await server.upload(
        rider,
        file: gpxRide(
          start: midnight.add(Duration(minutes: 1 + 60 * i)),
          seconds: seconds,
        ),
        name: 'ride-$daysAgo-$i.gpx',
      );
    }
  });

  /// This week two rides of 45 minutes and 21.6 km each; a week ago one of 60 km.
  Future<void> twoWeeks(WidgetTester tester) async {
    await rides(tester, [2701, 2701]);
    await rides(tester, [7501], daysAgo: 7);
  }

  Future<void> openProgress(
    WidgetTester tester, {
    Size size = const Size(1000, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress');
  }

  Iterable<Uri> totalsAsked() =>
      server.client.sent.where((u) => u.path == '/api/v1/analytics/totals');

  testWidgets('ProgressScreen_ShouldShowFourStatCards_WhenTheRiderJustRides', (
    tester,
  ) async {
    rider = await tester.given(
      () => server.add('rider@example.com', riderMode: 'just_riding'),
    );
    await openProgress(tester);

    for (final key in [
      'metric-readiness',
      'metric-form',
      'metric-period',
      'metric-next-event',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    // The deep charts answer their own question on their own page: none of them is on the overview.
    for (final key in [
      'training-tss',
      'tss-chart',
      'fitness-chart',
      'power-curve-card',
      'intensity-card',
      'efficiency-card',
      'readiness-card',
      'wellbeing-card',
      'more-details',
    ]) {
      expect(find.byKey(Key(key)), findsNothing, reason: key);
    }
    // The overview still shows the totals chart and its period control, and links on to Totals.
    expect(find.byKey(const Key('progress-period')), findsOneWidget);
    expect(find.byKey(const Key('progress-totals-link')), findsOneWidget);
  });

  testWidgets(
    'ProgressScreen_ShouldWeighThisWeekAgainstTheEarlierOnes_WhenShowingTotals',
    (tester) async {
      await twoWeeks(tester);
      await openProgress(tester);

      final card = find.byKey(const Key('metric-period'));
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      expect(inCard('This week'), findsOneWidget);
      expect(inCard('43.2 km'), findsOneWidget);
      // The eleven weeks before this one: 60 km in one, nothing in the rest, 5.45 km a week.
      expect(
        inCard(
          '2 activities, 1 h 30 min. Above your 12-week average of 5.5 km.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ProgressScreen_ShouldNotOverflow_WhenTheWindowIsShortAndFillLastIsOn',
    (tester) async {
      await twoWeeks(tester);
      // A 500 dp window at the sidebar width: the card is taller than the room left, so the page
      // scrolls rather than overflowing.
      await openProgress(tester, size: const Size(1300, 500));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -800));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('progress-totals-link')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ProgressScreen_ShouldAskMonthlyTotals_WhenSwitchingToMonths', (
    tester,
  ) async {
    await openProgress(tester);

    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('progress-period')),
        matching: find.text('Months'),
      ),
    );

    expect(find.text('Distance per month'), findsOneWidget);
    expect(totalsAsked().last.queryParameters['period'], 'month');
  });

  testWidgets(
    'ProgressScreen_ShouldShowOnlyTheChosenPeriod_WhenThePeriodChangesDuringALoad',
    (tester) async {
      await openProgress(tester);

      final gate = server.client.delayNext('/api/v1/analytics/totals');
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('progress-period')),
          matching: find.text('Months'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));

      gate.complete();
      await settle(tester);

      expect(find.text('Distance per month'), findsOneWidget);
      expect(find.text('Distance per week'), findsNothing);
    },
  );

  testWidgets(
    'ProgressScreen_ShouldAskForOneDisciplineFromItsDropdown_WhenAPhoneChoosesOne',
    (tester) async {
      await openProgress(tester, size: const Size(390, 844));

      // The dropdown on the page is the only way to the filter: no menu repeats it, and no sheet opens.
      expect(find.byKey(const Key('progress-actions')), findsNothing);
      await tapAndSettle(tester, find.byKey(const Key('progress-filter-chip')));
      expect(find.byType(BottomSheet), findsNothing);
      await tapAndSettle(
        tester,
        find.byKey(const Key('progress-filter-gravel')),
      );

      expect(totalsAsked().last.queryParameters['discipline'], 'gravel');
    },
  );

  testWidgets(
    'ProgressScreen_ShouldOpenTheFitnessPage_WhenThePhoneTapsTheFormLink',
    (tester) async {
      await openProgress(tester, size: const Size(390, 844));

      // The kit's 2 x 2 grid: a number, a state and a link, no sentence.
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byKey(const Key('metric-form')),
          matching: find.byType(CardLink),
        ),
      );

      expect(find.byKey(const Key('fitness-chart')), findsOneWidget);
    },
  );

  testWidgets(
    'ProgressScreen_ShouldSummarisePeakInWords_WhenAPhoneShowsTheChart',
    (tester) async {
      await twoWeeks(tester);
      await openProgress(tester, size: const Size(390, 844));

      expect(find.textContaining('Peak '), findsOneWidget);
      expect(find.text('Hover a bar to inspect'), findsNothing);
    },
  );

  testWidgets('ProgressScreen_ShouldHintAtHover_WhenTheWindowIsWide', (
    tester,
  ) async {
    await twoWeeks(tester);
    await openProgress(tester);

    expect(find.text('Hover a bar to inspect'), findsOneWidget);
    expect(find.textContaining('Peak '), findsNothing);
  });

  testWidgets(
    'ProgressScreen_ShouldSayWhatMakesEachCardAppear_WhenTheRiderHasNothingYet',
    (tester) async {
      await openProgress(tester);

      // No data is a fact the cards carry: they say what makes one appear instead of vanishing.
      for (final (key, sentence) in [
        (
          'metric-form',
          'No training load in this range. Activities with power or heart rate add to it.',
        ),
        (
          'metric-period',
          'No activities yet. Upload or record an activity to see your totals.',
        ),
        (
          'metric-next-event',
          'No event planned. Add one to see the days to go.',
        ),
      ]) {
        expect(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.text(sentence),
          ),
          findsOneWidget,
          reason: key,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('metric-next-event')),
          matching: find.text('Goals and events'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('ProgressScreen_ShouldShowTheNextEvent_WhenOneIsPlanned', (
    tester,
  ) async {
    await tester.given(() async {
      final now = DateTime.now().toUtc();
      await TrainingApi(await server.as(rider)).addEvent(
        EventRequest(
          name: 'Gran Fondo',
          date: DateTime(now.year, now.month, now.day + 10),
          kind: const Optional.present('sportive'),
          distanceM: const Optional.present(120000),
          elevationGainM: const Optional.present(null),
          notes: const Optional.present(null),
        ),
      );
    });
    await openProgress(tester);

    final card = find.byKey(const Key('metric-next-event'));
    expect(
      find.descendant(of: card, matching: find.text('10 days')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('Gran Fondo')),
      findsOneWidget,
    );
  });

  testWidgets(
    'ProgressScreen_ShouldClearMemberData_WhenAnotherAccountSignsIn',
    (tester) async {
      await twoWeeks(tester);
      final second = await tester.given(() => server.add('other@example.com'));
      await openProgress(tester);
      expect(find.text('43.2 km'), findsWidgets);

      await openAccount(tester, 'sign-out');
      await settle(tester);
      await tester.enterText(find.byKey(const Key('email')), second.email);
      await tester.enterText(
        find.byKey(const Key('password')),
        second.password,
      );
      await tapAndSettle(tester, find.byKey(const Key('sign-in')));
      await goTo(tester, '/progress');

      expect(find.text('43.2 km'), findsNothing);
      expect(totalsAsked(), hasLength(2));
    },
  );

  testWidgets(
    'ProgressScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await twoWeeks(tester);
      await openProgress(tester, size: const Size(390, 2000));

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.byKey(const Key('metric-period')), findsOneWidget);
      }, 2000);
    },
  );

  testWidgets('ProgressScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await twoWeeks(tester);
    await openProgress(tester, size: const Size(390, 2400));

    expect(tester.takeException(), isNull);
  });
}
