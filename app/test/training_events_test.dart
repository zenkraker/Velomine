import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/widgets/kit_switch.dart';
import 'package:velomine/features/training/event_text.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Training › Events: the list, the form, the route an event is about and *Prepare for this event*.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<TrainingApi> training() async => TrainingApi(await server.as(rider));

  /// Today in the rider's calendar, which is UTC for a new account.
  DateTime today() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  String day(DateTime date) => date.toIso8601String().substring(0, 10);

  /// An event [daysFromToday] days away; its id.
  Future<String> event(
    WidgetTester tester, {
    String name = 'Gran Fondo',
    int daysFromToday = 10,
    String kind = 'sportive',
    double? distanceM,
    bool prepare = false,
    double? expectedTimeS,
  }) => tester.given(
    () async => (await (await training()).addEvent(
      EventRequest(
        name: name,
        date: today().add(Duration(days: daysFromToday)),
        kind: Optional.present(kind),
        distanceM: Optional.present(distanceM),
        prepare: Optional.present(prepare),
        expectedTimeS: Optional.present(expectedTimeS),
      ),
    ))!.id,
  );

  Future<List<EventResponse>> events(WidgetTester tester) =>
      tester.given(() async => (await (await training()).listEvents())!.events);

  Future<String> route(WidgetTester tester, {String name = 'Lake loop'}) =>
      tester.given(
        () async => (await RoutesApi(await server.as(rider)).createRoute(
          CreateRouteRequest(
            name: name,
            surface: 'road',
            latitude: Optional.present([
              for (var i = 0; i < 30; i++) 46 + i * 0.002,
            ]),
            longitude: Optional.present([for (var i = 0; i < 30; i++) 9.0]),
            elevation: Optional.present([
              for (var i = 0; i < 30; i++) 300.0 + i * 4,
            ]),
          ),
        ))!.id,
      );

  Future<void> open(
    WidgetTester tester, {
    String path = '/training/events',
    double width = 1000,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider, overrides: overrides);
    await goTo(tester, path);
  }

  Future<void> openMenu(WidgetTester tester, String id, String entry) async {
    await tapAndSettle(tester, find.byKey(Key('event-actions-$id')));
    await tapAndSettle(tester, find.byKey(Key('event-$entry-$id')));
  }

  /// A ride on 2 Nov 2026 at [hour] UTC, its id: the day [pastDay] events are put on.
  final rideDay = DateTime(2026, 11, 2);
  Future<String> ride(WidgetTester tester, {int hour = 9}) => tester.given(
    () async => (await server.upload(
      rider,
      file: gpxRide(start: DateTime.utc(2026, 11, 2, hour), seconds: 30),
      name: 'ride-$hour.gpx',
    )).id,
  );

  Future<void> typeIn(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.pump();
  }

  test('ParseExpectedTime_ShouldReadHoursAndMinutes_WhenTheRiderTypesThem', () {
    // 5 h 15 = 5 × 3600 + 15 × 60 = 18 900 s; a bare number is hours: 5.5 h = 19 800 s.
    expect(parseExpectedTime('5 h 15'), 18900);
    expect(parseExpectedTime('5h15'), 18900);
    expect(parseExpectedTime('5:15'), 18900);
    expect(parseExpectedTime('5 h'), 18000);
    expect(parseExpectedTime('5,5'), 19800);
    expect(parseExpectedTime('5 h 75'), isNull);
    expect(parseExpectedTime('soon'), isNull);
  });

  testWidgets(
    'EventsScreen_ShouldListTheNextEventFirstWithDaysAndType_WhenThereAreSeveral',
    (tester) async {
      await event(
        tester,
        name: 'Lake Iseo club tour',
        daysFromToday: 57,
        kind: 'tour',
      );
      await event(
        tester,
        name: 'Granfondo Bergamo',
        daysFromToday: 36,
        distanceM: 122000,
      );
      await event(tester, name: 'Old race', daysFromToday: -20, kind: 'race');
      await open(tester);

      expect(
        find.text(
          'Races, sportives and tours on a date. Switch on Prepare for this event to count one as a goal.',
        ),
        findsOneWidget,
      );
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('2 events'), findsOneWidget);
      expect(find.text('Past'), findsOneWidget);
      // The nearest first, then the next one, then what is past.
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Granfondo Bergamo'), lessThan(top('Lake Iseo club tour')));
      expect(top('Lake Iseo club tour'), lessThan(top('Old race')));
      expect(
        find.textContaining('Sportive · in 36 days · 122 km'),
        findsOneWidget,
      );
      expect(find.textContaining('Tour · in 57 days'), findsOneWidget);
      expect(find.textContaining('· Race'), findsOneWidget);
    },
  );

  testWidgets(
    'EventsScreen_ShouldCallSportiveGranfondo_WhenTheAccountIsItalian',
    (tester) async {
      rider = await tester.given(
        () => server.add('italiano@example.com', language: 'it'),
      );
      await event(
        tester,
        name: 'Bergamo',
        daysFromToday: 36,
        distanceM: 122000,
      );
      await open(tester);

      expect(
        find.textContaining('Granfondo · tra 36 giorni · 122 km'),
        findsOneWidget,
      );
      expect(find.text('Prepararsi per questo evento'), findsOneWidget);
    },
  );

  testWidgets('EventsScreen_ShouldSayYouDoNotNeedOne_WhenThereAreNoEvents', (
    tester,
  ) async {
    await open(tester);

    expect(
      find.text("You don't need an event to ride or build your week."),
      findsOneWidget,
    );
    expect(find.byKey(const Key('add-event')), findsOneWidget);
  });

  testWidgets('EventsScreen_ShouldLinkTheRide_WhenAPastEventHasOne', (
    tester,
  ) async {
    final linked = await ride(tester);
    final id = await tester.given(
      () async => (await (await training()).addEvent(
        EventRequest(name: 'Tour of the Lakes', date: rideDay),
      ))!.id,
    );
    await open(tester);

    // The only ride of that day was linked by the server: the card links to it.
    expect((await events(tester)).single.rideId, linked);
    await tapAndSettle(tester, find.byKey(Key('event-ride-$id')));
    expect(find.textContaining('Tour of the Lakes'), findsWidgets);
    expect(find.byKey(const Key('ride-event')), findsOneWidget);
  });

  testWidgets('EventForm_ShouldSaveTypedNumbersAndTime_WhenThereIsNoRoute', (
    tester,
  ) async {
    await open(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    // The switch is off until the rider turns it on, with its help under it.
    expect(
      tester
          .widget<KitSwitchListTile>(find.byKey(const Key('event-prepare')))
          .value,
      isFalse,
    );
    expect(
      find.text(
        'Your plan builds up to this event, starting about 12 weeks before.',
      ),
      findsOneWidget,
    );
    await typeIn(tester, 'event-name', 'Granfondo Bergamo');
    await typeIn(tester, 'event-distance', '122');
    await typeIn(tester, 'event-climbing', '2140');
    await typeIn(tester, 'event-time', '5 h 15');
    await typeIn(tester, 'event-notes', 'Pace the first climb');
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    final saved = (await events(tester)).single;
    expect(saved.name, 'Granfondo Bergamo');
    expect((saved.distanceM, saved.elevationGainM), (122000, 2140));
    expect((saved.expectedTimeS, saved.expectedTimeSource), (18900, 'typed'));
    expect(saved.notes, 'Pace the first climb');
    expect(saved.prepare, isFalse);
    expect(find.text('Granfondo Bergamo'), findsOneWidget);
  });

  testWidgets('EventForm_ShouldRefuseATimeItCannotRead_WhenSaving', (
    tester,
  ) async {
    await open(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    await typeIn(tester, 'event-name', 'Tour');
    await typeIn(tester, 'event-time', 'soon');
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    expect(
      find.text('Write the time as hours and minutes, like 5 h 15.'),
      findsOneWidget,
    );
    expect(await events(tester), isEmpty);
  });

  testWidgets('EventForm_ShouldRefuseAnEventWithoutAName_WhenSaving', (
    tester,
  ) async {
    await open(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    await tapAndSettle(tester, find.byKey(const Key('event-kind')));
    await tapAndSettle(tester, find.text('Sportive (Granfondo)').last);
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    expect(find.text('Give the event a name.'), findsOneWidget);
    expect(await events(tester), isEmpty);
  });

  testWidgets('EventForm_ShouldAttachARouteFromTheLibrary_WhenOneIsPicked', (
    tester,
  ) async {
    final id = await route(tester);
    await open(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    await typeIn(tester, 'event-name', 'Lake day');
    await tapAndSettle(tester, find.byKey(const Key('event-route-attach')));
    await tapAndSettle(tester, find.byKey(Key('pick-route-$id')));
    // With a route the typed distance and climbing are gone: the route's own are used.
    expect(find.text('Lake loop'), findsOneWidget);
    expect(find.byKey(const Key('event-distance')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    final saved = (await events(tester)).single;
    expect(saved.routeId, id);
    expect(saved.distanceM, greaterThan(0));
    expect(saved.longestClimbM, isNotNull);
    expect(find.byKey(Key('event-route-${saved.id}')), findsOneWidget);
  });

  testWidgets('EventForm_ShouldAttachAGpxFileAsARoute_WhenTheFileIsChosen', (
    tester,
  ) async {
    await open(
      tester,
      overrides: [
        gpxFilePickerProvider.overrideWithValue(
          () async => gpxFile(name: 'Sunday climb.gpx'),
        ),
      ],
    );

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    await typeIn(tester, 'event-name', 'Sunday climb');
    await tapAndSettle(tester, find.byKey(const Key('event-route-attach')));
    await tapAndSettle(tester, find.byKey(const Key('event-route-gpx')));
    expect(find.text('Sunday climb'), findsWidgets);
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    // The file became a route of the rider's, and the event is about it.
    final routes = await tester.given(
      () async =>
          (await RoutesApi(await server.as(rider)).listMyRoutes())!.routes,
    );
    expect(routes.single.name, isNotEmpty);
    final saved = (await events(tester)).single;
    expect(saved.routeId, routes.single.id);
    expect(saved.distanceM, closeTo(routes.single.distanceM, 1));
  });

  testWidgets('EventForm_ShouldDetachTheRoute_WhenItIsRemoved', (tester) async {
    final routeId = await route(tester);
    final id = await tester.given(
      () async => (await (await training()).addEvent(
        EventRequest(
          name: 'Lake day',
          date: today().add(const Duration(days: 20)),
          routeId: Optional.present(routeId),
        ),
      ))!.id,
    );
    await open(tester);

    await openMenu(tester, id, 'edit');
    await tapAndSettle(tester, find.byKey(const Key('event-route-remove')));
    await typeIn(tester, 'event-distance', '90');
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    final saved = (await events(tester)).single;
    expect(
      (saved.routeId, saved.distanceM, saved.longestClimbM),
      (null, 90000, null),
    );
  });

  testWidgets('EventForm_ShouldPrepareTheEvent_WhenTheSwitchIsOnAndSaved', (
    tester,
  ) async {
    final id = await event(tester, daysFromToday: 42);
    await open(tester);

    await openMenu(tester, id, 'edit');
    await tapAndSettle(tester, find.byKey(const Key('event-prepare')));
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    final saved = (await events(tester)).single;
    expect(
      (saved.prepare, saved.steersPlan, saved.preparationWeeks),
      (true, true, 6),
    );
    expect(
      find.text('6 weeks to go: your plan makes the most of them'),
      findsOneWidget,
    );
  });

  testWidgets('EventForm_ShouldNotOfferPrepare_WhenTheEventIsToday', (
    tester,
  ) async {
    final id = await event(tester, daysFromToday: 0);
    await open(tester);

    await openMenu(tester, id, 'edit');

    // An event today cannot be prepared for: the switch is off and says why.
    expect(
      tester
          .widget<KitSwitchListTile>(find.byKey(const Key('event-prepare')))
          .onChanged,
      isNull,
    );
    expect(
      find.text('Only an event after today can be prepared for.'),
      findsOneWidget,
    );
    expect(find.byKey(Key('event-prepare-$id')), findsNothing);
  });

  testWidgets(
    'EventsScreen_ShouldSayWhenPreparationStarts_WhenTheEventIsFarAway',
    (tester) async {
      // 100 days away: the 12 weeks (84 days) begin in 16 days.
      final id = await event(tester, daysFromToday: 100);
      await open(tester);

      await tapAndSettle(tester, find.byKey(Key('event-prepare-$id')));

      final start = today().add(const Duration(days: 16));
      expect((await events(tester)).single.prepare, isTrue);
      expect(find.text('On calendar'), findsNothing);
      expect(find.text('Preparing'), findsOneWidget);
      expect(
        find.textContaining('Preparation starts on ${start.day} '),
        findsOneWidget,
      );
      expect(find.text('Sessions made easy count as done'), findsOneWidget);
    },
  );

  testWidgets(
    'EventsScreen_ShouldCountTheWeeksLeft_WhenTheEventIsSwitchedOnSixWeeksBefore',
    (tester) async {
      final id = await event(tester, daysFromToday: 42);
      await open(tester);

      await tapAndSettle(tester, find.byKey(Key('event-prepare-$id')));

      // Switched on 42 days before: a 6-week preparation that starts today.
      expect(
        find.text('6 weeks to go: your plan makes the most of them'),
        findsOneWidget,
      );
      expect((await events(tester)).single.preparationWeeks, 6);
    },
  );

  testWidgets(
    'EventsScreen_ShouldShowTheWeekAndShare_WhenPreparationHasStarted',
    (tester) async {
      final id = await event(tester, daysFromToday: 36, prepare: true);
      // No endpoint switches an event on in the past: it started 48 days ago, so 36 + 48 = 84 days, 12 weeks.
      await tester.given(
        () => server.sql(
          "UPDATE training.events SET prepare_started_on = date '${day(today().subtract(const Duration(days: 48)))}' WHERE id = '$id'",
        ),
      );
      await open(tester);

      // 48 days in: 48 / 7 = 6, plus 1 = week 7 of 12.
      final start = today().subtract(const Duration(days: 48));
      expect(
        find.textContaining('Preparation started ${start.day} '),
        findsOneWidget,
      );
      expect(find.textContaining('week 7 of 12'), findsOneWidget);
    },
  );

  testWidgets(
    'EventsScreen_ShouldNameTheNearestEvent_WhenAnotherOneSteersThePlan',
    (tester) async {
      await event(
        tester,
        name: 'Granfondo Bergamo',
        daysFromToday: 36,
        prepare: true,
      );
      final other = await event(
        tester,
        name: 'Lake Iseo club tour',
        daysFromToday: 57,
      );
      await open(tester);

      expect(find.text('Granfondo Bergamo is nearest'), findsOneWidget);
      expect(find.text('On calendar'), findsOneWidget);
      expect(
        find.text('Granfondo Bergamo shapes your weekly sessions on Training.'),
        findsOneWidget,
      );
      expect(find.byKey(Key('event-prepare-$other')), findsOneWidget);
    },
  );

  testWidgets('EventForm_ShouldEnableSaveOnlyWhileChanged_WhenEditingEvent', (
    tester,
  ) async {
    final id = await event(tester);
    await open(tester);

    await openMenu(tester, id, 'edit');
    FilledButton save() =>
        tester.widget<FilledButton>(find.byKey(const Key('event-save')));
    expect(save().onPressed, isNull);

    await typeIn(tester, 'event-notes', 'Bring a spare');
    expect(save().onPressed, isNotNull);

    await typeIn(tester, 'event-notes', '');
    expect(save().onPressed, isNull);
  });

  testWidgets('EventsScreen_ShouldAskBeforeDeleting_WhenTheMenuSaysDelete', (
    tester,
  ) async {
    final id = await event(tester);
    await open(tester);

    await openMenu(tester, id, 'delete');
    expect(await events(tester), hasLength(1));
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete-event')));

    expect(await events(tester), isEmpty);
    expect(find.byKey(Key('event-$id')), findsNothing);
  });

  testWidgets('EventsScreen_ShouldLinkTheRide_WhenOneIsPicked', (tester) async {
    // Two rides that day: the rider says which one the event was.
    final morning = await ride(tester);
    await ride(tester, hour: 16);
    final id = await tester.given(
      () async => (await (await training()).addEvent(
        EventRequest(name: 'Gran Fondo', date: rideDay),
      ))!.id,
    );
    await open(tester);
    // Both rides are there before the event is: it was linked to neither, so the rider picks.
    await tester.given(
      () async => (await training()).setEventRide(
        id,
        SetEventRideRequest(rideId: const Optional.present(null)),
      ),
    );
    await openMenu(tester, id, 'link');
    await tapAndSettle(tester, find.byKey(Key('pick-ride-$morning')));

    expect((await events(tester)).single.rideId, morning);
  });

  testWidgets('EventsScreen_ShouldUnlinkTheRide_WhenTheMenuSaysUnlink', (
    tester,
  ) async {
    final linked = await ride(tester);
    final id = await tester.given(
      () async => (await (await training()).addEvent(
        EventRequest(name: 'Gran Fondo', date: rideDay),
      ))!.id,
    );
    await open(tester);
    expect((await events(tester)).single.rideId, linked);

    await openMenu(tester, id, 'unlink');

    expect((await events(tester)).single.rideId, isNull);
  });

  testWidgets(
    'EventsScreen_ShouldRedirectTheOldAddress_WhenOpenedByProgressEvents',
    (tester) async {
      await open(tester, path: '/home');

      await goTo(tester, '/progress/events');

      expect(find.byKey(const Key('add-event')), findsOneWidget);
    },
  );

  testWidgets('EventsScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final id = await event(
      tester,
      daysFromToday: 36,
      prepare: true,
      distanceM: 122000,
    );
    await open(tester, width: 390);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('event-$id')), findsOneWidget);
    });
  });

  testWidgets('RideDetailScreen_ShouldNameTheEvent_WhenTheRideWasOne', (
    tester,
  ) async {
    final linked = await ride(tester);
    await tester.given(
      () async => (await training()).addEvent(
        EventRequest(name: 'Gran Fondo', date: rideDay),
      ),
    );
    await open(tester, path: '/rides/$linked');

    expect(find.textContaining('Gran Fondo'), findsWidgets);
    expect(find.byKey(const Key('ride-event')), findsOneWidget);
  });
}
