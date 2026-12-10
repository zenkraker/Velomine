import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<TrainingApi> training() async => TrainingApi(await server.as(rider));

  /// The day [gpxRide] rides start on by default, so an event that day has the uploaded rides to link.
  final rideDay = DateTime(2026, 11, 2);

  /// A Gran Fondo [daysFromToday] days away (a whole week by default, so the card reads the same on any day), or
  /// on [date]; its id.
  Future<String> event(
    WidgetTester tester, {
    int daysFromToday = 10,
    DateTime? date,
    String? rideId,
  }) => tester.given(() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final api = await training();
    final added = (await api.addEvent(
      EventRequest(
        name: 'Gran Fondo',
        date: date ?? today.add(Duration(days: daysFromToday)),
        kind: const Optional.present('sportive'),
        distanceM: const Optional.present(120000),
      ),
    ))!;
    if (rideId != null) {
      await api.setEventRide(
        added.id,
        SetEventRideRequest(rideId: Optional.present(rideId)),
      );
    }
    return added.id;
  });

  Future<List<EventResponse>> events(WidgetTester tester) =>
      tester.given(() async => (await (await training()).listEvents())!.events);

  /// A ride on [rideDay] at [hour]:[minute] UTC, its id.
  Future<String> ride(WidgetTester tester, {int hour = 9, int minute = 0}) =>
      tester.given(
        () async => (await server.upload(
          rider,
          file: gpxRide(
            start: DateTime.utc(2026, 11, 2, hour, minute),
            seconds: 30,
          ),
          name: 'ride-$hour-$minute.gpx',
        )).id,
      );

  Future<void> open(
    WidgetTester tester,
    String path, {
    double width = 1000,
  }) async {
    tester.view.physicalSize = Size(width, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, path);
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
  }

  Future<void> openMenu(WidgetTester tester, String id, String entry) async {
    await tapAndSettle(tester, find.byKey(Key('event-actions-$id')));
    await tapAndSettle(tester, find.byKey(Key('event-$entry-$id')));
  }

  testWidgets('NextEventCard_ShouldSayHowFarAwayItIs_WhenThereIsANextEvent', (
    tester,
  ) async {
    await event(tester);

    await open(tester, '/goals');
    await reveal(tester, find.byKey(const Key('next-event')));

    expect(find.textContaining('Gran Fondo'), findsWidgets);
    expect(find.textContaining('in 1 week'), findsWidgets);
  });

  testWidgets('NextEventCard_ShouldSayToday_WhenTheEventIsToday', (
    tester,
  ) async {
    await event(tester, daysFromToday: 0);

    await open(tester, '/goals');
    await reveal(tester, find.byKey(const Key('next-event')));

    expect(find.textContaining('today'), findsWidgets);
  });

  testWidgets('GoalsScreen_ShouldNotShowAnEventCard_WhenThereIsNoEvent', (
    tester,
  ) async {
    await open(tester, '/goals');

    expect(find.byKey(const Key('next-event')), findsNothing);
  });

  testWidgets('AllEvents_ShouldOpen_WhenTheCardIsTapped', (tester) async {
    await event(tester);

    await open(tester, '/goals');
    await reveal(tester, find.byKey(const Key('all-events')));
    await tapAndSettle(tester, find.byKey(const Key('all-events')));

    expect(find.byKey(const Key('add-event')), findsOneWidget);
    expect(find.text('Gran Fondo'), findsOneWidget);
  });

  testWidgets('EventsScreen_ShouldAddAnEvent_WhenTheFormIsSaved', (
    tester,
  ) async {
    await open(tester, '/progress/events');

    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    await tester.enterText(
      find.byKey(const Key('event-name')),
      'Tour of the Lakes',
    );
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('event-save')));

    expect((await events(tester)).single.name, 'Tour of the Lakes');
    expect(find.text('Tour of the Lakes'), findsOneWidget);
  });

  testWidgets(
    'EventsScreen_ShouldRefuseAnEventWithoutAName_WhenTheFormIsSaved',
    (tester) async {
      await open(tester, '/progress/events');

      await tapAndSettle(tester, find.byKey(const Key('add-event')));
      // Nothing is changed yet, so Save is off: change the kind, then save with no name.
      await tapAndSettle(tester, find.byKey(const Key('event-kind')));
      await tapAndSettle(tester, find.text('Sportive').last);
      await tapAndSettle(tester, find.byKey(const Key('event-save')));

      expect(find.byKey(const Key('event-save')), findsOneWidget);
      expect(await events(tester), isEmpty);
    },
  );

  testWidgets('EventForm_ShouldEnableSaveOnlyWhileChanged_WhenAddingEvent', (
    tester,
  ) async {
    await open(tester, '/progress/events');
    await tapAndSettle(tester, find.byKey(const Key('add-event')));
    FilledButton save() =>
        tester.widget<FilledButton>(find.byKey(const Key('event-save')));

    expect(save().onPressed, isNull);

    await tester.enterText(find.byKey(const Key('event-name')), 'Tour');
    await tester.pump();
    expect(save().onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('event-name')), '');
    await tester.pump();
    expect(save().onPressed, isNull);
  });

  testWidgets('EventForm_ShouldEnableSaveOnlyWhileChanged_WhenEditingEvent', (
    tester,
  ) async {
    final id = await event(tester);
    await open(tester, '/progress/events');

    await openMenu(tester, id, 'edit');
    FilledButton save() =>
        tester.widget<FilledButton>(find.byKey(const Key('event-save')));

    expect(save().onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('event-notes')),
      'Bring a spare',
    );
    await tester.pump();
    expect(save().onPressed, isNotNull);

    // Typing the starting notes back again is no change.
    await tester.enterText(find.byKey(const Key('event-notes')), '');
    await tester.pump();
    expect(save().onPressed, isNull);
  });

  testWidgets('EventsScreen_ShouldAskBeforeDeleting_WhenTheMenuSaysDelete', (
    tester,
  ) async {
    final id = await event(tester);
    await open(tester, '/progress/events');

    await openMenu(tester, id, 'delete');
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete-event')));

    expect(await events(tester), isEmpty);
    expect(find.byKey(Key('event-$id')), findsNothing);
  });

  testWidgets('EventsScreen_ShouldLinkTheRide_WhenOneIsPicked', (tester) async {
    // Two rides that day: the rider says which one the event was.
    final morning = await ride(tester);
    await ride(tester, hour: 16);
    final id = await event(tester, date: rideDay);
    await open(tester, '/progress/events');

    await openMenu(tester, id, 'link');
    await tapAndSettle(tester, find.byKey(Key('pick-ride-$morning')));

    expect((await events(tester)).single.rideId, morning);
  });

  testWidgets('EventsScreen_ShouldLinkTheOnlyRideOfTheDay_WhenNothingIsPicked', (
    tester,
  ) async {
    // Two events that day before the ride, so the server leaves the choice to the rider and links neither.
    final id = await event(tester, date: rideDay);
    await event(tester, date: rideDay);
    final only = await ride(tester);
    await open(tester, '/progress/events');

    await openMenu(tester, id, 'link');

    // One ride that day can only be the event's: it is linked without a picker.
    expect(find.byKey(Key('pick-ride-$only')), findsNothing);
    expect((await events(tester)).singleWhere((e) => e.id == id).rideId, only);
  });

  testWidgets(
    'EventsScreen_ShouldOfferTheLastPageRide_WhenTheDayHasMoreRidesThanOnePage',
    (tester) async {
      // 51 rides that day, newest first in pages of 50: the earliest is only on the second page.
      final earliest = await ride(tester, hour: 6);
      for (var i = 0; i < 50; i++) {
        await ride(tester, hour: 7, minute: i);
      }
      final id = await event(tester, date: rideDay);
      await open(tester, '/progress/events');

      await openMenu(tester, id, 'link');
      await tester.ensureVisible(find.byKey(Key('pick-ride-$earliest')));
      await settle(tester);
      await tapAndSettle(tester, find.byKey(Key('pick-ride-$earliest')));

      expect((await events(tester)).single.rideId, earliest);
    },
  );

  testWidgets(
    "EventsScreen_ShouldNotOpenThePicker_WhenTheDay'sRidesCannotBeRead",
    (tester) async {
      final id = await event(tester, date: rideDay);
      await open(tester, '/progress/events');

      server.client.broken.add('/api/v1/rides');
      await openMenu(tester, id, 'link');

      // The failure is said, and the picker never opens claiming the day has no rides.
      expect(find.byKey(const Key('no-rides-that-day')), findsNothing);
      expect(
        find.text('Could not load your activities (500). Try again.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('EventsScreen_ShouldUnlinkTheRide_WhenTheMenuSaysUnlink', (
    tester,
  ) async {
    final id = await event(tester, date: rideDay, rideId: await ride(tester));
    await open(tester, '/progress/events');

    // Unlinking is not destructive: it says what it does and does it.
    await openMenu(tester, id, 'unlink');

    expect((await events(tester)).single.rideId, isNull);
  });

  testWidgets('EventsScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final id = await event(tester);
    await open(tester, '/progress/events', width: 390);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('event-$id')), findsOneWidget);
    });
  });

  testWidgets('RideDetailScreen_ShouldNameTheEvent_WhenTheRideWasOne', (
    tester,
  ) async {
    final linked = await ride(tester);
    await event(tester, date: rideDay, rideId: linked);
    await open(tester, '/rides/$linked');

    expect(find.textContaining('Gran Fondo'), findsWidgets);
    expect(find.byKey(const Key('ride-event')), findsOneWidget);
  });
}
