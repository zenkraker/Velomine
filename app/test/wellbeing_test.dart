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

  Future<WellbeingApi> wellbeing() async =>
      WellbeingApi(await server.as(rider));

  Future<WellbeingResponse> current(WidgetTester tester) =>
      tester.given(() async => (await (await wellbeing()).getWellbeing())!);

  Future<void> consent(WidgetTester tester) => tester.given(
    () async => (await wellbeing()).giveWellbeingConsent(
      WellbeingConsentRequest(accepted: true),
    ),
  );

  /// Today's check-in as one saved before sleep was asked: no sleep at all.
  Future<void> checkIn(WidgetTester tester) => tester.given(
    () async => (await wellbeing()).saveCheckIn(
      SaveCheckInRequest(
        fatigue: 3,
        soreness: 2,
        mood: 4,
        stress: 2,
        motivation: 5,
      ),
    ),
  );

  Future<void> openWellbeing(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/wellbeing');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  testWidgets(
    'WellbeingScreen_ShouldShowOnlyTheConsentCard_WhenTheRiderHasNotAgreed',
    (tester) async {
      await openWellbeing(tester);

      // The consent card is the whole page: its words, its one button, and nothing of the page behind it.
      expect(find.text('Wellbeing check-ins'), findsOneWidget);
      expect(
        find.textContaining('Track sleep, energy and soreness in 10 seconds'),
        findsOneWidget,
      );
      expect(find.text('Agree and enable check-ins'), findsOneWidget);
      for (final key in [
        'wellbeing-check-in',
        'wellbeing-actions',
        'readiness-card',
        'wellbeing-card',
      ]) {
        expect(find.byKey(Key(key)), findsNothing, reason: key);
      }
      expect(find.text('Manage consent →'), findsNothing);

      // Nothing was saved by looking at it.
      final before = await current(tester);
      expect(before.consented, isFalse);
      expect(before.consentRequired, isTrue);
    },
  );

  testWidgets(
    'WellbeingScreen_ShouldOfferManageConsentAndCheckIn_WhenTheRiderAgrees',
    (tester) async {
      await openWellbeing(tester);

      await tapAndSettle(tester, find.byKey(const Key('wellbeing-consent')));
      expect((await current(tester)).consented, isTrue);

      // Checking in opens a sheet, and the page's own action is the way in; every answer starts at 3.
      await tapAndSettle(tester, find.byKey(const Key('wellbeing-check-in')));
      expect(find.byType(BottomSheet), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('wellbeing-save')));

      final today = (await current(tester)).today!;
      expect(today.fatigue, 3);
      expect(today.motivation, 3);
      expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);

      // Withdrawing is decided in Privacy & sharing: the menu leads there and does not withdraw itself.
      await tapAndSettle(tester, find.byKey(const Key('wellbeing-actions')));
      expect(find.byKey(const Key('wellbeing-withdraw')), findsNothing);
      await tapAndSettle(
        tester,
        find.byKey(const Key('wellbeing-manage-consent')),
      );

      expect(find.byKey(const Key('profile-withdraw-consent')), findsOneWidget);
      expect((await current(tester)).consented, isTrue);
    },
  );

  testWidgets('WellbeingScreen_ShouldShowReadinessAndWhy_WhenConsented', (
    tester,
  ) async {
    await consent(tester);
    await checkIn(tester);
    // Readiness reads the last eight days of riding, so it needs one ride.
    await tester.given(
      () => server.upload(
        rider,
        file: gpxRide(
          start: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        ),
      ),
    );
    await openWellbeing(tester);

    await reveal(tester, find.byKey(const Key('readiness-card')));
    expect(find.byKey(const Key('readiness-score')), findsOneWidget);
    expect(find.byKey(const Key('readiness-band')), findsOneWidget);
    // Why the score is what it is sits on its own card, beside the score.
    expect(find.byKey(const Key('readiness-why')), findsOneWidget);
  });

  testWidgets(
    'WellbeingCard_ShouldSayThereAreNoCheckIns_WhenNoneWasEverSaved',
    (tester) async {
      await consent(tester);
      await openWellbeing(tester);

      await reveal(tester, find.byKey(const Key('wellbeing-empty')));
      expect(
        find.descendant(
          of: find.byKey(const Key('wellbeing-empty')),
          matching: find.text(
            'No check-in today. Your readiness is measured from your activities alone.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wellbeing-history-chart')), findsNothing);
    },
  );

  testWidgets('WellbeingCard_ShouldSaveSleep_WhenTheRiderPicksAScore', (
    tester,
  ) async {
    await consent(tester);
    await openWellbeing(tester);

    await tapAndSettle(tester, find.byKey(const Key('wellbeing-check-in')));
    // Sleep is the first question, and starts at 3 like the others.
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('wellbeing-sleep')),
        matching: find.text('2'),
      ),
    );
    await tapAndSettle(tester, find.byKey(const Key('wellbeing-save')));

    expect((await current(tester)).today!.sleep.value, 2);
    expect(find.text('Sleep 2'), findsOneWidget);
  });

  testWidgets('WellbeingCard_ShouldShowNoSleep_WhenTheCheckInHasNone', (
    tester,
  ) async {
    await consent(tester);
    await checkIn(tester);
    await openWellbeing(tester);

    await reveal(tester, find.byKey(const Key('wellbeing-card')));
    expect(find.textContaining('Sleep'), findsNothing);
    expect(find.text('Motivation 5'), findsOneWidget);
    // Fatigue 3, soreness 2 and stress 2 count the other way round: (4 + 5 + 3 + 4 + 4) / 5.
    expect(find.text('4.0 out of 5 today; your usual is 4.0.'), findsOneWidget);
  });

  testWidgets(
    'WellbeingScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await consent(tester);
      await checkIn(tester);
      await openWellbeing(tester, size: const Size(390, 2400));

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);
      });
    },
  );

  testWidgets('WellbeingScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await consent(tester);
    await checkIn(tester);
    await openWellbeing(tester, size: const Size(390, 2800));

    expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);
  });
}
