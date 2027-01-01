import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount owner, rider;
  // Two tests turn club creation on or rely on it being off: the file runs on the stack whose settings go back
  // before each test.
  useRealServer((found) => server = found, true);

  setUp(() async {
    owner = await server.add('owner@example.com', name: 'Owner Rina');
    rider = await server.add('rider@example.com', name: 'Rider Luca');
  });

  Future<ClubApi> clubAs(TestAccount account) async =>
      ClubApi(await server.as(account));

  Future<ClubResponse?> myClub(WidgetTester tester, TestAccount who) =>
      tester.given(() async => (await (await clubAs(who)).getMyClub())!.club);

  /// The owner's club, with [members] in it.
  Future<AdminClubResponse> club(
    WidgetTester tester, {
    List<TestAccount> members = const [],
  }) => tester.given(() => server.club(owner, members: members));

  Future<void> open(
    WidgetTester tester,
    TestAccount who, {
    String path = '/club',
    double width = 1000,
  }) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: who);
    await goTo(tester, path);
  }

  Future<void> clubCreation(WidgetTester tester) => tester.given(
    () async => AdminApi(await server.admin()).updateSettings(
      UpdateSettingsRequest(
        signUpEnabled: true,
        requireAdminApproval: false,
        clubCreationEnabled: const Optional.present(true),
      ),
    ),
  );

  testWidgets('JoinClubScreen_ShouldJoinAndLeave_WhenTheCodeIsValid', (
    tester,
  ) async {
    final joined = await club(tester);
    await open(tester, rider);

    await tester.enterText(find.byKey(const Key('join-code')), 'WRONG123');
    await tapAndSettle(tester, find.byKey(const Key('join-club')));
    expect(find.byKey(const Key('join-error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('join-code')), joined.joinCode);
    await tapAndSettle(tester, find.byKey(const Key('join-club')));

    // Joined: the Club tab shows the club, and a rider sees neither the roster nor the code.
    expect((await myClub(tester, rider))?.myRole, 'member');
    expect(find.text(joined.name), findsOneWidget);
    expect(find.byKey(const Key('club-open-members')), findsNothing);
    expect(find.byKey(const Key('join-code-value')), findsNothing);

    await tapAndSettle(tester, find.byKey(const Key('club-actions')));
    await tapAndSettle(tester, find.byKey(const Key('leave-club')));
    await tapAndSettle(tester, find.byKey(const Key('confirm-leave-club')));

    expect(find.byKey(const Key('join-code')), findsOneWidget);
    expect(await myClub(tester, rider), isNull);
  });

  testWidgets('JoinClubScreen_ShouldReturnToHome_WhenSkipped', (tester) async {
    await open(tester, rider);

    await tapAndSettle(tester, find.byKey(const Key('skip-join')));

    expect(find.byKey(const Key('home-today-empty')), findsOneWidget);
  });

  testWidgets('JoinClubScreen_ShouldPrefillTheCode_WhenInvited', (
    tester,
  ) async {
    final invited = await club(tester);
    final session = server.session(
      tokenStore: (await tester.runAsync(() => server.signedIn(rider)))!,
    )..pendingJoinCode = invited.joinCode;
    await startApp(tester, server, session: session);

    expect(find.text('Join a club'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('join-code')))
          .controller!
          .text,
      invited.joinCode,
    );
  });

  testWidgets('ClubScreen_ShouldShowTheCodeAndMakeACoach_WhenTheOwnerChooses', (
    tester,
  ) async {
    final mine = await club(tester, members: [rider]);
    await open(tester, owner);

    expect(find.text(mine.joinCode), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('club-open-members')));
    await tapAndSettle(tester, find.byKey(const Key('club-open-members')));
    await tester.ensureVisible(find.byKey(Key('member-menu-${rider.id}')));
    await tapAndSettle(tester, find.byKey(Key('member-menu-${rider.id}')));
    await tapAndSettle(tester, find.byKey(Key('member-roles-${rider.id}')));

    // Nothing to save until another role is picked.
    final save = find.byKey(const Key('member-role-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tapAndSettle(tester, find.text('Make coach'));
    await tapAndSettle(tester, save);

    final members = (await myClub(tester, owner))!.members;
    expect(members.singleWhere((m) => m.userId == rider.id).role, 'coach');
    expect(find.text('Coach'), findsWidgets);
  });

  testWidgets('ClubScreen_ShouldOfferANewCodeButNoLeave_WhenTheRiderOwns', (
    tester,
  ) async {
    await club(tester);
    await open(tester, owner);

    expect(find.byKey(const Key('leave-club')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('club-actions')));
    expect(find.byKey(const Key('new-join-code')), findsOneWidget);
    expect(find.byKey(const Key('leave-club')), findsNothing);
    expect(find.textContaining('cannot leave'), findsOneWidget);
  });

  testWidgets('ClubScreen_ShouldNotLinkToTheRoster_WhenTheRiderIsAMember', (
    tester,
  ) async {
    await club(tester, members: [rider]);
    await open(tester, rider);

    // The roster is the club's business: a rider sees the count, not the way in.
    expect(find.byKey(const Key('club-open-members')), findsNothing);
    expect(find.byKey(const Key('club-members-card')), findsNothing);
  });

  testWidgets('ClubMembersScreen_ShouldListTheRoster_WhenTheRiderIsACoach', (
    tester,
  ) async {
    final coach = await tester.given(
      () => server.add('coach@example.com', name: 'Coach Marco'),
    );
    await club(tester, members: [coach, rider]);
    await tester.given(
      () async => (await clubAs(owner))
          .setClubMemberRole(coach.id, SetClubMemberRoleRequest(role: 'coach')),
    );
    await open(tester, coach);

    await tester.ensureVisible(find.byKey(const Key('club-open-members')));
    await tapAndSettle(tester, find.byKey(const Key('club-open-members')));

    expect(find.byKey(const Key('club-members-card')), findsOneWidget);
    expect(find.text('Rider Luca'), findsOneWidget);
    // The owner, the coach and the rider.
    expect(find.text('3 active'), findsOneWidget);

    // Editing the club is the owner's alone.
    await goTo(tester, '/club');
    await tapAndSettle(tester, find.byKey(const Key('club-actions')));
    expect(find.byKey(const Key('edit-club')), findsNothing);
  });

  testWidgets(
    'CreateClubSheet_ShouldStartTheClub_WhenTheRiderSendsTheChoices',
    (tester) async {
      await clubCreation(tester);
      await open(tester, rider);
      await tapAndSettle(tester, find.byKey(const Key('create-club')));

      // Nothing to send without a name, and the sheet says so.
      await tapAndSettle(tester, find.byKey(const Key('start-club')));
      expect(find.text('Enter a club name.'), findsOneWidget);

      // Club names are unique on a server, and this one is shared by the whole run.
      final name = 'Hill Club ${rider.id.substring(0, 8)}';
      await tester.enterText(find.byKey(const Key('start-club-name')), name);
      await tester.enterText(
        find.byKey(const Key('start-club-home-base')),
        'Bergamo',
      );
      await tester.tap(find.byKey(const Key('start-club-discipline-gravel')));
      await tester.ensureVisible(find.text('Code'));
      await tapAndSettle(tester, find.text('Code'));
      await tapAndSettle(tester, find.byKey(const Key('start-club')));

      final started = (await myClub(tester, rider))!;
      expect(started.name, name);
      expect(started.myRole, 'owner');
      expect(started.homeBase, 'Bergamo');
      expect(started.primaryDiscipline, 'gravel');
      expect(started.joinPolicy, 'code');
      // The caption under the name is written from those details.
      expect(find.text('Bergamo · Gravel · Join by code'), findsOneWidget);
    },
  );

  testWidgets('NoClubPage_ShouldSayCreationIsOff_WhenTheOperatorTurnedItOff', (
    tester,
  ) async {
    await open(tester, rider);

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

  testWidgets('EditClubSheet_ShouldSayWhatIsWrong_WhenTheSaveFails', (
    tester,
  ) async {
    await club(tester);
    await open(tester, owner);
    await tapAndSettle(tester, find.byKey(const Key('club-actions')));
    await tapAndSettle(tester, find.byKey(const Key('edit-club')));

    await tester.enterText(
      find.byKey(const Key('edit-club-home-base')),
      'x' * 101,
    );
    await tapAndSettle(tester, find.byKey(const Key('edit-club-save')));
    expect(
      find.text('Home base must be 100 characters or fewer.'),
      findsOneWidget,
    );
    expect(server.client.requests, isNot(contains('PUT /api/v1/club/details')));

    await tester.enterText(
      find.byKey(const Key('edit-club-home-base')),
      'Bergamo',
    );
    server.client.failing.add('/api/v1/club/details');
    await tapAndSettle(tester, find.byKey(const Key('edit-club-save')));
    expect(find.text("Couldn't save the club. Try again."), findsOneWidget);
    expect((await myClub(tester, owner))!.homeBase, isNull);
  });

  testWidgets('ClubScreen_ShouldLinkToTheSharingInProfile_WhenInAClub', (
    tester,
  ) async {
    await club(tester, members: [rider]);
    await open(tester, rider);

    expect(find.byKey(const Key('share-rides')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('open-sharing')));
    await tapAndSettle(tester, find.byKey(const Key('open-sharing')));
    expect(find.byKey(const Key('share-rides')), findsOneWidget);
  });

  testWidgets(
    'CalendarFeedScreen_ShouldReplaceAndStopTheAddress_WhenConfirmed',
    (tester) async {
      await club(tester, members: [rider]);
      // The calendar is reached from the club rides' menu.
      await open(tester, rider, path: '/club/rides');
      await tapAndSettle(tester, find.byKey(const Key('club-rides-actions')));
      await tapAndSettle(tester, find.byKey(const Key('open-calendar-feed')));
      expect(find.byKey(const Key('calendar-status')), findsOneWidget);

      String address() => tester
          .widget<AppText>(find.byKey(const Key('calendar-address')))
          .data!;

      // With no address there is only the action that makes one.
      expect(find.byKey(const Key('calendar-actions')), findsNothing);
      await tapAndSettle(
        tester,
        find.byKey(const Key('create-calendar-address')),
      );
      final first = address();

      await tapAndSettle(tester, find.byKey(const Key('calendar-actions')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('replace-calendar-address')),
      );
      await tapAndSettle(
        tester,
        find.byKey(const Key('confirm-replace-calendar')),
      );

      expect(address(), isNot(first));

      await tapAndSettle(tester, find.byKey(const Key('calendar-actions')));
      await tapAndSettle(
        tester,
        find.byKey(const Key('stop-calendar-address')),
      );
      await tapAndSettle(
        tester,
        find.byKey(const Key('confirm-stop-calendar')),
      );
      expect(find.byKey(const Key('calendar-status')), findsOneWidget);
      expect(
        (await tester.given(
          () async => (await (await clubAs(rider)).getCalendarFeed())!,
        )).active,
        isFalse,
      );
    },
  );

  Future<SharingResponse> sharing(WidgetTester tester) => tester.given(
    () async => (await SharingApi(await server.as(rider)).getSharing())!,
  );

  Future<void> shareRides(WidgetTester tester) => tester.given(
    () async => SharingApi(await server.as(rider)).updateSharing(
      UpdateSharingRequest(
        rides: 'coaches',
        analytics: 'coaches',
        routes: 'none',
        wellbeing: 'none',
      ),
    ),
  );

  /// Profile, where the rider's sharing switches are, for a rider in a club; [rides] already shared.
  Future<void> openSharing(WidgetTester tester, {bool rides = false}) async {
    await club(tester, members: [rider]);
    if (rides) await shareRides(tester);
    await open(tester, rider, path: '/profile');
  }

  Future<void> toggle(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapAndSettle(tester, find.byKey(Key(key)));
  }

  testWidgets(
    'ProfileSharing_ShouldAskForConsent_WhenWellbeingIsSharedWithCoaches',
    (tester) async {
      await openSharing(tester);

      // Wellbeing is health data: nothing is shared until the rider agrees, and Cancel keeps it so.
      await toggle(tester, 'share-wellbeing');
      expect(
        find.text('Share your wellbeing with your coaches?'),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.text('Cancel'));
      expect((await sharing(tester)).wellbeing, 'none');

      await toggle(tester, 'share-wellbeing');
      await tapAndSettle(
        tester,
        find.byKey(const Key('share-wellbeing-confirm')),
      );
      expect((await sharing(tester)).wellbeing, 'coaches');
    },
  );

  testWidgets(
    'ProfileSharing_ShouldStopTheTrainingWithTheRidesWithoutAsking_WhenSharingStops',
    (tester) async {
      await openSharing(tester, rides: true);

      // There is no training switch of its own: it follows the rides.
      await toggle(tester, 'share-rides');

      expect(find.text('Share with your coaches?'), findsNothing);
      final now = await sharing(tester);
      expect(now.rides, 'none');
      expect(now.analytics, 'none');
    },
  );

  testWidgets('ProfileSharing_ShouldNotAsk_WhenRoutesAreShared', (
    tester,
  ) async {
    await openSharing(tester, rides: true);

    await toggle(tester, 'share-routes');

    // Routes add the map to rides already shared, and their own row says what it shows.
    expect(find.text('Share with your coaches?'), findsNothing);
    expect((await sharing(tester)).routes, 'coaches');
  });

  testWidgets('ProfileScreen_ShouldNameAPlanLook_WhenACoachOpenedThePlan', (
    tester,
  ) async {
    final coach = await tester.given(
      () => server.add('coach@example.com', name: 'Coach Marco'),
    );
    final ours = await club(tester, members: [coach, rider]);
    await tester.given(() async {
      await (await clubAs(owner))
          .setClubMemberRole(coach.id, SetClubMemberRoleRequest(role: 'coach'));
      await server.startTraining(rider);
    });
    await shareRides(tester);
    await tester.given(
      () async =>
          ClubsApi(await server.as(coach)).coachGetCoachPlan(ours.id, rider.id),
    );
    await open(tester, rider, path: '/profile');

    // The rider's "who looked" log says what was read, in their words: a plan look reads "Plan".
    final look = find.widgetWithText(ListTile, 'Coach Marco');
    await tester.scrollUntilVisible(
      look,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: look, matching: find.text('Plan')),
      findsOneWidget,
    );
  });

  testWidgets('ClubScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300', (
    tester,
  ) async {
    await club(tester, members: [rider]);
    await open(tester, owner, width: 390);

    await atWidths(tester, [390, 600, 820, 1300], (_) async {
      expect(find.byKey(const Key('join-code-value')), findsOneWidget);
    });

    await goTo(tester, '/club/calendar');
    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('calendar-address-card')), findsOneWidget);
    });
  });

  testWidgets(
    'NoClubPage_ShouldNotOverflowNorItsCreateSheet_WhenWidthIs390And1300',
    (tester) async {
      await clubCreation(tester);
      await open(tester, rider, width: 390);
      await atWidths(tester, [390, 1300], (_) async {
        expect(find.byKey(const Key('browse-clubs-section')), findsOneWidget);
      });

      await tapAndSettle(tester, find.byKey(const Key('create-club')));
      await atWidths(tester, [390, 1300], (_) async {
        expect(find.byKey(const Key('start-club-name')), findsOneWidget);
      });
    },
  );

  testWidgets('ClubMembersScreen_ShouldSendTheReport_WhenAMemberIsReported', (
    tester,
  ) async {
    await club(tester, members: [rider]);
    await open(tester, owner);
    await tester.ensureVisible(find.byKey(const Key('club-open-members')));
    await tapAndSettle(tester, find.byKey(const Key('club-open-members')));

    // Nobody reports themselves.
    expect(find.byKey(Key('member-menu-${owner.id}')), findsNothing);
    await tapAndSettle(tester, find.byKey(Key('member-menu-${rider.id}')));
    await tapAndSettle(tester, find.byKey(Key('report-rider-${rider.id}')));
    await tester.enterText(find.byKey(const Key('report-reason')), 'Rude name');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('report-send')));

    expect(find.byKey(const Key('report-send')), findsNothing);
    expect(find.textContaining('Report sent'), findsOneWidget);
  });
}
