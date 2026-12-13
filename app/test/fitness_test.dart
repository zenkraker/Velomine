import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  // An FTP of 200 W and a maximum heart rate of 185 bpm.
  setUp(() async {
    rider = await server.add('rider@example.com');
    final accounts = AccountsApi(await server.as(rider));
    await accounts.setFtp(SetFtpRequest(ftpW: 200));
    await accounts.setHeartRate('max', SetHeartRateRequest(bpm: 185));
  });

  /// An hour at the FTP and 150 bpm, [daysAgo] days back: TSS 100 (1 h × IF 1² × 100), and TRIMP 240, since
  /// 150 bpm is 81 % of the maximum, zone 4, for 60 minutes.
  Future<void> hourAtFtp(WidgetTester tester, {int daysAgo = 1}) =>
      tester.given(
        () => server.upload(
          rider,
          file: gpxRide(
            start: DateTime.now().toUtc().subtract(Duration(days: daysAgo)),
            seconds: 3601,
            power: (_) => 200,
            heartRate: (_) => 150,
          ),
        ),
      );

  /// 60 minutes easy (100 W, under 75 % of FTP), 30 moderate (180 W) and 10 hard (230 W, from 105 %).
  Future<void> mixedRide(WidgetTester tester) => tester.given(
    () => server.upload(
      rider,
      file: gpxRide(
        start: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        seconds: 6001,
        power: (s) => s < 3600
            ? 100
            : s < 5400
            ? 180
            : 230,
      ),
    ),
  );

  Future<void> openFitness(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/fitness');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  String figure(WidgetTester tester, String key) =>
      tester.widget<AppText>(find.byKey(Key(key))).data!;

  testWidgets(
    'FitnessScreen_ShouldPutTheNumbersInOneLineAndTheLoadInTheIntensityCard_WhenTheWindowIsWide',
    (tester) async {
      await hourAtFtp(tester);
      await openFitness(tester);

      expect(find.textContaining(' · Fatigue '), findsOneWidget);
      expect(find.text('Intensity & 90d load'), findsOneWidget);
      await reveal(tester, find.byKey(const Key('training-trimp')));
      expect(find.byKey(const Key('training-tss')), findsOneWidget);
      expect(find.byKey(const Key('training-rides')), findsOneWidget);
      expect(find.byKey(const Key('load-notes')), findsOneWidget);
    },
  );

  testWidgets(
    'FitnessScreen_ShouldShowThreeFiguresAndOneLoadCard_WhenAPhoneOpensIt',
    (tester) async {
      await hourAtFtp(tester);
      await openFitness(tester, size: const Size(390, 2400));

      expect(find.textContaining(' · Fatigue '), findsNothing);
      expect(find.text('Fatigue'), findsWidgets);
      await reveal(tester, find.byKey(const Key('load-intensity-card')));
      expect(find.byKey(const Key('training-trimp')), findsOneWidget);
      // Efficiency has its own card now, not a figure of the load card.
      expect(find.byKey(const Key('training-efficiency')), findsNothing);
      await reveal(tester, find.byKey(const Key('efficiency-card')));
      expect(find.byKey(const Key('efficiency-card')), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('load-notes')));
      expect(find.byKey(const Key('training-trimp-note')), findsOneWidget);
    },
  );

  testWidgets('FitnessScreen_ShouldShowTheTrainingTotals_WhenTheRangeChanges', (
    tester,
  ) async {
    await hourAtFtp(tester);
    await hourAtFtp(tester, daysAgo: 2);
    await openFitness(tester);

    await reveal(tester, find.byKey(const Key('training-tss')));
    // Two hours at the FTP: 2 × 100 TSS and 2 × 240 TRIMP.
    expect(figure(tester, 'training-tss'), '200');
    expect(figure(tester, 'training-trimp'), '480');

    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('training-range')),
        matching: find.text('30 days'),
      ),
    );

    expect(
      server.client.sent.where((u) => u.path == '/api/v1/analytics/training'),
      contains(
        predicate<Uri>((u) => u.queryParameters['days'] == '30', 'days=30'),
      ),
    );
  });

  testWidgets('FitnessScreen_ShouldSayFitnessIsRising_WhenTheRiderTrains', (
    tester,
  ) async {
    for (final daysAgo in [3, 2, 1]) {
      await hourAtFtp(tester, daysAgo: daysAgo);
    }
    await openFitness(tester);

    // One chart draws all three series, and the sentence says which way it goes.
    expect(find.byKey(const Key('fitness-chart')), findsOneWidget);
    expect(find.text('Your fitness is rising.'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'Fitness \d+, fatigue \d+, form -?\d+\.')),
      findsOneWidget,
    );
  });

  testWidgets(
    'FitnessScreen_ShouldSayHowTheRangeSplits_WhenThereIsIntensityData',
    (tester) async {
      await mixedRide(tester);
      await openFitness(tester);

      final card = find.byKey(const Key('intensity-card'));
      await reveal(tester, card);

      // 60, 30 and 10 minutes of 100.
      expect(
        find.text('Pyramidal: most easy, less moderate, least hard'),
        findsOneWidget,
      );
      for (final (label, share) in [
        ('Easy', '60 %'),
        ('Moderate', '30 %'),
        ('Hard', '10 %'),
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(label)),
          findsOneWidget,
          reason: label,
        );
        expect(
          find.descendant(of: card, matching: find.text(share)),
          findsOneWidget,
          reason: share,
        );
      }
    },
  );

  testWidgets(
    'FitnessScreen_ShouldHideTheIntensityCard_WhenNoRideHadPowerOrHeartRate',
    (tester) async {
      await tester.given(() => server.upload(rider));
      await openFitness(tester);

      expect(find.byKey(const Key('intensity-card')), findsNothing);
    },
  );

  testWidgets(
    'FitnessScreen_ShouldNotShowTheHeartRateSuggestion_WhenARideBeatTheTypedMaximum',
    (tester) async {
      // 192 bpm is above the typed 185: the ride suggests it, and the suggestion is in Plan › My Condition now.
      await tester.given(
        () => server.upload(rider, file: gpxRide(heartRate: (_) => 192)),
      );
      final open = await tester.given(
        () async => (await AnalyticsApi(
          await server.as(rider),
        ).listHeartRateSuggestions())!.suggestions,
      );
      expect(open, hasLength(1));
      await openFitness(tester);

      expect(find.byKey(const Key('heart-rate-note-max')), findsNothing);
    },
  );

  // 390 and 1000 are the layout tests above; an overflow fails any test.
  testWidgets('FitnessScreen_ShouldNotOverflow_WhenWidthIs600_820And1300', (
    tester,
  ) async {
    await mixedRide(tester);
    await hourAtFtp(tester);
    await openFitness(tester, size: const Size(600, 2400));

    await atWidths(tester, [600, 820, 1300], (_) async {
      expect(find.byKey(const Key('fitness-chart')), findsOneWidget);
    });
  });

  testWidgets('FitnessScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await mixedRide(tester);
    await openFitness(tester, size: const Size(390, 2600));

    expect(find.byKey(const Key('fitness-chart')), findsOneWidget);
  });
}
