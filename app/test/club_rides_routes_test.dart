import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/tokens.dart';
import 'package:velomine/core/widgets/app_card.dart';
import 'package:velomine/core/widgets/avatar.dart';
import 'package:velomine/core/widgets/badge.dart';
import 'package:velomine/core/widgets/page_scaffold.dart';
import 'package:velomine/core/widgets/bottom_action_bar.dart';
import 'package:velomine/core/widgets/section_card.dart';
import 'package:velomine/features/calendar/club_ride_widgets.dart';

import 'package:velomine/features/routes/route_widgets.dart';

import 'fake_server.dart';

Map<String, Object?> routeSeed({
  required String id,
  required String name,
  required String ownerId,
  required String ownerName,
  bool shared = true,
  String surface = 'road',
}) => {
  'id': id,
  'name': name,
  'description': 'Rolling, one climb',
  'surface': surface,
  'distanceM': 48200.0,
  'climbingM': 620.0,
  'ownerId': ownerId,
  'ownerName': ownerName,
  'createdAt': '2026-11-01T09:00:00Z',
  'shared': shared,
  'latitude': [46.0, 46.01, 46.02],
  'longitude': [11.0, 11.01, 11.02],
  'elevation': [300.0, 350.0, 400.0],
};

Map<String, Object?> rideSeed({
  required String id,
  required String title,
  DateTime? startsAt,
  int? maxRiders,
  String? routeId,
  String createdByName = 'Test Rider',
}) => {
  'id': id,
  'title': title,
  'startsAt': (startsAt ?? DateTime.now().add(const Duration(days: 3)))
      .toUtc()
      .toIso8601String(),
  'utcOffsetMinutes': 60,
  'meetingName': 'Fountain, Piazza Garibaldi',
  'latitude': 46.0,
  'longitude': 11.0,
  'routeId': routeId,
  'pace': 'steady',
  'noDrop': true,
  'notes': 'Coffee at the lake',
  'maxRiders': maxRiders,
  'createdByName': createdByName,
  'cancelledAt': null,
};

Future<void> openClub(WidgetTester tester) async {
  await tester.tap(find.text('Club'));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// The Save button inside a bottom action bar, found by the bar's key.
FilledButton barButton(WidgetTester tester, String key) =>
    tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(Key(key)),
        matching: find.byType(FilledButton),
        matchRoot: true,
      ),
    );

bool savedMarkVisible(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(PageScaffold).first))
        .read(savedMarkViewModelProvider);

