import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/units.dart';
import 'package:velomine/features/profile/profile_screen.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Goes back from the profile with a field still focused, the way the back action pops the route.
void popProfile(WidgetTester tester) {
  Navigator.of(tester.element(find.byType(ProfileScreen))).pop();
}

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  Future<AccountsApi> accounts() async => AccountsApi(await server.as(rider));

  Future<ProfileResponse> profile(WidgetTester tester) =>
      tester.given(() async => (await (await accounts()).getProfile())!);

  /// The rider's profile as a rider who filled it in has it.
  Future<void> setProfile(
    WidgetTester tester, {
    int? ftpW,
    double? weightKg,
    int? birthYear,
    String? timeZone,
    String firstDayOfWeek = 'monday',
  }) => tester.given(
    () async => (await accounts()).updateProfile(
      UpdateProfileRequest(
        displayName: 'Ada',
        ftpW: ftpW,
        weightKg: weightKg,
        birthYear: birthYear,
        timeZone: timeZone,
        firstDayOfWeek: firstDayOfWeek,
      ),
    ),
  );

  Future<void> openProfile(
    WidgetTester tester, {
    Size size = const Size(1000, 1600),
    LinkOpener? openLink,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider, openLink: openLink);
    await openAccount(tester, 'profile');
  }

  String field(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  /// What the app wrote to [path]: every request to it but the reads.
  Iterable<String> sent(String path) => server.client.requests.where(
    (r) => !r.startsWith('GET ') && r.endsWith(path),
  );

  testWidgets('ProfileScreen_ShouldShowTheSavedFields_WhenOpened', (
    tester,
  ) async {
    await setProfile(
      tester,
      ftpW: 250,
      weightKg: 64.5,
      birthYear: 1990,
      timeZone: 'Europe/Rome',
      firstDayOfWeek: 'sunday',
    );
    await openProfile(tester);

    expect(field(tester, 'profile-name'), 'Ada');
    expect(field(tester, 'profile-zone'), 'Europe/Rome');
    expect(find.text('Sunday'), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldNotShowTheNumbersOfMyCondition_WhenOpened', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 250, weightKg: 64.5, birthYear: 1990);
    await openProfile(tester);

    // FTP, weight, year of birth, the heart rates, how the rider rides and the auto training switch are on
    // Plan › My Condition (and Training), not here.
    for (final key in [
      'profile-ftp',
      'profile-weight',
      'profile-birth-year',
      'profile-max-hr',
      'profile-threshold-hr',
      'profile-rider-mode',
      'profile-auto-training',
    ]) {
      expect(find.byKey(Key(key)), findsNothing, reason: key);
    }
  });

  Future<String?> units(WidgetTester tester) =>
      tester.given(() async => (await (await accounts()).getMe())!.units);

  testWidgets(
    'ProfileScreen_ShouldSaveImperialUnits_WhenTheMemberChoosesThem',
    (tester) async {
      await openProfile(tester);

      // Units are a segmented control, and the choice is saved as it is made.
      await tester.ensureVisible(find.byKey(const Key('profile-units')));
      await settle(tester);
      await tapAndSettle(tester, find.text('Imperial (miles, lb)'));

      expect(await units(tester), 'imperial');
    },
  );

  testWidgets('ProfileScreen_ShouldPutTheUnitsBack_WhenTheSaveFails', (
    tester,
  ) async {
    await openProfile(tester);
    server.client.broken.add('/api/v1/accounts/me/units');

    await tester.ensureVisible(find.byKey(const Key('profile-units')));
    await settle(tester);
    await tapAndSettle(tester, find.text('Imperial (miles, lb)'));

    expect(
      ProviderScope.containerOf(
        tester.element(find.byKey(const Key('profile-name'))),
      ).read(unitsChoiceViewModelProvider),
      Units.metric,
    );
    expect(await units(tester), 'metric');
  });

  testWidgets(
    'ProfileScreen_ShouldExplainTelemetryUnavailable_WhenServerHasNoDsn',
    (tester) async {
      await openProfile(tester);

      expect(
        find.text('This server does not collect telemetry.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('telemetry-crash')), findsNothing);
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSaveTheNameAndPreferences_WhenTheyAreFilledIn',
    (tester) async {
      await openProfile(tester);

      await type(tester, 'profile-name', 'Ada L');
      await tapAndSettle(tester, find.byKey(const Key('profile-zone')));
      await tapAndSettle(tester, find.text('UTC').last);
      await tapAndSettle(tester, find.byKey(const Key('profile-first-day')));
      await tapAndSettle(tester, find.text('Saturday').last);

      final saved = await profile(tester);
      expect(saved.displayName, 'Ada L');
      expect(saved.timeZone, 'UTC');
      expect(saved.firstDayOfWeek, 'saturday');
    },
  );

  testWidgets('ProfileScreen_ShouldSaveTheNameOnce_WhenFocusLeavesIt', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tapAndSettle(tester, find.byKey(const Key('profile-zone')));
    expect((await profile(tester)).displayName, 'Ada L');

    // Leaving the screen afterwards does not send it a second time.
    popProfile(tester);
    await settle(tester);
    expect(sent('/accounts/me/profile'), hasLength(1));
  });

  testWidgets('ProfileScreen_ShouldSaveTheName_WhenLeftWhileTyping', (
    tester,
  ) async {
    await openProfile(tester);

    // The name still has the focus when the rider goes back: it is saved on the way out.
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    popProfile(tester);
    await settle(tester);

    expect((await profile(tester)).displayName, 'Ada L');
  });

  testWidgets('ProfileScreen_ShouldOpenTheDownloadLink_WhenExportingData', (
    tester,
  ) async {
    Uri? opened;
    await openProfile(
      tester,
      size: const Size(1000, 2000),
      openLink: (uri) async => opened = uri,
    );

    await tester.ensureVisible(find.byKey(const Key('export-data')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('export-data')));

    expect(opened!.path, startsWith('/api/v1/accounts/export/'));
    expect(find.byKey(const Key('export-started')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldSignOut_WhenThePasswordIsChanged', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.ensureVisible(find.byKey(const Key('change-password')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('change-password')));
    await tester.enterText(
      find.byKey(const Key('current-password')),
      rider.password,
    );
    await tester.enterText(
      find.byKey(const Key('new-password')),
      'New-password-1',
    );
    await tester.enterText(
      find.byKey(const Key('confirm-password')),
      'New-password-1',
    );
    await tapAndSettle(
      tester,
      find.byKey(const Key('confirm-change-password')),
    );

    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    // The new password is the one that works now.
    await tester.given(
      () => server.login(
        TestAccount(rider.id, rider.email, 'New-password-1', rider.name),
      ),
    );
  });

  Future<void> chooseDelete(WidgetTester tester) async {
    expect(find.byKey(const Key('delete-account')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('profile-actions')));
    await tapAndSettle(tester, find.byKey(const Key('delete-account')));
  }

  Future<void> confirmDelete(WidgetTester tester, String typed) async {
    await tester.enterText(find.byKey(const Key('delete-confirm')), typed);
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete-account')));
  }

  Future<bool> canSignIn(WidgetTester tester, TestAccount who) =>
      tester.given(() async {
        try {
          await server.login(who);
          return true;
        } on ApiException {
          return false;
        }
      });

  testWidgets(
    'DeleteAccountDialog_ShouldDeleteNothing_WhenThePasswordIsWrong',
    (tester) async {
      await openProfile(tester);
      await chooseDelete(tester);

      expect(find.text('Delete your account?'), findsOneWidget);
      expect(find.textContaining('Download your data first'), findsOneWidget);
      expect(find.text('Your password'), findsOneWidget);
      await confirmDelete(tester, 'nope');

      expect(
        find.text('That does not match. Nothing was deleted.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('account-menu')), findsOneWidget);
      expect(await canSignIn(tester, rider), isTrue);
    },
  );

  testWidgets(
    'DeleteAccountDialog_ShouldDeleteTheAccount_WhenThePasswordIsRight',
    (tester) async {
      await openProfile(tester);
      await chooseDelete(tester);
      await confirmDelete(tester, rider.password);

      expect(find.byKey(const Key('account-menu')), findsNothing);
      expect(find.text('Sign in'), findsWidgets);
      expect(await canSignIn(tester, rider), isFalse);
    },
  );

  testWidgets(
    'DeleteAccountDialog_ShouldSayWhoMustTakeTheClub_WhenItHasOtherMembers',
    (tester) async {
      await tester.given(() async {
        final other = await server.add('other@example.com', name: 'Bea');
        await server.club(rider, members: [other]);
      });
      await openProfile(tester);
      await chooseDelete(tester);
      await confirmDelete(tester, rider.password);

      expect(
        find.text(
          'This account owns a club with other members. The server admin must make another member the owner first.',
        ),
        findsOneWidget,
      );
      expect(await canSignIn(tester, rider), isTrue);
    },
  );

  testWidgets(
    'DeleteAccountDialog_ShouldConfirmWithTheEmail_WhenTheAccountHasNoPassword',
    (tester) async {
      // An account made through single sign-on has no password; only the shared Dex account is one, so this one
      // loses its password in the database instead. Signed in first, while it still has one.
      final tokens = await tester.given(() => server.signedIn(rider));
      await tester.given(
        () => server.sql(
          "UPDATE accounts.users SET password_hash = NULL WHERE id = '${rider.id}'",
        ),
      );
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(
        tester,
        server,
        session: server.session(tokenStore: tokens),
      );
      await openAccount(tester, 'profile');
      await chooseDelete(tester);

      expect(find.text('Type your email address to confirm'), findsOneWidget);
      await confirmDelete(tester, 'wrong@example.com');
      expect(
        find.text('That does not match. Nothing was deleted.'),
        findsOneWidget,
      );

      // Let the message go away before reaching for the button behind it.
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);
      await chooseDelete(tester);
      await confirmDelete(tester, rider.email);

      expect(find.text('Sign in'), findsWidgets);
    },
  );

  Future<BikeResponse> bikeWithAJobDue(WidgetTester tester) =>
      tester.given(() async {
        final bikes = BikesApi(await server.as(rider));
        final bike = (await bikes.createBike(
          CreateBikeRequest(
            name: 'Climber',
            kind: 'road',
            wheelCircumferenceMm: 2105,
            initialDistanceM: 0,
          ),
        ))!.bike;
        // A monthly job last done on 1 October 2026 is overdue by today.
        await bikes.createReminder(
          bike.id,
          CreateReminderRequest(
            name: 'Lube the chain',
            intervalMonths: const Optional.present(1),
            lastDoneOn: Optional.present(DateTime(2026, 10, 1)),
          ),
        );
        return bike;
      });

  testWidgets(
    'ProfileScreen_ShouldMarkAndOpenTheWorkshop_WhenABikeHasAJobDue',
    (tester) async {
      final bike = await bikeWithAJobDue(tester);
      await openProfile(tester);

      expect(find.byKey(const Key('service-due')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('profile-my-bikes')));
      expect(find.byKey(Key('bike-${bike.id}')), findsOneWidget);

      // The Workshop is a destination, so it has no back arrow of its own: the system's back returns to the profile.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const Key('profile-name')), findsOneWidget);
    },
  );

  testWidgets('BikeDetailScreen_ShouldOpen_WhenAnOldBikeLinkIsFollowed', (
    tester,
  ) async {
    final bike = await bikeWithAJobDue(tester);
    await openProfile(tester);

    await goTo(tester, '/bikes/${bike.id}');
    expect(find.text('Climber'), findsWidgets);
    expect(find.byKey(const Key('bike-actions')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldSuggestEuropeZones_WhenTheRiderTypesEu', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    // Typing "Eu" suggests the Europe zones and not the Americas; typing a zone in full narrows to it.
    await tester.tap(find.byKey(const Key('profile-zone')));
    await tester.enterText(find.byKey(const Key('profile-zone')), 'Eu');
    await settle(tester);
    expect(find.textContaining('Europe/'), findsWidgets);
    expect(find.textContaining('America/'), findsNothing);
    expect(sent('/accounts/me/profile'), isEmpty);

    await tester.enterText(
      find.byKey(const Key('profile-zone')),
      'Europe/Rome',
    );
    await settle(tester);
    // The suggestion is the last match: the field itself also holds the text. A pick saves at once.
    await tapAndSettle(tester, find.text('Europe/Rome').last);

    expect((await profile(tester)).timeZone, 'Europe/Rome');
  });

  testWidgets(
    'ProfileScreen_ShouldKeepTheZoneUsable_WhenThePhoneKeyboardIsOpen',
    (tester) async {
      // A phone: 360 wide, 640 high, with the on-screen keyboard taking the bottom 300.
      await openProfile(tester, size: const Size(360, 640));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);

      final zone = find.byKey(const Key('profile-zone'));
      await tester.ensureVisible(zone);
      await settle(tester);
      await tester.tap(zone);
      await tester.enterText(zone, 'Eu');
      await settle(tester);

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Europe/'), findsWidgets);
    },
  );

  testWidgets('ProfileScreen_ShouldNotSaveAnUnknownZone_WhenTypedAndLeft', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    await tester.enterText(
      find.byKey(const Key('profile-zone')),
      'Mars/Olympus',
    );
    await settle(tester);
    // Leaving the field puts back the zone the account shows.
    await tapAndSettle(tester, find.byKey(const Key('profile-first-day')));

    expect(sent('/accounts/me/profile'), isEmpty);
    expect(find.text('Mars/Olympus'), findsNothing);
  });

  testWidgets('ProfileScreen_ShouldSaveTheFirstDay_WhenItIsChosen', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 250);
    await openProfile(tester, size: const Size(1000, 4000));

    await tapAndSettle(tester, find.byKey(const Key('profile-first-day')));
    await tapAndSettle(tester, find.text('Saturday').last);

    // No Save pressed: the choice saved itself, and the athlete's numbers are untouched.
    final saved = await profile(tester);
    expect(saved.firstDayOfWeek, 'saturday');
    expect(saved.ftpW, 250);
  });

  testWidgets('ProfileScreen_ShouldSaySo_WhenAPreferenceCannotBeSaved', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));
    server.client.broken.add('/api/v1/accounts/me/profile');

    await tapAndSettle(tester, find.byKey(const Key('profile-first-day')));
    await tapAndSettle(tester, find.text('Saturday').last);

    // The error sits under the card that made the choice, not under the athlete fields.
    expect(find.byKey(const Key('preferences-error')), findsOneWidget);
    expect(find.byKey(const Key('profile-error')), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldWithdrawWellbeingConsent_WhenTheRiderConfirms',
    (tester) async {
      Future<bool> consented() => tester.given(
        () async => (await WellbeingApi(
          await server.as(rider),
        ).getWellbeing())!.consented,
      );
      await tester.given(
        () async =>
            WellbeingApi(await server.as(rider))
                .giveWellbeingConsent(WellbeingConsentRequest(accepted: true)),
      );
      await openProfile(tester, size: const Size(1000, 4000));

      await tester.ensureVisible(
        find.byKey(const Key('profile-withdraw-consent')),
      );
      await tapAndSettle(
        tester,
        find.byKey(const Key('profile-withdraw-consent')),
      );
      // Withdrawing is asked first, in the same words as on the Wellbeing page.
      expect(
        find.text('Withdraw and delete your wellbeing answers?'),
        findsOneWidget,
      );
      expect(await consented(), isTrue);

      await tapAndSettle(
        tester,
        find.byKey(const Key('wellbeing-withdraw-confirm')),
      );

      expect(await consented(), isFalse);
      expect(find.byKey(const Key('profile-withdraw-consent')), findsNothing);
    },
  );

  testWidgets('ProfileScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await bikeWithAJobDue(tester);
    await openProfile(tester, size: const Size(390, 2400));

    await atWidths(tester, [390, 1300], (_) async {
      // The segmented choices are the widest thing on the page, so they are laid out before the check.
      await tester.ensureVisible(find.byKey(const Key('profile-units')));
      await settle(tester);
    });
  });
}
