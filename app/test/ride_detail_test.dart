import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/core/widgets/kit_switch.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// A trainer's TCX file: no positions, [laps] laps of [lapSeconds] one-second points at 8 m/s and 200 W, the distance
/// from the wheel.
Uint8List tcxRide({int laps = 2, int lapSeconds = 600}) {
  final start = DateTime.utc(2026, 11, 2, 7);
  final body = StringBuffer();
  for (var lap = 0; lap < laps; lap++) {
    final from = start.add(Duration(seconds: lap * lapSeconds));
    body.write(
      '<Lap StartTime="${from.toIso8601String()}">'
      '<TotalTimeSeconds>$lapSeconds</TotalTimeSeconds><Track>',
    );
    final last = lap == laps - 1
        ? (lap + 1) * lapSeconds
        : (lap + 1) * lapSeconds - 1;
    for (var i = lap * lapSeconds; i <= last; i++) {
      body.write(
        '<Trackpoint><Time>${start.add(Duration(seconds: i)).toIso8601String()}</Time>'
        '<DistanceMeters>${i * 8}</DistanceMeters>'
        '<Extensions><TPX><Watts>200</Watts></TPX></Extensions></Trackpoint>',
      );
    }
    body.write('</Track></Lap>');
  }
  return Uint8List.fromList(
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8"?><TrainingCenterDatabase><Activities>'
      '<Activity Sport="Biking"><Id>${start.toIso8601String()}</Id>$body</Activity>'
      '</Activities></TrainingCenterDatabase>',
    ),
  );
}

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<ApiClient> api() => server.as(rider);

  Future<RideResponse> upload(
    WidgetTester tester, {
    Uint8List? file,
    String name = 'morning.gpx',
  }) => tester.given(() => server.upload(rider, file: file, name: name));

  /// 5401 one-second points 8 m apart at 190 W and 148 bpm: 43.2 km in 1 h 30 min at 28.8 km/h.
  Future<RideResponse> longRide(WidgetTester tester) => upload(
    tester,
    file: gpxRide(seconds: 5401, power: (_) => 190, heartRate: (_) => 148),
  );

  Future<void> setProfile(
    WidgetTester tester, {
    int? ftpW,
    double? weightKg,
    int? birthYear,
  }) => tester.given(
    () async => AccountsApi(await api()).updateProfile(
      UpdateProfileRequest(
        displayName: rider.name,
        ftpW: ftpW,
        weightKg: weightKg,
        birthYear: birthYear,
        timeZone: 'Europe/Rome',
        firstDayOfWeek: 'monday',
      ),
    ),
  );

  Future<void> heartRate(WidgetTester tester, String kind, int bpm) =>
      tester.given(
        () async =>
            AccountsApi(await api())
                .setHeartRate(kind, SetHeartRateRequest(bpm: bpm)),
      );

  Future<RideResponse> rideNow(WidgetTester tester, String id) =>
      tester.given(() async => (await RidesApi(await api()).getRide(id))!);

  /// The rides list, then the ride.
  Future<void> open(
    WidgetTester tester,
    String id, {
    Size size = const Size(1000, 2800),
    LinkOpener? openLink,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider, openLink: openLink);
    await goTo(tester, '/home/activities');
    await tapAndSettle(tester, find.byKey(Key('ride-$id')));
  }

  void expectStat(String id, String value) => expect(
    find.descendant(
      of: find.byKey(Key('stat-$id')),
      matching: find.text(value),
    ),
    findsOneWidget,
    reason: id,
  );

  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  /// Opens "Show all details" when the page folds them, so the technical parts are on it.
  Future<void> showAllDetails(WidgetTester tester) async {
    await scrollTo(tester, find.byKey(const Key('more-details')));
    await tapAndSettle(tester, find.byKey(const Key('more-details')));
  }

  Future<void> openMenuItem(WidgetTester tester, String item) async {
    await tapAndSettle(tester, find.byKey(const Key('ride-actions')));
    await tester.tap(find.byKey(Key(item)));
    // The sheet or dialog opens from the menu's callback, after the menu has closed.
    await settle(tester);
    await settle(tester);
  }

  FilledButton saveButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(FilledButton),
          matchRoot: true,
        ),
      );

  int sent(String request) =>
      server.client.requests.where((r) => r == request).length;

  testWidgets(
    'RideDetailScreen_ShouldShowNumbersRouteAndCharts_WhenRideIsOpened',
    (tester) async {
      final ride = await longRide(tester);
      await open(tester, ride.id);

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      expect(find.byType(TileLayer), findsOneWidget);
      expectStat('distance', '43.2 km');
      expectStat('moving-time', '1 h 30 min');
      expectStat('average-speed', '28.8 km/h');
      // Steady power: its 30-second averages are all 190, so NP is 190 too.
      expectStat('average-power', '190 W');
      expectStat('normalized-power', '190 W');
      expectStat('average-heart-rate', '148 bpm');
      for (final chart in ['speed', 'power', 'heartrate']) {
        expect(find.byKey(Key('chart-$chart')), findsOneWidget, reason: chart);
      }
      // The file has no cadence, and no estimate where power was measured.
      expect(find.byKey(const Key('chart-cadence')), findsNothing);
      expect(find.byKey(const Key('chart-estimatedpower')), findsNothing);
      // Nobody else has opened it.
      await scrollTo(tester, find.byKey(const Key('ride-views-empty')));
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheValuesAtThatMoment_WhenAChartIsTouched',
    (tester) async {
      final ride = await longRide(tester);
      await open(tester, ride.id);
      final readout = find.byKey(const Key('readout-power'));
      expect(tester.widget<AppText>(readout).data, contains('avg'));

      final chart = find.byKey(const Key('chart-power'));
      await tester.ensureVisible(chart);
      await settle(tester);
      final box = tester.getRect(chart);
      await tester.tapAt(box.center);
      await settle(tester);

      // Somewhere in the middle of the ride: where exactly depends on the pixel.
      expect(
        tester.widget<AppText>(find.byKey(const Key('moment'))).data,
        matches(RegExp(r'^At \d+:\d\d(:\d\d)? · \d+\.\d km$')),
      );
      // The sample's own values, not the ride's averages.
      expect(tester.widget<AppText>(readout).data, '190 W');
      expect(
        tester.widget<AppText>(find.byKey(const Key('readout-heartrate'))).data,
        '148 bpm',
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldSayTheReserveIsBigger_WhenTheRideNeededMoreThanWPrime',
    (tester) async {
      // Bests of 417, 317, 283 and 267 W over 2, 5, 10 and 20 minutes fit CP 250 W and W′ 20,037 J (P7).
      final now = DateTime.now().toUtc();
      for (final (day, seconds, watts) in [
        (5, 120, 417),
        (4, 300, 317),
        (3, 600, 283),
        (2, 1200, 267),
      ]) {
        await upload(
          tester,
          file: gpxRide(
            start: now.subtract(Duration(days: day)),
            seconds: seconds + 1,
            power: (_) => watts,
          ),
        );
      }
      // 200 s at 400 W is 150 J a second above CP: 30,000 J, more than the 20,037 J the fit allows.
      final hard = await upload(
        tester,
        file: gpxRide(
          start: now.subtract(const Duration(days: 1)),
          seconds: 201,
          power: (_) => 400,
        ),
      );

      await open(tester, hard.id);
      await showAllDetails(tester);

      expect(
        find.text(
          'This activity was harder than your estimated reserve above critical '
          'power (W′ 20.0 kJ), so your real reserve is probably bigger.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wprime-lowest')), findsNothing);
    },
  );

  testWidgets('RideDetailScreen_ShouldShowZonesAndLoad_WhenProfileHasThem', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 200);
    await heartRate(tester, 'max', 190);
    final ride = await longRide(tester);
    await open(tester, ride.id);
    await showAllDetails(tester);

    // IF = 190 / 200 = 0.95. TSS = 5400 s × 190 W × 0.95 / (200 W × 3600) × 100 = 135.4.
    expectStat('intensity', '0.95');
    expectStat('tss', '135');
    // 148 / 190 = 78 % of the maximum is zone 3: TRIMP = 5400 s × 3 / 60 = 270.
    expectStat('trimp', '270');
    // TSS comes first among the effort scores.
    expectStat('effort-score', '135');
    expect(find.text('From your power'), findsOneWidget);

    await scrollTo(tester, find.byKey(const Key('zone-switch')));
    expect(find.text('Heart rate zones'), findsWidgets);
    expect(
      find.text('Zones from your maximum heart rate (190 bpm)'),
      findsOneWidget,
    );
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('zone-switch')),
        matching: find.text('Power'),
      ),
    );
    expect(find.text('Power zones'), findsWidgets);
    expect(find.text('Heart rate zones'), findsNothing);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowTheEstimate_WhenTheRideHasNoPowerMeter',
    (tester) async {
      await setProfile(tester, weightKg: 70);
      final ride = await upload(tester);
      await open(tester, ride.id);

      // Always said as an estimate, with what it was made from: the number is the server's.
      expect(ride.estimatedAvgPowerW.value, isNotNull);
      expectStat(
        'estimated-average-power',
        '${ride.estimatedAvgPowerW.value} W',
      );
      expect(find.byKey(const Key('estimated-power-source')), findsOneWidget);
      expect(find.byKey(const Key('chart-estimatedpower')), findsOneWidget);
      expect(find.byKey(const Key('chart-power')), findsNothing);
      // No power and no heart rate: the effort score falls back to the estimate.
      expect(find.text('From estimated watts'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldSayTheEffortCameFromTheFeel_WhenTheRiderRatedTheRide',
    (tester) async {
      final ride = await upload(tester);
      await tester.given(() async {
        final client = await api();
        await WellbeingApi(client)
            .giveWellbeingConsent(WellbeingConsentRequest(accepted: true));
        await RidesApi(client)
            .wellbeingSaveRideFeel(ride.id, SaveRideFeelRequest(rpe: 7));
      });
      await open(tester, ride.id);

      // 599 s at RPE 7: 599 / 3600 h × (7 / 7)² × 100 = 16.6.
      expectStat('effort-score', '17');
      expect(find.text('From how hard it felt'), findsOneWidget);
    },
  );

  testWidgets('RouteMap_ShouldHideHeartRateLegend_WhenTheToggleIsUnchecked', (
    tester,
  ) async {
    final ride = await upload(tester, file: gpxRide(heartRate: (_) => 148));
    await open(tester, ride.id);
    final toggle = find.byKey(const Key('heart-rate-map-toggle'));
    expect(find.byKey(const Key('heart-rate-legend')), findsOneWidget);

    await scrollTo(tester, toggle);
    await tapAndSettle(tester, toggle);

    expect(find.byKey(const Key('heart-rate-legend')), findsNothing);
    expect(tester.widget<KitCheckboxListTile>(toggle).value, isFalse);
  });

  testWidgets(
    'RouteMap_ShouldShowNoHeartRateToggle_WhenTheRideHasNoHeartRate',
    (tester) async {
      final ride = await upload(tester);
      await open(tester, ride.id);

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      expect(find.byKey(const Key('heart-rate-map-toggle')), findsNothing);
      expect(find.byKey(const Key('heart-rate-legend')), findsNothing);
    },
  );

  testWidgets('RouteMap_ShouldOpenFullScreenAndClose_WhenTheMapIsTapped', (
    tester,
  ) async {
    final ride = await upload(tester);
    await open(tester, ride.id);
    final map = find.byKey(const Key('route-map-open'));
    await tester.ensureVisible(map);
    await settle(tester);

    await tapAndSettle(tester, map);
    expect(find.byKey(const Key('full-route-map')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('full-map-close')));
    expect(find.byKey(const Key('full-route-map')), findsNothing);
  });

  testWidgets(
    'RouteMap_ShouldDrawTheLineWithoutTilesAndSayWhy_WhenTheRideIsVirtual',
    (tester) async {
      final ride = await upload(tester);
      await tester.given(
        () async => RidesApi(await api()).setRideType(
          ride.id,
          SetRideTypeRequest(environment: const Optional.present('virtual')),
        ),
      );
      await open(tester, ride.id);

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      expect(find.byKey(const Key('map-virtual-caption')), findsOneWidget);
      expect(find.byType(TileLayer), findsNothing);
    },
  );

  testWidgets('RideDetailScreen_ShouldShowChartsAndNoMap_WhenRideHasNoGps', (
    tester,
  ) async {
    final ride = await upload(tester, file: tcxRide(), name: 'trainer.tcx');
    await open(tester, ride.id);

    expect(find.byKey(const Key('route-map')), findsNothing);
    expect(find.byKey(const Key('map-facts')), findsNothing);
    // 1200 s at 8 m/s from the wheel.
    expectStat('distance', '9.6 km');
    expect(find.byKey(const Key('chart-power')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldShowLapsAndSelectOne_WhenItHasThem', (
    tester,
  ) async {
    final ride = await upload(tester, file: tcxRide(), name: 'trainer.tcx');
    await open(tester, ride.id);

    expect(find.byKey(const Key('laps')), findsOneWidget);
    expect(find.byKey(const Key('lap-1')), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('lap-2')));
    await tapAndSettle(tester, find.byKey(const Key('lap-2')));

    expect(find.byKey(const Key('lap-2-selected')), findsOneWidget);
    expect(find.byKey(const Key('lap-1')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldExplainAndHideCharts_WhenReadFailed', (
    tester,
  ) async {
    final run = utf8
        .decode(gpxRide())
        .replaceFirst('<type>cycling</type>', '<type>running</type>');
    final ride = await upload(tester, file: utf8.encode(run), name: 'run.gpx');
    await open(tester, ride.id);

    expect(find.text('This is not a cycling activity.'), findsOneWidget);
    expect(find.byKey(const Key('route-map')), findsNothing);
    expect(find.byKey(const Key('ride-charts')), findsNothing);
    expect(sent('GET /api/v1/rides/${ride.id}/streams'), 0);
  });

  testWidgets('RideDetailScreen_ShouldReportNotFound_WhenRideIsMissing', (
    tester,
  ) async {
    await startApp(tester, server, as: rider);
    await goTo(tester, '/rides/0b9c3a52-1d7e-4f0a-9d2c-5e8f6a4b3c21');

    expect(find.byKey(const Key('not-found')), findsOneWidget);
    expect(find.byKey(const Key('ride-actions')), findsNothing);
  });

  testWidgets('RideDetailScreen_ShouldAskAndDelete_WhenTapped', (tester) async {
    final ride = await upload(tester);
    await open(tester, ride.id);

    await openMenuItem(tester, 'delete');
    expect(find.text('Delete activity?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Cancel'));
    expect(sent('DELETE /api/v1/rides/${ride.id}'), 0);
    expect(find.byKey(const Key('ride-actions')), findsOneWidget);

    await openMenuItem(tester, 'delete');
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete')));

    expect(find.byKey(Key('ride-${ride.id}')), findsNothing);
    expect(find.byKey(const Key('no-rides')), findsOneWidget);
    final left = await tester.given(
      () async => (await RidesApi(await api()).listRides())!.rides,
    );
    expect(left, isEmpty);
  });

  group('feel', () {
    Future<RideResponse> rideWithConsent(WidgetTester tester) async {
      await tester.given(
        () async =>
            WellbeingApi(await api())
                .giveWellbeingConsent(WellbeingConsentRequest(accepted: true)),
      );
      return upload(tester);
    }

    Future<RideFeelResponse> feel(WidgetTester tester, String id) =>
        tester.given(
          () async => (await RidesApi(await api()).wellbeingGetRideFeel(id))!,
        );

    Future<void> showFeel(WidgetTester tester) async {
      await scrollTo(tester, find.byKey(const Key('ride-feel-card')));
      // The card is compact until the rider chooses to log effort.
      final toggle = find.byKey(const Key('ride-feel-toggle'));
      if (toggle.evaluate().isNotEmpty) await tapAndSettle(tester, toggle);
    }

    /// Leaves the notes field, which saves them when they changed.
    Future<void> leaveNotes(WidgetTester tester) async {
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester);
    }

    testWidgets('RideDetailScreen_ShouldSaveRpe_WhenAChipIsTapped', (
      tester,
    ) async {
      final ride = await rideWithConsent(tester);
      await open(tester, ride.id);
      await scrollTo(tester, find.byKey(const Key('ride-feel-card')));
      expect(find.textContaining('Not rated'), findsOneWidget);
      expect(find.byKey(const Key('ride-feel-7')), findsNothing);

      await showFeel(tester);
      await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));

      final saved = await feel(tester, ride.id);
      expect((saved.rpe, saved.notes), (7, null));
    });

    testWidgets('RideDetailScreen_ShouldSaveNotesOnBlur_WhenTheNotesChange', (
      tester,
    ) async {
      final ride = await rideWithConsent(tester);
      await open(tester, ride.id);
      await showFeel(tester);
      await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));

      await tester.enterText(
        find.byKey(const Key('ride-feel-notes')),
        'Felt strong',
      );
      await leaveNotes(tester);

      final saved = await feel(tester, ride.id);
      expect((saved.rpe, saved.notes), (7, 'Felt strong'));
    });

    testWidgets(
      'RideDetailScreen_ShouldSaveTheNotes_WhenTheRiderGoesBackWhileTyping',
      (tester) async {
        final ride = await rideWithConsent(tester);
        await open(tester, ride.id);
        await showFeel(tester);
        await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));
        await tester.enterText(
          find.byKey(const Key('ride-feel-notes')),
          'Left early',
        );

        await tapAndSettle(tester, find.byType(BackButton));

        final saved = await feel(tester, ride.id);
        expect((saved.rpe, saved.notes), (7, 'Left early'));
      },
    );

    testWidgets('RideDetailScreen_ShouldSendNothing_WhenNothingChanged', (
      tester,
    ) async {
      final ride = await rideWithConsent(tester);
      await open(tester, ride.id);
      await showFeel(tester);
      await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));

      await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));
      await leaveNotes(tester);

      expect(sent('PUT /api/v1/rides/${ride.id}/feel'), 1);
      expect(sent('DELETE /api/v1/rides/${ride.id}/feel'), 0);
    });

    testWidgets('RideDetailScreen_ShouldSendNothing_WhenNoRpeIsChosen', (
      tester,
    ) async {
      final ride = await rideWithConsent(tester);
      await open(tester, ride.id);
      await showFeel(tester);

      await tester.enterText(
        find.byKey(const Key('ride-feel-notes')),
        'Felt strong',
      );
      await leaveNotes(tester);

      expect(sent('PUT /api/v1/rides/${ride.id}/feel'), 0);
      expect((await feel(tester, ride.id)).rpe, isNull);
    });

    testWidgets('RideDetailScreen_ShouldKeepTheChoice_WhenTheSaveFails', (
      tester,
    ) async {
      final ride = await rideWithConsent(tester);
      await open(tester, ride.id);
      await showFeel(tester);
      server.client.broken.add('/api/v1/rides/${ride.id}/feel');

      await tapAndSettle(tester, find.byKey(const Key('ride-feel-7')));

      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('ride-feel-7')))
            .selected,
        isTrue,
      );
      // The typing stays on screen, and leaving the field tries again.
      await tester.enterText(
        find.byKey(const Key('ride-feel-notes')),
        'Felt strong',
      );
      await leaveNotes(tester);
      expect(
        find.descendant(
          of: find.byKey(const Key('ride-feel-notes')),
          matching: find.text('Felt strong'),
        ),
        findsOneWidget,
      );
      expect(sent('PUT /api/v1/rides/${ride.id}/feel'), 2);
      server.client.broken.clear();
      expect((await feel(tester, ride.id)).rpe, isNull);
    });

    testWidgets(
      'RideDetailScreen_ShouldShowOnlyTheConsentPrompt_WhenConsentIsMissing',
      (tester) async {
        final ride = await upload(tester);
        await open(tester, ride.id);
        await showFeel(tester);

        expect(
          find.text(
            'Set up wellbeing in Progress to add how an activity felt.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('ride-feel-7')), findsNothing);
      },
    );
  });

  testWidgets('RideTypeSheet_ShouldSaveTheSurface_OnceAChoiceChanged', (
    tester,
  ) async {
    final ride = await upload(tester);
    await open(tester, ride.id);
    await openMenuItem(tester, 'edit-ride-type');
    expect(saveButton(tester, 'ride-type-save').onPressed, isNull);

    await tapAndSettle(tester, find.byKey(const Key('ride-type-discipline')));
    await tapAndSettle(tester, find.text('Gravel').last);
    expect(saveButton(tester, 'ride-type-save').onPressed, isNotNull);
    await tapAndSettle(tester, find.byKey(const Key('ride-type-save')));

    expect((await rideNow(tester, ride.id)).discipline, 'gravel');
    // The surface is a chip under the title, and it opens the same sheet.
    final chip = find.byKey(const Key('ride-type-discipline-gravel'));
    expect(chip, findsOneWidget);
    await tapAndSettle(tester, chip);
    expect(find.byKey(const Key('ride-type-save')), findsOneWidget);
  });

  testWidgets(
    'RideTextSheet_ShouldSaveTheTitleAndDescription_OnceTheTextChanged',
    (tester) async {
      // The GPX's own track name is the ride's title until the rider writes one.
      final ride = await upload(tester);
      await open(tester, ride.id);
      await openMenuItem(tester, 'edit-ride-text');
      final title = find.byKey(const Key('ride-title-field'));
      expect(saveButton(tester, 'ride-text-save').onPressed, isNull);

      await tester.enterText(title, 'Dawn patrol');
      await settle(tester);
      expect(saveButton(tester, 'ride-text-save').onPressed, isNotNull);
      await tester.enterText(title, 'Morning ride');
      await settle(tester);
      expect(saveButton(tester, 'ride-text-save').onPressed, isNull);

      await tester.enterText(title, 'Dawn patrol');
      await tester.enterText(
        find.byKey(const Key('ride-description-field')),
        'Cold start',
      );
      await settle(tester);
      await tapAndSettle(tester, find.byKey(const Key('ride-text-save')));

      final saved = await rideNow(tester, ride.id);
      expect((saved.title, saved.description), ('Dawn patrol', 'Cold start'));
      expect(find.text('Cold start'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('map-facts')),
          matching: find.text('Dawn patrol'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('RideDetailScreen_ShouldListWhoLooked_WhenACoachOpenedTheRide', (
    tester,
  ) async {
    final ride = await upload(tester);
    await tester.given(() async {
      final coach = await server.add('coach@example.com', name: 'Owner Rina');
      final club = await server.club(coach, members: [rider]);
      await SharingApi(await api()).updateSharing(
        UpdateSharingRequest(
          rides: 'coaches',
          analytics: 'none',
          routes: 'none',
          wellbeing: 'none',
        ),
      );
      await ClubsApi(await server.as(coach))
          .coachGetCoachRide(club.id, rider.id, ride.id);
    });
    await open(tester, ride.id);

    await scrollTo(tester, find.byKey(const Key('ride-views')));
    expect(find.textContaining('Seen by Owner Rina'), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowTheMeasuredMaximumOnlyOnItsRide_WhenALaterRideRaisedIt',
    (tester) async {
      // Born in 1990: the estimate is 208 − 0.7 × 36 = 183, so the first ride's 192 replaces it, and the second's 195
      // replaces that.
      await setProfile(tester, birthYear: 1990);
      final first = await upload(tester, file: gpxRide(heartRate: (_) => 192));
      final second = await upload(
        tester,
        file: gpxRide(
          start: DateTime.utc(2026, 11, 3, 7),
          heartRate: (_) => 195,
        ),
      );
      await open(tester, first.id);
      expect(find.byKey(const Key('heart-rate-note-max')), findsNothing);

      await tapAndSettle(tester, find.byType(BackButton));
      await tapAndSettle(tester, find.byKey(Key('ride-${second.id}')));

      expect(
        find.text('New maximum heart rate: 195 bpm. Your zones now use it.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldNotSayZonesChanged_WhenANewMaxIsMeasuredAndZonesComeFromTheThreshold',
    (tester) async {
      // A threshold the rider typed: zones come from it, so a new maximum does not move them.
      await setProfile(tester, birthYear: 1990);
      await heartRate(tester, 'threshold', 165);
      final ride = await upload(tester, file: gpxRide(heartRate: (_) => 192));
      await open(tester, ride.id);

      expect(find.text('New maximum heart rate: 192 bpm.'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheMeasuredThreshold_WhenTheRideHadAThirtyMinuteEffort',
    (tester) async {
      // Born in 1990: the maximum is the estimate, 183. Thirty minutes at a steady 165 bpm, two hours ago, is a
      // threshold test: the last 20 of them average 165, below the maximum, and replace the estimated threshold.
      await setProfile(tester, birthYear: 1990);
      final ride = await upload(
        tester,
        file: gpxRide(
          start: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
          seconds: 1801,
          heartRate: (_) => 165,
        ),
      );
      await open(tester, ride.id);

      expect(
        find.text('New threshold heart rate: 165 bpm. Your zones now use it.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('heart-rate-note-max')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldChartTheWPrimeBalanceInKj_WhenTheRiderHasAFit',
    (tester) async {
      // Two minutes at 417 W, then 250 W: the 2, 5, 10 and 20-minute bests are 417, 317, 283 and 267 W, which fit
      // P = CP + W′/t with CP = 250 W and W′ = 20 037 J. A later ride spends one minute at 417 W: 60 × (417 − 250) =
      // 10 020 J of it, so its lowest balance is 10 017 J.
      final now = DateTime.now().toUtc();
      await upload(
        tester,
        file: gpxRide(
          start: now.subtract(const Duration(days: 3)),
          seconds: 1201,
          power: (i) => i < 120 ? 417 : 250,
        ),
      );
      final ride = await upload(
        tester,
        file: gpxRide(
          start: now.subtract(const Duration(days: 1)),
          seconds: 601,
          power: (i) => i < 60 ? 417 : 250,
        ),
      );
      await open(tester, ride.id);
      await showAllDetails(tester);

      await scrollTo(tester, find.byKey(const Key('chart-wprime')));
      expect(find.text('Lowest W′ balance 10.0 kJ of 20.0 kJ'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldSuggestAnFtpAndUseIt_WhenTheRideHasA20MinuteEffort',
    (tester) async {
      await setProfile(tester, ftpW: 200);
      // Twenty minutes at 280 W, two hours ago: 95 % of 280 W is 266 W, more than 3 % above 200 W.
      final ride = await upload(
        tester,
        file: gpxRide(
          start: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
          seconds: 1201,
          power: (_) => 280,
        ),
      );
      await open(tester, ride.id);

      // Measured on this ride, as one line with Use: 95 % of the best 20 minutes (280 W) is 266 W.
      expect(find.text('New FTP 266 W'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('ftp-suggestion-use')));

      final profile = await tester.given(
        () async => (await AccountsApi(await api()).getProfile())!,
      );
      expect(profile.ftpW, 266);
      expect(find.byKey(const Key('ftp-suggestion')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldFoldTheTechnicalNumbersAndKeepThemOpen_WhenShowAllDetailsIsTapped',
    (tester) async {
      await setProfile(tester, ftpW: 200);
      await heartRate(tester, 'max', 190);
      final first = await longRide(tester);
      final second = await upload(
        tester,
        file: gpxRide(
          start: DateTime.utc(2026, 11, 3, 7),
          seconds: 5401,
          power: (_) => 190,
          heartRate: (_) => 148,
        ),
      );
      final store = MemoryDetailsOpenStore();
      tester.view.physicalSize = const Size(1000, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: rider, detailsOpenStore: store);
      await goTo(tester, '/home/activities');
      await tapAndSettle(tester, find.byKey(Key('ride-${first.id}')));

      // Training load, decoupling and efficiency start folded; the plain numbers do not.
      expect(find.byKey(const Key('stat-tss')), findsOneWidget);
      expect(find.byKey(const Key('stat-trimp')), findsNothing);
      expect(find.byKey(const Key('ride-numbers-technical')), findsNothing);
      expect(find.text('Show all details'), findsOneWidget);

      await scrollTo(tester, find.byKey(const Key('more-details')));
      await tapAndSettle(tester, find.byKey(const Key('more-details')));

      expectStat('trimp', '270');
      expect(find.text('Hide details'), findsOneWidget);
      // TRIMP is Edwards': the minutes in each heart-rate zone, weighted 1 to 5.
      expect(find.textContaining("Edwards'"), findsOneWidget);
      expect(store.open, isTrue);

      // Once opened they stay open on the next activity.
      await goTo(tester, '/home/activities');
      await tapAndSettle(tester, find.byKey(Key('ride-${second.id}')));
      expect(find.byKey(const Key('stat-trimp')), findsOneWidget);

      await scrollTo(tester, find.byKey(const Key('more-details')));
      await tapAndSettle(tester, find.byKey(const Key('more-details')));
      expect(find.byKey(const Key('stat-trimp')), findsNothing);
      expect(store.open, isFalse);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOpenTheDetails_WhenTheDeviceRemembersThem',
    (tester) async {
      await setProfile(tester, ftpW: 200);
      await heartRate(tester, 'max', 190);
      final ride = await longRide(tester);
      tester.view.physicalSize = const Size(1000, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(
        tester,
        server,
        as: rider,
        detailsOpenStore: MemoryDetailsOpenStore()..open = true,
      );
      await goTo(tester, '/home/activities');
      await tapAndSettle(tester, find.byKey(Key('ride-${ride.id}')));

      expectStat('trimp', '270');
      expect(find.text('Hide details'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldDrawNoChartAndNoZones_WhenTheRideHasNoPowerOrHeartRate',
    (tester) async {
      final ride = await upload(tester);
      await open(tester, ride.id);

      expect(find.byKey(const Key('chart-power')), findsNothing);
      expect(find.byKey(const Key('chart-heartrate')), findsNothing);
      expect(find.byKey(const Key('chart-wprime')), findsNothing);
      expect(find.byKey(const Key('zones')), findsNothing);
      expect(find.byKey(const Key('stat-trimp')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowPowerRecordChips_WhenTheRideSetRecords',
    (tester) async {
      // Ten minutes at 200 W, then a later ride at 280 W: every duration both have is a record; 20 minutes, which
      // only the later one has, is not.
      await upload(tester, file: gpxRide(seconds: 601, power: (_) => 200));
      final ride = await upload(
        tester,
        file: gpxRide(
          start: DateTime.utc(2026, 11, 3, 7),
          seconds: 1201,
          power: (_) => 280,
        ),
      );
      await open(tester, ride.id);

      expect(find.text('Best 5 min ever: 280 W'), findsOneWidget);
      expect(find.byKey(const Key('power-record-1200-all_time')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOpenAFitDownload_WhenTheRideCameFromGpx',
    (tester) async {
      Uri? opened;
      final ride = await upload(tester);
      await open(tester, ride.id, openLink: (uri) async => opened = uri);
      await tapAndSettle(tester, find.byKey(const Key('ride-actions')));
      expect(find.byKey(const Key('download-original')), findsOneWidget);

      await tester.tap(find.byKey(const Key('download-fit')));
      await settle(tester);
      await settle(tester);

      expect(opened!.path, startsWith('/api/v1/rides/${ride.id}/file/'));
      expect(opened!.queryParameters['format'], 'fit');
      // The browser gets a FIT file: its header says ".FIT" at bytes 8 to 11.
      final file = await tester.given(() => server.client.get(opened!));
      expect(file.statusCode, 200);
      expect(ascii.decode(file.bodyBytes.sublist(8, 12)), '.FIT');
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOfferOnlyTheOriginal_WhenTheRideIsAlreadyFit',
    (tester) async {
      // A real FIT file: the one the server writes from another rider's GPX.
      final fit = await tester.given(() async {
        final other = await server.add('other@example.com');
        final api = await server.as(other);
        final gpx = await server.upload(other);
        final link = (await RidesApi(api).createRideFileLink(
          gpx.id,
          CreateRideFileLinkRequest(format: const Optional.present('fit')),
        ))!;
        return (await server.client.get(Uri.parse('${server.url}${link.path}')))
            .bodyBytes;
      });
      final ride = await upload(tester, file: fit, name: 'morning.fit');
      await open(tester, ride.id);

      await tapAndSettle(tester, find.byKey(const Key('ride-actions')));

      expect(find.byKey(const Key('download-original')), findsOneWidget);
      expect(find.byKey(const Key('download-fit')), findsNothing);
    },
  );

  testWidgets('RideDetailScreen_ShouldFillInAfterProcessing_WhenRideIsRead', (
    tester,
  ) async {
    // The server reads a ride in well under a second, so it is put back to "being read" for the page to find it so.
    final ride = await upload(tester);
    Future<void> status(String to) => tester.given(
      () => server.sql(
        "UPDATE rides.rides SET status = '$to' WHERE id = '${ride.id}'",
      ),
    );
    tester.view.physicalSize = const Size(1000, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The page asks again once an hour, so the test says when the next look happens.
    const poll = Duration(hours: 1);
    late void Function(String) go;
    await startApp(
      tester,
      server,
      as: rider,
      overrides: [ridePollIntervalProvider.overrideWithValue(poll)],
      onRouter: (router) => go = router.go,
    );
    await goTo(tester, '/home/activities');
    await status('Processing');
    // Step by step: "being read" spins for as long as it shows, so the page never settles on it.
    go('/rides/${ride.id}');
    await tester.pump();
    await tester.runAsync(() => server.client.idle);
    await tester.pump();
    expect(find.byKey(const Key('processing')), findsOneWidget);

    await status('Ready');
    await tester.pump(poll);
    // 599 steps of 8 m.
    await waitFor(tester, find.text('4.8 km'));

    expect(find.byKey(const Key('processing')), findsNothing);
    expectStat('distance', '4.8 km');
  });

  testWidgets(
    'RideDetailScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await setProfile(tester, ftpW: 200);
      await heartRate(tester, 'max', 190);
      final ride = await longRide(tester);
      await open(tester, ride.id, size: const Size(390, 2400));

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.byKey(const Key('ride-numbers')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowEveryPlainNumberAndChart_WhenTheRideHasPowerAndHeartRate',
    (tester) async {
      await setProfile(tester, ftpW: 250);
      await heartRate(tester, 'max', 185);
      final ride = await longRide(tester);

      await open(tester, ride.id);

      // Every rider sees the whole page: the plain numbers and the charts are there, no effort word stands in for
      // them, and only the technical parts (the zones) wait behind Show all details.
      expect(find.byKey(const Key('stat-tss')), findsOneWidget);
      expect(find.byKey(const Key('stat-average-heart-rate')), findsOneWidget);
      expect(find.byKey(const Key('ride-charts')), findsOneWidget);
      expect(find.byKey(const Key('ride-effort')), findsNothing);
      expect(find.byKey(const Key('zones')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldNameTheReserveTheRiderSet_WhenTheirOwnWPrimeRanOut',
    (tester) async {
      // Critical power 100 W and W′ 3 kJ: the ride's steady 190 W spends 90 J a second above it, so the 3000 J are gone
      // after 34 s of a 90 minute ride.
      await tester.given(
        () async => AccountsApi(await server.as(rider)).setCriticalPower(
          SetCriticalPowerRequest(criticalPowerW: 100, wPrimeJ: 3000),
        ),
      );
      final ride = await longRide(tester);
      await open(tester, ride.id);
      await showAllDetails(tester);

      expect(
        find.text(
          'This activity was harder than the reserve you set above critical power (W′ 3.0 kJ), so your real reserve is probably bigger.',
        ),
        findsOneWidget,
      );
    },
  );
}
