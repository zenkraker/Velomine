import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/core/timing.dart';

import 'package:velomine/features/rides/rides_screen.dart';
import 'package:velomine/features/rides/rides_view_model.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// A ride starting on Nov [day] 2026 at 07:[minute] UTC, its id. Each start is its own, so no upload is a duplicate.
  Future<String> ride(
    WidgetTester tester, {
    int day = 2,
    int minute = 0,
    int seconds = 600,
    String name = 'Morning ride',
    String? discipline,
    String? assist,
    String? environment,
    bool? commute,
  }) => tester.given(() async {
    final id = (await server.upload(
      rider,
      file: gpxRide(
        start: DateTime.utc(2026, 11, day, 7, minute),
        seconds: seconds,
        name: name,
      ),
      name: 'ride-$day-$minute.gpx',
    )).id;
    if (discipline != null ||
        assist != null ||
        environment != null ||
        commute != null) {
      await RidesApi(await server.as(rider)).setRideType(
        id,
        SetRideTypeRequest(
          discipline: Optional.present(discipline),
          assist: Optional.present(assist),
          environment: Optional.present(environment),
          commute: Optional.present(commute),
        ),
      );
    }
    return id;
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/home/activities');
  }

  Future<void> pickType(WidgetTester tester, String key) async {
    await tapAndSettle(tester, find.byKey(const Key('ride-type-menu')));
    await tapAndSettle(tester, find.byKey(Key('filter-$key')));
  }

  testWidgets(
    'RidesScreen_ShouldOfferBothWaysIn_WhenTheUploadButtonIsPressed',
    (tester) async {
      await open(tester, size: const Size(1300, 900));

      await tapAndSettle(tester, find.byKey(const Key('upload')));

      expect(find.byKey(const Key('upload-browse')), findsOneWidget);
      expect(find.byKey(const Key('import-strava')), findsOneWidget);
    },
  );

  testWidgets(
    'RidesScreen_ShouldKeepItsScroll_WhenTheMemberComesBackToTheTab',
    (tester) async {
      final first = await ride(tester, minute: 59);
      for (var i = 0; i < 11; i++) {
        await ride(tester, minute: i);
      }
      await open(tester, size: const Size(320, 640));

      ScrollableState list() => tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(RidesScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.drag(find.byKey(Key('ride-$first')), const Offset(0, -400));
      await settle(tester);
      final offset = list().position.pixels;
      expect(offset, greaterThan(0));

      await tapAndSettle(tester, find.byKey(const Key('tab-progress')));
      await goTo(tester, '/home/activities');

      expect(list().position.pixels, closeTo(offset, 1));
    },
  );

  testWidgets('RidesScreen_ShouldShowNoRides_WhenThereAreNone', (tester) async {
    await open(tester);

    expect(find.byKey(const Key('no-rides')), findsOneWidget);
  });

  testWidgets(
    'RidesScreen_ShouldShowAFilterBadgeOnTheButton_WhenAFilterIsActive',
    (tester) async {
      await ride(tester, discipline: 'road');
      await open(tester, size: const Size(390, 844));

      Badge badge() => tester.widget<Badge>(
        find.descendant(
          of: find.byKey(const Key('rides-filter')),
          matching: find.byType(Badge),
        ),
      );
      expect(badge().isLabelVisible, isFalse);

      await tapAndSettle(tester, find.byKey(const Key('rides-filter')));
      await tapAndSettle(tester, find.byKey(const Key('filter-gravel')));
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);

      expect(badge().isLabelVisible, isTrue);
    },
  );

  testWidgets(
    'RidesScreen_ShouldFilterFromOneSheet_WhenTheFilterButtonIsPressed',
    (tester) async {
      final road = await ride(tester, discipline: 'road');
      await open(tester, size: const Size(390, 844));

      // The chips and the search are not on the list itself.
      expect(find.byKey(const Key('filter-gravel')), findsNothing);
      expect(find.byKey(const Key('ride-search')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('rides-filter')));

      expect(find.byKey(const Key('ride-search')), findsOneWidget);
      expect(find.byKey(const Key('ride-dates')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('filter-gravel')));
      expect(find.byKey(Key('ride-$road')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('rides-filter-close')));
      expect(find.byKey(const Key('rides-filter-drawer')), findsNothing);
    },
  );

  // 5401 one-second points 8 m apart: 43.2 km in 1 h 30 min, 8 m/s = 28.8 km/h, at 190 W and 148 bpm.
  Future<void> numbers(WidgetTester tester) => tester.given(
    () => server.upload(
      rider,
      file: gpxRide(seconds: 5401, power: (_) => 190, heartRate: (_) => 148),
    ),
  );

  testWidgets('RidesScreen_ShouldShowRideNumbers_WhenReady', (tester) async {
    await numbers(tester);
    await open(tester);

    for (final text in [
      '43.2 km',
      '1 h 30 min',
      '28.8 km/h',
      '190 W',
      '148 bpm',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('RidesScreen_ShouldShowMiles_WhenUnitsAreImperial', (
    tester,
  ) async {
    rider = await tester.given(
      () => server.add('imperial@example.com', units: 'imperial'),
    );
    await numbers(tester);
    await open(tester);

    // 43.2 km / 1.609344 = 26.84 mi; 28.8 km/h = 17.90 mph.
    for (final text in ['26.8 mi', '17.9 mph', '190 W']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('43.2 km'), findsNothing);
  });

  testWidgets('RidesScreen_ShouldSayNoData_WhenTheFileHasNoSamples', (
    tester,
  ) async {
    // A minute standing still: read, but with no distance and no moving time.
    final id = await tester.given(
      () async =>
          (await server.upload(rider, file: gpxRide(seconds: 60, speed: 0))).id,
    );
    await open(tester);

    expect(find.byKey(Key('ride-$id')), findsOneWidget);
    expect(find.byKey(const Key('ride-no-data')), findsOneWidget);
    expect(find.text('0.0 km'), findsNothing);
  });

  testWidgets('RidesScreen_ShouldExplainFailure_WhenReadFails', (tester) async {
    final run = utf8
        .decode(gpxRide())
        .replaceFirst('<type>cycling</type>', '<type>running</type>');
    final failed = await tester.given(
      () => server.upload(rider, file: utf8.encode(run), name: 'run.gpx'),
    );
    await open(tester);

    expect(failed.status, 'failed');
    expect(find.byKey(Key('ride-${failed.id}')), findsOneWidget);
    expect(find.text('This is not a cycling activity.'), findsOneWidget);
  });

  testWidgets('RidesScreen_ShouldShowRideBecomingReady_WhenAFileIsUploaded', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      pickFile: () async =>
          gpxFile(bytes: gpxRide(seconds: 5401, power: (_) => 190)),
    );
    await goTo(tester, '/home/activities');

    await tapAndSettle(tester, find.byKey(const Key('upload')));
    await tester.tap(find.byKey(const Key('upload-browse')));
    await waitFor(tester, find.text('43.2 km'));

    expect(find.text('190 W'), findsOneWidget);
    expect(find.byKey(const Key('processing')), findsNothing);
    // The list can show the ready ride before the upload's own watch looks again: it looks once more and stops.
    await tester.pump(AppTiming.importPoll);
    await settle(tester);
  });

  testWidgets('RidesScreen_ShouldUploadNothing_WhenCancelled', (tester) async {
    await startApp(tester, server, as: rider, pickFile: () async => null);
    await goTo(tester, '/home/activities');

    await tapAndSettle(tester, find.byKey(const Key('upload')));
    await tapAndSettle(tester, find.byKey(const Key('upload-browse')));

    expect(
      server.client.requests,
      isNot(contains('POST /api/v1/rides/uploads')),
    );
    expect(find.byKey(const Key('no-rides')), findsOneWidget);
  });

  testWidgets(
    'RidesScreen_ShouldShowTheRideTypeChips_WhenTheRideHasDimensions',
    (tester) async {
      await ride(
        tester,
        discipline: 'gravel',
        assist: 'ebike',
        environment: 'indoor',
        commute: true,
      );
      await open(tester);

      for (final key in [
        'discipline-gravel',
        'assist-ebike',
        'environment-indoor',
        'commute',
      ]) {
        expect(find.byKey(Key('ride-type-$key')), findsOneWidget, reason: key);
      }
    },
  );

  testWidgets(
    'RidesScreen_ShouldShowOnlyOneSurface_WhenTheGravelFilterIsChosen',
    (tester) async {
      final road = await ride(tester, discipline: 'road');
      final gravel = await ride(tester, minute: 30, discipline: 'gravel');
      await open(tester);
      expect(find.byKey(Key('ride-$road')), findsOneWidget);
      expect(find.byKey(Key('ride-$gravel')), findsOneWidget);

      await pickType(tester, 'gravel');

      expect(find.byKey(Key('ride-$gravel')), findsOneWidget);
      expect(find.byKey(Key('ride-$road')), findsNothing);
    },
  );

  testWidgets(
    'RidesScreen_ShouldShowOnlyTheChosenDiscipline_WhenTheFilterChangesDuringALoad',
    (tester) async {
      final road = await ride(tester, discipline: 'road');
      final gravel = await ride(tester, minute: 30, discipline: 'gravel');
      await open(tester);

      final gate = server.client.delayNext('/api/v1/rides');
      await tapAndSettle(tester, find.byKey(const Key('ride-type-menu')));
      await tester.tap(find.byKey(const Key('filter-gravel')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('ride-type-menu')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.byKey(const Key('filter-road')));
      await tester.pump(const Duration(milliseconds: 400));

      gate.complete();
      await settle(tester);

      expect(find.byKey(Key('ride-$road')), findsOneWidget);
      expect(find.byKey(Key('ride-$gravel')), findsNothing);
    },
  );

  testWidgets(
    'RidesScreen_ShouldAskForOnlyThePlaceOrTheCommute_WhenTheMenuChoiceChanges',
    (tester) async {
      final indoor = await ride(tester, environment: 'indoor');
      final commute = await ride(tester, minute: 30, commute: true);
      await open(tester);

      // Indoor is a place, never a discipline: the server would refuse it there.
      await pickType(tester, 'indoor');
      expect(find.byKey(Key('ride-$indoor')), findsOneWidget);
      expect(find.byKey(Key('ride-$commute')), findsNothing);

      // The menu is one choice: the place the rider left is not asked for any more.
      await pickType(tester, 'commute');
      expect(find.byKey(Key('ride-$commute')), findsOneWidget);
      expect(find.byKey(Key('ride-$indoor')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('ride-type-menu')),
          matching: find.text('Commute'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('RidesScreen_ShouldMakeUpATitle_WhenTheRideHasNone', (
    tester,
  ) async {
    // 07:00 UTC in a UTC clock is the morning.
    await ride(tester, name: '', discipline: 'gravel');
    await open(tester);

    expect(find.text('Morning gravel activity'), findsOneWidget);
  });

  testWidgets('RidesScreen_ShouldFindRidesByAWord_WhenTheMemberSearches', (
    tester,
  ) async {
    await ride(tester, name: 'Gravel with Marco');
    await ride(tester, minute: 30, name: 'Road loop');
    await open(tester);

    await tester.enterText(find.byKey(const Key('ride-search')), 'marco');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);

    expect(find.text('Gravel with Marco'), findsOneWidget);
    expect(find.text('Road loop'), findsNothing);
  });

  testWidgets('RidesScreen_ShouldExplainAndClear_WhenNothingMatchesTheSearch', (
    tester,
  ) async {
    await ride(tester, name: 'Gravel with Marco');
    await open(tester);

    await tester.enterText(find.byKey(const Key('ride-search')), 'nothing');
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
    expect(find.byKey(const Key('no-rides-match')), findsOneWidget);
    expect(find.text('No activities match.'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('clear-filters')));

    expect(find.text('Gravel with Marco'), findsOneWidget);
    expect(find.byKey(const Key('no-rides-match')), findsNothing);
  });

  testWidgets('RidesScreen_ShouldNarrowToTheChosenDays_WhenADateRangeIsSet', (
    tester,
  ) async {
    final first = await ride(tester, day: 1);
    final fifth = await ride(tester, day: 5);
    await open(tester);

    // Not awaited: the load is real IO, which only settle lets through.
    final narrowed = containerOf(tester)
        .read(ridesViewModelProvider.notifier)
        .setDateRange((from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 1)));
    await settle(tester);
    await narrowed;

    expect(find.byKey(Key('ride-$first')), findsOneWidget);
    expect(find.byKey(Key('ride-$fifth')), findsNothing);
    expect(find.byKey(const Key('ride-dates-chip')), findsOneWidget);

    await tapAndSettle(tester, find.byTooltip('Remove the date filter'));

    expect(find.byKey(Key('ride-$first')), findsOneWidget);
    expect(find.byKey(Key('ride-$fifth')), findsOneWidget);
    expect(find.byKey(const Key('ride-dates-chip')), findsNothing);
  });

  testWidgets('RidesScreen_ShouldNotOverflow_WhenWidthIs390_600And1300', (
    tester,
  ) async {
    final id = await ride(tester, seconds: 5401);
    await open(tester, size: const Size(390, 2400));

    await atWidths(tester, [390, 600, 1300], (_) async {
      expect(find.byKey(Key('ride-$id')), findsOneWidget);
    });
  });

  testWidgets('RidesScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await ride(tester, seconds: 5401);
    await open(tester, size: const Size(390, 2600));

    expect(tester.takeException(), isNull);
  });
}
