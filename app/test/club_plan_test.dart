import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/features/notifications/notifications_text.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount owner, rider;
  // Club creation is a server-wide setting: this file has a server of its own.
  useRealServer((found) => server = found, true);

  setUp(() async {
    owner = await server.add('owner@example.com');
    rider = await server.add('rider@example.com', name: 'Asker');
  });

  /// The owner's club, with [members], on the plan the operator set: [limit] members, paid until [paidUntil].
  Future<AdminClubResponse> club(
    WidgetTester tester, {
    int? limit,
    DateTime? paidUntil,
    List<TestAccount> members = const [],
  }) => tester.given(() async {
    final club = await server.club(owner, members: members);
    if (limit == null && paidUntil == null) return club;
    return (await AdminApi(await server.admin()).clubsSetClubPlan(
      club.id,
      SetClubPlanRequest(
        memberLimit: Optional.present(limit),
        paidUntil: Optional.present(paidUntil),
      ),
    ))!;
  });

  /// [rider] asks to join [club], which the owner first lists for riders to find; returns the request's id.
  Future<String> ask(WidgetTester tester, AdminClubResponse club) =>
      tester.given(() async {
        await ClubApi(await server.as(owner)).setClubLocation(
          SetClubLocationRequest(
            latitude: const Optional.present(45.46),
            longitude: const Optional.present(9.19),
            isDiscoverable: true,
          ),
        );
        return (await ClubApi(await server.as(rider)).requestToJoin(
          RequestToJoinRequest(
            clubId: club.id,
            note: const Optional.present(null),
          ),
        ))!.request!.id;
      });

  Future<void> openClub(WidgetTester tester, TestAccount who) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: who);
    await goTo(tester, '/club');
  }

  Future<String?> myRole(WidgetTester tester) => tester.given(
    () async =>
        (await ClubApi(await server.as(rider)).getMyClub())!.club?.myRole,
  );

  /// A club on the smallest plan with all 25 places taken: the owner and 24 riders.
  Future<AdminClubResponse> fullClub(WidgetTester tester) async => club(
    tester,
    limit: 25,
    paidUntil: DateTime(2099, 3, 31),
    members: await tester.given(
      () => Future.wait([
        for (var i = 0; i < 24; i++) server.add('member$i@example.com'),
      ]),
    ),
  );

  final future = DateTime(2099, 3, 31);
  final past = DateTime(2020, 1, 31);

  testWidgets(
    'ClubScreen_ShouldShowRoomAndPaidUntilAndAllowApprove_WhenOwnerHasAPlanWithRoom',
    (tester) async {
      final plan = await club(
        tester,
        limit: 25,
        paidUntil: future,
        members: [await tester.given(() => server.add('member@example.com'))],
      );
      final request = await ask(tester, plan);

      await openClub(tester, owner);

      expect(find.byKey(const Key('club-plan-card')), findsOneWidget);
      expect(find.text('2 of 25 members'), findsOneWidget);
      expect(find.byKey(const Key('club-plan-bar')), findsOneWidget);
      expect(find.textContaining('Paid until'), findsOneWidget);
      expect(find.byKey(const Key('club-plan-notice')), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.byKey(Key('approve-$request')))
            .onPressed,
        isNotNull,
      );
      expect(find.byKey(const Key('join-requests-blocked')), findsNothing);
    },
  );

  testWidgets('ClubScreen_ShouldShowNothingAboutThePlan_WhenAnOrdinaryMember', (
    tester,
  ) async {
    await club(tester, limit: 25, paidUntil: future, members: [rider]);

    await openClub(tester, rider);

    expect(find.byKey(const Key('club-plan-card')), findsNothing);
    expect(find.textContaining('Paid until'), findsNothing);
    expect(find.textContaining('of 25'), findsNothing);
  });

  testWidgets('ClubScreen_ShouldShowNoPlan_WhenTheClubHasNoLimitAndNoDate', (
    tester,
  ) async {
    await club(tester);

    await openClub(tester, owner);

    expect(find.byKey(const Key('club-plan-card')), findsNothing);
  });

  testWidgets(
    'ClubScreen_ShouldShowTheMemberCountOnce_WhenThePlanHasNoMemberLimit',
    (tester) async {
      await club(tester, paidUntil: future);

      await openClub(tester, owner);

      // The plan card is drawn for the paid-until day alone; the count is the hero card's, once.
      expect(find.byKey(const Key('club-plan-card')), findsOneWidget);
      expect(find.byKey(const Key('club-plan-members')), findsNothing);
      expect(find.text('1 member'), findsOneWidget);
      expect(find.textContaining('Paid until'), findsOneWidget);
    },
  );

  testWidgets('ClubScreen_ShouldExplainAndDisableApprove_WhenTheClubIsFull', (
    tester,
  ) async {
    final request = await ask(tester, await fullClub(tester));

    await openClub(tester, owner);

    expect(find.byKey(const Key('club-plan-notice')), findsOneWidget);
    expect(find.textContaining('The club is full'), findsWidgets);
    expect(find.byKey(const Key('join-requests-blocked')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(Key('approve-$request')))
          .onPressed,
      isNull,
    );
    expect(
      tester.widget<TextButton>(find.byKey(Key('decline-$request'))).onPressed,
      isNotNull,
    );
  });

  testWidgets('ClubScreen_ShouldSayThePlanEnded_WhenThePaidUntilDayHasPassed', (
    tester,
  ) async {
    final request = await ask(tester, await club(tester, paidUntil: past));

    await openClub(tester, owner);

    expect(find.textContaining('plan ended on'), findsOneWidget);
    expect(find.textContaining('Get in touch to renew it'), findsOneWidget);
    expect(find.byKey(const Key('join-requests-blocked')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(Key('approve-$request')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('JoinClubScreen_ShouldShowWhyItFailed_WhenTheClubIsFull', (
    tester,
  ) async {
    final full = await fullClub(tester);
    await openClub(tester, rider);

    await tester.enterText(find.byKey(const Key('join-code')), full.joinCode);
    await tapAndSettle(tester, find.byKey(const Key('join-club')));

    expect(find.byKey(const Key('join-error')), findsOneWidget);
    // The reason arrives as a code, so the sentence is the app's own, in the language on screen.
    expect(find.text('This club is full.'), findsOneWidget);
    expect(await myRole(tester), isNull);
  });

  testWidgets(
    'JoinClubScreen_ShouldSayThePlanEnded_WhenTheClubPaidUntilLapsed',
    (tester) async {
      final ended = await club(tester, paidUntil: past);
      await openClub(tester, rider);

      await tester.enterText(
        find.byKey(const Key('join-code')),
        ended.joinCode,
      );
      await tapAndSettle(tester, find.byKey(const Key('join-club')));

      expect(find.text("This club's plan has ended."), findsOneWidget);
      expect(await myRole(tester), isNull);

      // The box has a close button, as the design draws it.
      await tapAndSettle(tester, find.byKey(const Key('join-error-dismiss')));
      expect(find.byKey(const Key('join-error')), findsNothing);
    },
  );

  testWidgets('ClubScreen_ShouldStartAClub_WhenTheOperatorAllowsIt', (
    tester,
  ) async {
    await tester.given(
      () async => AdminApi(await server.admin()).updateSettings(
        UpdateSettingsRequest(
          signUpEnabled: true,
          requireAdminApproval: false,
          clubCreationEnabled: const Optional.present(true),
        ),
      ),
    );
    await openClub(tester, rider);

    await tapAndSettle(tester, find.byKey(const Key('create-club')));
    await tapAndSettle(tester, find.byKey(const Key('start-club')));
    expect(find.text('Enter a club name.'), findsOneWidget);
    expect(await myRole(tester), isNull);

    // Club names are unique on a server, and this one keeps every run's clubs.
    final name = 'Friday Riders ${DateTime.now().microsecondsSinceEpoch}';
    await tester.enterText(find.byKey(const Key('start-club-name')), name);
    await tapAndSettle(tester, find.byKey(const Key('start-club')));

    expect(await myRole(tester), 'owner');
    // Only the hero card names it: the page's title is "Club".
    expect(find.text(name), findsOneWidget);
    // A club started by a member gets the smallest plan.
    expect(find.text('1 of 25 members'), findsOneWidget);
    expect(find.byKey(const Key('create-club')), findsNothing);
  });

  testWidgets('NoClubPage_ShouldTurnCreateOff_WhenTheSettingIsOff', (
    tester,
  ) async {
    await openClub(tester, rider);

    // Club creation being off turns the Create button off; the code and the browse list stay.
    expect(find.byKey(const Key('join-club-form')), findsOneWidget);
    expect(find.byKey(const Key('browse-clubs-section')), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('create-club')))
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'ClubsTab_ShouldSaveTheBandOnlyOnceChanged_WhenTheOperatorEditsAPlan',
    (tester) async {
      final plan = await club(tester, limit: 25, paidUntil: future);
      final admin = await tester.given(
        () => server.add('admin@example.com', roles: ['admin', 'member']),
      );
      await openClub(tester, admin);
      await openAccount(tester, 'admin');
      await tapAndSettle(tester, find.byKey(const Key('tab-clubs')));
      final menu = find.byKey(Key('club-menu-${plan.id}'));
      // Every club of the run is listed: the list scrolls to this one, wherever the server put it.
      await tester.ensureVisible(menu);
      await settle(tester);
      await tapAndSettle(tester, menu);
      await tapAndSettle(tester, find.byKey(Key('edit-plan-${plan.id}')));
      bool saveEnabled() =>
          tester
              .widget<FilledButton>(find.byKey(const Key('save-plan')))
              .onPressed !=
          null;
      Future<void> limit(String band) async {
        await tapAndSettle(tester, find.byKey(const Key('plan-limit')));
        await tapAndSettle(tester, find.text(band).last);
      }

      expect(saveEnabled(), isFalse);
      await limit('Up to 75 members');
      expect(saveEnabled(), isTrue);
      await limit('Up to 25 members');
      expect(saveEnabled(), isFalse);

      await limit('Up to 75 members');
      await tapAndSettle(tester, find.byKey(const Key('plan-clear-date')));
      await tapAndSettle(tester, find.byKey(const Key('save-plan')));

      final saved = await tester.given(
        () async => (await AdminApi(
          await server.admin(),
        ).clubsListAdminClubs())!.clubs.singleWhere((c) => c.id == plan.id),
      );
      expect((saved.memberLimit, saved.paidUntil), (75, null));
      expect(find.byKey(Key('club-paid-until-${plan.id}')), findsNothing);
    },
  );

  testWidgets('SettingsTab_ShouldSaveClubCreation_WhenSwitchedOn', (
    tester,
  ) async {
    final admin = await tester.given(
      () => server.add('admin@example.com', roles: ['admin', 'member']),
    );
    await openClub(tester, admin);
    await openAccount(tester, 'admin');
    await tapAndSettle(tester, find.byKey(const Key('tab-settings')));

    await tester.ensureVisible(find.byKey(const Key('setting-club-creation')));
    await tapAndSettle(tester, find.byKey(const Key('setting-club-creation')));

    final settings = await tester.given(
      () async => (await AdminApi(await server.admin()).getSettings())!,
    );
    expect(settings.clubCreationEnabled, isTrue);
  });

  test('NotificationText_ShouldNameTheDay_WhenAPlanIsEndingInEachLanguage', () async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('it');
    NotificationResponse note(String type) => NotificationResponse(
      id: 'n1',
      type: type,
      subject: '2027-03-31',
      rideId: null,
      plannedRideId: null,
      bikeId: null,
      componentId: null,
      aboutUserId: null,
      createdAt: DateTime.utc(2027, 3, 17),
      isRead: false,
    );

    Intl.defaultLocale = 'en';
    final en = lookupAppLocalizations(const Locale('en'));
    expect(
      notificationText(en, note('club_plan_ending')),
      "Your club's plan ends on ${DateFormat.yMMMd('en').format(DateTime.utc(2027, 3, 31))}. Get in touch to renew it.",
    );
    expect(
      notificationText(en, note('club_plan_ended')),
      contains('cannot join until it is renewed'),
    );
    expect(notificationTarget(note('club_plan_ending')), '/club');
    expect(notificationTarget(note('club_plan_ended')), '/club');

    Intl.defaultLocale = 'it';
    final it = lookupAppLocalizations(const Locale('it'));
    expect(
      notificationText(it, note('club_plan_ending')),
      startsWith('Il piano del tuo club scade il '),
    );
    expect(notificationText(it, note('club_plan_ending')), contains('2027'));
    Intl.defaultLocale = null;
  });
}
