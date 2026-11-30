import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/features/progress/progress_view_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/theme.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
  });

  /// An event that is a whole number of weeks away, so the card reads the same on any day the test runs.
  Map<String, Object?> eventJson({
    String id = 'event-1',
    String name = 'Gran Fondo',
    int daysFromToday = 10,
    String kind = 'sportive',
    double? distanceM = 120000,
    String? rideId,
  }) {
    final date = DateUtils.dateOnly(DateTime.now())
        .add(Duration(days: daysFromToday));
    final day =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return {
      'id': id,
      'name': name,
      'date': day,
      'kind': kind,
      'distanceM': distanceM,
      'elevationGainM': null,
      'notes': null,
      'rideId': rideId,
      'createdAt': '2026-11-10T09:00:00Z',
    };
  }

  /// Goals is where the next event is shown, with the way to the events page.
  Future<void> openGoals(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/goals');
  }

  /// The events page, by its address.
  Future<void> openEvents(WidgetTester tester) async {
    await goTo(tester, '/progress/events');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('NextEventCard_ShouldSayHowFarAwayItIs_WhenThereIsANextEvent', (
    tester,
  ) async {
    server.events.add(eventJson());

    await openGoals(tester);
    await reveal(tester, find.byKey(const Key('next-event')));

    expect(find.textContaining('Gran Fondo'), findsWidgets);
    expect(find.textContaining('in 1 week'), findsWidgets);
  });

  testWidgets('NextEventCard_ShouldSayToday_WhenTheEventIsToday', (
    tester,
  ) async {
    server.events.add(eventJson(daysFromToday: 0));

    await openGoals(tester);
    await reveal(tester, find.byKey(const Key('next-event')));

    expect(find.textContaining('today'), findsWidgets);
  });

  testWidgets('GoalsScreen_ShouldNotShowAnEventCard_WhenThereIsNoEvent', (
    tester,
  ) async {
    await openGoals(tester);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('next-event')), findsNothing);
  });

  testWidgets('AllEvents_ShouldOpen_WhenTheCardIsTapped', (tester) async {
    server.events.add(eventJson());

    await openGoals(tester);
    await reveal(tester, find.byKey(const Key('all-events')));
    await tester.tap(find.byKey(const Key('all-events')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-event')), findsOneWidget);
    expect(find.text('Gran Fondo'), findsOneWidget);
  });

  testWidgets('EventsScreen_ShouldAddAnEvent_WhenTheFormIsSaved', (
    tester,
  ) async {
    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('add-event')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('event-name')),
      'Tour of the Lakes',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('event-save')));
    await tester.pumpAndSettle();

    expect(server.eventWrites.single, 'add event-1');
    expect(find.text('Tour of the Lakes'), findsOneWidget);
  });

  testWidgets(
    'EventsScreen_ShouldRefuseAnEventWithoutAName_WhenTheFormIsSaved',
    (tester) async {
      await openGoals(tester);
      await openEvents(tester);

      await tester.tap(find.byKey(const Key('add-event')));
      await tester.pumpAndSettle();
      // Nothing is changed yet, so Save is off: change the kind, then save with no name.
      await tester.tap(find.byKey(const Key('event-kind')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sportive').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('event-save')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('event-save')), findsOneWidget);
      expect(server.eventWrites, isEmpty);
    },
  );

  testWidgets('EventForm_ShouldEnableSaveOnlyWhileChanged_WhenAddingEvent', (
    tester,
  ) async {
    await openGoals(tester);
    await openEvents(tester);
    await tester.tap(find.byKey(const Key('add-event')));
    await tester.pumpAndSettle();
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
    server.events.add(eventJson());
    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-edit-event-1')));
    await tester.pumpAndSettle();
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
    server.events.add(eventJson());

    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-delete-event-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirm-delete-event')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-delete-event')));
    await tester.pumpAndSettle();

    expect(server.eventWrites.single, 'delete event-1');
    expect(find.byKey(const Key('event-event-1')), findsNothing);
  });

  testWidgets('EventsScreen_ShouldShowTheAddEventPillInTheHeader_WhenOpened', (
    tester,
  ) async {
    await openGoals(tester);
    await openEvents(tester);

    final context = tester.element(find.byKey(const Key('add-event')));
    final pill = tester.widget<Material>(
      find
          .descendant(
            of: find.byKey(const Key('add-event')),
            matching: find.byType(Material),
          )
          .first,
    );
    // The page's one action wears the accent, like every other page's main action.
    expect(pill.color, VelomineColors.of(context).accent);
  });

  testWidgets('EventsScreen_ShouldLinkTheRide_WhenOneIsPicked', (tester) async {
    final event = eventJson();
    server.events.add(event);
    server.rides.add(
      rideJson(
        'ride-1',
        'ready',
        startTime: '${event['date']}T09:00:00Z',
        utcOffsetMinutes: 0,
        distanceM: 30000,
        movingS: 3600,
      ),
    );
    // Two rides that day: the rider says which one the event was.
    server.rides.add(
      rideJson('ride-2', 'ready', startTime: '${event['date']}T16:00:00Z'),
    );
    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-link-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-ride-ride-1')));
    await tester.pumpAndSettle();

    expect(server.eventWrites, contains('ride event-1'));
    expect(server.events.single['rideId'], 'ride-1');
  });

  testWidgets('EventsScreen_ShouldLinkTheOnlyRideOfTheDay_WhenNothingIsPicked', (
    tester,
  ) async {
    final event = eventJson();
    server.events.add(event);
    server.rides.add(
      rideJson(
        'ride-1',
        'ready',
        startTime: '${event['date']}T09:00:00Z',
        utcOffsetMinutes: 0,
      ),
    );
    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('event-link-event-1')));
    await tester.pumpAndSettle();

    // One ride that day can only be the event's: it is linked without a picker.
    expect(find.byKey(const Key('pick-ride-ride-1')), findsNothing);
    expect(server.eventWrites, contains('ride event-1'));
    expect(server.events.single['rideId'], 'ride-1');
  });

  testWidgets(
    'EventsScreen_ShouldOfferTheLastPageRide_WhenTheDayHasMoreRidesThanOnePage',
    (tester) async {
      final event = eventJson();
      server.events.add(event);
      // More than the first page of the day's rides: the 51st is only on the second one.
      for (var i = 1; i <= 51; i++) {
        server.rides.add(
          rideJson(
            'ride-$i',
            'ready',
            startTime: '${event['date']}T09:00:00Z',
            utcOffsetMinutes: 0,
          ),
        );
      }
      await openGoals(tester);
      await openEvents(tester);

      await tester.tap(find.byKey(const Key('event-actions-event-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('event-link-event-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('pick-ride-ride-51')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pick-ride-ride-51')));
      await tester.pumpAndSettle();

      expect(server.events.single['rideId'], 'ride-51');
    },
  );

  testWidgets(
    "EventsScreen_ShouldNotOpenThePicker_WhenTheDay'sRidesCannotBeRead",
    (tester) async {
      server.events.add(eventJson());
      await openGoals(tester);
      await openEvents(tester);

      server.broken.add('/api/v1/rides');
      addTearDown(() => server.broken.clear());
      await tester.tap(find.byKey(const Key('event-actions-event-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('event-link-event-1')));
      await tester.pumpAndSettle();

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
    server.events.add(eventJson(rideId: 'ride-1'));
    await openGoals(tester);
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    // Unlinking is not destructive: it says what it does and does it.
    await tester.tap(find.byKey(const Key('event-unlink-event-1')));
    await tester.pumpAndSettle();

    expect(server.eventWrites, contains('ride event-1'));
    expect(server.events.single['rideId'], isNull);
  });

  testWidgets('EventsScreen_ShouldPickTheRide_WhenTheLanguageIsItalian', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('it')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final event = eventJson();
    server.events.add(event);
    server.rides.add(
      rideJson(
        'ride-1',
        'ready',
        startTime: '${event['date']}T09:00:00Z',
        utcOffsetMinutes: 0,
      ),
    );
    // Two rides that day, so the picker is what the Italian labels are read on.
    server.rides.add(
      rideJson('ride-2', 'ready', startTime: '${event['date']}T16:00:00Z'),
    );
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await openEvents(tester);

    await tester.tap(find.byKey(const Key('event-actions-event-1')));
    await tester.pumpAndSettle();
    expect(find.text("Collega un'attività"), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-link-event-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-ride-ride-1')));
    await tester.pumpAndSettle();

    expect(server.events.single['rideId'], 'ride-1');
  });

  for (final width in [390.0, 1300.0]) {
    testWidgets('EventsScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      server.events.add(eventJson());
      tester.view.physicalSize = Size(width, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await openEvents(tester);

      expect(find.byKey(const Key('event-event-1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('RideDetailScreen_ShouldNameTheEvent_WhenTheRideWasOne', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.rides.add(rideJson('ride-1', 'ready', fileName: 'lake.gpx'));
    server.events.add({
      'id': 'event-1',
      'name': 'Gran Fondo',
      'date': '2026-05-10',
      'kind': 'sportive',
      'distanceM': 120000.0,
      'elevationGainM': null,
      'notes': null,
      'rideId': 'ride-1',
      'createdAt': '2026-11-10T09:00:00Z',
    });
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/rides/ride-1');

    expect(find.textContaining('Gran Fondo'), findsWidgets);
    expect(find.byKey(const Key('ride-event')), findsOneWidget);
  });

  /// The app's providers over the fake server, signed in, without a widget tree.
  Future<ProviderContainer> signedIn() async {
    final session = server.session(useCookies: true);
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    return container;
  }

  bool savedMark(ProviderContainer container) =>
      container.read(savedMarkViewModelProvider);

  testWidgets('EventsViewModel_ShouldNotShowSavedMark_WhenAnEventIsAdded', (
    tester,
  ) async {
    final container = await signedIn();
    final events = container.read(eventsViewModelProvider.notifier);

    await events.add(
      EventRequest(name: 'Gran Fondo', date: DateTime(2099, 3, 1)),
    );

    expect(server.events, hasLength(1));
    expect(savedMark(container), isFalse);
  });

  testWidgets('EventsViewModel_ShouldNotShowSavedMark_WhenAnEventIsChanged', (
    tester,
  ) async {
    server.events.add(eventJson());
    final container = await signedIn();
    final events = container.read(eventsViewModelProvider.notifier);

    await events.update(
      'event-1',
      UpdateEventRequest(name: 'Gran Fondo 2', date: DateTime(2099, 3, 1)),
    );

    expect(savedMark(container), isFalse);
  });

  testWidgets('EventsViewModel_ShouldNotShowSavedMark_WhenAChangeFails', (
    tester,
  ) async {
    server.events.add(eventJson());
    final container = await signedIn();
    final events = container.read(eventsViewModelProvider.notifier);
    await events.update(
      'event-1',
      UpdateEventRequest(name: 'Gran Fondo 2', date: DateTime(2099, 3, 1)),
    );
    server.failing.add('/api/v1/training/events/event-1');

    await events.update(
      'event-1',
      UpdateEventRequest(name: 'Gran Fondo 3', date: DateTime(2099, 3, 1)),
    );

    expect(savedMark(container), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMark(container), isFalse);
  });

  testWidgets('EventsViewModel_ShouldNotShowTheMark_WhenAnEventIsDeleted', (
    tester,
  ) async {
    server.events.add(eventJson());
    final container = await signedIn();
    final events = container.read(eventsViewModelProvider.notifier);

    await events.delete('event-1');

    expect(server.events, isEmpty);
    expect(savedMark(container), isFalse);
  });

  testWidgets('EventsViewModel_ShouldNotShowTheMark_WhenARideIsUnlinked', (
    tester,
  ) async {
    server.events.add(eventJson());
    final container = await signedIn();
    final events = container.read(eventsViewModelProvider.notifier);

    await events.unlinkRide('event-1');

    expect(savedMark(container), isFalse);
  });
}
