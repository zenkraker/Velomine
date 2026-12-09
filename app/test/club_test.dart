import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:velomine_api/api.dart';

import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/widgets/avatar.dart';
import 'package:velomine/core/widgets/page_scaffold.dart';
import 'package:velomine/features/club/widgets/club_hero_card.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'fake_server.dart';

/// Whether the app's "Saved." mark is showing, read from the container the screen saves through.
bool savedMarkVisible(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byKey(const Key('saved-mark'))),
).read(savedMarkViewModelProvider);

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  testWidgets('JoinClubScreen_ShouldJoinAndOpenTheClub_WhenCodeIsValid', (
    tester,
  ) async {
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));

    // No club: the app goes straight to the rides, so riding alone is the default.
    expect(find.text('Logbook'), findsWidgets);

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    expect(find.text('Join a club'), findsWidgets);
    expect(find.byKey(const Key('join-code')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('join-code')), 'WRONG123');
    await tester.tap(find.byKey(const Key('join-club')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('join-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('join-code')), server.joinCode);
    await tester.tap(find.byKey(const Key('join-club')));
    await tester.pumpAndSettle();

    // Joined: the Club tab shows the club itself.
    expect(server.clubRoles[rider.email], 'member');
    expect(find.byKey(const Key('join-code')), findsNothing);
    // The club's name is written once, on its hero card; a rider sees no roster, only the owner and
    // coaches do.
    expect(find.text('Test Club'), findsOneWidget);
    expect(find.byKey(const Key('club-members-card')), findsNothing);
    expect(find.byKey(const Key('join-code-value')), findsNothing);

    await tester.tap(find.byKey(const Key('club-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('leave-club')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-leave-club')));
    await tester.pumpAndSettle();

    // Back to the club tab's Join a club page, with no membership left.
    expect(find.byKey(const Key('join-code')), findsOneWidget);
    expect(server.clubRoles.containsKey(rider.email), isFalse);
  });

  testWidgets('JoinClubScreen_ShouldReturnToRides_WhenSkipped', (tester) async {
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skip-join')));
    await tester.pumpAndSettle();

    expect(find.text('Logbook'), findsWidgets);
    expect(server.clubRoles.containsKey(rider.email), isFalse);
  });

  testWidgets('ClubScreen_ShouldShowCodeAndPromoteMember_WhenOwner', (
    tester,
  ) async {
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: 'owner',
    );
    final rider = server.add('rider@example.com', name: 'Rider Luca');
    server.signInBrowser(owner);
    await startApp(tester, server.session(useCookies: true));

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('join-code-value')), findsOneWidget);
    expect(find.text(server.joinCode), findsOneWidget);

    // The roster is a page of its own, opened from the hero card.
    await tester.ensureVisible(find.byKey(const Key('club-open-members')));
    await tester.tap(find.byKey(const Key('club-open-members')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make coach'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-role-save')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[rider.email], 'coach');
    expect(find.text('Coach'), findsWidgets);
  });

  testWidgets('ClubScreen_ShouldKeepLeaveLastInTheMenu_WhenTheRiderIsAMember', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('leave-club')), findsNothing);
    await tester.tap(find.byKey(const Key('club-actions')));
    await tester.pumpAndSettle();
    final leave = tester.widget<MenuItemButton>(
      find.byKey(const Key('leave-club')),
    );
    expect(
      leave.style?.foregroundColor?.resolve({}),
      Theme.of(tester.element(find.byKey(const Key('leave-club'))))
          .colorScheme
          .error,
    );
    expect(find.byType(MenuItemButton).last.evaluate().single.widget, leave);
  });

  testWidgets('ClubScreen_ShouldShowTheOwnerNote_WhenTheRiderOwns', (
    tester,
  ) async {
    final owner = server.add('owner@example.com', clubRole: 'owner');
    server.signInBrowser(owner);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();

    // A new join code is the owner's rare action: in the menu, never a button, and never Leave club.
    expect(find.byKey(const Key('leave-club')), findsNothing);
    await tester.tap(find.byKey(const Key('club-actions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('new-join-code')), findsOneWidget);
    expect(find.textContaining('cannot leave'), findsOneWidget);
  });

  testWidgets('ClubHeroCard_ShouldShowTheRoleAsABadge_WhenBuilt', (
    tester,
  ) async {
    final club = ClubResponse(
      id: 'c1',
      name: 'Hero Club',
      myRole: 'coach',
      joinCode: null,
      latitude: null,
      longitude: null,
      plan: null,
      isActive: true,
      isDiscoverable: false,
      homeBase: null,
      primaryDiscipline: null,
      joinPolicy: 'request',
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ClubHeroCard(club: club)),
      ),
    );
    // The club's name heads the card, and the club's state sits under it.
    expect(find.text('Hero Club'), findsOneWidget);
    expect(find.byKey(const Key('club-role')), findsOneWidget);
    expect(find.text('Coach'), findsOneWidget);
  });

  testWidgets('ClubScreen_ShouldNotLinkToTheRoster_WhenTheRiderIsAMember', (
    tester,
  ) async {
    final rider = server.add('rider@example.com', name: 'Rider Luca');
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    // The roster is the club's business: a rider sees the count, not the way in.
    expect(find.byKey(const Key('club-open-members')), findsNothing);
    expect(find.byKey(const Key('club-members-card')), findsNothing);
    expect(find.byKey(Key('member-${rider.id}')), findsNothing);
  });

  testWidgets('ClubMembersScreen_ShouldListTheRoster_WhenTheRiderIsACoach', (
    tester,
  ) async {
    final coach = server.add(
      'coach@example.com',
      name: 'Coach Marco',
      clubRole: 'coach',
    );
    server.add('rider@example.com', name: 'Rider Luca');
    server.signInBrowser(coach);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    expect(find.byKey(const Key('club-members-card')), findsNothing);
    await tester.tap(find.byKey(const Key('club-open-members')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('club-members-card')), findsOneWidget);
    expect(find.text('Rider Luca'), findsOneWidget);
    expect(find.text('Club roster'), findsOneWidget);
    expect(find.text('2 active'), findsOneWidget);
  });

  testWidgets(
    'ClubMembersScreen_ShouldShowInitialsAndRoleBadges_WhenACoachOpensIt',
    (tester) async {
      final coach = server.add(
        'coach@example.com',
        name: 'Coach Marco',
        clubRole: 'coach',
      );
      for (final name in [
        'Rider Luca',
        'Giulia Ferri',
        'Anna Greco',
        'Luca Conti',
        'Sara Bianchi',
      ]) {
        server.add(
          '${name.split(' ').last.toLowerCase()}@example.com',
          name: name,
        );
      }
      server.signInBrowser(coach);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club/members');

      // Each row leads with the member's initial in a circle, and the role is a badge beside the name.
      expect(find.byType(Avatar), findsNWidgets(6));
      // The day each one joined sits under the name.
      expect(find.textContaining('Joined '), findsNWidgets(6));
      final row = find.byKey(Key('member-${coach.id}'));
      expect(
        find.descendant(of: row, matching: find.byType(Avatar)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('Coach')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ClubScreen_ShouldLeadAnUpcomingRideWithItsDay_WhenTheClubHasRides',
    (tester) async {
      final rider = server.add('rider@example.com');
      server.clubRides.add({
        'id': 'plan-1',
        'title': 'Saturday hills',
        'startsAt': DateTime.now()
            .add(const Duration(days: 3))
            .toUtc()
            .toIso8601String(),
        'utcOffsetMinutes': 60,
        'meetingName': 'Piazza Duomo',
        'latitude': 46.0,
        'longitude': 11.0,
        'routeId': null,
        'pace': 'steady',
        'noDrop': true,
        'notes': null,
        'maxRiders': 12,
        'createdByName': 'Test Rider',
        'cancelledAt': null,
      });
      server.signInBrowser(rider);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      final row = find.byKey(const Key('club-ride-plan-1'));
      expect(row, findsOneWidget);
      // A date block leads the row, not an icon and a date string.
      // The row shows the day at the ride's own offset (utcOffsetMinutes: 60), not the machine's.
      final shown = DateTime.now().toUtc().add(
        const Duration(days: 3, minutes: 60),
      );
      final date = DateFormat('d').format(shown);
      expect(
        find.descendant(of: row, matching: find.text(date)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.byIcon(Icons.event)),
        findsNothing,
      );
      // The pace, the meeting point and the room left are on the row.
      expect(
        find.descendant(of: row, matching: find.textContaining('Steady')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.textContaining('Piazza Duomo')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: row, matching: find.text('12 of 12 places left')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ClubLocationCard_ShouldDisableSave_WhenDiscoverableIsUnchanged',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.clubLatitude = 45.4642;
      server.clubLongitude = 9.19;
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');
      await tester.pumpAndSettle();

      final save = find.byKey(const Key('club-discoverable-save'));
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
    },
  );

  testWidgets('ClubLocationCard_ShouldSaveWithoutTheBadge_WhenSaveIsPressed', (
    tester,
  ) async {
    final owner = server.add('owner@example.com', clubRole: 'owner');
    server.clubLatitude = 45.4642;
    server.clubLongitude = 9.19;
    server.signInBrowser(owner);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('club-discoverable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('club-discoverable')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('club-discoverable-save')));
    await tester.pumpAndSettle();

    expect(server.clubDiscoverable, isTrue);
    expect(savedMarkVisible(tester), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'ClubLocationCard_ShouldKeepTheValueAndShowNoBadge_WhenDiscoverableSaveFails',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.clubLatitude = 45.4642;
      server.clubLongitude = 9.19;
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');
      await tester.pumpAndSettle();
      server.failing.add('/api/v1/club/location');

      await tester.ensureVisible(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('club-discoverable')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('club-discoverable-save')));
      await tester.pumpAndSettle();

      expect(server.clubDiscoverable, isFalse);
      expect(savedMarkVisible(tester), isFalse);
      await tester.pump(const Duration(seconds: 3));
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets(
    'ClubLocationCard_ShouldNotShowSavedMark_WhenThePickerSavesThePoint',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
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
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('set-club-location')));
      await tester.tap(find.byKey(const Key('set-club-location')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('location-use')));
      await tester.pumpAndSettle();

      expect(server.clubLatitude, closeTo(45.4642, 0.00001));
      expect(savedMarkVisible(tester), isFalse);
    },
  );

  testWidgets(
    'ClubLocationCard_ShouldDrawTheMapAboveTheSwitchAndButton_WhenSet',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server.clubLatitude = 45.4642;
      server.clubLongitude = 9.19;
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('club-location-map')), findsOneWidget);
      // The switch comes before the button, under the map.
      final switchY = tester
          .getTopLeft(find.byKey(const Key('club-discoverable')))
          .dy;
      final buttonY = tester
          .getTopLeft(find.byKey(const Key('set-club-location')))
          .dy;
      expect(switchY, lessThan(buttonY));
      expect(
        tester.getTopLeft(find.byKey(const Key('club-location-map'))).dy,
        lessThan(switchY),
      );
    },
  );

  testWidgets('ClubScreen_ShouldDisableSave_WhenTheRoleIsUnchanged', (
    tester,
  ) async {
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: 'owner',
    );
    final rider = server.add(
      'rider@example.com',
      name: 'Rider Luca',
      clubRole: 'member',
    );
    server.signInBrowser(owner);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await goTo(tester, '/club/members');

    await tester.ensureVisible(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();

    final save = find.byKey(const Key('member-role-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.tap(find.text('Make coach'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });

  testWidgets('ClubScreen_ShouldSaveWithoutTheBadge_WhenOwnerSavesARole', (
    tester,
  ) async {
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: 'owner',
    );
    final rider = server.add(
      'rider@example.com',
      name: 'Rider Luca',
      clubRole: 'member',
    );
    server.signInBrowser(owner);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await goTo(tester, '/club/members');

    await tester.ensureVisible(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make coach'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-role-save')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[rider.email], 'coach');
    expect(savedMarkVisible(tester), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ClubScreen_ShouldShowNoBadge_WhenRoleSaveFails', (tester) async {
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: 'owner',
    );
    final rider = server.add(
      'rider@example.com',
      name: 'Rider Luca',
      clubRole: 'member',
    );
    server.signInBrowser(owner);
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await goTo(tester, '/club/members');
    server.failing.add('/api/v1/club/members');

    await tester.ensureVisible(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('member-menu-${rider.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Make coach'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('member-role-save')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[rider.email], 'member');
    expect(savedMarkVisible(tester), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('JoinClubScreen_ShouldPrefillCode_WhenInvited', (tester) async {
    final rider = server.add('rider@example.com', clubRole: null);
    final session = server.session(useCookies: true);
    session.pendingJoinCode = server.joinCode;
    server.signInBrowser(rider);
    await startApp(tester, session);

    expect(find.text('Join a club'), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(const Key('join-code')));
    expect(field.controller!.text, server.joinCode);
  });

  testWidgets('ClubsTab_ShouldMoveOwnership_WhenAdminChangesIt', (
    tester,
  ) async {
    final admin = server.add(
      'admin@example.com',
      roles: ['admin', 'member'],
      name: 'Boss',
      clubRole: null,
    );
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: null,
    );
    final rider = server.add('rider@example.com', name: 'Rider Luca');
    server.signInBrowser(admin);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await startApp(tester, server.session(useCookies: true));
    await openAccount(tester, 'admin');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-clubs')));
    await tester.pumpAndSettle();

    // Create the club, then hand ownership to the rider who is already in the fake club.
    await tester.tap(find.byKey(const Key('create-club')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('club-name')), 'Velocità');
    await tester.enterText(
      find.byKey(const Key('club-owner-email')),
      owner.email,
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-club')));
    await tester.pumpAndSettle();
    expect(server.clubRoles[owner.email], 'owner');

    await tester.tap(find.byKey(const Key('club-menu-club-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-owner-club-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('new-owner')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rider Luca').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-owner')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[rider.email], 'owner');
    expect(server.clubRoles[owner.email], 'member');
  });

  testWidgets('ClubsTab_ShouldShowValidationMessage_WhenOwnerUnknown', (
    tester,
  ) async {
    final admin = server.add(
      'admin@example.com',
      roles: ['admin', 'member'],
      name: 'Boss',
      clubRole: null,
    );
    server.signInBrowser(admin);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await startApp(tester, server.session(useCookies: true));
    await openAccount(tester, 'admin');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-clubs')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('create-club')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('club-name')), 'Velocità');
    await tester.enterText(
      find.byKey(const Key('club-owner-email')),
      'nobody@example.com',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-club')));
    await tester.pumpAndSettle();

    expect(
      find.text('There is no account with that email address.'),
      findsOneWidget,
    );
  });

  testWidgets('ClubsTab_ShouldCreateClub_WhenAdminSubmits', (tester) async {
    final admin = server.add(
      'admin@example.com',
      roles: ['admin', 'member'],
      name: 'Boss',
      clubRole: null,
    );
    final owner = server.add(
      'owner@example.com',
      name: 'Owner Rina',
      clubRole: null,
    );
    server.signInBrowser(admin);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await startApp(tester, server.session(useCookies: true));
    // An admin without a club still reaches the admin pages.
    expect(find.text('Logbook'), findsWidgets);

    await openAccount(tester, 'admin');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tab-clubs')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('create-club')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('club-name')), 'Velocità');
    await tester.enterText(
      find.byKey(const Key('club-owner-email')),
      owner.email,
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('save-club')));
    await tester.pumpAndSettle();

    expect(server.clubRoles[owner.email], 'owner');
    expect(find.text('Velocità'), findsWidgets);
  });

  /// Opens Profile, where the rider's sharing switches are, as a rider who belongs to the fake club.
  Future<void> openProfile(WidgetTester tester, {String? language}) async {
    server.signInBrowser(server.add('rider@example.com', language: language));
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/profile');
    await tester.pumpAndSettle();
  }

  /// Turns one sharing switch on or off, as a rider would.
  Future<void> toggle(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('ProfileSharing_ShouldShowSavedMark_WhenSharingIsSaved', (
    tester,
  ) async {
    await openProfile(tester);
    await toggle(tester, 'share-rides');
    await tester.tap(find.byKey(const Key('share-rides-confirm')));
    await tester.pumpAndSettle();

    expect(server.sharingChoices['rides'], 'coaches');
    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileSharing_ShouldNotShowSavedMark_WhenSharingSaveFails', (
    tester,
  ) async {
    await openProfile(tester);
    server.failing.add('/api/v1/sharing');
    await toggle(tester, 'share-rides');
    await tester.tap(find.byKey(const Key('share-rides-confirm')));
    await tester.pumpAndSettle();

    expect(server.sharingChoices['rides'], 'none');
    expect(savedMarkVisible(tester), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileSharing_ShouldAskFirst_WhenRidesAreSharedWithCoaches', (
    tester,
  ) async {
    await openProfile(tester);
    await toggle(tester, 'share-rides');

    // Nothing is shared until the rider agrees, and the prompt says what a coach then reads.
    expect(find.text('Share with your coaches?'), findsOneWidget);
    expect(server.sharingChoices['rides'], 'none');

    await tester.tap(find.byKey(const Key('share-rides-confirm')));
    await tester.pumpAndSettle();

    expect(server.sharingChoices['rides'], 'coaches');
  });

  testWidgets(
    'ProfileSharing_ShouldShareTrainingWithTheRides_WhenRidesAreSharedOrStopped',
    (tester) async {
      await openProfile(tester);

      // There is no separate training choice: it follows the rides.
      expect(find.byKey(const Key('share-analytics')), findsNothing);

      await toggle(tester, 'share-rides');
      await tester.tap(find.byKey(const Key('share-rides-confirm')));
      await tester.pumpAndSettle();
      expect(server.sharingChoices['analytics'], 'coaches');

      await toggle(tester, 'share-rides');
      expect(server.sharingChoices['rides'], 'none');
      expect(server.sharingChoices['analytics'], 'none');
    },
  );

  testWidgets(
    'ProfileSharing_ShouldAskForConsent_WhenWellbeingIsSharedWithCoaches',
    (tester) async {
      await openProfile(tester);
      await toggle(tester, 'share-wellbeing');

      // Wellbeing is health data, so the prompt asks for consent in its own words.
      expect(
        find.text('Share your wellbeing with your coaches?'),
        findsOneWidget,
      );
      expect(server.sharingChoices['wellbeing'], 'none');

      await tester.tap(find.byKey(const Key('share-wellbeing-confirm')));
      await tester.pumpAndSettle();

      expect(server.sharingChoices['wellbeing'], 'coaches');
    },
  );

  testWidgets(
    'ProfileSharing_ShouldAskForConsentInItalian_WhenWellbeingIsSharedWithCoaches',
    (tester) async {
      await openProfile(tester, language: 'it');
      await toggle(tester, 'share-wellbeing');

      expect(
        find.text('Condividere il tuo benessere con i tuoi allenatori?'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('share-wellbeing-confirm')));
      await tester.pumpAndSettle();

      expect(server.sharingChoices['wellbeing'], 'coaches');
    },
  );

  testWidgets('ProfileSharing_ShouldNotShare_WhenTheRiderCancels', (
    tester,
  ) async {
    await openProfile(tester);
    await toggle(tester, 'share-wellbeing');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(server.sharingChoices['wellbeing'], 'none');
  });

  testWidgets('ProfileSharing_ShouldNotAsk_WhenSharingStops', (tester) async {
    server.sharingChoices['rides'] = 'coaches';
    await openProfile(tester);

    await toggle(tester, 'share-rides');

    // Turning sharing off never asks: it takes nothing away.
    expect(find.text('Share with your coaches?'), findsNothing);
    expect(server.sharingChoices['rides'], 'none');
  });

  testWidgets('ProfileSharing_ShouldNotAsk_WhenRoutesAreShared', (
    tester,
  ) async {
    server.sharingChoices['rides'] = 'coaches';
    await openProfile(tester);

    await toggle(tester, 'share-routes');

    // Routes borrow the map to rides the rider already shares, and their own row says what it shows.
    expect(find.text('Share with your coaches?'), findsNothing);
    expect(server.sharingChoices['routes'], 'coaches');
  });

  testWidgets('CreateClubSheet_ShouldSendTheChoices_WhenTheRiderCreatesAClub', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.adminSettings['clubCreationEnabled'] = true;
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    await startApp(tester, server.session(useCookies: true));

    await tester.tap(find.text('Club'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create-club')));
    await tester.pumpAndSettle();

    // Nothing to send without a name, and the sheet says so.
    await tester.tap(find.byKey(const Key('start-club')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a club name.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('start-club-name')),
      'Hill Club',
    );
    await tester.enterText(
      find.byKey(const Key('start-club-home-base')),
      'Bergamo',
    );
    await tester.tap(find.byKey(const Key('start-club-discipline-gravel')));
    // The policy is a select, as the design draws it.
    await tester.tap(find.byKey(const Key('start-club-policy')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Code').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('start-club')));
    await tester.pumpAndSettle();

    expect(server.lastStartClubBody?['name'], 'Hill Club');
    expect(server.lastStartClubBody?['homeBase'], 'Bergamo');
    expect(server.lastStartClubBody?['primaryDiscipline'], 'gravel');
    expect(server.lastStartClubBody?['joinPolicy'], 'code');
    expect(server.clubRoles[rider.email], 'owner');
  });

  testWidgets(
    'ClubScreen_ShouldWriteTheCaptionFromTheClubsDetails_WhenTheyAreSet',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      server
        ..clubHomeBase = 'Vancouver, BC'
        ..clubDiscipline = 'road'
        ..clubJoinPolicy = 'open';
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      expect(find.text('Vancouver, BC · Road · Open to join'), findsOneWidget);
    },
  );

  testWidgets('EditClubSheet_ShouldSayWhatIsWrong_WhenTheSaveFails', (
    tester,
  ) async {
    final owner = server.add('owner@example.com', clubRole: 'owner');
    server.signInBrowser(owner);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');
    await tester.tap(find.byKey(const Key('club-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-club')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('edit-club-home-base')),
      'x' * 101,
    );
    await tester.tap(find.byKey(const Key('edit-club-save')));
    await tester.pumpAndSettle();
    expect(
      find.text('Home base must be 100 characters or fewer.'),
      findsOneWidget,
    );
    expect(server.lastClubDetailsBody, isNull);

    await tester.enterText(
      find.byKey(const Key('edit-club-home-base')),
      'Bergamo',
    );
    server.failing.add('/api/v1/club/details');
    await tester.tap(find.byKey(const Key('edit-club-save')));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't save the club. Try again."), findsOneWidget);
  });

  testWidgets('EditClubSheet_ShouldNotBeInTheMenu_WhenTheRiderIsACoach', (
    tester,
  ) async {
    final coach = server.add('coach@example.com', clubRole: 'coach');
    server.signInBrowser(coach);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    await tester.tap(find.byKey(const Key('club-actions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-club')), findsNothing);
  });

  testWidgets('ClubPages_ShouldNotShowAnotherClubsData_WhenTheClubDiffers', (
    tester,
  ) async {
    // A rider of no club opens Club: the server answers with no club, and the page shows no member of
    // any club at all — it never asks for one it does not belong to.
    final outsider = server.add(
      'outsider@example.com',
      name: 'Outsider Bea',
      clubRole: null,
    );
    server.signInBrowser(outsider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    expect(find.byKey(const Key('browse-clubs')), findsOneWidget);
    expect(find.text(server.clubName), findsNothing);
    expect(server.requests.where((r) => r.contains('/club/members/')), isEmpty);
  });

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets('ClubScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      final owner = server.add(
        'owner@example.com',
        name: 'Owner Rina',
        clubRole: 'owner',
      );
      server.signInBrowser(owner);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      expect(find.byKey(const Key('join-code-value')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'NoClubPage_ShouldOfferCodeBrowseAndCreate_WhenTheRiderHasNoClub',
    (tester) async {
      server.adminSettings['clubCreationEnabled'] = true;
      final rider = server.add('rider@example.com', clubRole: null);
      server.signInBrowser(rider);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      // One page: the code form, the browse list, and Browse and Create in the header.
      expect(find.byKey(const Key('join-club-form')), findsOneWidget);
      expect(find.byKey(const Key('browse-clubs-section')), findsOneWidget);
      expect(find.byKey(const Key('browse-clubs')), findsOneWidget);
      expect(find.byKey(const Key('create-club')), findsOneWidget);
      expect(find.text('Your club'), findsNothing);
      expect(
        tester.widget<PageScaffold>(find.byType(PageScaffold).first).title,
        'Join a club',
      );
    },
  );

  testWidgets('ClubScreen_ShouldLinkToTheSharingInProfile_WhenInAClub', (
    tester,
  ) async {
    server.signInBrowser(server.add('rider@example.com'));
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    // The switches are not on the Club page any more: a row leads to Profile's Privacy & sharing.
    expect(find.byKey(const Key('share-rides')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('open-sharing')));
    await tester.tap(find.byKey(const Key('open-sharing')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('share-rides')), findsOneWidget);
  });

  testWidgets('ClubScreen_ShouldNameAPlanLook_WhenACoachOpenedThePlan', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.shareViews.add({
      'viewerName': 'Marco',
      'what': 'plan',
      'at': '2026-11-24T14:10:00Z',
    });
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/profile');

    // The rider's "who looked" log says what was read, in their own words: a plan look reads "Plan".
    final look = find.widgetWithText(ListTile, 'Marco');
    expect(look, findsOneWidget);
    expect(
      find.descendant(of: look, matching: find.text('Plan')),
      findsOneWidget,
    );
  });

  testWidgets('NoClubPage_ShouldMarkTheClubRequested_WhenAskedToJoin', (
    tester,
  ) async {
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
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    // The club's row says "Requested", and the page has no card of its own for the ask.
    expect(find.byKey(const Key('requested-club-1')), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
  });

  testWidgets(
    'CalendarFeedScreen_ShouldPutReplaceAheadOfStopInTheMenu_WhenAnAddressExists',
    (tester) async {
      final rider = server.add('rider@example.com');
      server.signInBrowser(rider);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club/calendar');

      // With no address there is only the action that makes one.
      expect(find.byKey(const Key('calendar-actions')), findsNothing);
      await tester.tap(find.byKey(const Key('create-calendar-address')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('calendar-address')), findsOneWidget);

      await tester.tap(find.byKey(const Key('calendar-actions')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('replace-calendar-address')), findsOneWidget);
      // Replace is a rare action in the menu, ahead of the destructive Stop.
      final entries = tester
          .widgetList<MenuItemButton>(find.byType(MenuItemButton))
          .toList();
      expect(entries.first.key, const Key('replace-calendar-address'));
      expect(entries.last.key, const Key('stop-calendar-address'));

      await tester.tap(find.byKey(const Key('replace-calendar-address')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm-replace-calendar')), findsOneWidget);
    },
  );

  for (final width in [390.0, 1300.0]) {
    testWidgets('NoClubPage_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      server.adminSettings['clubCreationEnabled'] = true;
      final rider = server.add('rider@example.com', clubRole: null);
      server.signInBrowser(rider);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      expect(find.byKey(const Key('browse-clubs-section')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('JoinClubPage_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      final rider = server.add('rider@example.com', clubRole: null);
      server.signInBrowser(rider);
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/join');

      expect(find.byKey(const Key('join-club-form')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'CreateClubSheet_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        server.adminSettings['clubCreationEnabled'] = true;
        final rider = server.add('rider@example.com', clubRole: null);
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));
        await goTo(tester, '/club');
        await tester.tap(find.byKey(const Key('create-club')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('start-club-name')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CalendarFeedPage_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        final rider = server.add('rider@example.com');
        server.signInBrowser(rider);
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));
        await goTo(tester, '/club/calendar');

        expect(find.byKey(const Key('calendar-address-card')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'ClubScreen_ShouldQuoteTheNoteInTheLanguagesMarks_WhenTheOwnerReadsARequest',
    (tester) async {
      final owner = server.add('owner@example.com', clubRole: 'owner');
      final asker = server.add('asker@example.com', clubRole: null);
      server.joinRequests.add({
        'id': 'join-1',
        'clubId': 'club-1',
        'userId': asker.id,
        'displayName': asker.name,
        'note': 'May I join?',
        'createdAt': '2026-11-09T10:00:00Z',
      });
      server.signInBrowser(owner);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/club');

      // The note is quoted in English's marks here and in the Italian "« »" there, never hardcoded.
      expect(find.text('\u201cMay I join?\u201d'), findsOneWidget);
    },
  );

  testWidgets('NoClubPage_ShouldSayCreationIsOff_WhenTheOperatorTurnedItOff', (
    tester,
  ) async {
    server.adminSettings['clubCreationEnabled'] = false;
    final rider = server.add('rider@example.com', clubRole: null);
    server.signInBrowser(rider);
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/club');

    // The Create button stays with its action off, and its tooltip says why.
    final create = tester.widget<OutlinedButton>(
      find.byKey(const Key('create-club')),
    );
    expect(create.onPressed, isNull);
    expect(
      find.byTooltip('Club creation is turned off on this server.'),
      findsOneWidget,
    );
  });
}
