import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/features/progress/efficiency_card.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Efficiency factor and decoupling as the server works them out (docs/training-models.md, L6): after a 15-minute
/// warm-up, EF = NP / mean(HR), and decoupling compares the EF of the two halves of what is left.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// An hour: the 15-minute warm-up, then 22.5 minutes at [firstHalf] bpm and 22.5 at [secondHalf] bpm.
  Future<String> rideAt(
    WidgetTester tester, {
    required int firstHalf,
    required int secondHalf,
    int Function(int second)? power,
  }) async {
    final ride = await tester.given(
      () => server.upload(
        rider,
        file: gpxRide(
          start: DateTime.now().toUtc().subtract(const Duration(days: 3)),
          seconds: 3600,
          heartRate: (s) => s < 2250 ? firstHalf : secondHalf,
          power: power ?? (_) => 200,
        ),
      ),
    );
    return ride.id;
  }

  Future<void> openRide(WidgetTester tester, String id) async {
    tester.view.physicalSize = const Size(1000, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/home/activities');
    await tapAndSettle(tester, find.byKey(Key('ride-$id')));
    // Efficiency and decoupling are technical numbers, folded under Show all details.
    await tester.ensureVisible(find.byKey(const Key('more-details')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('more-details')));
  }

  Future<void> openEfficiencyCard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/fitness');
    await tester.scrollUntilVisible(
      find.byKey(const Key('efficiency-card')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  // At a steady 200 W the halves' EF are 200/140 and 200/h2, so decoupling = (1 − 140/h2) × 100.
  for (final (secondHalf, efficiency, words) in [
    // 1 − 140/146 = 4.1 %; EF = 200 / 143 = 1.40.
    (146, '1.40', 'Decoupling 4.1 % · Steady heart rate'),
    // 1 − 140/152 = 7.9 %; EF = 200 / 146 = 1.37.
    (152, '1.37', 'Decoupling 7.9 % · Some drift'),
    // 1 − 140/160 = 12.5 %; EF = 200 / 150 = 1.33.
    (160, '1.33', 'Decoupling 12.5 % · Large drift'),
  ]) {
    testWidgets(
      'RideStats_ShouldSay${words.split(' · ').last.replaceAll(' ', '')}_WhenTheHeartRateRisesTo$secondHalf',
      (tester) async {
        final id = await rideAt(tester, firstHalf: 140, secondHalf: secondHalf);

        await openRide(tester, id);

        expect(
          find.descendant(
            of: find.byKey(const Key('stat-efficiency')),
            matching: find.text(efficiency),
          ),
          findsOneWidget,
        );
        expect(find.text(words), findsOneWidget);
      },
    );
  }

  testWidgets('RideStats_ShouldShowNoDecoupling_WhenThePowerIsNotSteady', (
    tester,
  ) async {
    // Two minutes at 100 W, two at 300 W: the mean is 200 W but NP is well above 1.05 × 200.
    final id = await rideAt(
      tester,
      firstHalf: 140,
      secondHalf: 140,
      power: (s) => s ~/ 120 % 2 == 0 ? 100 : 300,
    );

    await openRide(tester, id);

    expect(find.byKey(const Key('stat-efficiency')), findsOneWidget);
    expect(find.byKey(const Key('stat-decoupling')), findsNothing);
    expect(find.byKey(const Key('decoupling')), findsNothing);
  });

  testWidgets(
    'FitnessScreen_ShouldShowEfficiencyInWords_WhenSteadyRidesExist',
    (tester) async {
      await rideAt(tester, firstHalf: 140, secondHalf: 146);

      await openEfficiencyCard(tester);

      expect(find.byKey(const Key('efficiency-chart')), findsOneWidget);
      // EF = 200 / 143 = 1.40 on the one steady ride.
      expect(
        tester.widget<AppText>(find.byKey(const Key('efficiency-latest'))).data,
        '1.40',
      );
      expect(
        find.text('Your power for each heartbeat on steady activities.'),
        findsOneWidget,
      );
      expect(find.text('Uses FTP & HR in My Condition'), findsOneWidget);
    },
  );

  for (final (name, factors, sentence) in [
    (
      'Rises',
      [1.40, 1.45],
      'More power for the same heart rate than the time before.',
    ),
    (
      'Falls',
      [1.45, 1.40],
      'Less power for the same heart rate than the time before.',
    ),
    (
      'ReadsTheSame',
      [1.401, 1.404],
      'Your power for each heartbeat on steady activities.',
    ),
  ]) {
    testWidgets('EfficiencyCard_ShouldSayWhichWayItWent_WhenTheFactor$name', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: EfficiencyCard(
              weeks: [
                for (final (i, factor) in factors.indexed)
                  EfficiencyWeek(
                    weekStart: DateTime(2026, 12, 7 + 7 * i),
                    efficiencyFactor: factor,
                    rides: 1,
                  ),
              ],
            ),
          ),
        ),
      );

      expect(find.text(sentence), findsOneWidget);
    });
  }

  testWidgets('FitnessScreen_ShouldSayWhatIsMissing_WhenThereIsNoSteadyRide', (
    tester,
  ) async {
    await openEfficiencyCard(tester);

    expect(find.byKey(const Key('efficiency-chart')), findsNothing);
    expect(
      find.text(
        'Appears after a steady activity of about an hour with power and heart rate.',
      ),
      findsOneWidget,
    );

    // The way to the numbers it needs.
    expect(find.text('Add numbers in My Condition'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('efficiency-condition')));
    expect(find.byKey(const Key('condition-max-hr')), findsOneWidget);
  });
}
