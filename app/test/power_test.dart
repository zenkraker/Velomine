import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// Three days ago, 25 minutes at 280 W: the estimate is 95 % of the best 20 minutes, 266 W.
  Future<void> hardRide(WidgetTester tester) => tester.given(
    () => server.upload(
      rider,
      file: gpxRide(
        start: DateTime.now().toUtc().subtract(const Duration(days: 3)),
        seconds: 1500,
        power: (_) => 280,
      ),
    ),
  );

  Future<void> setFtp(WidgetTester tester, int watts) => tester.given(
    () async =>
        AccountsApi(await server.as(rider)).setFtp(SetFtpRequest(ftpW: watts)),
  );

  Future<int?> ftp() async =>
      (await AccountsApi(await server.as(rider)).getProfile())!.ftpW;

  Future<void> openPower(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/power');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  testWidgets('PowerScreen_ShouldSetTheEstimateAsFtp_WhenUseIsPressed', (
    tester,
  ) async {
    await hardRide(tester);
    await openPower(tester);

    // The estimate is offered on the FTP card, which is the number it would change.
    expect(
      find.descendant(
        of: find.byKey(const Key('power-ftp-card')),
        matching: find.byKey(const Key('use-ftp')),
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.byKey(const Key('use-ftp')));

    expect(await tester.given(ftp), 266);
  });

  testWidgets(
    'PowerScreen_ShouldNotShowTheFtpSuggestionOrReminder_WhenARideSuggestsAHigherFtp',
    (tester) async {
      // 266 W is over 105 % of 250 W, so a ride suggests it and the reminder has a reason: both are in Plan › My Condition now.
      await setFtp(tester, 250);
      await hardRide(tester);
      await openPower(tester);

      expect(find.byKey(const Key('ftp-suggestion')), findsNothing);
      expect(find.byKey(const Key('ftp-reminder')), findsNothing);
    },
  );

  testWidgets('PowerScreen_ShouldFoldTheNumbersIntoOneCard_WhenOnAPhone', (
    tester,
  ) async {
    await hardRide(tester);
    await openPower(tester, size: const Size(390, 2400));

    // One FTP card holds critical power, VO2max and the 5 s peak; the three cards of the wide page are gone.
    expect(find.byKey(const Key('power-ftp-card')), findsOneWidget);
    expect(find.text('CP'), findsOneWidget);
    final ftpCard = find.byKey(const Key('power-ftp-card'));
    expect(
      find.descendant(
        of: ftpCard,
        matching: find.byKey(const Key('power-change-FTP')),
      ),
      findsOneWidget,
    );
    // Change under the critical power figure takes the rider to the critical power fields.
    expect(
      find.descendant(
        of: ftpCard,
        matching: find.byKey(const Key('power-change-critical-power')),
      ),
      findsOneWidget,
    );
    expect(find.text('VO2max'), findsOneWidget);
    expect(find.text('Peak 5 s'), findsOneWidget);
    expect(find.byKey(const Key('critical-power-card')), findsNothing);

    // The curve and the best efforts are one Power profile card, switched between Chart and Table.
    await reveal(tester, find.byKey(const Key('power-curve-card')));
    expect(find.byKey(const Key('power-curve-chart')), findsOneWidget);
    expect(find.byKey(const Key('best-efforts-card')), findsNothing);
    await tapAndSettle(tester, find.text('Table'));
    expect(find.byKey(const Key('power-curve-chart')), findsNothing);
    expect(find.byKey(const Key('best-efforts-card')), findsOneWidget);
  });

  testWidgets(
    'PowerScreen_ShouldShowReadOnlyCardsWithChangeLinks_WhenTheRiderHasPowerRides',
    (tester) async {
      await setFtp(tester, 250);
      await hardRide(tester);
      await openPower(tester);

      // The FTP and critical power are read, not typed: no field on the page, only the way to My Condition.
      expect(find.byType(TextField), findsNothing);
      final ftpCard = find.byKey(const Key('power-ftp-card'));
      expect(
        find.descendant(of: ftpCard, matching: find.text('Change')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('critical-power-card')),
          matching: find.text('Change'),
        ),
        findsOneWidget,
      );
      // The 20 min best of 280 W suggests 266 W, and one tap adopts it.
      expect(
        find.descendant(of: ftpCard, matching: find.text('Use 266 W')),
        findsOneWidget,
      );
      // The whole rider card is gone: neither its card, its sheet nor its request.
      expect(find.byKey(const Key('rider-card')), findsNothing);
      expect(find.byKey(const Key('power-all-durations')), findsNothing);
      expect(
        server.client.requests,
        isNot(contains('GET /api/v1/analytics/rider-card')),
      );

      await tapAndSettle(
        tester,
        find.descendant(of: ftpCard, matching: find.text('Change')),
      );

      expect(find.byKey(const Key('condition-max-hr')), findsOneWidget);
    },
  );

  /// The rider's own critical power 262 W and W′ 24.5 kJ.
  Future<void> setCriticalPower(WidgetTester tester) => tester.given(
    () async => AccountsApi(await server.as(rider)).setCriticalPower(
      SetCriticalPowerRequest(criticalPowerW: 262, wPrimeJ: 24500),
    ),
  );

  testWidgets(
    'PowerScreen_ShouldShowTheRidersOwnCriticalPower_WhenTheyHaveSetIt',
    (tester) async {
      await hardRide(tester);
      await setCriticalPower(tester);
      await openPower(tester);

      final card = find.byKey(const Key('critical-power-card'));
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('W′ 24.5 kJ', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SourceNote>(find.byKey(const Key('critical-power-source')))
            .text,
        startsWith('Set by you on '),
      );
    },
  );

  testWidgets(
    'PowerScreen_ShouldOpenMyConditionAtTheCriticalPowerFields_WhenChangeIsPressedOnAPhone',
    (tester) async {
      await hardRide(tester);
      await setCriticalPower(tester);
      // A short window: the fields are below it until the page scrolls to them.
      await openPower(tester, size: const Size(390, 520));

      await reveal(
        tester,
        find.byKey(const Key('power-change-critical-power')),
      );
      await tapAndSettle(
        tester,
        find.byKey(const Key('power-change-critical-power')),
      );

      final field = find.byKey(const Key('condition-critical-power'));
      expect(field, findsOneWidget);
      expect(tester.getTopLeft(field).dy, inInclusiveRange(0, 520));
      expect(tester.widget<TextField>(field).controller!.text, '262');
    },
  );

  testWidgets('PowerScreen_ShouldOpenTheRide_WhenABestEffortIsTapped', (
    tester,
  ) async {
    final ride = await tester.given(
      () => server.upload(
        rider,
        file: gpxRide(
          start: DateTime.now().toUtc().subtract(const Duration(days: 3)),
          seconds: 1500,
          power: (_) => 280,
        ),
      ),
    );
    await openPower(tester);

    await reveal(tester, find.byKey(const Key('best-effort-1200')));
    await tapAndSettle(tester, find.byKey(const Key('best-effort-1200')));

    expect(find.byKey(const Key('ride-title')), findsOneWidget);
    expect(server.client.requests, contains('GET /api/v1/rides/${ride.id}'));
  });

  testWidgets('PowerScreen_ShouldSayItNeedsAPowerMeter_WhenNoRideHasPower', (
    tester,
  ) async {
    await openPower(tester);

    expect(find.byKey(const Key('power-no-meter')), findsOneWidget);
    expect(find.text('Power needs a power meter'), findsOneWidget);
    expect(
      find.text(
        'Your bests, power curve and critical power appear after your first '
        'ride with one.',
      ),
      findsOneWidget,
    );
    // With no FTP of their own either, there is no card but the one explanation.
    expect(find.byKey(const Key('power-ftp-card')), findsNothing);
    expect(find.byKey(const Key('power-curve-card')), findsNothing);

    await tapAndSettle(
      tester,
      find.byKey(const Key('power-no-meter-condition')),
    );

    expect(find.byKey(const Key('condition-max-hr')), findsOneWidget);
  });

  testWidgets(
    'PowerScreen_ShouldShowAnEmptyCurveNotTheNoMeterPage_WhenTheChosenRangeHasNoPowerRide',
    (tester) async {
      // A power ride 40 days old: outside the 30-day range, so the rider has a meter that the range does not show.
      await tester.given(
        () => server.upload(
          rider,
          file: gpxRide(
            start: DateTime.now().toUtc().subtract(const Duration(days: 40)),
            seconds: 1500,
            power: (_) => 280,
          ),
        ),
      );
      await openPower(tester);

      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byKey(const Key('power-range')),
          matching: find.text('30 days'),
        ),
      );

      expect(find.byKey(const Key('power-no-meter')), findsNothing);
      expect(find.text('Power needs a power meter'), findsNothing);
      expect(find.byKey(const Key('power-curve-empty')), findsOneWidget);
    },
  );

  testWidgets('PowerScreen_ShouldKeepTheFtpCard_WhenTheFtpWasSetByHand', (
    tester,
  ) async {
    await setFtp(tester, 250);
    await openPower(tester);

    expect(find.byKey(const Key('power-no-meter')), findsOneWidget);
    final ftpCard = find.byKey(const Key('power-ftp-card'));
    expect(
      find.descendant(
        of: ftpCard,
        matching: find.textContaining('250 W', findRichText: true),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: ftpCard, matching: find.text('Change')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('use-ftp')), findsNothing);
  });

  // 390 is the phone test above; an overflow fails any test.
  testWidgets('PowerScreen_ShouldNotOverflow_WhenWidthIs600_820And1300', (
    tester,
  ) async {
    await hardRide(tester);
    await openPower(tester, size: const Size(600, 2400));

    await atWidths(tester, [600, 820, 1300], (_) async {
      await reveal(tester, find.byKey(const Key('power-curve-card')));
      expect(find.byKey(const Key('power-curve-card')), findsOneWidget);
    });
  });

  testWidgets('PowerScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await hardRide(tester);
    await openPower(tester, size: const Size(390, 2600));

    expect(find.byKey(const Key('power-ftp-card')), findsOneWidget);
  });
}
