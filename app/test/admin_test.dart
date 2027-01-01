import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/widgets/kit_switch.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/widgets/badge.dart';
import 'package:velomine/core/widgets/error_state.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/features/admin/admin_data.dart';
import 'package:velomine/features/admin/admin_view_models.dart';
import 'package:velomine/features/admin/settings_tab.dart';
import 'package:velomine/core/timing.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount admin;
  // One test turns a server-wide setting: the file runs on the stack whose settings go back before each test.
  useRealServer((found) => server = found, true);

  setUp(
    () async => admin = await server.add(
      'admin@example.com',
      roles: ['admin', 'member'],
      name: 'Boss',
    ),
  );

  Future<AdminApi> adminApi() async => AdminApi(await server.as(admin));

  /// The account as the admin's list has it, or null once it is gone.
  Future<AdminUserSummary?> account(WidgetTester tester, TestAccount a) =>
      tester.given(
        () async => (await (await adminApi()).listAdminUsers())!.users
            .where((u) => u.id == a.id)
            .firstOrNull,
      );

  Future<void> openAdmin(
    WidgetTester tester, {
    String tab = 'accounts',
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: admin, overrides: overrides);
    await openAccount(tester, 'admin');
    // Admin opens on the overview; most of these tests are about the accounts.
    await tapAndSettle(tester, find.byKey(Key('tab-$tab')));
  }

  /// Narrows the accounts to [a], as the server holds every account the run made.
  Future<void> search(WidgetTester tester, TestAccount a) async {
    await tester.enterText(find.byKey(const Key('account-search')), a.email);
    // The server is asked once the admin stops typing.
    await tester.pump(AppTiming.searchDebounce);
    await settle(tester);
  }

  Future<void> menu(WidgetTester tester, TestAccount a, String item) async {
    await tester.ensureVisible(find.byKey(Key('user-menu-${a.id}')));
    await tapAndSettle(tester, find.byKey(Key('user-menu-${a.id}')));
    await tapAndSettle(tester, find.byKey(Key('$item-${a.id}')));
  }

  /// A rider; one not [approved] signs up while the server asks for approval, so it waits for an admin.
  Future<TestAccount> rider(WidgetTester tester, {bool approved = true}) =>
      tester.given(() async {
        if (!approved) {
          await (await adminApi()).updateSettings(
            UpdateSettingsRequest(
              signUpEnabled: true,
              requireAdminApproval: true,
              clubCreationEnabled: const Optional.present(false),
            ),
          );
        }
        return server.add(
          approved ? 'rider@example.com' : 'new@example.com',
          name: approved ? 'Rider' : 'Newcomer',
          approved: approved,
        );
      });

  testWidgets('AccountsTab_ShouldShowOnlyMatchingAccounts_WhenSearched', (
    tester,
  ) async {
    final ada = await tester.given(
      () => server.add('ada@example.com', name: 'Ada'),
    );
    final bob = await tester.given(
      () => server.add('bob@example.com', name: 'Bob'),
    );
    await openAdmin(tester);

    await search(tester, ada);

    expect(find.byKey(Key('user-${ada.id}')), findsOneWidget);
    expect(find.byKey(Key('user-${bob.id}')), findsNothing);
  });

  testWidgets('AccountsTab_ShouldApproveWaitingAccount_WhenApproved', (
    tester,
  ) async {
    final waiting = await rider(tester, approved: false);
    await openAdmin(tester);
    final approve = find.byKey(Key('approve-${waiting.id}'));
    await tester.ensureVisible(approve);
    await settle(tester);
    // A waiting account has its row menu too.
    expect(find.byKey(Key('user-menu-${waiting.id}')), findsOneWidget);

    await tapAndSettle(tester, approve);

    expect((await account(tester, waiting))!.isApproved, isTrue);
    expect(approve, findsNothing);
    await search(tester, waiting);
    expect(find.byKey(Key('user-${waiting.id}')), findsOneWidget);
  });

  testWidgets('AccountsTab_ShouldSayHowLongAgo_WhenTheAccountIsWaiting', (
    tester,
  ) async {
    final waiting = await rider(tester, approved: false);
    await openAdmin(tester);

    String subtitle(String id) {
      final tile = tester.widget<ListTile>(find.byKey(Key('user-$id')));
      return (tile.subtitle! as AppText).data!;
    }

    // A waiting account says when it asked (hours, days, then the day alone); an approved one shows
    // the moment itself. Neither is a clock time on the waiting row, whichever way its age falls.
    expect(subtitle(waiting.id), contains(waiting.email));
    expect(subtitle(waiting.id), isNot(contains(':')));
    await search(tester, admin);
    expect(subtitle(admin.id), contains(':'));
  });

  testWidgets('AccountsTab_ShouldListAccountsWithoutOwnActions_WhenOpened', (
    tester,
  ) async {
    final other = await rider(tester);
    await openAdmin(tester);

    await search(tester, admin);
    expect(find.text('You'), findsOneWidget);
    expect(find.byKey(Key('user-menu-${admin.id}')), findsNothing);

    await search(tester, other);
    expect(find.byKey(Key('user-menu-${other.id}')), findsOneWidget);
    // An account with no other role says Member.
    expect(
      find.descendant(
        of: find.byKey(Key('user-${other.id}')),
        matching: find.text('Member'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AccountsTab_ShouldChangeRolesAndKeepMember_WhenSaved', (
    tester,
  ) async {
    final other = await rider(tester);
    await openAdmin(tester);
    await search(tester, other);

    await menu(tester, other, 'roles');
    await tapAndSettle(tester, find.byKey(const Key('role-coach')));
    await tapAndSettle(tester, find.byKey(const Key('roles-save')));

    expect(
      (await account(tester, other))!.roles,
      unorderedEquals(['member', 'coach']),
    );
    expect(find.text('Coach'), findsOneWidget);
  });

  testWidgets('AccountsTab_ShouldKeepSaveRolesInactive_UntilRolesChange', (
    tester,
  ) async {
    final other = await rider(tester);
    await openAdmin(tester);
    await search(tester, other);

    bool saveEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(const Key('roles-save')))
            .onPressed !=
        null;

    await menu(tester, other, 'roles');
    expect(saveEnabled(), isFalse);

    await tapAndSettle(tester, find.byKey(const Key('role-coach')));
    expect(saveEnabled(), isTrue);

    await tapAndSettle(tester, find.byKey(const Key('role-coach')));
    expect(saveEnabled(), isFalse);
  });

  testWidgets('AccountsTab_ShouldShowOneTimeResetLink_WhenAnAdminAsks', (
    tester,
  ) async {
    final other = await rider(tester);
    await openAdmin(tester);
    await search(tester, other);

    await menu(tester, other, 'reset-password');

    expect(find.byKey(const Key('reset-link')), findsOneWidget);
    expect(find.textContaining('token='), findsOneWidget);
    expect(find.textContaining('30 minutes'), findsOneWidget);
  });

  testWidgets('AccountsTab_ShouldLockAndUnlock_WhenUsed', (tester) async {
    final other = await rider(tester);
    await openAdmin(tester);
    await search(tester, other);

    await menu(tester, other, 'lock');
    expect((await account(tester, other))!.isLockedOut, isTrue);
    expect(find.text('Locked'), findsOneWidget);

    await menu(tester, other, 'unlock');
    expect((await account(tester, other))!.isLockedOut, isFalse);
    expect(find.text('Locked'), findsNothing);
  });

  testWidgets('AccountsTab_ShouldConfirmBeforeDeleting_WhenDeleteIsPicked', (
    tester,
  ) async {
    final other = await rider(tester);
    await openAdmin(tester);
    await search(tester, other);

    await menu(tester, other, 'delete');
    expect(find.text('Delete Rider?'), findsOneWidget);
    await tapAndSettle(tester, find.text('Cancel'));
    expect(await account(tester, other), isNotNull);

    await menu(tester, other, 'delete');
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete')));

    expect(await account(tester, other), isNull);
    expect(find.byKey(Key('user-${other.id}')), findsNothing);
  });

  testWidgets('ClubsTab_ShouldKeepSaveClubInactive_UntilSomethingIsTyped', (
    tester,
  ) async {
    await openAdmin(tester, tab: 'clubs');
    await tapAndSettle(tester, find.byKey(const Key('create-club')));

    bool saveEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(const Key('save-club')))
            .onPressed !=
        null;

    expect(saveEnabled(), isFalse);

    await tester.enterText(find.byKey(const Key('club-name')), 'Velocità');
    await settle(tester);
    expect(saveEnabled(), isTrue);

    await tester.enterText(find.byKey(const Key('club-name')), '');
    await settle(tester);
    expect(saveEnabled(), isFalse);
  });

  testWidgets('ClubsTab_ShouldCreateAClub_WhenAdminSubmits', (tester) async {
    final owner = await tester.given(
      () => server.add('owner@example.com', name: 'Owner Rina'),
    );
    await openAdmin(tester, tab: 'clubs');

    await tapAndSettle(tester, find.byKey(const Key('create-club')));
    // Club names are unique on a server, and this one is shared by the whole run.
    final name = 'Velocità ${owner.id.substring(0, 8)}';
    await tester.enterText(find.byKey(const Key('club-name')), name);
    await tester.enterText(
      find.byKey(const Key('club-owner-email')),
      owner.email,
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('save-club')));

    final club = (await tester.given(
      () async => (await ClubApi(await server.as(owner)).getMyClub())!.club,
    ))!;
    expect(club.name, name);
    expect(club.myRole, 'owner');
  });

  testWidgets('ClubsTab_ShouldHandTheClubOver_WhenAnotherMemberIsChosen', (
    tester,
  ) async {
    final (owner, rider) = await tester.given(
      () async => (
        await server.add('owner@example.com', name: 'Owner Rina'),
        await server.add('rider@example.com', name: 'Rider Luca'),
      ),
    );
    final club = await tester.given(() => server.club(owner, members: [rider]));
    await openAdmin(tester, tab: 'clubs');

    // Every club of the run is listed: the list scrolls to this one, wherever the server put it.
    await tester.ensureVisible(find.byKey(Key('club-menu-${club.id}')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(Key('club-menu-${club.id}')));
    await tapAndSettle(tester, find.byKey(Key('change-owner-${club.id}')));
    await tapAndSettle(tester, find.byKey(const Key('new-owner')));
    await tapAndSettle(tester, find.text('Rider Luca').last);
    await tapAndSettle(tester, find.byKey(const Key('save-owner')));

    final members = (await tester.given(
      () async => (await ClubApi(await server.as(rider)).getMyClub())!.club!,
    )).members;
    expect(members.singleWhere((m) => m.userId == rider.id).role, 'owner');
    expect(members.singleWhere((m) => m.userId == owner.id).role, 'member');
  });

  testWidgets('ClubsTab_ShouldSaySo_WhenTheOwnerIsUnknown', (tester) async {
    await openAdmin(tester, tab: 'clubs');

    await tapAndSettle(tester, find.byKey(const Key('create-club')));
    await tester.enterText(find.byKey(const Key('club-name')), 'Velocità');
    await tester.enterText(
      find.byKey(const Key('club-owner-email')),
      'nobody@example.com',
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('save-club')));

    expect(
      find.text('There is no account with that email address.'),
      findsOneWidget,
    );
  });

  /// A club of its own, owned by a new rider; [paidUntil] ends its plan.
  Future<AdminClubResponse> club(WidgetTester tester, {DateTime? paidUntil}) =>
      tester.given(() async {
        final made = await server.club(await server.add('owner@example.com'));
        if (paidUntil == null) return made;
        return (await (await adminApi()).clubsSetClubPlan(
          made.id,
          SetClubPlanRequest(
            memberLimit: const Optional.present(null),
            paidUntil: Optional.present(paidUntil),
          ),
        ))!;
      });

  Future<AppBadge> stateOf(WidgetTester tester, String id) async {
    final badge = find.byKey(Key('club-state-$id'));
    await tester.ensureVisible(badge);
    await settle(tester);
    return tester.widget<AppBadge>(badge);
  }

  testWidgets('ClubsTab_ShouldShowPlanEnded_WhenThePlanHasEnded', (
    tester,
  ) async {
    final running = await club(tester);
    final ended = await club(tester, paidUntil: DateTime(2026, 11, 1));
    await openAdmin(tester, tab: 'clubs');

    final active = await stateOf(tester, running.id);
    expect(active.label, 'Active');
    expect(active.tone, AppBadgeTone.good);
    final over = await stateOf(tester, ended.id);
    expect(over.label, 'Plan ended');
    expect(over.tone, AppBadgeTone.care);
  });

  testWidgets('ClubsTab_ShouldShowOlderClubs_WhenMoreAreLoaded', (
    tester,
  ) async {
    // Three clubs made now are the server's newest: two pages of two hold them, the first made on the second page.
    final first = await club(tester);
    final second = await club(tester);
    final third = await club(tester);
    await openAdmin(
      tester,
      tab: 'clubs',
      overrides: [adminPageSizeProvider.overrideWithValue(2)],
    );

    expect(find.byKey(Key('club-menu-${third.id}')), findsOneWidget);
    expect(find.byKey(Key('club-menu-${second.id}')), findsOneWidget);
    expect(find.byKey(Key('club-menu-${first.id}')), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('clubs-load-more')));
    await tapAndSettle(tester, find.byKey(const Key('clubs-load-more')));

    expect(find.byKey(Key('club-menu-${first.id}')), findsOneWidget);
    expect(find.byKey(Key('club-menu-${third.id}')), findsOneWidget);
  });

  testWidgets('ClubsTab_ShouldAskBeforeTurningTheClubOff_WhenChosen', (
    tester,
  ) async {
    final running = await club(tester);
    await openAdmin(tester, tab: 'clubs');
    await stateOf(tester, running.id);

    await tapAndSettle(tester, find.byKey(Key('club-menu-${running.id}')));
    await tapAndSettle(tester, find.byKey(Key('club-active-${running.id}')));
    expect(find.text('Deactivate club'), findsWidgets);

    await tapAndSettle(
      tester,
      find.byKey(Key('confirm-club-active-${running.id}')),
    );

    final clubs = await tester.given(
      () async => (await (await adminApi()).clubsListAdminClubs())!.clubs,
    );
    expect(clubs.singleWhere((c) => c.id == running.id).isActive, isFalse);
    expect((await stateOf(tester, running.id)).label, 'Inactive');
  });

  bool savedMarkVisible(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SettingsTab)))
          .read(savedMarkViewModelProvider);

  testWidgets('SettingsTab_ShouldSaveAndShowTheMark_WhenASwitchChanges', (
    tester,
  ) async {
    await openAdmin(tester, tab: 'settings');

    await tapAndSettle(tester, find.byKey(const Key('setting-approval')));

    expect(
      (await tester.given(() async => (await adminApi()).getSettings()))!
          .requireAdminApproval,
      isTrue,
    );
    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  test('SettingsTab_ShouldNotSend_WhenSwitchIsAlreadyItsSavedValue', () async {
    final session = server.session(tokenStore: await server.signedIn(admin));
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    container.listen(adminSettingsViewModelProvider, (_, _) {});
    while (container.read(adminSettingsViewModelProvider).settings == null) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final notifier = container.read(adminSettingsViewModelProvider.notifier);

    // A new server takes sign-ups, so turning them on is no change.
    expect(await notifier.setSignUpEnabled(true), isFalse);
    expect(
      server.client.requests,
      isNot(contains('PUT /api/v1/admin/settings')),
    );
  });

  testWidgets('SettingsTab_ShouldHideTheMark_WhenTheSaveFails', (tester) async {
    await openAdmin(tester, tab: 'settings');
    server.client.failing.add('/api/v1/admin/settings');

    await tapAndSettle(tester, find.byKey(const Key('setting-approval')));

    expect(savedMarkVisible(tester), isFalse);
    // The switch goes back to the value the server holds, under the error.
    expect(
      tester
          .widget<KitSwitchListTile>(find.byKey(const Key('setting-approval')))
          .value,
      isFalse,
    );
  });

  testWidgets('OverviewTab_ShouldShowTheServersTotals_WhenOpened', (
    tester,
  ) async {
    await rider(tester, approved: false);
    await openAdmin(tester, tab: 'overview');
    final totals = (await tester.given(
      () async => (await adminApi()).getOverview(),
    ))!;

    String value(String key) =>
        (tester.widget<ListTile>(find.byKey(Key(key))).trailing! as AppText)
            .data!;
    expect(value('overview-accounts'), '${totals.accounts}');
    expect(value('overview-waiting'), '${totals.waitingForApproval}');
    expect(totals.waitingForApproval, greaterThan(0));
    expect(value('overview-version'), totals.version);
    expect(value('overview-parser-version'), '${totals.parserVersion}');
  });

  testWidgets('AdminScreen_ShouldBeHiddenAndRefused_WhenNotAdmin', (
    tester,
  ) async {
    await startApp(tester, server, as: await rider(tester));

    await openAccountMenu(tester);
    expect(find.byKey(const Key('account-admin')), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await goTo(tester, '/admin');

    expect(find.byKey(const Key('tab-overview')), findsNothing);
    expect(find.byKey(const Key('upload')), findsOneWidget);
  });

  for (final (tab, path) in [
    ('overview', '/api/v1/admin/overview'),
    ('settings', '/api/v1/admin/settings'),
  ]) {
    testWidgets(
      '${tab == 'overview' ? 'Overview' : 'Settings'}Tab_ShouldOfferARetry_WhenTheLoadFails',
      (tester) async {
        server.client.broken.add(path);
        await openAdmin(tester, tab: tab);

        expect(find.byType(ErrorState), findsOneWidget);

        server.client.broken.remove(path);
        await tapAndSettle(tester, find.byKey(Key('$tab-retry')));
        expect(find.byType(ErrorState), findsNothing);
      },
    );
  }

  testWidgets('AdminScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await club(tester, paidUntil: DateTime(2026, 11, 1));
    await rider(tester, approved: false);
    await startApp(tester, server, as: admin);
    await openAccount(tester, 'admin');

    await atWidths(tester, [390, 1300], (_) async {
      for (final tab in ['overview', 'accounts', 'clubs', 'settings']) {
        final chip = find.byKey(Key('tab-$tab'));
        // The chips scroll sideways: on a phone the last one starts off-screen.
        await tester.ensureVisible(chip);
        await settle(tester);
        await tapAndSettle(tester, chip);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  });

  testWidgets('AccountsTab_ShouldLockAndCloseTheReport_WhenARiderIsReported', (
    tester,
  ) async {
    final reported = await rider(tester);
    await tester.given(() async {
      final reporter = await server.add('reporter@example.com');
      await server.club(reported, members: [reporter]);
      await RidersApi(await server.as(reporter)).moderationReportRider(
        reported.id,
        ReportRiderRequest(reason: 'Rude name'),
      );
    });
    await openAdmin(tester);

    expect(find.text('“Rude name”'), findsWidgets);
    final menu = find.byKey(Key('reported-menu-${reported.id}'));
    await tester.ensureVisible(menu);
    await tapAndSettle(tester, menu);
    await tapAndSettle(tester, find.byKey(Key('reported-lock-${reported.id}')));
    expect((await account(tester, reported))!.isLockedOut, isTrue);

    await tester.ensureVisible(menu);
    await tapAndSettle(tester, menu);
    expect(find.byKey(Key('reported-lock-${reported.id}')), findsNothing);
    await tapAndSettle(tester, find.byKey(Key('close-reports-${reported.id}')));
    expect(menu, findsNothing);
  });
}
