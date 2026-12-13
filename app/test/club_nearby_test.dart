import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/home_location.dart';
import 'package:velomine/core/solo_hint.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider, owner;
  // Each test's club stands on its own patch of the map, which no other test of the shared server has a club in.
  late double lat, lon;
  final places = Random();
  useRealServer((found) => server = found);

  setUp(() async {
    rider = await server.add('rider@example.com', name: 'Rider Luca');
    owner = await server.add('owner@example.com');
    lat = -50 + places.nextDouble() * 100;
    lon = -170 + places.nextDouble() * 340;
  });

  Future<ClubApi> clubAs(TestAccount account) async =>
      ClubApi(await server.as(account));

  /// The owner's club, standing on the test's patch and shown to riders nearby.
  Future<AdminClubResponse> nearbyClub(
    WidgetTester tester, {
    String policy = 'request',
    String? homeBase,
    String? discipline,
  }) => tester.given(() async {
    final club = await server.club(owner);
    final api = await clubAs(owner);
    await api.setClubLocation(
      SetClubLocationRequest(
        latitude: Optional.present(lat),
        longitude: Optional.present(lon),
        isDiscoverable: true,
      ),
    );
    await api.updateClubDetails(
      UpdateClubDetailsRequest(
        homeBase: Optional.present(homeBase),
        primaryDiscipline: Optional.present(discipline),
        joinPolicy: policy,
      ),
    );
    return club;
  });

  Future<void> start(
    WidgetTester tester,
    TestAccount who, {
    double width = 1000,
    bool located = true,
    HomeLocationStore? homeLocationStore,
    SoloHintStore? soloHintStore,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: who,
      locationService: located
          ? FakeLocationService((latitude: lat, longitude: lon))
          : null,
      homeLocationStore: homeLocationStore,
      soloHintStore: soloHintStore,
    );
    await goTo(tester, '/home/activities');
  }

  /// The rider, in reach of the test's club, on the Club tab.
  Future<void> openBrowse(WidgetTester tester, {double width = 1000}) async {
    await start(tester, rider, width: width);
    await goTo(tester, '/club');
  }

  Future<MyClubResponse> myClub(WidgetTester tester, TestAccount who) =>
      tester.given(() async => (await (await clubAs(who)).getMyClub())!);

  testWidgets('JoinClubScreen_ShouldShowTheClubWithItsFacts_WhenItIsInReach', (
    tester,
  ) async {
    final club = await nearbyClub(
      tester,
      homeBase: 'Bergamo',
      discipline: 'gravel',
    );
    await openBrowse(tester);

    final row = find.byKey(Key('nearby-club-${club.id}'));
    expect(
      find.descendant(of: row, matching: find.text(club.name)),
      findsOneWidget,
    );
    // The owner is its one rider, nobody has ridden with it, and the rider stands on it.
    expect(
      find.descendant(
        of: row,
        matching: find.text('Bergamo · 1 rider · 0.0 rides/wk · 0 km'),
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

  testWidgets('JoinClubScreen_ShouldAskToJoin_WhenTheRiderSendsANote', (
    tester,
  ) async {
    final club = await nearbyClub(tester);
    await openBrowse(tester);

    await tapAndSettle(tester, find.byKey(Key('ask-${club.id}')));
    await tester.enterText(
      find.byKey(const Key('join-request-note')),
      'I ride on Sundays.',
    );
    await tapAndSettle(tester, find.byKey(const Key('send-join-request')));

    final asked = await tester.given(
      () async => (await (await clubAs(owner)).listJoinRequests())!.requests,
    );
    expect(
      [for (final r in asked) (r.displayName, r.note)],
      [('Rider Luca', 'I ride on Sundays.')],
    );
    expect(find.byKey(Key('requested-${club.id}')), findsOneWidget);
  });

  testWidgets(
    'JoinClubScreen_ShouldUseTheSavedPoint_WhenTheDeviceSharesNothing',
    (tester) async {
      final club = await nearbyClub(tester);
      await start(
        tester,
        rider,
        located: false,
        homeLocationStore: MemoryHomeLocationStore()
          ..value = (latitude: lat, longitude: lon),
      );

      await goTo(tester, '/club');

      expect(find.byKey(Key('nearby-club-${club.id}')), findsOneWidget);
    },
  );

  testWidgets(
    'ClubScreen_ShouldTakeTheAskBackAfterConfirming_WhenTheRiderTapsRequested',
    (tester) async {
      final club = await nearbyClub(tester);
      await tester.given(
        () async => (await clubAs(rider)).requestToJoin(
          RequestToJoinRequest(
            clubId: club.id,
            note: const Optional.present('May I join?'),
          ),
        ),
      );
      Future<PendingJoinRequestResponse?> pending() => tester.given(
        () async => (await (await clubAs(rider)).getMyJoinRequest())!.request,
      );
      await openBrowse(tester);

      await tapAndSettle(tester, find.byKey(Key('requested-${club.id}')));
      // Taking the ask back is destructive: keeping it leaves it where it was.
      expect(find.text('Cancel your request to ${club.name}?'), findsOneWidget);
      await tapAndSettle(tester, find.text('Keep it'));
      expect(await pending(), isNotNull);

      await tapAndSettle(tester, find.byKey(Key('requested-${club.id}')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('confirm-cancel-request')),
      );

      expect(await pending(), isNull);
      expect(find.byKey(Key('requested-${club.id}')), findsNothing);
    },
  );

  testWidgets('RidesScreen_ShouldShowTheSoloCard_WhenThereIsNoClub', (
    tester,
  ) async {
    await start(tester, rider);

    expect(find.byKey(const Key('solo-club-card')), findsOneWidget);
    expect(find.text('Ride at your own pace'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('open-nearby-from-rides')));
    expect(find.text('Browse clubs'), findsWidgets);
  });

  testWidgets(
    'RidesScreen_ShouldRememberTheDismissal_WhenTheSoloCardIsClosed',
    (tester) async {
      final store = MemorySoloHintStore();
      await start(tester, rider, soloHintStore: store);

      await tapAndSettle(tester, find.byKey(const Key('dismiss-solo-card')));

      expect(find.byKey(const Key('solo-club-card')), findsNothing);
      expect(store.value, isTrue);
    },
  );

  testWidgets(
    'ClubScreen_ShouldSaveThePointAndDiscovery_WhenTheOwnerSetsThem',
    (tester) async {
      await tester.given(() => server.club(owner));
      await start(tester, owner);
      await goTo(tester, '/club');

      await tester.ensureVisible(find.byKey(const Key('set-club-location')));
      await tapAndSettle(tester, find.byKey(const Key('set-club-location')));
      await tapAndSettle(tester, find.byKey(const Key('location-use')));

      var club = (await myClub(tester, owner)).club!;
      expect(club.latitude, closeTo(lat, 0.00001));
      expect(club.longitude, closeTo(lon, 0.00001));
      expect(club.isDiscoverable, isFalse);

      // The map above it grew the card, so the switch needs the scroll to settle first.
      await tester.ensureVisible(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byKey(const Key('club-discoverable')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('club-discoverable-save')),
      );

      club = (await myClub(tester, owner)).club!;
      expect(club.isDiscoverable, isTrue);
    },
  );

  testWidgets('ClubScreen_ShouldApproveTheRequest_WhenTheOwnerConfirms', (
    tester,
  ) async {
    final club = await nearbyClub(tester);
    final request = await tester.given(
      () async => (await (await clubAs(rider)).requestToJoin(
        RequestToJoinRequest(
          clubId: club.id,
          note: const Optional.present('May I join?'),
        ),
      ))!.request!,
    );
    await start(tester, owner);
    await goTo(tester, '/club');

    expect(find.byKey(const Key('join-requests-card')), findsOneWidget);
    // The note is quoted in the language's own marks (English here, Italian's « » there), never hardcoded.
    expect(find.text('\u201cMay I join?\u201d'), findsOneWidget);
    await tester.ensureVisible(find.byKey(Key('approve-${request.id}')));
    await tapAndSettle(tester, find.byKey(Key('approve-${request.id}')));
    await tapAndSettle(
      tester,
      find.byKey(Key('confirm-approve-${request.id}')),
    );

    expect((await myClub(tester, rider)).club?.myRole, 'member');
    expect(find.byKey(const Key('join-requests-empty')), findsOneWidget);
  });

  testWidgets(
    'JoinClubScreen_ShouldFilterByDisciplineAndName_WhenTheRiderNarrowsTheList',
    (tester) async {
      final club = await nearbyClub(tester, discipline: 'gravel');
      await openBrowse(tester);

      await tapAndSettle(tester, find.byKey(const Key('club-discipline-road')));
      expect(find.text('No clubs match.'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('club-discipline-all')));
      expect(find.byKey(Key('nearby-club-${club.id}')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('club-search')), 'zzz');
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      expect(find.text('No clubs match.'), findsOneWidget);
    },
  );

  testWidgets('JoinClubScreen_ShouldJoinAtOnce_WhenTheClubIsOpen', (
    tester,
  ) async {
    final club = await nearbyClub(tester, policy: 'open');
    await openBrowse(tester);

    await tapAndSettle(tester, find.byKey(Key('join-open-${club.id}')));

    expect((await myClub(tester, rider)).club?.myRole, 'member');
    expect(find.byKey(const Key('join-code')), findsNothing);
    expect(find.text(club.name), findsWidgets);
  });

  testWidgets('JoinClubScreen_ShouldSayNoLongerOpen_WhenTheClubClosedItsDoor', (
    tester,
  ) async {
    final club = await nearbyClub(tester, policy: 'open');
    await openBrowse(tester);
    await tester.given(
      () async => (await clubAs(owner)).updateClubDetails(
        UpdateClubDetailsRequest(
          homeBase: const Optional.present(null),
          primaryDiscipline: const Optional.present(null),
          joinPolicy: 'request',
        ),
      ),
    );

    await tapAndSettle(tester, find.byKey(Key('join-open-${club.id}')));

    expect(
      find.text('This club is no longer open to browsers.'),
      findsOneWidget,
    );
    expect((await myClub(tester, rider)).club, isNull);
  });

  testWidgets('JoinClubScreen_ShouldOfferNoButton_WhenTheClubTakesACodeOnly', (
    tester,
  ) async {
    final club = await nearbyClub(tester, policy: 'code');
    await openBrowse(tester);

    expect(find.byKey(Key('join-with-code-${club.id}')), findsOneWidget);
    expect(find.byKey(Key('join-open-${club.id}')), findsNothing);
    expect(find.byKey(Key('ask-${club.id}')), findsNothing);
  });

  testWidgets('JoinClubScreen_ShouldListTheClubsInASheet_WhenBrowseIsTapped', (
    tester,
  ) async {
    final club = await nearbyClub(tester);
    await openBrowse(tester);

    await tapAndSettle(tester, find.byKey(const Key('browse-clubs')));

    // The page's list and the sheet's list.
    expect(find.text(club.name), findsNWidgets(2));
  });

  testWidgets('JoinClubScreen_ShouldAskForALocation_WhenNoneIsKnown', (
    tester,
  ) async {
    await start(tester, rider, located: false);
    await goTo(tester, '/club');

    expect(find.text('Set your location'), findsOneWidget);
    expect(find.byKey(const Key('nearby-set-location')), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldSayNoClubsInRange_WhenNoneIsFound', (
    tester,
  ) async {
    await openBrowse(tester);

    expect(find.text('No clubs in range'), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final club = await nearbyClub(tester);
    await openBrowse(tester, width: 390);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('nearby-club-${club.id}')), findsOneWidget);
    });
  });
}
