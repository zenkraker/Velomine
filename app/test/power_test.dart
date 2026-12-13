import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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
    'PowerScreen_ShouldOpenEveryDuration_WhenTheAllDurationsLinkIsChosen',
    (tester) async {
      await hardRide(tester);
      await openPower(tester);

      // The page's own card shows only four facts; every duration is listed in the sheet.
      await reveal(tester, find.byKey(const Key('power-all-durations')));
      expect(find.byKey(const Key('rider-card-row-bests')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('power-all-durations')));

      expect(find.byKey(const Key('rider-card-row-bests')), findsOneWidget);
    },
  );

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
