import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  void widen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('JoinClubScreen_ShouldListTheClub_WhenItIsInReach', (
    tester,
  ) async {
    widen(tester);
    server.clubLatitude = 45.4642;
    server.clubLongitude = 9.19;
    server.clubDiscoverable = true;
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: FakeLocationService((
        latitude: 45.4642,
        longitude: 9.19,
      )),
    );

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    expect(find.text('Test Club'), findsOneWidget);
    expect(find.byKey(const Key('nearby-club-club-1')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('nearby-club-club-1')),
        matching: find.textContaining('0 km'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('JoinClubScreen_ShouldAskToJoin_WhenTheRiderSendsANote', (
    tester,
  ) async {
    widen(tester);
    server.clubLatitude = 45.4642;
    server.clubLongitude = 9.19;
    server.clubDiscoverable = true;
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: FakeLocationService((
        latitude: 45.4642,
        longitude: 9.19,
      )),
    );

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ask-club-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('join-request-note')),
      'I ride on Sundays.',
    );
    await tester.tap(find.byKey(const Key('send-join-request')));
    await tester.pumpAndSettle();

    expect(server.joinRequests, hasLength(1));
    expect(server.joinRequests.single['note'], 'I ride on Sundays.');
    expect(find.byKey(const Key('requested-club-1')), findsOneWidget);
    expect(find.byKey(const Key('pending-join-request')), findsNothing);
  });

  testWidgets(
    'JoinClubScreen_ShouldUseTheSavedPoint_WhenTheDeviceSharesNothing',
    (tester) async {
      widen(tester);
      server.clubLatitude = 45.4642;
      server.clubLongitude = 9.19;
      server.clubDiscoverable = true;
      final rider = server.add('rider@example.com', clubRole: null);
      server.signInBrowser(rider);
      final homeStore = MemoryHomeLocationStore()
        ..value = (latitude: 45.4642, longitude: 9.19);
      await startApp(
        tester,
        server.session(useCookies: true),
        homeLocationStore: homeStore,
      );

      await tester.tap(find.text('Club'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('nearby-club-club-1')), findsOneWidget);
    },
  );

  testWidgets(
    'ClubScreen_ShouldTakeTheAskBackAfterConfirming_WhenTheRiderTapsRequested',
    (tester) async {
      widen(tester);
      final rider = server.add('rider@example.com', clubRole: null);
      server.joinRequests.add({
        'id': 'join-1',
        'clubId': 'club-1',
        'userId': rider.id,
        'displayName': rider.name,
        'note': 'May I join?',
        'createdAt': '2026-11-09T10:00:00Z',
      });
      server.signInBrowser(rider);
      await startApp(tester, server.session(useCookies: true));

      await tester.tap(find.text('Club'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('requested-club-1')));
      await tester.pumpAndSettle();
      // Taking the ask back is destructive: keeping it leaves it where it was.
      expect(find.text('Cancel your request to Test Club?'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(server.joinRequests, hasLength(1));

      await tester.tap(find.byKey(const Key('requested-club-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-cancel-request')));
      await tester.pumpAndSettle();

      expect(server.joinRequests, isEmpty);
      expect(find.byKey(const Key('requested-club-1')), findsNothing);
    },
  );

  testWidgets('RidesScreen_ShouldShowTheSoloCard_WhenThereIsNoClub', (
    tester,
  ) async {
    widen(tester);
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    expect(find.byKey(const Key('solo-club-card')), findsOneWidget);
    expect(find.text('Ride at your own pace'), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-nearby-from-rides')));
    await tester.pumpAndSettle();
    expect(find.text('Browse clubs'), findsWidgets);
  });

  testWidgets(
    'RidesScreen_ShouldRememberTheDismissal_WhenTheSoloCardIsClosed',
    (tester) async {
      widen(tester);
      final rider = server.add('rider@example.com', clubRole: null);
      server.signInBrowser(rider);
      final store = MemorySoloHintStore();
      await startApp(
        tester,
        server.session(useCookies: true),
        soloHintStore: store,
      );

      await tester.tap(find.byKey(const Key('dismiss-solo-card')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('solo-club-card')), findsNothing);
      expect(store.value, isTrue);
    },
  );

  testWidgets(
    'ClubScreen_ShouldSaveThePointAndDiscovery_WhenTheOwnerSetsThem',
    (tester) async {
      widen(tester);
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.signInBrowser(owner);
      await startApp(
        tester,
        server.session(useCookies: true),
        locationService: FakeLocationService((
          latitude: 45.4642,
          longitude: 9.19,
        )),
      );

      await tester.tap(find.text('Club'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('set-club-location')));
      await tester.tap(find.byKey(const Key('set-club-location')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('location-use')));
      await tester.pumpAndSettle();

      expect(server.clubLatitude, closeTo(45.4642, 0.00001));
      expect(server.clubLongitude, closeTo(9.19, 0.00001));

      // The map above it grew the card, so the switch needs the scroll to settle first.
      await tester.ensureVisible(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('club-discoverable-save')));
      await tester.pumpAndSettle();

      expect(server.clubDiscoverable, isTrue);
    },
  );

  testWidgets('ClubScreen_ShouldApproveTheRequest_WhenTheOwnerConfirms', (
    tester,
  ) async {
    widen(tester);
    final owner = server.add('owner@example.com', clubRole: 'owner');
    final rider = server.add('rider@example.com', name: 'Rider Luca');
    server.joinRequests.add({
      'id': 'join-1',
      'clubId': 'club-1',
      'userId': rider.id,
      'displayName': rider.name,
      'note': 'May I join?',
      'createdAt': '2026-11-09T10:00:00Z',
    });
    server.signInBrowser(owner);
    await startApp(tester, server.session(useCookies: true));

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('join-requests-card')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('approve-join-1')));
    await tester.tap(find.byKey(const Key('approve-join-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-approve-join-1')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[rider.email], 'member');
    expect(server.joinRequests, isEmpty);
    expect(find.byKey(const Key('join-requests-empty')), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldShowNoAppBar_WhenOpenedOnAPhone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: FakeLocationService((
        latitude: 45.4642,
        longitude: 9.19,
      )),
    );

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Browse clubs'), findsWidgets);
  });

  testWidgets('JoinClubScreen_ShouldOpenTheNoteInASheet_WhenAskingToJoin', (
    tester,
  ) async {
    widen(tester);
    server.clubLatitude = 45.4642;
    server.clubLongitude = 9.19;
    server.clubDiscoverable = true;
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: FakeLocationService((
        latitude: 45.4642,
        longitude: 9.19,
      )),
    );

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ask-club-1')));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const Key('join-request-note')), findsOneWidget);
  });

  /// A rider in reach of the one club the fake hosts, on the Club tab.
  Future<void> openBrowse(
    WidgetTester tester, {
    String policy = 'request',
    bool located = true,
  }) async {
    widen(tester);
    final rider = server.add('rider@example.com', clubRole: null);
    server.clubLatitude = 45.4642;
    server.clubLongitude = 9.19;
    server.clubDiscoverable = true;
    server.clubJoinPolicy = policy;
    server.signInBrowser(rider);
    await startApp(
      tester,
      server.session(useCookies: true),
      locationService: located
          ? FakeLocationService((latitude: 45.4642, longitude: 9.19))
          : null,
    );
    await goTo(tester, '/club');
  }

  testWidgets('JoinClubScreen_ShouldShowTheClubFacts_WhenItIsInReach', (
    tester,
  ) async {
    server.clubHomeBase = 'Bergamo';
    server.clubDiscipline = 'gravel';
    await openBrowse(tester);

    final row = find.byKey(const Key('nearby-club-club-1'));
    expect(
      find.descendant(
        of: row,
        matching: find.text('Bergamo · 0 riders · 0.0 rides/wk · 0 km'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('Gravel')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('Request')),
      findsOneWidget,
    );
  });

  testWidgets(
    'JoinClubScreen_ShouldSendTheDisciplineAndSearch_WhenTheRiderFilters',
    (tester) async {
      server.clubDiscipline = 'gravel';
      await openBrowse(tester);

      await tester.tap(find.byKey(const Key('club-discipline-road')));
      await tester.pumpAndSettle();
      expect(server.lastNearbyBody?['discipline'], 'road');
      expect(find.text('No clubs match.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('club-discipline-all')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('nearby-club-club-1')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('club-search')), 'zzz');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(server.lastNearbyBody?['search'], 'zzz');
      expect(find.text('No clubs match.'), findsOneWidget);
    },
  );

  testWidgets('JoinClubScreen_ShouldJoinAtOnce_WhenTheClubIsOpen', (
    tester,
  ) async {
    await openBrowse(tester, policy: 'open');

    await tester.tap(find.byKey(const Key('join-open-club-1')));
    await tester.pumpAndSettle();

    expect(server.clubRoles.values, contains('member'));
    expect(find.byKey(const Key('join-code')), findsNothing);
    expect(find.text('Test Club'), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldSayNoLongerOpen_WhenTheClubClosedItsDoor', (
    tester,
  ) async {
    await openBrowse(tester, policy: 'open');
    server.clubJoinPolicy = 'request';

    await tester.tap(find.byKey(const Key('join-open-club-1')));
    await tester.pumpAndSettle();

    expect(
      find.text('This club is no longer open to browsers.'),
      findsOneWidget,
    );
    expect(server.clubRoles.values, isNot(contains('member')));
  });

  testWidgets('JoinClubScreen_ShouldOfferNoButton_WhenTheClubTakesACodeOnly', (
    tester,
  ) async {
    await openBrowse(tester, policy: 'code');

    expect(find.byKey(const Key('join-with-code-club-1')), findsOneWidget);
    expect(find.byKey(const Key('join-open-club-1')), findsNothing);
    expect(find.byKey(const Key('ask-club-1')), findsNothing);
  });

  testWidgets('JoinClubScreen_ShouldListTheClubsInASheet_WhenBrowseIsTapped', (
    tester,
  ) async {
    await openBrowse(tester);

    await tester.tap(find.byKey(const Key('browse-clubs')));
    await tester.pumpAndSettle();

    // The page's list and the sheet's list.
    expect(find.text('Test Club'), findsNWidgets(2));
  });

  testWidgets('JoinClubScreen_ShouldAskForALocation_WhenNoneIsKnown', (
    tester,
  ) async {
    await openBrowse(tester, located: false);

    expect(find.text('Set your location'), findsOneWidget);
    expect(find.byKey(const Key('nearby-set-location')), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldSayNoClubsInRange_WhenNoneIsFound', (
    tester,
  ) async {
    await openBrowse(tester);
    server.clubDiscoverable = false;
    await tester.tap(find.byKey(const Key('club-discipline-road')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('club-discipline-all')));
    await tester.pumpAndSettle();

    expect(find.text('No clubs in range'), findsOneWidget);
  });

  for (final width in [390.0, 1300.0]) {
    testWidgets(
      'JoinClubScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com', clubRole: null);
        server.clubLatitude = 45.4642;
        server.clubLongitude = 9.19;
        server.clubDiscoverable = true;
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(
          tester,
          server.session(useCookies: true),
          locationService: FakeLocationService((
            latitude: 45.4642,
            longitude: 9.19,
          )),
        );
        await goTo(tester, '/club');

        expect(find.byKey(const Key('nearby-club-club-1')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
