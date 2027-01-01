import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/units.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine/features/plan/my_condition_screen.dart';
import 'package:velomine/features/rides/detail/ride_detail_screen.dart';
import 'package:velomine/home_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Goes back from My Condition with a field still focused, the way the back action pops the route.
void popCondition(WidgetTester tester) {
  Navigator.of(tester.element(find.byType(MyConditionScreen))).pop();
}

/// Plan › My Condition: every number Velomine calculates with, where each came from, what a ride suggests, and the
/// zones those numbers give.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  Future<AccountsApi> accounts() async => AccountsApi(await server.as(rider));

  Future<ProfileResponse> profile(WidgetTester tester) =>
      tester.given(() async => (await (await accounts()).getProfile())!);

  /// The rider's profile as a rider who filled it in has it; [birthYear] gives the heart-rate estimates.
  Future<void> setProfile(
    WidgetTester tester, {
    int? ftpW,
    double? weightKg,
    int? birthYear,
  }) => tester.given(
    () async => (await accounts()).updateProfile(
      UpdateProfileRequest(
        displayName: 'Ada',
        ftpW: ftpW,
        weightKg: weightKg,
        birthYear: birthYear,
        timeZone: null,
        firstDayOfWeek: 'monday',
      ),
    ),
  );

  Future<void> heartRate(WidgetTester tester, String kind, int bpm) =>
      tester.given(
        () async => (await accounts()).setHeartRate(
          kind,
          SetHeartRateRequest(bpm: bpm),
        ),
      );

  /// The Plan's My Condition page, pushed over the shell as a rider's own links open it, so leaving it pops a route.
  Future<void> openCondition(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    GoRouter.of(tester.element(find.byType(HomeShell))).push('/condition');
    await settle(tester);
  }

  String field(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  String? hint(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).decoration!.hintText;

  String note(WidgetTester tester, String key) =>
      tester.widget<SourceNote>(find.byKey(Key(key))).text;

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  /// What the app wrote to [path]: every request to it but the reads.
  Iterable<String> sent(String path) => server.client.requests.where(
    (r) => !r.startsWith('GET ') && r.endsWith(path),
  );

  /// Three days ago, 25 minutes at 280 W: the ride suggests 95 % of its best 20 minutes, 266 W.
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

  /// A ride late on 12 November UTC, early on the 13th at its +01:00, whose heart rate of 192 is above the 183
  /// estimate: the server takes it as the measured maximum.
  Future<String> measuringRide(WidgetTester tester) async {
    await tester.given(
      () async => (await accounts()).updateProfile(
        UpdateProfileRequest(
          displayName: 'Ada',
          ftpW: null,
          weightKg: null,
          birthYear: 1990,
          timeZone: 'Europe/Rome',
          firstDayOfWeek: 'monday',
        ),
      ),
    );
    return tester.given(
      () async => (await server.upload(
        rider,
        file: gpxRide(
          start: DateTime.utc(2026, 11, 12, 23, 30),
          heartRate: (_) => 192,
        ),
      )).id,
    );
  }

  testWidgets(
    'MyConditionScreen_ShouldSuggestAddingWeight_WhenRidesHaveNoPowerAndNoWeight',
    (tester) async {
      await tester.given(() => server.upload(rider));
      await openCondition(tester);

      expect(
        find.text(
          'Add your weight to estimate watts on activities without a power meter.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldOpenTheRide_WhenAMeasuredMaximumIsTapped',
    (tester) async {
      await measuringRide(tester);
      await openCondition(tester);

      expect(field(tester, 'condition-max-hr'), '192');
      // The ride's own local date, not the UTC one.
      expect(
        find.text(
          'Measured on your activity of ${DateFormat.yMMMd().format(DateTime(2026, 11, 13))}',
        ),
        findsOneWidget,
      );
      await tapAndSettle(
        tester,
        find.byKey(const Key('condition-max-hr-source')),
      );
      expect(find.byType(RideDetailScreen), findsOneWidget);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldShowNoLink_WhenTheMeasuringRideWasDeleted',
    (tester) async {
      final id = await measuringRide(tester);
      await tester.given(
        () async => RidesApi(await server.as(rider)).deleteRide(id),
      );
      await openCondition(tester);

      expect(find.text('Measured on an activity you deleted'), findsOneWidget);
      expect(
        tester
            .widget<SourceNote>(
              find.byKey(const Key('condition-max-hr-source')),
            )
            .onTap,
        isNull,
      );
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldSaveNothing_WhenAnEstimatedFieldIsLeftUntouched',
    (tester) async {
      await setProfile(tester, birthYear: 1990);
      await openCondition(tester);

      await type(tester, 'condition-max-hr', '');
      await type(tester, 'condition-threshold-hr', '');

      expect(
        server.client.requests.where(
          (r) => !r.startsWith('GET ') && r.contains('/heart-rate'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldSaveAsManual_WhenTheRiderTypesTheEstimates',
    (tester) async {
      // At 36 both numbers are estimates, shown only as hints. Typing those very numbers makes them the rider's.
      await setProfile(tester, birthYear: DateTime.now().toUtc().year - 36);
      await openCondition(tester);

      await type(tester, 'condition-max-hr', hint(tester, 'condition-max-hr')!);
      await type(
        tester,
        'condition-threshold-hr',
        hint(tester, 'condition-threshold-hr')!,
      );

      final saved = await profile(tester);
      expect(saved.maxHeartRate, 183);
      expect(saved.maxHeartRateSource.value, 'manual');
      expect(saved.thresholdHeartRate.value, 163);
      expect(saved.thresholdHeartRateSource.value, 'manual');
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldGoBackToTheEstimate_WhenATypedValueIsEmptied',
    (tester) async {
      await heartRate(tester, 'max', 195);
      await openCondition(tester);

      expect(field(tester, 'condition-max-hr'), '195');
      await type(tester, 'condition-max-hr', '');

      expect(sent('/accounts/me/heart-rate/max'), [
        'DELETE /api/v1/accounts/me/heart-rate/max',
      ]);
      // No year of birth, so no estimate to go back to.
      expect((await profile(tester)).maxHeartRate, isNull);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldSayTheThresholdIsAboveTheMaximum_WhenTheMaximumWasLowered',
    (tester) async {
      await heartRate(tester, 'threshold', 170);
      await heartRate(tester, 'max', 150);
      await openCondition(tester);

      expect(
        tester
            .widget<SourceNote>(
              find.byKey(const Key('condition-threshold-hr-above-max')),
            )
            .text,
        'Above the maximum in use (150 bpm). Your zones still follow the maximum.',
      );
    },
  );

  testWidgets('MyConditionScreen_ShouldSaveTheHeartRate_WhenFocusLeavesIt', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(
      find.byKey(const Key('condition-threshold-hr')),
      '170',
    );
    await tapAndSettle(tester, find.byKey(const Key('condition-ftp')));

    expect((await profile(tester)).thresholdHeartRate.value, 170);
  });

  testWidgets('MyConditionScreen_ShouldSaveTheHeartRate_WhenLeftWhileTyping', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(find.byKey(const Key('condition-max-hr')), '190');
    popCondition(tester);
    await settle(tester);

    expect((await profile(tester)).maxHeartRate, 190);
  });

  testWidgets(
    'MyConditionScreen_ShouldShowAndSendPounds_WhenUnitsAreImperial',
    (tester) async {
      await tester.given(
        () async =>
            (await accounts()).setMyUnits(SetMyUnitsRequest(units: 'imperial')),
      );
      await setProfile(tester, weightKg: 64.5);
      await openCondition(tester);

      // 64.5 kg ÷ 0.45359237 = 142.198 lb, shown to a tenth.
      expect(field(tester, 'condition-weight'), '142.2');
      await type(tester, 'condition-weight', '150');

      // 150 lb × 0.45359237 = 68.039 kg, which the server keeps to a tenth.
      expect((await profile(tester)).weightKg, 68.0);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldAcceptTheLightestWeight_WhenUnitsAreImperial',
    (tester) async {
      await tester.given(
        () async =>
            (await accounts()).setMyUnits(SetMyUnitsRequest(units: 'imperial')),
      );
      await openCondition(tester);

      // 44 lb is 19.958 kg, which rounds to the server's lightest, 20.0 kg. It must not be refused.
      await type(tester, 'condition-weight', '44');

      expect((await profile(tester)).weightKg, 20.0);
    },
  );

  testWidgets('MyConditionScreen_ShouldSendNothing_WhenAValueIsInvalid', (
    tester,
  ) async {
    await openCondition(tester);

    await type(tester, 'condition-ftp', '1500');
    expect(find.text('FTP is 30 to 1000 watts.'), findsOneWidget);
    // Nor on the way out.
    popCondition(tester);
    await settle(tester);

    expect(sent('/accounts/me/profile'), isEmpty);
  });

  testWidgets('MyConditionScreen_ShouldSendNothing_WhenValuesAreUnchanged', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 250, weightKg: 64.5);
    await openCondition(tester);

    // Tapping through every field, the way a rider looks at them, and going back writes nothing.
    await tester.tap(find.byKey(const Key('condition-ftp')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.byKey(const Key('condition-weight')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await tester.tap(find.byKey(const Key('condition-ftp')));
    popCondition(tester);
    await settle(tester);

    expect(sent('/accounts/me/profile'), isEmpty);
  });

  testWidgets(
    'MyConditionScreen_ShouldShowEveryNumberWithItsSource_WhenTheRiderHasThem',
    (tester) async {
      // Born 1994: Tanaka's 208 − 0.7 × age, the age being this year's number minus 1994, rounded.
      final age = DateTime.now().year - 1994;
      final estimate = (208 - 0.7 * age).round();
      await setProfile(tester, ftpW: 255, weightKg: 71, birthYear: 1994);
      await heartRate(tester, 'threshold', 168);
      await openCondition(tester);

      expect(find.text('My Condition'), findsWidgets);
      expect(field(tester, 'condition-ftp'), '255');
      // 255 W ÷ 71 kg = 3.59, so 3.6, before where the FTP came from.
      expect(
        note(tester, 'condition-ftp-source'),
        startsWith('3.6 W/kg at 71.0 kg · Set by you on '),
      );
      expect(find.text('History'), findsOneWidget);
      expect(field(tester, 'condition-weight'), '71.0');
      expect(field(tester, 'condition-birth-year'), '1994');
      expect(find.text('Used to estimate maximum heart rate'), findsOneWidget);
      // An estimate is the field's hint, not its value; a typed threshold is the value.
      expect(field(tester, 'condition-max-hr'), '');
      expect(hint(tester, 'condition-max-hr'), '$estimate');
      expect(
        note(tester, 'condition-max-hr-source'),
        'Estimated from your age: $estimate',
      );
      expect(field(tester, 'condition-threshold-hr'), '168');
      expect(
        note(tester, 'condition-threshold-hr-source'),
        startsWith('Set by you on '),
      );
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldListPowerAndThresholdZones_WhenTheFtpIs255AndTheThreshold168',
    (tester) async {
      await setProfile(tester, ftpW: 255);
      await heartRate(tester, 'threshold', 168);
      await openCondition(tester);

      // P4 of FTP 255 W: 55 % is 140.25 → 140, 75 % 191.25 → 191, 90 % 229.5 → 230, 105 % 267.75 → 268,
      // 120 % 306, 150 % 382.5 → 383. Each zone ends where the next begins.
      expect(find.text('Power · 7 zones from FTP 255 W'), findsOneWidget);
      for (final range in [
        '< 140 W',
        '140–191 W',
        '191–230 W',
        '230–268 W',
        '268–306 W',
        '306–383 W',
        '> 383 W',
      ]) {
        expect(find.text(range), findsOneWidget, reason: range);
      }
      // H5 of threshold 168 bpm: 81 % is 136.08 → 136, 90 % 151.2 → 151, 94 % 157.92 → 158, 100 % 168.
      expect(
        find.text('Heart rate · 5 zones from threshold 168 bpm'),
        findsOneWidget,
      );
      for (final range in [
        '< 136 bpm',
        '136–151 bpm',
        '151–158 bpm',
        '158–168 bpm',
        '> 168 bpm',
      ]) {
        expect(find.text(range), findsOneWidget, reason: range);
      }
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldListZonesFromTheMaximum_WhenNoThresholdWasTypedOrMeasured',
    (tester) async {
      await heartRate(tester, 'max', 186);
      await openCondition(tester);

      // H4 of maximum 186 bpm: 60 % is 111.6 → 112, 70 % 130.2 → 130, 80 % 148.8 → 149, 90 % 167.4 → 167.
      expect(
        find.text('Heart rate · 5 zones from maximum 186 bpm'),
        findsOneWidget,
      );
      for (final range in [
        '< 112 bpm',
        '112–130 bpm',
        '130–149 bpm',
        '149–167 bpm',
        '> 167 bpm',
      ]) {
        expect(find.text(range), findsOneWidget, reason: range);
      }
      // No FTP: there are no power zones to list.
      expect(find.textContaining('zones from FTP'), findsNothing);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldLeaveTheFtpSourceEmpty_WhenThereAreRidesWithPowerButNoFtp',
    (tester) async {
      await tester.given(
        () => server.upload(rider, file: gpxRide(power: (_) => 200)),
      );
      await openCondition(tester);

      expect(
        find.text('No rides with power yet. Add your FTP if you know it.'),
        findsNothing,
      );
      expect(find.byKey(const Key('condition-ftp-source')), findsNothing);
    },
  );

  testWidgets('MyConditionScreen_ShouldInviteTheRider_WhenThereIsNothingYet', (
    tester,
  ) async {
    await openCondition(tester);

    expect(
      note(tester, 'condition-ftp-source'),
      'No rides with power yet. Add your FTP if you know it.',
    );
    // Without a strap and a year of birth neither heart rate has a number, so both say they are optional.
    expect(
      note(tester, 'condition-max-hr-source'),
      'Optional · add if you know it',
    );
    expect(
      note(tester, 'condition-threshold-hr-source'),
      'Optional · add if you know it',
    );
    expect(find.text('Zones'), findsNothing);
  });

  testWidgets('MyConditionScreen_ShouldSaveEachField_WhenTheyAreFilledIn', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 255);
    await openCondition(tester);

    await type(tester, 'condition-ftp', '265');
    // A comma is a decimal point too.
    await type(tester, 'condition-weight', '68,5');
    await type(tester, 'condition-birth-year', '1985');

    final saved = await profile(tester);
    expect(saved.ftpW, 265);
    expect(saved.weightKg, 68.5);
    expect(saved.birthYear, 1985);
    // The zones follow the new FTP without leaving the page.
    expect(find.text('Power · 7 zones from FTP 265 W'), findsOneWidget);
  });

  testWidgets('MyConditionScreen_ShouldRejectAnOutOfRangeYear_WhenSubmitted', (
    tester,
  ) async {
    await openCondition(tester);

    await type(tester, 'condition-birth-year', '1800');

    expect(
      find.text('Enter a year of birth between 1900 and ten years ago.'),
      findsOneWidget,
    );
    expect(sent('/accounts/me/profile'), isEmpty);
  });

  testWidgets(
    'MyConditionScreen_ShouldOfferTheFtpAUseWithDate_WhenARideSuggestsOne',
    (tester) async {
      await setProfile(tester, ftpW: 250);
      await hardRide(tester);
      await openCondition(tester);

      expect(
        find.textContaining('Velomine suggests 266 W from your ride on '),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('condition-ftp-use')));

      expect(find.byKey(const Key('condition-ftp-suggestion')), findsNothing);
      expect(field(tester, 'condition-ftp'), '266');
      expect((await profile(tester)).ftpW, 266);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldDropTheSuggestion_WhenTheRiderDismissesIt',
    (tester) async {
      await setProfile(tester, ftpW: 250);
      await hardRide(tester);
      await openCondition(tester);

      await tapAndSettle(
        tester,
        find.byKey(const Key('condition-ftp-dismiss')),
      );

      expect(find.byKey(const Key('condition-ftp-suggestion')), findsNothing);
      expect(
        await tester.given(
          () async => AnalyticsApi(await server.as(rider)).getFtpSuggestion(),
        ),
        isNull,
      );
      expect((await profile(tester)).ftpW, 250);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldOfferTheHeartRateAUse_WhenARideBeatTheTypedMaximum',
    (tester) async {
      await heartRate(tester, 'max', 150);
      await tester.given(
        () => server.upload(rider, file: gpxRide(heartRate: (_) => 192)),
      );
      await openCondition(tester);

      expect(
        find.textContaining('Velomine suggests 192 bpm from your ride on '),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('condition-max-hr-use')));

      expect(
        find.byKey(const Key('condition-max-hr-suggestion')),
        findsNothing,
      );
      expect(field(tester, 'condition-max-hr'), '192');
      final saved = await profile(tester);
      expect(saved.maxHeartRate, 192);
      expect(saved.maxHeartRateSource.value, 'measured');
    },
  );

  testWidgets('MyConditionScreen_ShouldOpenTheFtpHistory_WhenHistoryIsTapped', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 250);
    await openCondition(tester);

    await tapAndSettle(tester, find.text('History'));

    expect(find.byKey(const Key('ftp-history-empty')), findsOneWidget);
  });

  testWidgets(
    'MyConditionScreen_ShouldShowTheWeightInPounds_WhenUnitsAreChanged',
    (tester) async {
      await setProfile(tester, weightKg: 64.5);
      await openCondition(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MyConditionScreen)),
      );

      await tester.given(
        () => container
            .read(unitsChoiceViewModelProvider.notifier)
            .choose(Units.imperial),
      );
      await settle(tester);

      // 64.5 kg ÷ 0.45359237 = 142.198 lb, shown to a tenth.
      expect(field(tester, 'condition-weight'), '142.2');
    },
  );

  Future<PowerCurveResponse> curve(WidgetTester tester) => tester.given(
    () async =>
        (await AnalyticsApi(await server.as(rider)).getPowerCurve(days: 90))!,
  );

  /// Three days ago, 25 minutes that get easier as they go: the best 2, 5, 10 and 20 minutes differ, so there is a fit.
  Future<void> fitRide(WidgetTester tester) => tester.given(
    () => server.upload(
      rider,
      file: gpxRide(
        start: DateTime.now().toUtc().subtract(const Duration(days: 3)),
        seconds: 1500,
        power: (s) => s < 120 ? 420 : (s < 300 ? 340 : (s < 600 ? 300 : 260)),
      ),
    ),
  );

  testWidgets(
    'MyConditionScreen_ShouldSaveTheRidersOwnCriticalPower_WhenBothFieldsHoldAValue',
    (tester) async {
      await openCondition(tester);

      // One field alone is left until the other is filled: nothing is sent.
      await type(tester, 'condition-critical-power', '262');
      expect(sent('/accounts/me/critical-power'), isEmpty);
      // 24,5 kJ with a comma is 24500 J.
      await type(tester, 'condition-w-prime', '24,5');

      expect(sent('/accounts/me/critical-power'), [
        'PUT /api/v1/accounts/me/critical-power',
      ]);
      final saved = await curve(tester);
      expect(saved.riderCriticalPowerW.value, 262);
      expect(saved.riderWPrimeJ.value, 24500);
      expect(
        note(tester, 'condition-critical-power-source'),
        startsWith('Set by you on '),
      );
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldRefuseAndSendNothing_WhenAValueIsOutOfRange',
    (tester) async {
      await openCondition(tester);

      await type(tester, 'condition-critical-power', '700');
      expect(find.text('Critical power is 50 to 600 W.'), findsOneWidget);
      await type(tester, 'condition-critical-power', '');
      expect(find.text('Critical power is 50 to 600 W.'), findsNothing);
      await type(tester, 'condition-w-prime', '60');
      expect(find.text('W′ is 3 to 50 kJ.'), findsOneWidget);

      expect(sent('/accounts/me/critical-power'), isEmpty);
      expect((await curve(tester)).riderCriticalPowerW.value, isNull);
    },
  );

  testWidgets('MyConditionScreen_ShouldGoBackToTheFit_WhenBothFieldsAreEmptied', (
    tester,
  ) async {
    await fitRide(tester);
    await tester.given(
      () async => (await accounts()).setCriticalPower(
        SetCriticalPowerRequest(criticalPowerW: 262, wPrimeJ: 24500),
      ),
    );
    await openCondition(tester);

    expect(field(tester, 'condition-critical-power'), '262');
    expect(field(tester, 'condition-w-prime'), '24.5');
    // The fit is worked out by the server from the ride, so the line names whatever it answers.
    final fit = (await curve(tester)).criticalPower!;
    final fitText =
        'Leave empty to use the fit: ${fit.cpW} W · ${(fit.wPrimeJ / 1000).toStringAsFixed(1)} kJ';
    expect(note(tester, 'condition-critical-power-source'), endsWith(fitText));
    expect(
      note(tester, 'condition-critical-power-source'),
      startsWith('Set by you on '),
    );

    await type(tester, 'condition-critical-power', '');
    expect(sent('/accounts/me/critical-power'), isEmpty);
    await type(tester, 'condition-w-prime', '');

    expect(sent('/accounts/me/critical-power'), [
      'DELETE /api/v1/accounts/me/critical-power',
    ]);
    expect((await curve(tester)).riderCriticalPowerW.value, isNull);
    expect(note(tester, 'condition-critical-power-source'), fitText);
  });
}
