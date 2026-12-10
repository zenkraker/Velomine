import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/units.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine/features/profile/profile_screen.dart';
import 'package:velomine/features/rides/detail/ride_detail_screen.dart';
import 'package:velomine/home_shell.dart';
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

  /// The rider's profile as a rider who filled it in has it; [birthYear] gives the heart-rate estimates.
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

  Future<void> heartRate(WidgetTester tester, String kind, int bpm) =>
      tester.given(
        () async => (await accounts()).setHeartRate(
          kind,
          SetHeartRateRequest(bpm: bpm),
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

  /// The Plan's My Condition page: the athlete's numbers, their zones and how they ride.
  Future<void> openCondition(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    // Pushed over the shell, as a rider's own links open it, so leaving it pops a route.
    GoRouter.of(tester.element(find.byType(HomeShell))).push('/condition');
    await settle(tester);
  }

  String field(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  String? hint(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).decoration!.hintText;

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(Key(key)), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
  }

  /// What the app wrote to [path]: every request to it but the reads.
  Iterable<String> sent(String path) => server.client.requests.where(
    (r) => !r.startsWith('GET ') && r.endsWith(path),
  );

  testWidgets('ProfileScreen_ShouldShowTheSavedFieldsAndEstimates_WhenOpened', (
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
    expect(field(tester, 'profile-birth-year'), '1990');
    expect(field(tester, 'profile-zone'), 'Europe/Rome');
    expect(find.text('Sunday'), findsOneWidget);

    await goTo(tester, '/condition');
    expect(field(tester, 'profile-ftp'), '250');
    expect(field(tester, 'profile-weight'), '64.5');
    // Born 1990, 36 this year: 208 − 0.7 × 36 = 182.8, so 183, and 89 % of it is 162.9, so 163. An estimate is
    // the field's hint, not its value, and its note says where it comes from.
    expect(field(tester, 'profile-max-hr'), '');
    expect(hint(tester, 'profile-max-hr'), '183');
    expect(field(tester, 'profile-threshold-hr'), '');
    expect(hint(tester, 'profile-threshold-hr'), '163');
    expect(
      tester
          .widget<SourceNote>(find.byKey(const Key('profile-max-hr-source')))
          .text,
      'Estimated from your age (208 − 0.7 × age)',
    );
    expect(
      tester
          .widget<SourceNote>(
            find.byKey(const Key('profile-threshold-hr-source')),
          )
          .text,
      'Estimated as 89 % of your maximum',
    );
    // An estimated threshold is always below the maximum, so nothing is said about it.
    expect(
      find.byKey(const Key('profile-threshold-hr-above-max')),
      findsNothing,
    );
  });

  testWidgets(
    'ConditionScreen_ShouldSuggestAddingWeight_WhenRidesHaveNoPowerAndNoWeight',
    (tester) async {
      await tester.given(() => server.upload(rider));
      await openCondition(tester);

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile-weight')))
            .decoration!
            .helperText,
        'Add your weight to estimate watts on activities without a power meter.',
      );
    },
  );

  /// A ride late on 12 November UTC, early on the 13th at its +01:00, whose heart rate of 192 is above the 183
  /// estimate: the server takes it as the measured maximum.
  Future<String> measuringRide(WidgetTester tester) async {
    await setProfile(tester, birthYear: 1990, timeZone: 'Europe/Rome');
    return tester.given(
      () async => (await server.upload(
        rider,
        file: gpxRide(
          start: DateTime.utc(2026, 11, 12, 23, 30),
          heartRate: (_) => 192,
        ),
      )).id,
    );
  }

  testWidgets('ConditionScreen_ShouldOpenTheRide_WhenAMeasuredMaximumIsTapped', (
    tester,
  ) async {
    await measuringRide(tester);
    await openCondition(tester);

    expect(field(tester, 'profile-max-hr'), '192');
    // The ride's own local date, not the UTC one.
    expect(
      find.text(
        'Measured on your activity of ${DateFormat.yMMMd().format(DateTime(2026, 11, 13))}',
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.byKey(const Key('profile-max-hr-source')));
    expect(find.byType(RideDetailScreen), findsOneWidget);
  });

  testWidgets(
    'ConditionScreen_ShouldShowNoLink_WhenTheMeasuringRideWasDeleted',
    (tester) async {
      final id = await measuringRide(tester);
      await tester.given(
        () async => RidesApi(await server.as(rider)).deleteRide(id),
      );
      await openCondition(tester);

      expect(find.text('Measured on an activity you deleted'), findsOneWidget);
      expect(
        tester
            .widget<SourceNote>(find.byKey(const Key('profile-max-hr-source')))
            .onTap,
        isNull,
      );
    },
  );

  testWidgets(
    'ConditionScreen_ShouldSaveNothing_WhenAnEstimatedFieldIsLeftUntouched',
    (tester) async {
      await setProfile(tester, birthYear: 1990);
      await openCondition(tester);

      await type(tester, 'profile-max-hr', '');
      await type(tester, 'profile-threshold-hr', '');

      expect(
        server.client.requests.where((r) => r.contains('/heart-rate')),
        isEmpty,
      );
    },
  );

  testWidgets(
    'ConditionScreen_ShouldSaveAsManual_WhenTheRiderTypesTheEstimates',
    (tester) async {
      // Born 1990: both numbers are estimates, shown only as hints. Typing those very numbers makes them the rider's.
      await setProfile(tester, birthYear: 1990);
      await openCondition(tester);

      await type(tester, 'profile-max-hr', hint(tester, 'profile-max-hr')!);
      await type(
        tester,
        'profile-threshold-hr',
        hint(tester, 'profile-threshold-hr')!,
      );

      final saved = await profile(tester);
      expect(saved.maxHeartRate, 183);
      expect(saved.maxHeartRateSource.value, 'manual');
      expect(saved.thresholdHeartRate.value, 163);
      expect(saved.thresholdHeartRateSource.value, 'manual');
    },
  );

  testWidgets(
    'ConditionScreen_ShouldGoBackToTheEstimate_WhenATypedValueIsEmptied',
    (tester) async {
      await heartRate(tester, 'max', 195);
      await openCondition(tester);

      expect(field(tester, 'profile-max-hr'), '195');
      await type(tester, 'profile-max-hr', '');

      expect(sent('/accounts/me/heart-rate/max'), [
        'DELETE /api/v1/accounts/me/heart-rate/max',
      ]);
      // No year of birth, so no estimate to go back to.
      expect((await profile(tester)).maxHeartRate, isNull);
    },
  );

  testWidgets(
    'ConditionScreen_ShouldSayTheThresholdIsAboveTheMaximum_WhenTheMaximumWasLowered',
    (tester) async {
      await heartRate(tester, 'threshold', 170);
      await heartRate(tester, 'max', 150);
      await openCondition(tester);

      expect(
        tester
            .widget<SourceNote>(
              find.byKey(const Key('profile-threshold-hr-above-max')),
            )
            .text,
        'Above the maximum in use (150 bpm). Your zones still follow the maximum.',
      );
    },
  );

  testWidgets('ConditionScreen_ShouldSaveTheHeartRate_WhenFocusLeavesIt', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(
      find.byKey(const Key('profile-threshold-hr')),
      '170',
    );
    await tapAndSettle(tester, find.byKey(const Key('profile-ftp')));

    expect((await profile(tester)).thresholdHeartRate.value, 170);
  });

  testWidgets('ConditionScreen_ShouldSaveTheHeartRate_WhenLeftWhileTyping', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(find.byKey(const Key('profile-max-hr')), '190');
    popProfile(tester);
    await settle(tester);

    expect((await profile(tester)).maxHeartRate, 190);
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

  testWidgets('ConditionScreen_ShouldShowAndSendPounds_WhenUnitsAreImperial', (
    tester,
  ) async {
    await tester.given(
      () async =>
          (await accounts()).setMyUnits(SetMyUnitsRequest(units: 'imperial')),
    );
    await setProfile(tester, weightKg: 64.5);
    await openCondition(tester);

    // 64.5 kg ÷ 0.45359237 = 142.198 lb, shown to a tenth.
    expect(field(tester, 'profile-weight'), '142.2');
    await type(tester, 'profile-weight', '150');

    // 150 lb × 0.45359237 = 68.039 kg, which the server keeps to a tenth.
    expect((await profile(tester)).weightKg, 68.0);
  });

  testWidgets(
    'ConditionScreen_ShouldAcceptTheLightestWeight_WhenUnitsAreImperial',
    (tester) async {
      await tester.given(
        () async =>
            (await accounts()).setMyUnits(SetMyUnitsRequest(units: 'imperial')),
      );
      await openCondition(tester);

      // 44 lb is 19.958 kg, which rounds to the server's lightest, 20.0 kg. It must not be refused.
      await type(tester, 'profile-weight', '44');

      expect((await profile(tester)).weightKg, 20.0);
    },
  );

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

  testWidgets('ProfileScreen_ShouldSaveEveryField_WhenTheyAreFilledIn', (
    tester,
  ) async {
    await openProfile(tester);

    await type(tester, 'profile-name', 'Ada L');
    await type(tester, 'profile-birth-year', '1985');
    await tapAndSettle(tester, find.byKey(const Key('profile-zone')));
    await tapAndSettle(tester, find.text('UTC').last);
    await tapAndSettle(tester, find.byKey(const Key('profile-first-day')));
    await tapAndSettle(tester, find.text('Saturday').last);
    // The numbers are on the Plan's My Condition page and save through the same profile.
    await goTo(tester, '/condition');
    await type(tester, 'profile-ftp', '265');
    // A comma is a decimal point too.
    await type(tester, 'profile-weight', '68,5');

    final saved = await profile(tester);
    expect(saved.displayName, 'Ada L');
    expect(saved.birthYear, 1985);
    expect(saved.timeZone, 'UTC');
    expect(saved.firstDayOfWeek, 'saturday');
    expect(saved.ftpW, 265);
    expect(saved.weightKg, 68.5);
  });

  testWidgets('ProfileScreen_ShouldRejectAnOutOfRangeYear_WhenSubmitted', (
    tester,
  ) async {
    await openProfile(tester);

    await type(tester, 'profile-birth-year', '1800');

    expect(
      find.text('Enter a year of birth between 1900 and ten years ago.'),
      findsOneWidget,
    );
    expect(sent('/accounts/me/profile'), isEmpty);
  });

  testWidgets('ProfileScreen_ShouldSaveTheNameOnce_WhenFocusLeavesIt', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tapAndSettle(tester, find.byKey(const Key('profile-birth-year')));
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

  testWidgets('ConditionScreen_ShouldSendNothing_WhenAValueIsInvalid', (
    tester,
  ) async {
    await openCondition(tester);

    await type(tester, 'profile-ftp', '1500');
    expect(find.text('FTP is 30 to 1000 watts.'), findsOneWidget);
    // Nor on the way out.
    popProfile(tester);
    await settle(tester);

    expect(sent('/accounts/me/profile'), isEmpty);
  });

  testWidgets('ConditionScreen_ShouldSendNothing_WhenValuesAreUnchanged', (
    tester,
  ) async {
    await setProfile(tester, ftpW: 250, weightKg: 64.5);
    await openCondition(tester);

    // Tapping through every field, the way a rider looks at them, and going back writes nothing.
    await tester.tap(find.byKey(const Key('profile-ftp')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.byKey(const Key('profile-weight')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    await tester.tap(find.byKey(const Key('profile-ftp')));
    popProfile(tester);
    await settle(tester);

    expect(sent('/accounts/me/profile'), isEmpty);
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
      expect(find.text('Withdraw wellbeing consent?'), findsOneWidget);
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