void wide(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  testWidgets('ClubScreen_ShouldShowRidesAndRoutes_WhenTheClubHasThem', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);

    expect(find.text('Club activities'), findsWidgets);
    expect(find.text('Routes'), findsWidgets);
    expect(find.byKey(const Key('club-ride-plan-1')), findsOneWidget);
    expect(find.byKey(const Key('club-route-route-1')), findsOneWidget);
    expect(find.byKey(const Key('open-club-rides')), findsOneWidget);
    expect(find.byKey(const Key('open-club-routes')), findsOneWidget);
  });

  testWidgets(
    'RouteDetailScreen_ShouldOfferNoEditOrAudience_WhenTheRouteIsSomeoneElses',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(owner);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tapVisible(tester, const Key('route-route-1'));

      // Only the member who added the route edits it or decides who sees it; anyone else may report it.
      await tapVisible(tester, const Key('route-actions'));
      expect(find.byKey(const Key('edit-route')), findsNothing);
      expect(find.byKey(const Key('route-audience-menu')), findsNothing);
      expect(find.byKey(const Key('delete-route')), findsNothing);
      expect(find.byKey(const Key('report-route')), findsOneWidget);
      expect(server.routeLibrary.single['shared'], isTrue);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldShowTheClubRideCount_WhenTheRouteIsShared',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        )..['clubRideCount'] = 3,
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/routes/route-1');

      final fact = find.byKey(const Key('route-club-rides'));
      expect(fact, findsOneWidget);
      expect(
        find.descendant(of: fact, matching: find.text('Club activities')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: fact, matching: find.text('3')),
        findsOneWidget,
      );
    },
  );

  testWidgets('RoutesScreen_ShouldExplainTheSectionAndOfferAdding_WhenEmpty', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/routes?scope=mine');

    expect(find.byKey(const Key('no-routes')), findsOneWidget);
    expect(find.textContaining('No routes yet'), findsOneWidget);
    expect(find.byKey(const Key('add-route')), findsOneWidget);
    expect(find.byKey(const Key('add-route-empty')), findsOneWidget);

    // The shared list says nobody has shared one, and offers no way to add.
    await tester.tap(find.byKey(const Key('routes-scope')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routes-scope-shared')));
    await tester.pumpAndSettle();
    expect(
      find.text('Nobody has shared a route with you yet.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('add-route-empty')), findsNothing);
  });

  testWidgets('RoutesScreen_ShouldListOnlyMyRoutesFirst_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    final other = server.add('other@example.com', name: 'Olga');
    server.routeLibrary.addAll([
      routeSeed(
        id: 'route-1',
        name: 'Mine kept',
        ownerId: rider.id,
        ownerName: rider.name,
        shared: false,
      ),
      routeSeed(
        id: 'route-2',
        name: 'Olga shared',
        ownerId: other.id,
        ownerName: other.name,
      ),
    ]);
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/routes?scope=mine');

    expect(find.byKey(const Key('route-route-1')), findsOneWidget);
    expect(find.byKey(const Key('route-route-2')), findsNothing);

    await tester.tap(find.byKey(const Key('routes-scope')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routes-scope-shared')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('route-route-1')), findsNothing);
    expect(find.byKey(const Key('route-route-2')), findsOneWidget);
    expect(find.textContaining('Added by Olga'), findsOneWidget);
  });

  testWidgets('RoutesScreen_ShouldLetARiderWithNoClubAddARoute_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/routes?scope=mine');
    await tapVisible(tester, const Key('add-route'));

    expect(find.byKey(const Key('route-source')), findsOneWidget);
    expect(find.byKey(const Key('no-routes')), findsNothing);
  });

  testWidgets(
    'AddRouteScreen_ShouldKeepTheRouteOnlyMineAndDisableTheClub_WhenTheRiderHasNoClub',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com', clubRole: null);
      server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/routes/new');
      await tapVisible(tester, const Key('route-ride-ride-1'));

      final choice = tester.widget<SegmentedButton<String>>(
        find.byKey(const Key('route-audience')),
      );
      expect(choice.selected, {'only_me'});
      expect(
        choice.segments.singleWhere((s) => s.value == 'club').enabled,
        isFalse,
      );
      expect(find.text('Join a club to share a route with it.'), findsNothing);

      await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
      await tester.pumpAndSettle();
      await tapVisible(tester, const Key('save-route'));

      expect(server.routeLibrary.single['audience'], 'only_me');
      expect(server.routeLibrary.single['shared'], isFalse);
    },
  );

  testWidgets('AddRouteScreen_ShouldShareWithTheChosenAudience_WhenItIsSaved', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/routes/new');
    await tapVisible(tester, const Key('route-ride-ride-1'));
    await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
    await tester.tap(find.text('Everyone'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Every rider on this server can see this route and who added it.',
      ),
      findsOneWidget,
    );
    await tapVisible(tester, const Key('save-route'));

    expect(server.routeLibrary.single['audience'], 'everyone');
  });

  testWidgets(
    'RouteDetailScreen_ShouldWithdrawAnOwnRoute_WhenTheOwnerChoosesOnlyMe',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tapVisible(tester, const Key('route-route-1'));

      expect(find.text('Lake loop'), findsWidgets);
      await tapVisible(tester, const Key('route-actions'));
      await tapVisible(tester, const Key('route-audience-menu'));
      await tester.tap(find.text('Only me'));
      await tester.pumpAndSettle();

      expect(server.routeLibrary.single['shared'], isFalse);
      expect(server.routeLibrary.single['audience'], 'only_me');
      expect(savedMarkVisible(tester), isTrue);
      expect(find.byKey(const Key('route-audience-figure')), findsOneWidget);
    },
  );

  testWidgets('RoutesScreen_ShouldDrawTheLineOnTheCard_WhenTheRouteHasOne', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-routes'));

    // The card draws the line the list carries, on the dimmed map.
    expect(find.byKey(const Key('route-line-route-1')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('route-route-1')),
        matching: find.byType(RoutePreview),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'RoutesScreen_ShouldSortFromASegmentedControl_WhenLongestIsChosen',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tester.tap(find.byKey(const Key('routes-sort')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('routes-sort-longest')));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('routes-sort')),
          matching: find.text('Longest'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('RoutesScreen_ShouldNotShowAFloatingButton_WhenOnAPhone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rider = server.add('rider@example.com');
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-routes'));

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byKey(const Key('add-route')), findsOneWidget);
  });

  testWidgets(
    'RouteDetailScreen_ShouldListDeleteLastAndRedAndAskFirst_WhenTheOwnerOpensTheMenu',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tapVisible(tester, const Key('route-route-1'));
      expect(find.byKey(const Key('delete-route')), findsNothing);
      await tapVisible(tester, const Key('route-actions'));

      final delete = find.byKey(const Key('delete-route'));
      expect(
        tester.getTopLeft(delete).dy,
        greaterThan(
          tester.getTopLeft(find.byKey(const Key('route-audience-menu'))).dy,
        ),
      );
      final button = tester.widget<MenuItemButton>(delete);
      final error = Theme.of(tester.element(delete)).colorScheme.error;
      expect(button.style?.foregroundColor?.resolve({}), error);

      await tester.tap(delete);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm-delete-route')), findsOneWidget);
      expect(server.routeLibrary, hasLength(1));
      await tester.tap(find.byKey(const Key('confirm-delete-route')));
      await tester.pumpAndSettle();
      expect(server.routeLibrary, isEmpty);
    },
  );

  testWidgets('AddRouteScreen_ShouldPreviewARidesLine_WhenARideIsChosen', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    await tapVisible(tester, const Key('route-ride-ride-1'));
    expect(find.text('This is the line others will see'), findsOneWidget);
    // The ride's own name is the suggestion.
    expect(find.text('morning'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
    expect(
      find.descendant(
        of: find.byType(BottomActionBar),
        matching: find.byKey(const Key('save-route')),
      ),
      findsOneWidget,
    );
    await tapVisible(tester, const Key('save-route'));

    expect(server.routeLibrary, hasLength(1));
    expect(server.routeLibrary.single['name'], 'Lake loop');
    expect(server.routeLibrary.single['ownerId'], rider.id);
  });

  testWidgets('AddRouteScreen_ShouldLeaveOutVirtualRides_WhenRidesAreListed', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.rides.add(
      rideJson('zwift-1', 'ready', distanceM: 30000, environment: 'virtual'),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    expect(find.byKey(const Key('route-ride-ride-1')), findsOneWidget);
    expect(find.byKey(const Key('route-ride-zwift-1')), findsNothing);
  });

  testWidgets('ClubRidesScreen_ShouldLetAMemberJoin_WhenTheRideHasPlaces', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-rides'));
    expect(find.byKey(const Key('club-ride-plan-1')), findsOneWidget);

    await tapVisible(tester, const Key('club-ride-plan-1'));
    await tapVisible(tester, const Key('join-ride'));

    expect(find.byKey(const Key('leave-ride')), findsOneWidget);
    expect(server.rideSignUps['plan-1'], [rider.id]);
    expect(find.byKey(Key('participant-${rider.id}')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(Key('participant-${rider.id}')),
        matching: find.text(rider.name),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ClubRideDetailScreen_ShouldSayWhy_WhenTheRideIsFull', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    final other = server.add('other@example.com', name: 'Otto Other');
    server.clubRides.add(
      rideSeed(id: 'plan-1', title: 'Sunday activity', maxRiders: 1),
    );
    server.rideSignUps['plan-1'] = [other.id];
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-rides'));
    await tapVisible(tester, const Key('club-ride-plan-1'));

    expect(find.byKey(const Key('ride-full-reason')), findsOneWidget);
    final join = tester.widget<FilledButton>(
      find.byKey(const Key('join-ride')),
    );
    expect(join.onPressed, isNull);
  });

  testWidgets('ClubRideDetailScreen_ShouldSayCancelled_WhenTheRideIsOff', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.clubRides.add(
      rideSeed(id: 'plan-1', title: 'Sunday activity')
        ..['cancelledAt'] = '2026-11-10T09:00:00Z',
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-rides'));
    await tapVisible(tester, const Key('club-ride-plan-1'));

    expect(find.byKey(const Key('ride-cancelled-reason')), findsOneWidget);
    final join = tester.widget<FilledButton>(
      find.byKey(const Key('join-ride')),
    );
    expect(join.onPressed, isNull);
  });

  testWidgets('CalendarFeedScreen_ShouldShowTheAddressOnce_WhenCreated', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-rides'));
    await tapVisible(tester, const Key('club-rides-actions'));
    await tapVisible(tester, const Key('open-calendar-feed'));
    expect(find.byKey(const Key('calendar-status')), findsOneWidget);

    await tapVisible(tester, const Key('create-calendar-address'));
    expect(find.byKey(const Key('calendar-address')), findsOneWidget);
    expect(find.text('http://server/api/v1/calendar/fake.ics'), findsOneWidget);

    // Replace and Stop are the menu's entries: never a button on the page.
    expect(find.byKey(const Key('replace-calendar-address')), findsNothing);
    await tapVisible(tester, const Key('calendar-actions'));
    expect(find.byKey(const Key('replace-calendar-address')), findsOneWidget);
    expect(find.byKey(const Key('stop-calendar-address')), findsOneWidget);
    await tapVisible(tester, const Key('stop-calendar-address'));
    await tester.tap(find.byKey(const Key('confirm-stop-calendar')));
    await tester.pumpAndSettle();
    expect(server.calendarAddress, isNull);
    expect(find.byKey(const Key('calendar-status')), findsOneWidget);
  });

  testWidgets('PlanRideScreen_ShouldOpenTheForm_WhenACoachPlansARide', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('plan-ride-from-club'));

    expect(find.byKey(const Key('ride-title')), findsOneWidget);
    expect(find.byKey(const Key('ride-date')), findsOneWidget);
    expect(find.byKey(const Key('ride-meeting-point')), findsOneWidget);
    expect(find.byKey(const Key('save-ride')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomActionBar),
        matching: find.byKey(const Key('save-ride')),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'ClubRidesScreen_ShouldHavePlanRideInTheHeader_WhenACoachOpensIt',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byKey(const Key('plan-ride')), findsWidgets);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldPutEditAheadOfTheRedCancelInTheMenu_WhenACoachOpensIt',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, const Key('club-ride-plan-1'));

      // The design keeps both the planner's actions in the menu, not in the header.
      expect(find.byKey(const Key('edit-ride')), findsNothing);
      expect(find.byKey(const Key('cancel-ride')), findsNothing);
      await tapVisible(tester, const Key('club-ride-actions'));
      final edit = find.byKey(const Key('edit-ride'));
      final cancel = find.byKey(const Key('cancel-ride'));
      expect(edit, findsOneWidget);
      expect(
        tester.getTopLeft(edit).dy,
        lessThan(tester.getTopLeft(cancel).dy),
      );
      final button = tester.widget<MenuItemButton>(cancel);
      final scheme = Theme.of(tester.element(cancel)).colorScheme;
      expect(button.style?.foregroundColor?.resolve({}), scheme.error);
      expect(tester.widget(find.byType(MenuItemButton).last), same(button));

      await tester.tap(cancel);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-cancel-ride')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ride-cancelled-reason')), findsOneWidget);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldMakeJoinTheHeaderAction_WhenAMemberOpensIt',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, const Key('club-ride-plan-1'));

      final join = find.byKey(const Key('join-ride'));
      expect(join, findsOneWidget);
      expect(
        find.ancestor(of: join, matching: find.byType(SliverPersistentHeader)),
        findsOneWidget,
      );
      // Nothing else is a header action, and a member has no menu at all.
      expect(find.byKey(const Key('club-ride-actions')), findsNothing);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldStateTheStartAndPlannerOnce_WhenACoachOpensIt',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      final startsAt = DateTime.utc(2027, 3, 20, 8, 0);
      server.clubRides.add(
        rideSeed(
          id: 'plan-1',
          title: 'Sunday activity',
          startsAt: startsAt,
          createdByName: 'Marco',
        ),
      );
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, const Key('club-ride-plan-1'));

      final start = rideStartText(
        tester.element(find.byKey(const Key('club-ride-title'))),
        startsAt,
        60,
      );
      expect(find.text('$start · Planned by Marco'), findsOneWidget);
      expect(find.text(start), findsNothing);
    },
  );

  testWidgets(
    'ClubRidesScreen_ShouldLeadEachRowWithItsDate_WhenTheRidesAreListed',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.clubRides.add(
        rideSeed(
          id: 'plan-1',
          title: 'Sunday activity',
          startsAt: DateTime.utc(2027, 3, 20, 8, 0),
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));

      final block = find.byKey(const Key('club-ride-date-plan-1'));
      expect(block, findsOneWidget);
      expect(
        find.descendant(of: block, matching: find.text('20')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: block, matching: find.text('Mar')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ClubRidesScreen_ShouldPutTheRowsOfEachListInOneCard_WhenRidesAreUpcomingAndPast',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.clubRides.add(rideSeed(id: 'plan-2', title: 'Sunday activity'));
      server.clubRides.add(
        rideSeed(
          id: 'plan-1',
          title: 'Old activity',
          startsAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));

      // One card per list, and the rides are rows inside it.
      expect(find.byType(AppCard), findsNWidgets(2));
      expect(
        find.descendant(
          of: find.byKey(const Key('club-rides-upcoming')),
          matching: find.byKey(const Key('club-ride-plan-2')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('club-rides-past')),
          matching: find.byKey(const Key('club-ride-plan-1')),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'PlanRideScreen_ShouldOfferPaceAsASegmentedControl_WhenTheFormOpens',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/club/rides/new');

      final pace = find.byKey(const Key('ride-pace'));
      expect(tester.widget<SegmentedButton<String>>(pace).selected, {'steady'});
      await tester.tap(find.text('Fast'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<String>>(pace).selected, {'fast'});
    },
  );

  testWidgets('PlanRideScreen_ShouldSplitTheFormIntoThreeCards_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/club/rides/new');

    expect(find.text('Details'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byKey(const Key('ride-title')),
        matching: find.byType(SectionCard),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('ride-meeting')),
        matching: find.widgetWithText(SectionCard, 'Meeting point'),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.byKey(const Key('ride-pace')),
        matching: find.widgetWithText(SectionCard, 'Details'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'PlanRideScreen_ShouldShowTheChosenPointOnTheMap_WhenAMeetingPointIsPicked',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      await startApp(
        tester,
        server.session(useCookies: true),
        locationService: FakeLocationService((
          latitude: 46.07,
          longitude: 11.12,
        )),
      );

      await goTo(tester, '/club/rides/new');
      expect(find.byKey(const Key('ride-meeting-map')), findsNothing);

      await tapVisible(tester, const Key('ride-meeting-point'));
      await tapVisible(tester, const Key('location-use'));

      expect(find.byKey(const Key('ride-meeting-map')), findsOneWidget);
    },
  );

  testWidgets('AddRouteScreen_ShouldKeepSaveOff_UntilTheNameChanges', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));
    expect(find.byKey(const Key('save-route')), findsNothing);

    // Choosing a ride fills in its name, which is something to save.
    await tapVisible(tester, const Key('route-ride-ride-1'));
    expect(barButton(tester, 'save-route').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('route-name')), '');
    await tester.pump();
    expect(barButton(tester, 'save-route').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
    await tester.pump();
    expect(barButton(tester, 'save-route').onPressed, isNotNull);
  });

  testWidgets('EditRouteScreen_ShouldKeepSaveOff_UntilTheRouteChanges', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/routes/route-1/edit');

    expect(barButton(tester, 'save-route-edit').onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop south',
    );
    await tester.pump();
    expect(barButton(tester, 'save-route-edit').onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop',
    );
    await tester.pump();
    expect(barButton(tester, 'save-route-edit').onPressed, isNull);
  });

  testWidgets('PlanRideScreen_ShouldKeepSaveOff_UntilTheNewRideChanges', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/club/rides/new');
    expect(barButton(tester, 'save-ride').onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('ride-title')),
      'Sunday activity',
    );
    await tester.pump();
    expect(barButton(tester, 'save-ride').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('ride-title')), '');
    await tester.pump();
    expect(barButton(tester, 'save-ride').onPressed, isNull);

    await tester.tap(find.text('Fast'));
    await tester.pumpAndSettle();
    expect(barButton(tester, 'save-ride').onPressed, isNotNull);

    await tester.tap(find.text('Steady'));
    await tester.pumpAndSettle();
    expect(barButton(tester, 'save-ride').onPressed, isNull);
  });

  testWidgets('PlanRideScreen_ShouldKeepSaveOff_UntilTheLoadedRideChanges', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
    server.signInBrowser(coach);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/club/rides/plan-1/edit');
    expect(barButton(tester, 'save-ride').onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('ride-title')),
      'Sunday activity 2',
    );
    await tester.pump();
    expect(barButton(tester, 'save-ride').onPressed, isNotNull);

    await tester.enterText(
      find.byKey(const Key('ride-title')),
      'Sunday activity',
    );
    await tester.pump();
    expect(barButton(tester, 'save-ride').onPressed, isNull);
  });

  testWidgets('RouteDetailScreen_ShouldShowTheMark_WhenTheRouteIsShared', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
        shared: false,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/routes/route-1');
    await tapVisible(tester, const Key('route-actions'));
    await tapVisible(tester, const Key('route-audience-menu'));
    await tester.tap(find.text('My club'));
    await tester.pumpAndSettle();

    expect(server.routeLibrary.single['shared'], isTrue);
    expect(server.routeLibrary.single['audience'], 'club');
    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'RouteDetailScreen_ShouldRoundTheMapAtTheKitRadius_WhenTheRouteHasALine',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/routes/route-1');

      final clip = tester.widget<ClipRRect>(
        find
            .ancestor(
              of: find.byKey(const Key('route-map')),
              matching: find.byType(ClipRRect),
            )
            .first,
      );
      expect(clip.borderRadius, BorderRadius.circular(AppRadius.large));
    },
  );

  testWidgets('RouteDetailScreen_ShouldShowNoMark_WhenTheShareFails', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
        shared: false,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/routes/route-1');
    server.failing.add('/api/v1/routes/route-1/audience');

    await tapVisible(tester, const Key('route-actions'));
    await tapVisible(tester, const Key('route-audience-menu'));
    await tester.tap(find.text('My club'));
    await tester.pumpAndSettle();

    expect(server.routeLibrary.single['shared'], isFalse);
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('EditRouteScreen_ShouldNotShowSavedMark_WhenTheEditIsSaved', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/routes/route-1/edit');

    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop south',
    );
    await tapVisible(tester, const Key('save-route-edit'));

    expect(server.routeLibrary.single['name'], 'Lake loop south');
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('EditRouteScreen_ShouldShowNoMark_WhenTheEditSaveFails', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/routes/route-1/edit');
    server.failing.add('/api/v1/routes/route-1');

    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop south',
    );
    await tapVisible(tester, const Key('save-route-edit'));

    expect(server.routeLibrary.single['name'], 'Lake loop');
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'RouteDetailScreen_ShouldMakeDownloadTheHeaderAction_WhenTheOwnerOpensIt',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tapVisible(tester, const Key('route-route-1'));

      final download = find.byKey(const Key('download-route'));
      expect(download, findsOneWidget);
      expect(
        find.ancestor(
          of: download,
          matching: find.byType(SliverPersistentHeader),
        ),
        findsOneWidget,
      );
      // Edit is a menu entry, not a button on the page.
      expect(find.byKey(const Key('edit-route')), findsNothing);
      await tapVisible(tester, const Key('route-actions'));
      expect(find.byKey(const Key('edit-route')), findsOneWidget);
      expect(find.byKey(const Key('route-audience-menu')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldShowTheFiguresInTheRouteCard_WhenItOpens',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-routes'));
      await tapVisible(tester, const Key('route-route-1'));

      final card = find.widgetWithText(SectionCard, 'The route');
      expect(card, findsOneWidget);
      for (final figure in [
        'Distance',
        'Climbing',
        'Surface',
        '48.2 km',
        '620 m',
      ]) {
        expect(
          find.descendant(of: card, matching: find.text(figure)),
          findsOneWidget,
        );
      }
      expect(find.widgetWithText(SectionCard, 'Description'), findsOneWidget);
    },
  );

  testWidgets(
    'AddRouteScreen_ShouldOfferTheSourceAsASegmentedControl_WhenTheFormOpens',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/routes/new');

      final source = find.byKey(const Key('route-source'));
      expect(tester.widget<SegmentedButton<String>>(source).selected, {'ride'});
      await tester.tap(find.text('From a GPX file'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<String>>(source).selected, {'file'});
      expect(find.byKey(const Key('pick-gpx-file')), findsOneWidget);
    },
  );

  testWidgets(
    'AddRouteScreen_ShouldOfferTheSurfaceAsASegmentedControl_WhenARideIsChosen',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('add-route-from-club'));
      await tapVisible(tester, const Key('route-ride-ride-1'));

      final surface = find.byKey(const Key('route-surface'));
      expect(tester.widget<SegmentedButton<String>>(surface).selected, {
        'road',
      });
      await tester.ensureVisible(find.text('Gravel'));
      await tester.tap(find.text('Gravel'));
      await tester.pumpAndSettle();
      expect(tester.widget<SegmentedButton<String>>(surface).selected, {
        'gravel',
      });
    },
  );

  testWidgets('RoutesScreen_ShouldTitleThePageRoutesAndNoCaption_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-routes'));

    // Routes is a destination of its own, not a page of the club: there is no caption above its title.
    expect(
      find.descendant(
        of: find.byType(SliverPersistentHeader),
        matching: find.text('Club routes'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(SliverPersistentHeader),
        matching: find.text('Routes'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RoutesScreen_ShouldDrawTheNameAboveTheLine_WhenTheRouteHasOne', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      routeSeed(
        id: 'route-1',
        name: 'Lake loop',
        ownerId: rider.id,
        ownerName: rider.name,
      ),
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-routes'));

    final card = find.byKey(const Key('route-route-1'));
    final name = find.descendant(of: card, matching: find.text('Lake loop'));
    final line = find.descendant(
      of: card,
      matching: find.byKey(const Key('route-line-route-1')),
    );
    expect(tester.getTopLeft(name).dy, lessThan(tester.getTopLeft(line).dy));
    // The design draws the surface, and no second badge for a route that is out of the library.
    expect(
      find.descendant(of: card, matching: find.byType(AppBadge)),
      findsOneWidget,
    );
  });

  testWidgets('RoutesScreen_ShouldOfferTheSurfaceAsOneChoice_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-routes'));

    final surface = find.byKey(const Key('routes-surface'));
    expect(
      find.descendant(of: surface, matching: find.text('All')),
      findsOneWidget,
    );
  });

  testWidgets(
    'RouteDetailScreen_ShouldKeepAMissingRouteInThePage_WhenThereIsNone',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/routes/nowhere');

      expect(find.byKey(const Key('route-missing')), findsOneWidget);
      expect(find.byType(PageScaffold), findsOneWidget);
    },
  );

  testWidgets('AddRouteScreen_ShouldShowTheRideNotTheFile_WhenTheRidesArrive', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    final row = find.byKey(const Key('route-ride-ride-1'));
    expect(
      find.descendant(of: row, matching: find.text('Morning activity')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('ride.fit')),
      findsNothing,
    );
    // The design draws no radio: the chosen row is the raised one.
    expect(find.byIcon(Icons.radio_button_unchecked), findsNothing);
    expect(find.byIcon(Icons.radio_button_checked), findsNothing);
  });

  testWidgets('AddRouteScreen_ShouldTitleTheSourceCard_WhenItOpens', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    // The card is titled as the mock-up titles it, and holds the source choice under the title.
    expect(
      find.descendant(
        of: find.byType(SectionCard),
        matching: find.text('Where does it come from?'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('route-source')), findsOneWidget);
  });

  testWidgets('AddRouteScreen_ShouldBadgeTheChosenRide_WhenARideIsChosen', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
    server.rides.add(rideJson('ride-2', 'ready', distanceM: 62000));
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    // Nothing is chosen yet, so no row carries the design's badge.
    expect(find.text('Chosen'), findsNothing);

    await tapVisible(tester, const Key('route-ride-ride-1'));

    final row = find.byKey(const Key('route-ride-ride-1'));
    expect(
      find.descendant(of: row, matching: find.text('Chosen')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('route-ride-ride-2')),
        matching: find.text('Chosen'),
      ),
      findsNothing,
    );
  });

  testWidgets('AddRouteScreen_ShouldSayTheLoadFailed_WhenTheRidesDoNotArrive', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.failing.add('/api/v1/rides');
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('add-route-from-club'));

    expect(find.byKey(const Key('add-route-rides-error')), findsOneWidget);
    expect(find.byKey(const Key('no-rides-for-route')), findsNothing);
  });

  testWidgets(
    'AddRouteScreen_ShouldNoteThePrivacyUnderTheMap_WhenARideIsChosen',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('add-route-from-club'));
      await tapVisible(tester, const Key('route-ride-ride-1'));

      final map = find.byKey(const Key('route-map')).last;
      final note = find.byKey(const Key('add-route-privacy-note'));
      expect(
        tester.getTopLeft(note).dy,
        greaterThan(tester.getTopLeft(map).dy),
      );
    },
  );

  testWidgets('ClubRidesScreen_ShouldBadgeACancelledRide_WhenTheRideIsOff', (
    tester,
  ) async {
    wide(tester);
    final rider = server.add('rider@example.com');
    server.clubRides.add(
      rideSeed(id: 'plan-1', title: 'Sunday activity')
        ..['cancelledAt'] = '2026-11-10T09:00:00Z',
    );
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await openClub(tester);
    await tapVisible(tester, const Key('open-club-rides'));

    // A state is a badge of the app, never a raw Chip.
    final row = find.byKey(const Key('club-ride-plan-1'));
    expect(find.descendant(of: row, matching: find.byType(Chip)), findsNothing);
    expect(
      find.descendant(
        of: row,
        matching: find.widgetWithText(AppBadge, 'Cancelled'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'ClubRidesScreen_ShouldDrawTheRowTitleInTheBodySize_WhenTheRidesAreListed',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com');
      server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));

      final title = tester.widget<Text>(find.text('Sunday activity').last);
      expect(title.style?.fontSize, 15);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldMakeJoinTheActionForAPlannerToo_WhenACoachOpensIt',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, const Key('club-ride-plan-1'));

      // The planner rides too, so the page keeps one action and the ride's two live in the menu.
      final join = find.byKey(const Key('join-ride'));
      expect(
        find.ancestor(of: join, matching: find.byType(SliverPersistentHeader)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('club-ride-actions')), findsOneWidget);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldDrawTheFieldAsInitials_WhenTheRideHasParticipants',
    (tester) async {
      wide(tester);
      final rider = server.add('rider@example.com', name: 'Giulia Ferri');
      server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
      server.rideSignUps['plan-1'] = [rider.id];
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await openClub(tester);
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, const Key('club-ride-plan-1'));

      expect(find.byType(Avatar), findsOneWidget);
      expect(find.text('GF'), findsOneWidget);
    },
  );

  testWidgets('ClubRidesScreen_ShouldListTheNewRide_WhenARideIsPlanned', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: FakeLocationService((latitude: 46.07, longitude: 11.12)),
    );

    await goTo(tester, '/club/rides');
    expect(find.text('Evening loop'), findsNothing);

    await tapVisible(tester, const Key('plan-ride'));
    await tester.enterText(find.byKey(const Key('ride-title')), 'Evening loop');
    await tester.enterText(find.byKey(const Key('ride-meeting')), 'Bridge');
    await tapVisible(tester, const Key('ride-meeting-point'));
    await tapVisible(tester, const Key('location-use'));
    await tapVisible(tester, const Key('save-ride'));
    expect(find.byKey(const Key('club-ride-title')), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('club-ride-plan-1')), findsOneWidget);
    expect(find.text('Evening loop'), findsOneWidget);
  });

  testWidgets('ClubRidesScreen_ShouldShowTheRideCancelled_WhenItIsCancelled', (
    tester,
  ) async {
    wide(tester);
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
    await startApp(tester, server.session(useCookies: true));

    await goTo(tester, '/club/rides');
    await tapVisible(tester, const Key('club-ride-plan-1'));
    await tapVisible(tester, const Key('club-ride-actions'));
    await tester.tap(find.byKey(const Key('cancel-ride')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-cancel-ride')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(const Key('club-ride-plan-1')),
        matching: find.text('Cancelled'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'PlanRideScreen_ShouldMarkAndFocusTheMeetingField_WhenItIsEmptyOnSave',
    (tester) async {
      // A phone, so the meeting field starts below the fold.
      tester.view.physicalSize = const Size(390, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/club/rides/new');
      await tester.enterText(
        find.byKey(const Key('ride-title')),
        'Evening loop',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('save-ride')));
      await tester.pumpAndSettle();

      final meeting = find.byKey(const Key('ride-meeting'));
      final field = tester.widget<TextField>(meeting);
      expect(field.decoration?.errorText, 'Name the meeting point.');
      expect(field.focusNode?.hasFocus, isTrue);
      expect(tester.getRect(meeting).top, greaterThanOrEqualTo(0));
      expect(tester.getRect(meeting).bottom, lessThanOrEqualTo(700));
      expect(server.clubRides, isEmpty);

      await tester.enterText(meeting, 'Bridge');
      await tester.pump();
      expect(tester.widget<TextField>(meeting).decoration?.errorText, isNull);
    },
  );

  testWidgets(
    'PlanRideScreen_ShouldExplainUnderTheMeetingCard_WhenNoPointIsPicked',
    (tester) async {
      wide(tester);
      final coach = server.add('coach@example.com', clubRole: 'coach');
      server.signInBrowser(coach);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/club/rides/new');
      await tester.enterText(
        find.byKey(const Key('ride-title')),
        'Evening loop',
      );
      await tester.enterText(find.byKey(const Key('ride-meeting')), 'Bridge');
      await tester.pump();
      await tapVisible(tester, const Key('save-ride'));

      expect(
        find.descendant(
          of: find.widgetWithText(SectionCard, 'Meeting point'),
          matching: find.byKey(const Key('plan-ride-point-problem')),
        ),
        findsOneWidget,
      );
      expect(server.clubRides, isEmpty);
    },
  );

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'ClubRidesScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/club/rides');

        expect(find.byKey(const Key('club-ride-plan-1')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ClubRideDetailScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.clubRides.add(rideSeed(id: 'plan-1', title: 'Sunday activity'));
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/club/rides/plan-1');

        expect(find.byKey(const Key('club-ride-title')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PlanRideScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final coach = server.add('coach@example.com', clubRole: 'coach');
        server.signInBrowser(coach);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/club/rides/new');

        expect(find.byKey(const Key('save-ride')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('RoutesScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        routeSeed(
          id: 'route-1',
          name: 'Lake loop',
          ownerId: rider.id,
          ownerName: rider.name,
        ),
      );
      server.signInBrowser(rider);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));

      await goTo(tester, '/routes?scope=mine');

      expect(find.byKey(const Key('route-route-1')), findsOneWidget);
      // The phone folds Source, Surface and Sort behind one Filters button.
      expect(
        find.byKey(Key(width < 600 ? 'routes-filter' : 'routes-surface')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'RouteDetailScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.routeLibrary.add(
          routeSeed(
            id: 'route-1',
            name: 'Lake loop',
            ownerId: rider.id,
            ownerName: rider.name,
          ),
        );
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/routes/route-1');

        expect(find.byKey(const Key('route-title')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'EditRouteScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.routeLibrary.add(
          routeSeed(
            id: 'route-1',
            name: 'Lake loop',
            ownerId: rider.id,
            ownerName: rider.name,
          ),
        );
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/routes/route-1/edit');

        expect(find.byKey(const Key('edit-route-name')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'AddRouteScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.rides.add(rideJson('ride-1', 'ready', distanceM: 48000));
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));

        await goTo(tester, '/routes/new');

        expect(find.byKey(const Key('route-source')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'RoutesScreen_ShouldOpenTheFilterChips_WhenFiltersIsPressedOnAPhone',
    (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final rider = server.add('rider@example.com');
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/routes?scope=mine');

      await tester.tap(find.byKey(const Key('routes-filter')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('routes-filter-drawer')), findsOneWidget);
      await tester.tap(find.byKey(const Key('routes-scope-shared')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('routes-filter-close')), findsOneWidget);
      await tester.tap(find.byKey(const Key('routes-filter-close')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('routes-filter-drawer')), findsNothing);
    },
  );
}
