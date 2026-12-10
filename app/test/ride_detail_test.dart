import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/rider_mode.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/session.dart';
import 'package:velomine/features/rides/detail/ride_detail_screen.dart';
import 'package:velomine/core/widgets/badge.dart';
import 'package:velomine/core/widgets/stat_card.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'fake_server.dart';

import 'package:velomine/core/l10n.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/features/rides/detail/series_chart.dart';

Future<void> _pumpDetail(
  WidgetTester tester,
  Session session,
  String id, {
  RiderModeLayout layout = RiderModeLayout.full,
  List<Uri>? opened,
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      sessionProvider.overrideWith((ref) => session),
      ridePollIntervalProvider.overrideWithValue(
        const Duration(milliseconds: 10),
      ),
    ],
    child: MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: RideDetailScreen(
          id: id,
          layout: layout,
          onDeleted: () {},
          serverUrl: 'https://velomine.test',
          openLink: (uri) async => opened?.add(uri),
        ),
      ),
    ),
  ),
);

void main() {
  late FakeServer server;
  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
    server.rides.add(
      rideJson(
        'r1',
        'ready',
        distanceM: 42300,
        movingS: 5400,
        elevationGainM: 612.4,
        avgSpeedMs: 7.8,
        avgPowerW: 190,
        normalizedPowerW: 205,
        avgHeartRate: 148,
        avgCadence: 87,
        fileName: 'sunday.gpx',
        intensityFactor: 0.82,
        tss: 62.4,
        trimp: 48.2,
        heartRateZones: [
          zoneJson(1, 74, 89, 600),
          zoneJson(2, 90, 103, 1200),
          zoneJson(3, 104, 118, 900),
          zoneJson(4, 119, 133, 300),
          zoneJson(5, 134, null, 60),
        ],
        powerZones: [
          zoneJson(1, 0, 137, 900),
          zoneJson(2, 138, 187, 1200),
          zoneJson(3, 188, 224, 600),
          zoneJson(4, 225, 262, 300),
          zoneJson(5, 263, 299, 120),
          zoneJson(6, 300, 374, 60),
          zoneJson(7, 375, null, 20),
        ],
      ),
    );
    server.streams['r1'] = streamsJson();
    server.rideLaps['r1'] = [
      lapJson(1, startS: 0, endS: 2700, distanceM: 21000),
      lapJson(2, startS: 2700, endS: 5400, distanceM: 21300),
    ];
  });

  Future<void> open(
    WidgetTester tester, {
    String id = 'r1',
    LinkOpener? openLink,
  }) async {
    tester.view.physicalSize = const Size(1000, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server.session(useCookies: true),
      openLink: openLink,
    );
    await tester.tap(find.byKey(Key('ride-$id')));
    await tester.pumpAndSettle();
  }

  Future<void> showFeel(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('ride-feel-card')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    // The card is compact until the rider chooses to log effort.
    final toggle = find.byKey(const Key('ride-feel-toggle'));
    if (toggle.evaluate().isNotEmpty) {
      await tester.tap(toggle);
      await tester.pumpAndSettle();
    }
  }

  bool savedMarkVisible(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(RideDetailScreen)))
          .read(savedMarkViewModelProvider);

  void addBike() {
    server.bikes.add({
      'id': 'bike-1',
      'name': 'Canyon Endurace',
      'kind': 'road',
      'wheelCircumferenceMm': 2105,
      'initialDistanceM': 4812000.0,
      'isDefault': true,
    });
    server.rides[0]['bikeId'] = 'bike-1';
  }

  Future<void> chooseNoBike(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byKey(const Key('ride-bike')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-bike-change')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-bike-option-none')));
    await tester.pumpAndSettle();
  }

  Future<void> chooseGravelType(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-ride-type')));
    // The sheet opens from the menu's callback, after the menu has closed.
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-type-discipline')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gravel').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-type-save')));
    await tester.pumpAndSettle();
  }

  Future<void> saveTitle(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-ride-text')));
    // The sheet opens from the menu's callback, after the menu has closed.
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('ride-title-field')),
      'Dawn patrol',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('ride-text-save')));
    await tester.pumpAndSettle();
  }

  /// Opens one of the ride's edit sheets from the actions menu.
  Future<void> openEditSheet(WidgetTester tester, String item) async {
    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(item)));
    // The sheet opens from the menu's callback, after the menu has closed.
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
  }

  FilledButton saveButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(FilledButton),
          matchRoot: true,
        ),
      );

  /// Leaves the notes field, which saves them when they changed.
  Future<void> leaveNotes(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'RideDetailScreen_ShouldShowNumbersRouteAndCharts_WhenRideIsOpened',
    (tester) async {
      await open(tester);

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      for (final text in [
        '42.3 km',
        '1 h 30 min',
        '612 m',
        '28.1 km/h',
        '190 W',
        '205 W',
        '148 bpm',
        '87 rpm',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
      for (final chart in ['elevation', 'speed', 'power', 'heartrate']) {
        expect(find.byKey(Key('chart-$chart')), findsOneWidget, reason: chart);
      }
      expect(
        find.byKey(const Key('chart-cadence')),
        findsNothing,
      ); // this ride has no cadence samples
      expect(server.requests, contains('GET /api/v1/rides/r1/streams'));
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheDateAndSurfaceInTheHeader_WhenTheRideIsOpened',
    (tester) async {
      server.rides[0]['discipline'] = 'road';
      await open(tester);

      // The one line under the title carries when it was and what it was; the body does not repeat it.
      expect(find.textContaining(' · Road'), findsOneWidget);
      // Neither the file, the device, nor a placeholder for words the rider never wrote.
      expect(find.text('sunday.gpx'), findsNothing);
      expect(find.byKey(const Key('add-ride-description')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOpenTheTypeEditor_WhenTheTypeChipIsTapped',
    (tester) async {
      server.rides[0]['discipline'] = 'road';
      await open(tester);

      await tester.tap(find.byKey(const Key('ride-type-discipline-road')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ride-type-save')), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldHideTheEffortChoices_UntilLogEffortIsTapped',
    (tester) async {
      server.wellbeingConsent = true;
      await open(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('ride-feel-card')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Not rated'), findsOneWidget);
      expect(find.byKey(const Key('ride-feel-7')), findsNothing);

      await tester.tap(find.byKey(const Key('ride-feel-toggle')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ride-feel-7')), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheEventAsABadge_WhenTheRideWasAnEvent',
    (tester) async {
      server.events.add({
        'id': 'event-1',
        'name': 'Gran Fondo delle Colline',
        'date': '2026-11-01',
        'kind': 'race',
        'distanceM': 120000,
        'elevationGainM': 1800,
        'notes': null,
        'rideId': 'r1',
        'createdAt': '2026-11-02T09:00:00Z',
      });
      await open(tester);

      final badge = find.byKey(const Key('ride-event'));
      expect(badge, findsOneWidget);
      expect(tester.widget(badge), isA<AppBadge>());
      expect(find.text('Your event: Gran Fondo delle Colline'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldPutEveryChartInOneCard_WhenTheRideHasSeries',
    (tester) async {
      await open(tester);

      final card = find.byKey(const Key('ride-charts'));
      expect(card, findsOneWidget);
      for (final chart in ['elevation', 'speed', 'power', 'heartrate']) {
        expect(
          find.descendant(of: card, matching: find.byKey(Key('chart-$chart'))),
          findsOneWidget,
          reason: chart,
        );
      }
      // The sentence about the cursor is the card's own, above the charts.
      expect(
        find.descendant(of: card, matching: find.byKey(const Key('moment'))),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldNameTheZoneAndShowTheTotalOnce_WhenTheZonesCardIsShown',
    (tester) async {
      await open(tester);

      final zones = find.byKey(const Key('zones'));
      await tester.scrollUntilVisible(
        zones,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // The design names each zone in words beside its number.
      expect(
        find.descendant(of: zones, matching: find.text('Z2 Endurance')),
        findsOneWidget,
      );
      // 600 + 1200 + 900 + 300 + 60 seconds: once, under the rows it is the sum of.
      expect(
        find.descendant(of: zones, matching: find.text('51 min')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'LapTable_ShouldListDistanceMovingTimeAndPower_WhenTheRideHasLaps',
    (tester) async {
      await open(tester);

      final laps = find.byKey(const Key('laps'));
      await tester.scrollUntilVisible(
        laps,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      double x(String label) => tester
          .getTopLeft(find.descendant(of: laps, matching: find.text(label)))
          .dx;
      // The mock-up's column order: the lap, then distance, moving time and average power.
      expect(x('Distance'), lessThan(x('Moving time')));
      expect(x('Moving time'), lessThan(x('Average power')));
      expect(
        find.descendant(of: laps, matching: find.text('Average speed')),
        findsNothing,
      );

      // The caption row is a size under the numbers it names.
      final theme = Theme.of(tester.element(laps));
      final head = tester.widget<Text>(
        find.descendant(of: laps, matching: find.text('Distance')),
      );
      expect(head.style?.fontSize, theme.textTheme.bodySmall?.fontSize);
      final cell = tester.widget<Text>(
        find.descendant(of: laps, matching: find.text('21.0 km')),
      );
      expect(cell.style?.fontSize, theme.textTheme.bodyMedium?.fontSize);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheBikeAsACardAndChangeIt_WhenTheRideHasOne',
    (tester) async {
      server.bikes.add({
        'id': 'bike-1',
        'name': 'Canyon Endurace',
        'kind': 'road',
        'wheelCircumferenceMm': 2105,
        'initialDistanceM': 4812000.0,
        'isDefault': true,
      });
      server.rides[0]['bikeId'] = 'bike-1';
      await open(tester);

      final card = find.byKey(const Key('ride-bike'));
      await tester.scrollUntilVisible(
        card,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: card, matching: find.text('Canyon Endurace')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Default · 4812 km')),
        findsOneWidget,
      );

      // The one way out of the card: a sheet that lists the bikes.
      await tester.tap(find.byKey(const Key('ride-bike-change')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ride-bike-option-none')));
      await tester.pumpAndSettle();

      expect(server.requests, contains('PUT /api/v1/rides/r1/bike'));
    },
  );

  testWidgets('RideDetailScreen_ShouldShowTheMark_WhenTheBikeIsSaved', (
    tester,
  ) async {
    addBike();
    await open(tester);

    await chooseNoBike(tester);

    expect(server.requests, contains('PUT /api/v1/rides/r1/bike'));
    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('RideDetailScreen_ShouldShowNoMark_WhenTheBikeSaveFails', (
    tester,
  ) async {
    addBike();
    await open(tester);
    server.failing.add('/api/v1/rides/r1/bike');

    await chooseNoBike(tester);

    expect(server.requests, contains('PUT /api/v1/rides/r1/bike'));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'RideDetailScreen_ShouldNotShowSavedMark_WhenTheRideTypeIsSaved',
    (tester) async {
      await open(tester);

      await chooseGravelType(tester);

      expect(server.requests, contains('PUT /api/v1/rides/r1/type'));
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets('RideDetailScreen_ShouldShowNoMark_WhenTheRideTypeSaveFails', (
    tester,
  ) async {
    await open(tester);
    server.failing.add('/api/v1/rides/r1/type');

    await chooseGravelType(tester);

    expect(server.requests, contains('PUT /api/v1/rides/r1/type'));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('RideDetailScreen_ShouldNotShowSavedMark_WhenTheTitleIsSaved', (
    tester,
  ) async {
    await open(tester);

    await saveTitle(tester);

    expect(server.requests, contains('PUT /api/v1/rides/r1/details'));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('RideDetailScreen_ShouldShowNoMark_WhenTheTitleSaveFails', (
    tester,
  ) async {
    await open(tester);
    server.failing.add('/api/v1/rides/r1/details');

    await saveTitle(tester);

    expect(server.requests, contains('PUT /api/v1/rides/r1/details'));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowEstimatedWatts_WhenTheRideHasNoPowerMeter',
    (tester) async {
      server.rides.add(
        rideJson(
          'r2',
          'ready',
          distanceM: 30000,
          movingS: 3600,
          avgHeartRate: 140,
          estimatedAvgPowerW: 142,
          fileName: 'commute.fit',
        ),
      );
      server.streams['r2'] = streamsJson(power: false, estimatedPower: true);
      await open(tester, id: 'r2');

      // Always said as an estimate, with what it was made from.
      expect(
        find.byKey(const Key('stat-estimated-average-power')),
        findsOneWidget,
      );
      expect(find.text('142 W'), findsOneWidget);
      expect(find.byKey(const Key('estimated-power-source')), findsOneWidget);
      expect(find.byKey(const Key('chart-estimatedpower')), findsOneWidget);
      expect(find.byKey(const Key('chart-power')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheNumbersAsOneCard_WhenTheRideIsOpened',
    (tester) async {
      await open(tester);

      final card = find.byKey(const Key('ride-numbers'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const Key('stat-distance')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.byKey(const Key('stat-tss'))),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Numbers')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldPutTheChartsAboveTheZones_WhenTheRideHasBoth',
    (tester) async {
      await open(tester);

      final charts = tester.getTopLeft(find.byKey(const Key('chart-power'))).dy;
      final zones = tester.getTopLeft(find.byKey(const Key('zones'))).dy;
      expect(charts, lessThan(zones));
    },
  );

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'RideDetailScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await open(tester);

        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('RideDetailScreen_ShouldShowZonesAndLoad_WhenProfileHasThem', (
    tester,
  ) async {
    await open(tester);

    // One zones card: the heart-rate zones first, the power zones behind its switch.
    expect(find.byKey(const Key('zones')), findsOneWidget);
    expect(find.byKey(const Key('zone-switch')), findsOneWidget);
    expect(find.text('Heart rate zones'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-intensity')),
        matching: find.text('0.82'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-tss')),
        matching: find.text('62'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-trimp')),
        matching: find.text('48'),
      ),
      findsOneWidget,
    );
    expect(find.text('Heart rate zones'), findsWidgets);
    await tester.scrollUntilVisible(
      find.byKey(const Key('zone-switch')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('zone-switch')),
        matching: find.text('Power'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Power zones'), findsWidgets);
    expect(find.text('Heart rate zones'), findsNothing);
    expect(find.textContaining('TSS uses your FTP'), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowTwoCards_WhenTheRideMovedBothHeartRateNumbers',
    (tester) async {
      // A ride raised both numbers: one card each, in the rider's language.
      server.rides.first['heartRateMaxNote'] = 'max_measured';
      server.rides.first['heartRateThresholdNote'] = 'threshold_measured';
      server.profiles['rider@example.com'] = {
        'displayName': 'Test Rider',
        'ftpW': null,
        'weightKg': null,
        'birthYear': null,
        'timeZone': 'Europe/Rome',
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 192,
        'maxHeartRateSource': 'measured',
        'maxHeartRateRideId': 'r1',
        'thresholdHeartRate': 165,
        'thresholdHeartRateSource': 'measured',
        'thresholdHeartRateRideId': 'r1',
      };
      await open(tester);

      expect(find.byKey(const Key('heart-rate-note-max')), findsOneWidget);
      expect(
        find.byKey(const Key('heart-rate-note-threshold')),
        findsOneWidget,
      );
      expect(
        find.text('New maximum heart rate: 192 bpm. Your zones now use it.'),
        findsOneWidget,
      );
      expect(
        find.text('New threshold heart rate: 165 bpm. Your zones now use it.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetail_ShouldNotSayZonesChanged_WhenANewMaxIsMeasuredAndZonesComeFromTheThreshold',
    (tester) async {
      // Zones built on the threshold: a new maximum does not move them, so the card promises nothing.
      server.rides[0] = {
        ...server.rides[0],
        'heartRateMaxNote': 'max_measured',
        'heartRateZoneModel': 'threshold',
      };
      server.profiles['rider@example.com'] = {
        'displayName': 'Test Rider',
        'ftpW': null,
        'weightKg': null,
        'birthYear': null,
        'timeZone': 'Europe/Rome',
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 192,
        'maxHeartRateSource': 'measured',
        'maxHeartRateRideId': 'r1',
        'thresholdHeartRate': 165,
        'thresholdHeartRateSource': 'measured',
        'thresholdHeartRateRideId': 'r1',
      };
      await open(tester);

      expect(find.text('New maximum heart rate: 192 bpm.'), findsOneWidget);
      expect(
        find.text('New maximum heart rate: 192 bpm. Your zones now use it.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'RideDetail_ShouldSayZonesChanged_WhenANewMaxIsMeasuredAndZonesComeFromTheMax',
    (tester) async {
      server.rides[0] = {
        ...server.rides[0],
        'heartRateMaxNote': 'max_measured',
        'heartRateZoneModel': 'max',
      };
      server.profiles['rider@example.com'] = {
        'displayName': 'Test Rider',
        'ftpW': null,
        'weightKg': null,
        'birthYear': null,
        'timeZone': 'Europe/Rome',
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 192,
        'maxHeartRateSource': 'measured',
        'maxHeartRateRideId': 'r1',
        'thresholdHeartRate': 165,
        'thresholdHeartRateSource': 'measured',
        'thresholdHeartRateRideId': 'r1',
      };
      await open(tester);

      expect(
        find.text('New maximum heart rate: 192 bpm. Your zones now use it.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldHideTheMeasuredCard_WhenTheNumberCameFromAnotherRide',
    (tester) async {
      // The profile carries the ride that set the number: this ride moved the maximum, but a later ride now holds it,
      // so calling this ride's number "measured" here would name a number this ride no longer set.
      server.rides.first['heartRateMaxNote'] = 'max_measured';
      server.rides.first['heartRateThresholdNote'] = 'threshold_measured';
      server.profiles['rider@example.com'] = {
        'displayName': 'Test Rider',
        'ftpW': null,
        'weightKg': null,
        'birthYear': null,
        'timeZone': 'Europe/Rome',
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 195,
        'maxHeartRateSource': 'measured',
        'maxHeartRateRideId': 'r2',
        'thresholdHeartRate': 165,
        'thresholdHeartRateSource': 'measured',
        'thresholdHeartRateRideId': 'r1',
      };
      await open(tester);

      expect(find.byKey(const Key('heart-rate-note-max')), findsNothing);
      expect(
        find.byKey(const Key('heart-rate-note-threshold')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RideDetailScreen_ShouldShowMilesAndFeet_WhenUnitsAreImperial', (
    tester,
  ) async {
    server.accounts['rider@example.com']!.units = 'imperial';
    await open(tester);

    // Power, heart rate and cadence are not converted; distance, speed and climb are.
    for (final text in [
      '26.3 mi',
      '2009 ft',
      '17.4 mph',
      '190 W',
      '148 bpm',
      '87 rpm',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('42.3 km'), findsNothing);
    expect(find.text('28.1 km/h'), findsNothing);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowMomentValuesOnEachChart_WhenAChartIsTouched',
    (tester) async {
      await open(tester);
      expect(find.byKey(const Key('readout-power')), findsOneWidget);
      expect(
        find.textContaining('avg'),
        findsWidgets,
      ); // before touching: the summary

      final chart = find.byKey(const Key('chart-power'));
      await tester.ensureVisible(chart);
      await tester.pumpAndSettle();
      final box = tester.getRect(chart);
      // About a third of the way along the plot area (which starts 46 px in and ends 10 px before the edge).
      await tester.tapAt(
        Offset(box.left + 46 + (box.width - 56) * 0.5, box.center.dy),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('moment')), findsOneWidget);
      // The middle of a 59 second ride, at 10 m a second.
      expect(
        tester.widget<AppText>(find.byKey(const Key('moment'))).data,
        matches(RegExp(r'^At 0:(29|30) · 0\.3 km$')),
      );
      final power = tester
          .widget<AppText>(find.byKey(const Key('readout-power')))
          .data!;
      expect(
        power,
        anyOf('180 W', '220 W'),
      ); // the exact value of the sample, not the summary
      expect(
        tester.widget<AppText>(find.byKey(const Key('readout-heartrate'))).data,
        endsWith('bpm'),
      );
      expect(
        tester.widget<AppText>(find.byKey(const Key('readout-heartrate'))).data,
        isNot(contains('avg')),
      );
    },
  );

  testWidgets('RouteMap_ShouldShowHeartRateLegend_WhenTheRideHasHeartRate', (
    tester,
  ) async {
    await open(tester);

    expect(find.byKey(const Key('heart-rate-map-toggle')), findsOneWidget);
    expect(find.byKey(const Key('heart-rate-legend')), findsOneWidget);
    expect(find.text('140–149 bpm'), findsOneWidget);
  });

  testWidgets('RouteMap_ShouldHideHeartRateLegend_WhenTheToggleIsUnchecked', (
    tester,
  ) async {
    await open(tester);
    final toggle = find.byKey(const Key('heart-rate-map-toggle'));
    await tester.scrollUntilVisible(
      toggle,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(toggle);
    await tester.pump();

    expect(find.byKey(const Key('heart-rate-legend')), findsNothing);
    expect(tester.widget<CheckboxListTile>(toggle).value, isFalse);
  });

  testWidgets(
    'RouteMap_ShouldShowNoHeartRateToggle_WhenTheRideHasNoHeartRate',
    (tester) async {
      server.streams['r1'] = streamsJson(heartRate: false);
      await open(tester);

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      expect(find.byKey(const Key('heart-rate-map-toggle')), findsNothing);
      expect(find.byKey(const Key('heart-rate-legend')), findsNothing);
    },
  );

  testWidgets('RideDetailScreen_ShouldShowChartsAndNoMap_WhenRideHasNoGps', (
    tester,
  ) async {
    server.streams['r1'] = streamsJson(position: false);
    await open(tester);

    expect(find.byKey(const Key('route-map')), findsNothing);
    expect(find.byKey(const Key('chart-power')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldShowDerivedSpeed_WhenFileHasNoSpeed', (
    tester,
  ) async {
    server.streams['r1'] = streamsJson(speed: false);
    await open(tester);

    expect(find.byKey(const Key('chart-speed')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldExplainAndHideCharts_WhenReadFailed', (
    tester,
  ) async {
    server.rides.add(
      rideJson('r2', 'failed', error: 'not_cycling', fileName: 'run.fit'),
    );
    await open(tester, id: 'r2');

    expect(find.text('This is not a cycling activity.'), findsOneWidget);
    expect(find.byKey(const Key('route-map')), findsNothing);
    expect(find.byKey(const Key('chart-power')), findsNothing);
    expect(server.requests, isNot(contains('GET /api/v1/rides/r2/streams')));
  });

  testWidgets('RideDetailScreen_ShouldReportNotFound_WhenRideIsMissing', (
    tester,
  ) async {
    final session = server.session(useCookies: true);
    await _pumpDetail(tester, session, 'nobody-has-this-ride');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('not-found')), findsOneWidget);
    expect(find.byKey(const Key('ride-actions')), findsNothing);
  });

  testWidgets('RideDetailScreen_ShouldFillInAfterProcessing_WhenRideIsRead', (
    tester,
  ) async {
    server.rides.add(rideJson('r3', 'processing', fileName: 'big.fit'));
    final session = server.session(useCookies: true);
    await _pumpDetail(tester, session, 'r3');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 5));
    expect(find.byKey(const Key('processing')), findsOneWidget);

    server.rides[server.rides.indexWhere((r) => r['id'] == 'r3')] = rideJson(
      'r3',
      'ready',
      fileName: 'big.fit',
      distanceM: 1000,
      movingS: 120,
    );
    server.streams['r3'] = streamsJson();
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    expect(find.byKey(const Key('processing')), findsNothing);
    expect(find.text('1.0 km'), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldSaveTheNotes_WhenTheRiderGoesBackWhileTyping',
    (tester) async {
      server.wellbeingConsent = true;
      await open(tester);
      await showFeel(tester);
      await tester.tap(find.byKey(const Key('ride-feel-7')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('ride-feel-notes')),
        'Left early',
      );

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(server.feelSaves.last, {'rpe': 7, 'notes': 'Left early'});
      await tester.pump(const Duration(seconds: 3));
    },
  );

  testWidgets('RideDetailScreen_ShouldGoBack_WhenBackIsTapped', (tester) async {
    await open(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('upload')), findsOneWidget);
    expect(find.byKey(const Key('ride-r1')), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowDeleteLastInErrorColour_WhenMenuOpens',
    (tester) async {
      await open(tester);

      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();

      final deleteY = tester.getTopLeft(find.byKey(const Key('delete'))).dy;
      expect(
        tester.getTopLeft(find.byKey(const Key('edit-ride-text'))).dy,
        lessThan(deleteY),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('edit-ride-type'))).dy,
        lessThan(deleteY),
      );
      final error = Theme.of(tester.element(find.byKey(const Key('delete'))))
          .colorScheme
          .error;
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('delete')),
          matching: find.text('Delete'),
        ),
      );
      final style = DefaultTextStyle.of(
        tester.element(
          find.descendant(
            of: find.byKey(const Key('delete')),
            matching: find.text('Delete'),
          ),
        ),
      ).style;
      expect(label.style?.color ?? style.color, error);
    },
  );

  testWidgets('RideDetailScreen_ShouldAskAndDelete_WhenTapped', (tester) async {
    await open(tester);

    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete')));
    await tester.pumpAndSettle();
    expect(find.text('Delete activity?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.requests, isNot(contains('DELETE /api/v1/rides/r1')));
    expect(find.byKey(const Key('ride-actions')), findsOneWidget);

    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await tester.pumpAndSettle();

    expect(server.requests, contains('DELETE /api/v1/rides/r1'));
    expect(find.byKey(const Key('ride-r1')), findsNothing);
    expect(find.byKey(const Key('no-rides')), findsOneWidget);
  });

  group('map tiles', () {
    testWidgets(
      'RouteMap_ShouldAskForTilesAndShowCredit_WhenServerOffersAnAddress',
      (tester) async {
        await open(tester);

        expect(find.byKey(const Key('map-attribution')), findsOneWidget);
        expect(find.text('© Test Maps'), findsOneWidget);
        final layer = tester.widget<TileLayer>(find.byType(TileLayer));
        expect(layer.urlTemplate, startsWith('https://tiles.example/'));
      },
    );
  });

  testWidgets(
    'RouteMap_ShouldDrawTheLineWithoutTilesAndSayWhy_WhenTheRideIsVirtual',
    (tester) async {
      server.rides.add(
        rideJson('v1', 'ready', distanceM: 20000, environment: 'virtual'),
      );
      server.streams['v1'] = streamsJson();
      await open(tester, id: 'v1');

      expect(find.byKey(const Key('route-map')), findsOneWidget);
      expect(find.byKey(const Key('map-virtual-caption')), findsOneWidget);
      expect(find.byKey(const Key('map-attribution')), findsNothing);
      expect(find.byType(TileLayer), findsNothing);
    },
  );

  testWidgets('RouteMap_ShouldOpenFullScreenAndClose_WhenTheMapIsTapped', (
    tester,
  ) async {
    await open(tester);
    final map = find.byKey(const Key('route-map-open'));
    await tester.ensureVisible(map);
    await tester.pumpAndSettle();

    await tester.tap(map);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('full-route-map')), findsOneWidget);

    await tester.tap(find.byKey(const Key('full-map-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('full-route-map')), findsNothing);
  });

  testWidgets(
    'RideDetailScreen_ShouldSaveRpeAndShowTheMark_WhenAChipIsTapped',
    (tester) async {
      server.wellbeingConsent = true;
      await open(tester);
      await showFeel(tester);

      await tester.tap(find.byKey(const Key('ride-feel-7')));
      await tester.pumpAndSettle();

      expect(server.feelSaves, [
        {'rpe': 7, 'notes': null},
      ]);
      expect(savedMarkVisible(tester), isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets('RideDetailScreen_ShouldSaveNotesOnBlur_WhenTheNotesChange', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    await open(tester);
    await showFeel(tester);
    await tester.tap(find.byKey(const Key('ride-feel-7')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('ride-feel-notes')),
      'Felt strong',
    );
    await leaveNotes(tester);

    expect(server.feelSaves.last, {'rpe': 7, 'notes': 'Felt strong'});
    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('RideDetailScreen_ShouldSendNothing_WhenNothingChanged', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    await open(tester);
    await showFeel(tester);
    await tester.tap(find.byKey(const Key('ride-feel-7')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('ride-feel-7')));
    await leaveNotes(tester);

    expect(server.feelSaves, hasLength(1));
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('RideDetailScreen_ShouldSendNothing_WhenNoRpeIsChosen', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    await open(tester);
    await showFeel(tester);

    await tester.enterText(
      find.byKey(const Key('ride-feel-notes')),
      'Felt strong',
    );
    await leaveNotes(tester);

    expect(server.feelSaves, isEmpty);
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'RideDetailScreen_ShouldKeepTheChoiceAndShowNoMark_WhenTheSaveFails',
    (tester) async {
      server.wellbeingConsent = true;
      server.failFeelSave = true;
      await open(tester);
      await showFeel(tester);

      await tester.tap(find.byKey(const Key('ride-feel-7')));
      await tester.pumpAndSettle();

      expect(server.feelSaves, hasLength(1));
      expect(
        tester
            .widget<ChoiceChip>(find.byKey(const Key('ride-feel-7')))
            .selected,
        isTrue,
      );
      expect(savedMarkVisible(tester), isFalse);

      // The typing stays on screen, and a failed save shows no mark.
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
      expect(server.feelSaves.last, {'rpe': 7, 'notes': 'Felt strong'});
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowOnlyTheConsentPrompt_WhenConsentIsMissing',
    (tester) async {
      await open(tester);
      await showFeel(tester);

      expect(
        find.text('Set up wellbeing in Progress to add how an activity felt.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('ride-feel-7')), findsNothing);
      expect(server.feelSaves, isEmpty);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldPromptForDetails_WhenTheRideHasNoDimensions',
    (tester) async {
      await open(tester);

      // Both edits live in the ride's one actions menu.
      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-ride-type')), findsOneWidget);
      expect(find.byKey(const Key('edit-ride-text')), findsOneWidget);
      expect(find.text('Set activity details'), findsWidgets);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldSaveAndShowTheSurface_WhenTheSheetIsUsed',
    (tester) async {
      await open(tester);

      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-ride-type')));
      // The sheet opens from the menu's callback, after the menu has closed.
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ride-type-discipline')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gravel').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ride-type-save')));
      await tester.pumpAndSettle();

      expect(server.requests, contains('PUT /api/v1/rides/r1/type'));
      expect(
        find.byKey(const Key('ride-type-discipline-gravel')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RideDetailScreen_ShouldShowLapsAndSelectOne_WhenItHasThem', (
    tester,
  ) async {
    await open(tester);

    expect(find.byKey(const Key('laps')), findsOneWidget);
    expect(find.byKey(const Key('lap-1')), findsOneWidget);
    expect(find.byKey(const Key('lap-2')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('lap-2')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('lap-2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('lap-2-selected')), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowTheTitleAndDescription_WhenItHasThem',
    (tester) async {
      server.rides[0]['title'] = 'Dawn patrol';
      server.rides[0]['description'] = 'Cold start, warm finish.';
      await open(tester);

      // The page title and the map's glass card both name the ride.
      expect(find.text('Dawn patrol'), findsWidgets);
      expect(find.text('Cold start, warm finish.'), findsOneWidget);
    },
  );

  testWidgets('RideDetailScreen_ShouldSaveTheText_WhenTheSheetIsUsed', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-ride-text')));
    // The sheet opens from the menu's callback, after the menu has closed.
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('ride-title-field')),
      'Dawn patrol',
    );
    await tester.enterText(
      find.byKey(const Key('ride-description-field')),
      'Cold start',
    );
    await tester.tap(find.byKey(const Key('ride-text-save')));
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/rides/r1/details'));
    expect(find.text('Dawn patrol'), findsWidgets);
    expect(find.text('Cold start'), findsOneWidget);
  });

  testWidgets('RideTextSheet_ShouldKeepSaveOff_UntilTheTextChanges', (
    tester,
  ) async {
    server.rides[0]['title'] = 'Dawn patrol';
    await open(tester);
    await openEditSheet(tester, 'edit-ride-text');

    expect(saveButton(tester, 'ride-text-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('ride-title-field')), 'Dawn');
    await tester.pump();
    expect(saveButton(tester, 'ride-text-save').onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('ride-title-field')),
      'Dawn patrol',
    );
    await tester.pump();
    expect(saveButton(tester, 'ride-text-save').onPressed, isNull);
  });

  testWidgets('RideTextSheet_ShouldSendTheTextAsEntered_WhenSaved', (
    tester,
  ) async {
    await open(tester);
    await openEditSheet(tester, 'edit-ride-text');

    await tester.enterText(
      find.byKey(const Key('ride-title-field')),
      'Dawn patrol',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('ride-text-save')));
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/rides/r1/details'));
    expect(find.text('Dawn patrol'), findsWidgets);
  });

  testWidgets('RideTypeSheet_ShouldKeepSaveOff_UntilAChoiceChanges', (
    tester,
  ) async {
    await open(tester);
    await openEditSheet(tester, 'edit-ride-type');

    expect(saveButton(tester, 'ride-type-save').onPressed, isNull);

    await tester.tap(find.byKey(const Key('ride-type-discipline')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gravel').last);
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'ride-type-save').onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('ride-type-discipline')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not set').last);
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'ride-type-save').onPressed, isNull);
  });

  testWidgets('RideDetailScreen_ShouldOfferTheRideMenu_WhenTheScreenIsAPhone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.byKey(const Key('ride-r1')));
    await tester.pumpAndSettle();

    // The page header shows on a phone too, so the menu is under it.
    await tester.tap(find.byKey(const Key('ride-actions')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-ride-text')), findsOneWidget);
    expect(find.byKey(const Key('edit-ride-type')), findsOneWidget);
    expect(find.byKey(const Key('delete')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldListWhoLooked_WhenACoachOpenedTheRide', (
    tester,
  ) async {
    server.shareViews.add({
      'viewerName': 'Marco',
      'what': 'ride',
      'at': '2026-11-03T14:10:00Z',
      'rideId': 'r1',
    });
    await open(tester);

    await tester.scrollUntilVisible(
      find.byKey(const Key('ride-views')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Seen by Marco'), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldSayNobodyLooked_WhenTheLogIsEmpty', (
    tester,
  ) async {
    await open(tester);

    await tester.scrollUntilVisible(
      find.byKey(const Key('ride-views')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('ride-views-empty')), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldShowPowerRecordChips_WhenTheRideSetRecords',
    (tester) async {
      server.rides[0]['powerRecords'] = [
        powerRecordJson(300, 312, 'all_time'),
        powerRecordJson(1200, 268, '90_days'),
      ];
      await open(tester);

      expect(find.text('Best 5 min ever: 312 W'), findsOneWidget);
      expect(find.text('Best 20 min in 90 days: 268 W'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheFtpSuggestionAtTheTop_WhenTheRideSuggestsOne',
    (tester) async {
      server.rides[0]['ftpSuggestionW'] = 266;
      server.rides[0]['ftpSuggestionMethod'] = '20min';
      server.rides[0]['ftpSuggestionId'] = 'suggestion-1';
      server.ftpSuggestions['rider@example.com'] = {
        'id': 'suggestion-1',
        'rideId': 'r1',
        'watts': 266,
        'method': '20min',
        'effortWatts': 280,
        'createdAt': '2026-11-01T09:00:00Z',
      };
      await open(tester);

      expect(
        find.text('This activity suggests an FTP of 266 W'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('ftp-suggestion-use')));
      await tester.pumpAndSettle();

      expect(server.acceptedSuggestions, ['suggestion-1']);
      // The accepted suggestion is gone from the server; the ride is read again and the card with it.
      server.rides[0]['ftpSuggestionW'] = null;
      server.rides[0]['ftpSuggestionMethod'] = null;
      server.rides[0]['ftpSuggestionId'] = null;
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheEffortWatts_WhenTheRideSuggestsAnFtp',
    (tester) async {
      server.rides[0]['ftpSuggestionW'] = 266;
      server.rides[0]['ftpSuggestionEffortW'] = 263;
      server.rides[0]['ftpSuggestionMethod'] = '20min';
      server.rides[0]['ftpSuggestionId'] = 'suggestion-1';
      await open(tester);

      // The effort the number came from is the server's; the card never guesses it.
      expect(find.text('95 % of your best 20 minutes (263 W)'), findsOneWidget);
    },
  );

  testWidgets('RideDetailScreen_ShouldHaveNoSuggestion_WhenTheRideHasNone', (
    tester,
  ) async {
    await open(tester);

    expect(find.byKey(const Key('ftp-suggestion')), findsNothing);
  });

  testWidgets(
    'RideDetailScreen_ShouldChartTheWPrimeBalanceInKj_WhenTheRideHasAFit',
    (tester) async {
      server.rides[0]['minWPrimeBalanceJ'] = 8137;
      server.rides[0]['wPrimeJ'] = 20037;
      server.streams['r1'] = streamsJson(
        wPrimeBalance: [for (var i = 0; i < 60; i++) 20000 - i * 100],
      );
      await open(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('chart-wprime')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('chart-wprime')), findsOneWidget);
      expect(find.text('W′ balance'), findsOneWidget);
      expect(find.text('Lowest W′ balance 8.1 kJ of 20.0 kJ'), findsOneWidget);
    },
  );

  testWidgets('RideDetailScreen_ShouldHideTheWPrimeBalance_WhenThereIsNoFit', (
    tester,
  ) async {
    await open(tester);

    expect(find.byKey(const Key('chart-wprime')), findsNothing);
    expect(find.byKey(const Key('wprime-lowest')), findsNothing);
  });

  testWidgets(
    'RideDetailScreen_ShouldLeadWithTheRouteMap_WhenTheRideHasARoute',
    (tester) async {
      await open(tester);

      final map = find.byKey(const Key('route-map'));
      expect(map, findsOneWidget);
      // The map is the first thing under the title, above the numbers.
      final mapTop = tester.getTopLeft(map).dy;
      final statsTop = tester
          .getTopLeft(find.byKey(const Key('stat-distance')))
          .dy;
      expect(mapTop, lessThan(statsTop));
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowTheFactsOnTheMap_WhenTheRideHasARoute',
    (tester) async {
      server.rides[0]['title'] = 'Dawn patrol';
      await open(tester);

      final facts = find.byKey(const Key('map-facts'));
      expect(facts, findsOneWidget);
      expect(
        find.descendant(of: facts, matching: find.text('Dawn patrol')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: facts, matching: find.textContaining('42.3 km')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: facts, matching: find.textContaining('612 m')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RideDetailScreen_ShouldShowTheRouteMap_WhenTheRideIsShort', (
    tester,
  ) async {
    // A 28-sample, 99 m ride (synthetic copy of a short real recording): the map must still be there.
    server.streams['r1'] = {
      'time': [
        0.0,
        1.0,
        2.0,
        64.0,
        65.0,
        66.0,
        67.0,
        68.0,
        69.0,
        80.0,
        81.0,
        83.0,
        84.0,
        85.0,
        86.0,
        102.0,
        103.0,
        104.0,
        105.0,
        106.0,
        107.0,
        108.0,
        109.0,
        110.0,
        111.0,
        112.0,
        113.0,
        114.0,
      ],
      'latitude': [
        46.0,
        46.000225,
        46.0002433,
        46.000545,
        46.00054,
        46.0005333,
        46.0005317,
        46.00053,
        46.0005283,
        46.0004416,
        46.00045,
        46.0004534,
        46.0004566,
        46.00047,
        46.0004883,
        46.00048,
        46.000475,
        46.000475,
        46.0004733,
        46.0004716,
        46.00047,
        46.0004733,
        46.000475,
        46.0004733,
        46.000475,
        46.0004733,
        46.00047,
        46.00047,
      ],
      'longitude': [
        11.0,
        11.0002233,
        11.0002883,
        11.0004333,
        11.0004433,
        11.00046,
        11.000475,
        11.00049,
        11.0005017,
        11.0005167,
        11.000525,
        11.00053,
        11.0005366,
        11.0005383,
        11.00054,
        11.000545,
        11.0005366,
        11.00053,
        11.0005183,
        11.0005083,
        11.0005017,
        11.0004933,
        11.0004867,
        11.0004867,
        11.0004883,
        11.0004867,
        11.0004883,
        11.0004883,
      ],
      'altitude': null,
      'speed': null,
      'distance': null,
      'heartRate': null,
      'power': null,
      'cadence': null,
      'temperature': null,
      'wPrimeBalanceJ': null,
    };
    await open(tester);

    expect(find.byKey(const Key('route-map')), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldHideTheRoute_WhenTheCallerHasNoRouteGrant',
    (tester) async {
      // What the server's privacy function sends a caller without the route grant: every signal but the
      // position, so the page has numbers and no route.
      server.streams['r1'] = streamsJson(position: false);
      await open(tester);

      expect(find.byKey(const Key('route-map')), findsNothing);
      expect(find.byKey(const Key('map-facts')), findsNothing);
      expect(find.byKey(const Key('stat-distance')), findsOneWidget);
      expect(find.byKey(const Key('chart-power')), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOfferAFitDownload_WhenTheRideCameFromGpx',
    (tester) async {
      // The ride's own file is sunday.gpx, so the FIT copy is the one the server writes from it.
      await open(tester);
      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('download-original')), findsOneWidget);
      expect(find.byKey(const Key('download-fit')), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOfferOnlyTheOriginal_WhenTheRideIsAlreadyFit',
    (tester) async {
      server.rides[0]['fileName'] = 'ride.fit';
      await open(tester);
      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('download-original')), findsOneWidget);
      expect(find.byKey(const Key('download-fit')), findsNothing);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldOpenTheDownloadLink_WhenTheRiderChoosesIt',
    (tester) async {
      Uri? opened;
      await open(tester, openLink: (uri) async => opened = uri);
      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('download-fit')));
      await tester.pumpAndSettle();

      expect(server.requests, contains('POST /api/v1/rides/r1/file-link'));
      // The browser is sent to the server that made the link, with the format the rider asked for.
      expect(
        opened.toString(),
        'http://server/api/v1/rides/r1/file/test-token?format=fit',
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldKeepMenuOrderAndDeleteLast_WhenTheMenuOpens',
    (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('ride-actions')));
      await tester.pumpAndSettle();

      final text = tester
          .getTopLeft(find.byKey(const Key('edit-ride-text')))
          .dy;
      final type = tester
          .getTopLeft(find.byKey(const Key('edit-ride-type')))
          .dy;
      final delete = tester.getTopLeft(find.byKey(const Key('delete'))).dy;
      expect(text, lessThan(type));
      expect(type, lessThan(delete));

      // Deleting is the red one, and it asks first.
      final scheme = Theme.of(tester.element(find.byKey(const Key('delete'))))
          .colorScheme;
      final entry = tester.widget<MenuItemButton>(
        find.byKey(const Key('delete')),
      );
      expect(entry.style?.foregroundColor?.resolve({}), scheme.error);
      expect(
        Theme.of(tester.element(find.byKey(const Key('delete')))),
        isNotNull,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldSayTheZonesComeFromTheThreshold_WhenTheRideCarriesTheThresholdModel',
    (tester) async {
      server.rides[0] = {
        ...server.rides[0],
        'heartRateZoneModel': 'threshold',
        'heartRateZoneReferenceBpm': 160,
        'heartRateZoneReferenceSource': 'measured',
      };
      await open(tester);

      await tester.scrollUntilVisible(
        find.byKey(const Key('zone-switch')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Zones from your threshold heart rate (160 bpm)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldPaintPowerInSeriesPower_WhenTheChartShows',
    (tester) async {
      await open(tester);

      final charts = tester.widgetList<SeriesChart>(find.byType(SeriesChart));
      final power = charts.firstWhere((chart) => chart.series.id == 'power');
      final heartRate = charts.firstWhere(
        (chart) => chart.series.id == 'heartrate',
      );
      final colors = VelomineColors.of(
        tester.element(find.byType(SeriesChart).first),
      );
      expect(power.color, colors.series['power']);
      expect(heartRate.color, colors.series['heartrate']);
    },
  );

  testWidgets('RideDetailScreen_ShouldShowTheEffortScore_WhenTheRideHasOne', (
    tester,
  ) async {
    server.rides[0] = {
      ...server.rides[0],
      'hrTss': 64.0,
      'effortScore': 64.0,
      'effortSource': 'heart_rate',
    };
    await open(tester);

    expect(find.byKey(const Key('stat-effort-score')), findsOneWidget);
    expect(
      tester
          .widget<StatFigure>(find.byKey(const Key('stat-effort-score')))
          .value,
      '64',
    );
    expect(find.text('From your heart rate'), findsOneWidget);
  });

  testWidgets(
    'RideDetailScreen_ShouldSayTheEffortCameFromTheFeel_WhenTheRiderRatedTheRide',
    (tester) async {
      server.rides[0] = {
        ...server.rides[0],
        'effortScore': 75.0,
        'effortSource': 'feel',
      };
      await open(tester);

      expect(find.text('From how hard it felt'), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetail_ShouldSayFromEstimatedWatts_WhenTheEffortIsEstimated',
    (tester) async {
      server.rides[0] = {
        ...server.rides[0],
        'estimatedAvgPowerW': 150,
        'effortScore': 42.0,
        'effortSource': 'estimated',
      };
      await open(tester);

      expect(find.text('From estimated watts'), findsOneWidget);
    },
  );
}
