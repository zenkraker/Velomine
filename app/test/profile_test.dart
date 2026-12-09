import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/home_shell.dart';

import 'package:velomine/features/profile/profile_screen.dart';
import 'package:velomine/core/units.dart';
import 'package:velomine/core/widgets/section_card.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine/features/rides/detail/ride_detail_screen.dart';

import 'fake_server.dart';

/// Whether the app's "Saved." mark is showing, read from the same container the screen saves through.
bool savedMarkVisible(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ProfileScreen)))
        .read(savedMarkViewModelProvider);

/// Goes back from the profile with a field still focused, the way the back action pops the route.
void popProfile(WidgetTester tester) {
  Navigator.of(tester.element(find.byType(ProfileScreen))).pop();
}

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com', name: 'Ada'));
  });

  Future<void> openProfile(
    WidgetTester tester, {
    Size size = const Size(1000, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await openAccount(tester, 'profile');
    await tester.pumpAndSettle();
  }

  /// The Plan's My Condition page: the athlete's numbers, their zones and how they ride.
  Future<void> openCondition(
    WidgetTester tester, {
    Size size = const Size(1000, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    // Pushed over the shell, as a rider's own links open it, so leaving it pops a route.
    GoRouter.of(tester.element(find.byType(HomeShell))).push('/condition');
    await tester.pumpAndSettle();
  }

  testWidgets('ProfileScreen_ShouldShowFilledFields_WhenOpenedFromTitleBar', (
    tester,
  ) async {
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': 250,
      'weightKg': 64.5,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'sunday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    };
    await openProfile(tester);

    String field(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    String? hint(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).decoration!.hintText;
    expect(field('profile-name'), 'Ada');
    expect(field('profile-birth-year'), '1990');
    // The zone is a searchable picker of the zones the app knows; the account's zone is what it shows.
    expect(field('profile-zone'), 'Europe/Rome');
    expect(find.text('Sunday'), findsOneWidget);
    await goTo(tester, '/condition');
    expect(field('profile-ftp'), '250');
    expect(field('profile-weight'), '64.5');
    // Born 1990: 208 − 0.7 × 36 = 183, and 89 % of it. An estimate is the field's hint, not its value.
    expect(field('profile-max-hr'), '');
    expect(hint('profile-max-hr'), '183');
    expect(field('profile-threshold-hr'), '');
    expect(hint('profile-threshold-hr'), '163');
  });

  testWidgets('ProfileScreen_ShouldExplainTheMaxHeartRate_WhenItIsEstimated', (
    tester,
  ) async {
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': null,
      'weightKg': null,
      'birthYear': 1990,
      'timeZone': null,
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    };
    await openCondition(tester);

    final note = tester.widget<SourceNote>(
      find.byKey(const Key('profile-max-hr-source')),
    );
    expect(note.text, 'Estimated from your age (208 − 0.7 × age)');
    final threshold = tester.widget<SourceNote>(
      find.byKey(const Key('profile-threshold-hr-source')),
    );
    expect(threshold.text, 'Estimated as 89 % of your maximum');
    // An estimated threshold is always below the maximum, so nothing is said about it.
    expect(
      find.byKey(const Key('profile-threshold-hr-above-max')),
      findsNothing,
    );
    expect(
      find.text('The highest heart rate you can hold for about an hour.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'ProfileScreen_ShouldSuggestAddingWeight_WhenRidesHaveNoPowerAndNoWeight',
    (tester) async {
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'hasRidesWithoutPower': true,
      };
      await openCondition(tester);

      final weight = tester.widget<TextField>(
        find.byKey(const Key('profile-weight')),
      );
      expect(
        weight.decoration!.helperText,
        'Add your weight to estimate watts on activities without a power meter.',
      );
    },
  );

  testWidgets('ProfileScreen_ShouldOpenTheRide_WhenAMeasuredHeartRateIsTapped', (
    tester,
  ) async {
    server.rides.add(
      rideJson(
        'r1',
        'ready',
        startTime: '2026-11-12T23:30:00Z',
        utcOffsetMinutes: 60,
      ),
    );
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': null,
      'weightKg': null,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
      'maxHeartRate': 192,
      'maxHeartRateSource': 'measured',
      'maxHeartRateRideId': 'r1',
    };
    await openCondition(tester);

    // The ride's own local date: 23:30 UTC on the 12th is early on the 13th where it was ridden.
    expect(
      find.text(
        'Measured on your activity of ${DateFormat.yMMMd().format(DateTime(2026, 11, 13))}',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('profile-max-hr-source')));
    await tester.pumpAndSettle();
    expect(find.byType(RideDetailScreen), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldShowNoLink_WhenTheMeasuringRideWasDeleted', (
    tester,
  ) async {
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': null,
      'weightKg': null,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
      'maxHeartRate': 192,
      'maxHeartRateSource': 'measured',
      'maxHeartRateRideId': null,
    };
    await openCondition(tester);

    expect(find.text('Measured on an activity you deleted'), findsOneWidget);
    final note = tester.widget<SourceNote>(
      find.byKey(const Key('profile-max-hr-source')),
    );
    expect(note.onTap, isNull);
  });

  testWidgets(
    'ProfileScreen_ShouldNotSave_WhenAnEstimatedFieldIsLeftUntouched',
    (tester) async {
      // Born 1990: an estimated maximum and threshold, both shown as hints; leaving them alone writes nothing.
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
      };
      await openCondition(tester);

      await tester.enterText(find.byKey(const Key('profile-max-hr')), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('profile-threshold-hr')), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        server.requests.where((r) => r.contains('/accounts/me/heart-rate')),
        isEmpty,
      );
    },
  );

  testWidgets('ProfileScreen_ShouldSaveAsManual_WhenTheRiderTypesANumber', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(find.byKey(const Key('profile-max-hr')), '190');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/heart-rate/max'));
    expect(server.profiles['rider@example.com']!['maxHeartRate'], 190);
    expect(
      server.profiles['rider@example.com']!['maxHeartRateSource'],
      'manual',
    );
  });

  testWidgets(
    'ProfileScreen_ShouldSaveAsManual_WhenTheRiderTypesTheEstimatedMaximum',
    (tester) async {
      // Born 1990: the maximum is an estimate, so it is only the field's hint. Typing that very number is the
      // rider's own, not the server's value in use.
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
      };
      await openCondition(tester);
      final estimate = tester
          .widget<TextField>(find.byKey(const Key('profile-max-hr')))
          .decoration!
          .hintText!;

      await tester.enterText(find.byKey(const Key('profile-max-hr')), estimate);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        server.requests,
        contains('PUT /api/v1/accounts/me/heart-rate/max'),
      );
      expect(
        server.profiles['rider@example.com']!['maxHeartRateSource'],
        'manual',
      );
      expect(
        server.profiles['rider@example.com']!['maxHeartRate'],
        int.parse(estimate),
      );
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSaveAsManual_WhenTheRiderTypesTheEstimatedThreshold',
    (tester) async {
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
      };
      await openCondition(tester);
      final estimate = tester
          .widget<TextField>(find.byKey(const Key('profile-threshold-hr')))
          .decoration!
          .hintText!;

      await tester.enterText(
        find.byKey(const Key('profile-threshold-hr')),
        estimate,
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        server.requests,
        contains('PUT /api/v1/accounts/me/heart-rate/threshold'),
      );
      expect(
        server.profiles['rider@example.com']!['thresholdHeartRateSource'],
        'manual',
      );
      expect(
        server.profiles['rider@example.com']!['thresholdHeartRate'],
        int.parse(estimate),
      );
    },
  );

  testWidgets(
    'ProfileScreen_ShouldGoBackToTheEstimate_WhenATypedValueIsEmptied',
    (tester) async {
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 195,
        'maxHeartRateSource': 'manual',
        'maxHeartRateSetAt': '2026-11-12T09:00:00Z',
      };
      await openCondition(tester);

      // The field holds the typed 195, and emptying it goes back to the estimate.
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile-max-hr')))
            .controller!
            .text,
        '195',
      );
      await tester.enterText(find.byKey(const Key('profile-max-hr')), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        server.requests,
        contains('DELETE /api/v1/accounts/me/heart-rate/max'),
      );
      expect(server.profiles['rider@example.com']!['maxHeartRate'], isNull);
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSayTheThresholdIsAboveTheMaximum_WhenTheMaximumWasLowered',
    (tester) async {
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': null,
        'weightKg': null,
        'birthYear': 1990,
        'timeZone': null,
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
        'maxHeartRate': 150,
        'maxHeartRateSource': 'manual',
        'thresholdHeartRate': 170,
        'thresholdHeartRateSource': 'manual',
      };
      await openCondition(tester);

      final note = tester.widget<SourceNote>(
        find.byKey(const Key('profile-threshold-hr-above-max')),
      );
      expect(
        note.text,
        'Above the maximum in use (150 bpm). Your zones still follow the maximum.',
      );
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSaveImperialUnits_WhenTheMemberChoosesThem',
    (tester) async {
      await openProfile(tester);

      // Units are a segmented control, and the choice is saved as it is made.
      await tester.ensureVisible(find.byKey(const Key('profile-units')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Imperial (miles, lb)'));
      await tester.pumpAndSettle();

      expect(server.requests, contains('PUT /api/v1/accounts/me/units'));
      expect(server.accounts['rider@example.com']!.units, 'imperial');
    },
  );

  testWidgets('ProfileScreen_ShouldShowAndSendPounds_WhenUnitsAreImperial', (
    tester,
  ) async {
    server.accounts['rider@example.com']!.units = 'imperial';
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': 250,
      'weightKg': 64.5,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    };
    await openCondition(tester);

    // 64.5 kg reads as 142.2 lb. A new figure in pounds is sent to the server in kilograms.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('profile-weight')))
          .controller!
          .text,
      '142.2',
    );
    await tester.enterText(find.byKey(const Key('profile-weight')), '150');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
    expect(
      server.profiles['rider@example.com']!['weightKg'],
      closeTo(68.0, 0.05),
    );
  });

  testWidgets(
    'ProfileScreen_ShouldAcceptTheLightestWeight_WhenUnitsAreImperial',
    (tester) async {
      server.accounts['rider@example.com']!.units = 'imperial';
      await openCondition(tester);

      // 44 lb is exactly 20 kg, the lightest the server takes. It must not be refused here.
      await tester.enterText(find.byKey(const Key('profile-weight')), '44');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
      expect(
        server.profiles['rider@example.com']!['weightKg'],
        closeTo(19.96, 0.01),
      );
    },
  );

  testWidgets('ProfileScreen_ShouldSaveTelemetryChoice_WhenSwitched', (
    tester,
  ) async {
    server.telemetryEnabled = true;
    server.sentryDsn = 'https://key@example.invalid/1';
    await openProfile(tester);

    expect(find.byKey(const Key('telemetry-crash')), findsOneWidget);
    // The two heart-rate fields pushed the switch below the first screen.
    await tester.ensureVisible(find.byKey(const Key('telemetry-crash')));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('telemetry-crash')));
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/telemetry'));
    expect(server.accounts['rider@example.com']!.telemetryCrash, isTrue);
    expect(find.byKey(const Key('telemetry-saved')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldShowSavedMark_WhenUnitsAreSaved', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.tap(find.text('Imperial (miles, lb)'));
    await tester.pumpAndSettle();

    expect(server.accounts['rider@example.com']!.units, 'imperial');
    expect(savedMarkVisible(tester), isTrue);

    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileScreen_ShouldRevertUnitsAndHideMark_WhenUnitsSaveFails', (
    tester,
  ) async {
    await openProfile(tester);
    server.failing.add('/api/v1/accounts/me/units');

    await tester.tap(find.text('Imperial (miles, lb)'));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isFalse);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byKey(const Key('profile-name'))),
      ).read(unitsChoiceViewModelProvider),
      Units.metric,
    );
    expect(server.accounts['rider@example.com']!.units, 'metric');
  });

  testWidgets('ProfileScreen_ShouldShowSavedMark_WhenLanguageIsSaved', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    expect(server.accounts['rider@example.com']!.language, 'it');
    expect(savedMarkVisible(tester), isTrue);

    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileScreen_ShouldHideSavedMark_WhenLanguageSaveFails', (
    tester,
  ) async {
    await openProfile(tester);
    server.failing.add('/api/v1/accounts/me/language');

    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isFalse);
    expect(server.accounts['rider@example.com']!.language, isNull);
  });

  testWidgets('ProfileScreen_ShouldShowSavedMark_WhenTelemetryIsSaved', (
    tester,
  ) async {
    server.telemetryEnabled = true;
    server.sentryDsn = 'https://key@example.invalid/1';
    await openProfile(tester);

    await tester.ensureVisible(find.byKey(const Key('telemetry-crash')));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('telemetry-crash')));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isTrue);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileScreen_ShouldHideSavedMark_WhenTelemetrySaveFails', (
    tester,
  ) async {
    server.telemetryEnabled = true;
    server.sentryDsn = 'https://key@example.invalid/1';
    await openProfile(tester);
    server.failing.add('/api/v1/accounts/me/telemetry');

    await tester.ensureVisible(find.byKey(const Key('telemetry-crash')));
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('telemetry-crash')));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isFalse);
    expect(server.accounts['rider@example.com']!.telemetryCrash, isFalse);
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

  testWidgets('ProfileScreen_ShouldSendEveryField_WhenSomeAreEmpty', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.byKey(const Key('profile-birth-year')), '1985');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-zone')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UTC').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-first-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saturday').last);
    await tester.pumpAndSettle();
    // The numbers are on the Plan's My Condition page and save through the same profile.
    await goTo(tester, '/condition');
    await tester.enterText(find.byKey(const Key('profile-ftp')), '265');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.enterText(find.byKey(const Key('profile-weight')), '68,5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(server.profiles['rider@example.com'], {
      'displayName': 'Ada L',
      'ftpW': 265,
      'weightKg': 68.5,
      'birthYear': 1985,
      'timeZone': 'UTC',
      'firstDayOfWeek': 'saturday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    });
    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
  });

  testWidgets('ProfileScreen_ShouldRejectOutOfRangeValue_WhenSubmitted', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-birth-year')), '1800');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('Enter a year of birth between 1900 and ten years ago.'),
      findsOneWidget,
    );
    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));
  });

  testWidgets('ProfileScreen_ShouldSaveName_WhenFocusLeavesIt', (tester) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tester.tap(find.byKey(const Key('profile-birth-year')));
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
    expect(server.profiles['rider@example.com']!['displayName'], 'Ada L');
  });

  testWidgets('ProfileScreen_ShouldSendNothing_WhenAthleteValueIsInvalid', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(find.byKey(const Key('profile-ftp')), '1500');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('FTP is 30 to 1000 watts.'), findsOneWidget);
    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));
  });

  testWidgets('ProfileScreen_ShouldSendNothing_WhenAthleteValueIsUnchanged', (
    tester,
  ) async {
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': 250,
      'weightKg': 64.5,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    };
    await openCondition(tester);

    // Leaving every athlete field as it is, the way a rider taps through them, writes nothing.
    await tester.tap(find.byKey(const Key('profile-ftp')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.tap(find.byKey(const Key('profile-weight')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));
  });

  testWidgets('ProfileScreen_ShouldSaveName_WhenLeftWhileStillTyping', (
    tester,
  ) async {
    await openProfile(tester);

    // The name still has the focus when the rider goes back: it is saved on the way out.
    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    popProfile(tester);
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
    expect(server.profiles['rider@example.com']!['displayName'], 'Ada L');
  });

  testWidgets('ProfileScreen_ShouldSaveHeartRate_WhenLeftWhileStillTyping', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(find.byKey(const Key('profile-max-hr')), '190');
    popProfile(tester);
    await tester.pumpAndSettle();

    expect(server.requests, contains('PUT /api/v1/accounts/me/heart-rate/max'));
    expect(server.profiles['rider@example.com']!['maxHeartRate'], 190);
  });

  testWidgets('ProfileScreen_ShouldSaveHeartRate_WhenFocusLeavesIt', (
    tester,
  ) async {
    await openCondition(tester);

    await tester.enterText(
      find.byKey(const Key('profile-threshold-hr')),
      '170',
    );
    await tester.tap(find.byKey(const Key('profile-ftp')));
    await tester.pumpAndSettle();

    expect(
      server.requests,
      contains('PUT /api/v1/accounts/me/heart-rate/threshold'),
    );
    expect(server.profiles['rider@example.com']!['thresholdHeartRate'], 170);
  });

  testWidgets(
    'ProfileScreen_ShouldSendNothing_WhenAthleteValueIsInvalidAndLeft',
    (tester) async {
      await openCondition(tester);

      await tester.enterText(find.byKey(const Key('profile-ftp')), '1500');
      popProfile(tester);
      await tester.pumpAndSettle();

      expect(
        server.requests,
        isNot(contains('PUT /api/v1/accounts/me/profile')),
      );
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSendNothing_WhenAthleteValueIsUnchangedAndLeft',
    (tester) async {
      server.profiles['rider@example.com'] = {
        'displayName': 'Ada',
        'ftpW': 250,
        'weightKg': 64.5,
        'birthYear': 1990,
        'timeZone': 'Europe/Rome',
        'firstDayOfWeek': 'monday',
        'emailNotifications': true,
        'emailAccountNotifications': true,
        'emailTrainingNotifications': false,
        'hasPassword': true,
      };
      await openCondition(tester);

      await tester.tap(find.byKey(const Key('profile-ftp')));
      popProfile(tester);
      await tester.pumpAndSettle();

      expect(
        server.requests,
        isNot(contains('PUT /api/v1/accounts/me/profile')),
      );
    },
  );

  testWidgets(
    'ProfileScreen_ShouldSendOnce_WhenFocusLeftBeforeTheScreenCloses',
    (tester) async {
      await openProfile(tester);

      await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
      await tester.tap(find.byKey(const Key('profile-birth-year')));
      await tester.pumpAndSettle();
      popProfile(tester);
      await tester.pumpAndSettle();

      // The name was saved when it was left; leaving the screen does not send it a second time.
      expect(
        server.requests.where((r) => r == 'PUT /api/v1/accounts/me/profile'),
        hasLength(1),
      );
      expect(server.profiles['rider@example.com']!['displayName'], 'Ada L');
    },
  );

  testWidgets('ProfileScreen_ShouldShowSavedMark_WhenNameIsSaved', (
    tester,
  ) async {
    await openProfile(tester);

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tester.tap(find.byKey(const Key('profile-birth-year')));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isTrue);
    expect(find.text('Saved.'), findsOneWidget);

    // The mark goes on its own once the two seconds have passed.
    await tester.pump(const Duration(seconds: 3));
    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileScreen_ShouldNotShowSavedMark_WhenValueIsUnchanged', (
    tester,
  ) async {
    server.profiles['rider@example.com'] = {
      'displayName': 'Ada',
      'ftpW': 250,
      'weightKg': 64.5,
      'birthYear': 1990,
      'timeZone': 'Europe/Rome',
      'firstDayOfWeek': 'monday',
      'emailNotifications': true,
      'emailAccountNotifications': true,
      'emailTrainingNotifications': false,
      'hasPassword': true,
    };
    await openCondition(tester);

    await tester.tap(find.byKey(const Key('profile-ftp')));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets('ProfileScreen_ShouldNotShowSavedMark_WhenSaveFails', (
    tester,
  ) async {
    await openProfile(tester);
    server.failing.add('/api/v1/accounts/me/profile');

    await tester.enterText(find.byKey(const Key('profile-name')), 'Ada L');
    await tester.tap(find.byKey(const Key('profile-birth-year')));
    await tester.pumpAndSettle();

    expect(savedMarkVisible(tester), isFalse);
  });

  testWidgets(
    'ProfileScreen_ShouldDisableEmailSwitchAndExplain_WhenServerHasNoEmail',
    (tester) async {
      await openProfile(tester);

      final tile = tester.widget<SwitchListTile>(
        find.byKey(const Key('profile-email')),
      );
      expect(tile.onChanged, isNull);
      expect(find.textContaining('not set up to send email'), findsOneWidget);
    },
  );

  testWidgets('ProfileScreen_ShouldSendEmailSwitch_WhenServerHasEmail', (
    tester,
  ) async {
    server.smtpConfigured = true;
    await openProfile(tester);

    // The preferences card, above, pushes the notifications below the first screen.
    await tester.ensureVisible(find.byKey(const Key('profile-email')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-email')));
    await tester.pumpAndSettle();

    expect(server.profiles['rider@example.com']!['emailNotifications'], false);
  });

  testWidgets('ProfileScreen_ShouldSendEmailCategories_WhenChanged', (
    tester,
  ) async {
    server.smtpConfigured = true;
    await openProfile(tester);

    await tester.ensureVisible(find.byKey(const Key('profile-email-training')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-email-training')));
    await tester.pumpAndSettle();

    expect(
      server.profiles['rider@example.com']!['emailTrainingNotifications'],
      true,
    );
    expect(
      server.profiles['rider@example.com']!['emailAccountNotifications'],
      true,
    );
  });

  Future<void> tapVisible(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('ProfileScreen_ShouldOpenDownloadLink_WhenExportingData', (
    tester,
  ) async {
    Uri? opened;
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server.session(useCookies: true),
      openLink: (uri) async => opened = uri,
    );
    await openAccount(tester, 'profile');
    await tester.pumpAndSettle();

    await tapVisible(tester, 'export-data');

    expect(server.requests, contains('POST /api/v1/accounts/me/export-link'));
    expect(opened!.path, '/api/v1/accounts/export/token-1');
    expect(find.byKey(const Key('export-started')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldSignOut_WhenThePasswordIsChanged', (
    tester,
  ) async {
    await openProfile(tester);

    await tapVisible(tester, 'change-password');
    await tester.enterText(
      find.byKey(const Key('current-password')),
      'Rider-pass-123',
    );
    await tester.enterText(
      find.byKey(const Key('new-password')),
      'New-password-1',
    );
    await tester.enterText(
      find.byKey(const Key('confirm-password')),
      'New-password-1',
    );
    await tester.tap(find.byKey(const Key('confirm-change-password')));
    await tester.pumpAndSettle();

    expect(server.accounts['rider@example.com']!.password, 'New-password-1');
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
  });

  testWidgets(
    'ProfileScreen_ShouldOpenPasswordFormAsSheet_WhenChangingPassword',
    (tester) async {
      await openProfile(tester);

      await tapVisible(tester, 'change-password');

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byKey(const Key('confirm-change-password')), findsOneWidget);
    },
  );

  testWidgets('ProfileScreen_ShouldKeepDeleteLastAndRedInMenu_WhenMenuOpens', (
    tester,
  ) async {
    await openProfile(tester);

    // Not a visible button on the page any more.
    expect(find.byKey(const Key('delete-account')), findsNothing);
    await tester.tap(find.byKey(const Key('profile-actions')));
    await tester.pumpAndSettle();

    final delete = find.byKey(const Key('delete-account'));
    expect(delete, findsOneWidget);
    final style = tester.widget<MenuItemButton>(delete).style!;
    expect(
      style.foregroundColor!.resolve({}),
      Theme.of(tester.element(delete)).colorScheme.error,
    );
    final items = find.byType(MenuItemButton);
    expect(tester.getTopLeft(delete).dy, tester.getTopLeft(items.last).dy);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-confirm')), findsOneWidget);
    expect(find.text('Your password'), findsOneWidget);
  });

  group('deleting the account', () {
    Future<void> chooseDelete(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('profile-actions')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('delete-account')));
      await tester.pumpAndSettle();
    }

    Future<void> openDelete(WidgetTester tester) async {
      await openProfile(tester);
      await chooseDelete(tester);
    }

    testWidgets('DeleteAccountDialog_ShouldAskPasswordAndWarn_WhenOpened', (
      tester,
    ) async {
      await openDelete(tester);

      expect(find.text('Delete your account?'), findsOneWidget);
      expect(find.textContaining('Download your data first'), findsOneWidget);
      expect(find.text('Your password'), findsOneWidget);
    });

    testWidgets('DeleteAccountDialog_ShouldDeleteNothing_WhenPasswordIsWrong', (
      tester,
    ) async {
      await openDelete(tester);

      await tester.enterText(find.byKey(const Key('delete-confirm')), 'nope');
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();

      expect(server.accounts, contains('rider@example.com'));
      expect(
        find.text('That does not match. Nothing was deleted.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('account-menu')),
        findsOneWidget,
      ); // still signed in
    });

    testWidgets('DeleteAccountDialog_ShouldDeleteNothing_WhenCancelled', (
      tester,
    ) async {
      await openDelete(tester);

      // The sheet has no Cancel: dragging it down is the cancel.
      await tester.drag(find.byType(BottomSheet), const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('confirm-delete-account')), findsNothing);

      expect(server.accounts, contains('rider@example.com'));
      expect(
        server.requests,
        isNot(contains('POST /api/v1/accounts/me/delete')),
      );
    });

    testWidgets('DeleteAccountDialog_ShouldDeleteAccount_WhenPasswordIsRight', (
      tester,
    ) async {
      await openDelete(tester);

      await tester.enterText(
        find.byKey(const Key('delete-confirm')),
        'Rider-pass-123',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();

      expect(server.accounts, isNot(contains('rider@example.com')));
      expect(find.byKey(const Key('account-menu')), findsNothing);
      expect(find.text('Sign in'), findsWidgets); // back at the sign-in screen
    });

    testWidgets('DeleteAccountDialog_ShouldConfirmWithEmail_WhenNoPassword', (
      tester,
    ) async {
      server.accounts.clear();
      server.signInBrowser(server.add('sso@example.com', password: ''));
      await openDelete(tester);

      expect(find.text('Type your email address to confirm'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('delete-confirm')),
        'wrong@example.com',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();
      expect(server.accounts, contains('sso@example.com'));

      // Let the "does not match" message go away before reaching for the button behind it.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await chooseDelete(tester);
      await tester.enterText(
        find.byKey(const Key('delete-confirm')),
        'sso@example.com',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();
      expect(server.accounts, isNot(contains('sso@example.com')));
    });

    testWidgets('DeleteAccountDialog_ShouldRefuseDeletion_WhenOnlyAdmin', (
      tester,
    ) async {
      server.accounts.clear();
      server.signInBrowser(
        server.add('boss@example.com', roles: ['admin', 'member']),
      );
      await openDelete(tester);

      await tester.enterText(
        find.byKey(const Key('delete-confirm')),
        'Rider-pass-123',
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('confirm-delete-account')));
      await tester.pumpAndSettle();

      expect(server.accounts, contains('boss@example.com'));
      expect(
        find.text('You are the only admin. Make someone else an admin first.'),
        findsOneWidget,
      );
    });
  });

  Map<String, Object?> bike(String id, {int due = 0}) => {
    'id': id,
    'name': 'Bike $id',
    'kind': 'road',
    'wheelCircumferenceMm': 2105,
    'initialDistanceM': 0.0,
    'isDefault': false,
    'serviceDueCount': due,
  };

  testWidgets('ProfileScreen_ShouldOpenBikesAndReturn_WhenMyBikesIsTapped', (
    tester,
  ) async {
    server.bikes.add(bike('bike-1'));
    await openProfile(tester);

    await tester.tap(find.byKey(const Key('profile-my-bikes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bike-bike-1')), findsOneWidget);

    // The Workshop is a destination, so it has no back arrow of its own: the system's back returns to the profile.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-my-bikes')), findsOneWidget);
    expect(find.byKey(const Key('profile-name')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldShowCountAndDueMarker_WhenABikeHasAJobDue', (
    tester,
  ) async {
    server.bikes.addAll([bike('bike-1'), bike('bike-2', due: 1)]);
    await openProfile(tester);

    expect(find.byKey(const Key('service-due')), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldShowNoMarker_WhenNoBikeNeedsService', (
    tester,
  ) async {
    server.bikes.add(bike('bike-1'));
    await openProfile(tester);

    expect(find.byKey(const Key('profile-my-bikes')), findsOneWidget);
    expect(find.byKey(const Key('service-due')), findsNothing);
  });

  testWidgets('BikeDetailScreen_ShouldOpen_WhenAnOldBikeLinkIsFollowed', (
    tester,
  ) async {
    server.bikes.add(bike('bike-1'));
    await openProfile(tester);

    await goTo(tester, '/bikes/bike-1');
    expect(find.text('Bike bike-1'), findsWidgets);
    expect(find.byKey(const Key('bike-actions')), findsOneWidget);
  });

  /// The title of the card a widget sits in: the design's sections are cards of their own.
  String cardTitleOf(WidgetTester tester, String key) => tester
      .widget<SectionCard>(
        find
            .ancestor(
              of: find.byKey(Key(key)),
              matching: find.byType(SectionCard),
            )
            .first,
      )
      .title;

  testWidgets(
    'ProfileScreen_ShouldKeepThePreferencesInTheirOwnCard_WhenOpened',
    (tester) async {
      await openProfile(tester, size: const Size(1000, 4000));

      // The kit's Preferences card holds the name and the year first, then how the app behaves.
      expect(cardTitleOf(tester, 'profile-name'), 'Preferences');
      expect(cardTitleOf(tester, 'profile-birth-year'), 'Preferences');
      expect(cardTitleOf(tester, 'profile-zone'), 'Preferences');
      expect(cardTitleOf(tester, 'profile-language'), 'Preferences');
      expect(cardTitleOf(tester, 'profile-units'), 'Preferences');
    },
  );

  testWidgets('SettingsScreen_ShouldSuggestEuropeZones_WhenUserTypesEu', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    // Typing "Eu" suggests the Europe zones and not the Americas; typing a zone in full narrows to it.
    await tester.tap(find.byKey(const Key('profile-zone')));
    await tester.enterText(find.byKey(const Key('profile-zone')), 'Eu');
    await tester.pumpAndSettle();
    expect(find.textContaining('Europe/'), findsWidgets);
    expect(find.textContaining('America/'), findsNothing);
    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));

    await tester.enterText(
      find.byKey(const Key('profile-zone')),
      'Europe/Rome',
    );
    await tester.pumpAndSettle();
    // The suggestion is the last match: the field itself also holds the text.
    await tester.tap(find.text('Europe/Rome').last);
    await tester.pumpAndSettle();

    // A pick saves at once.
    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
    expect(server.profiles['rider@example.com']!['timeZone'], 'Europe/Rome');
  });

  testWidgets(
    'SettingsScreen_ShouldKeepTheZoneUsable_WhenPhoneKeyboardIsOpen',
    (tester) async {
      // A phone: 360 wide, 640 high, with the on-screen keyboard taking the bottom 300.
      await openProfile(tester, size: const Size(360, 640));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);

      final zone = find.byKey(const Key('profile-zone'));
      await tester.ensureVisible(zone);
      await tester.tap(zone);
      await tester.enterText(zone, 'Eu');
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Europe/'), findsWidgets);
    },
  );

  testWidgets('SettingsScreen_ShouldNotSaveAnUnknownZone_WhenTypedAndLeft', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    await tester.enterText(
      find.byKey(const Key('profile-zone')),
      'Mars/Olympus',
    );
    await tester.pumpAndSettle();
    // Leaving the field puts back the zone the account shows.
    await tester.tap(find.byKey(const Key('profile-first-day')));
    await tester.pumpAndSettle();

    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));
    expect(find.text('Mars/Olympus'), findsNothing);
  });

  testWidgets('ProfileScreen_ShouldSaveTheFirstDay_WhenItIsChosen', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));
    expect(server.requests, isNot(contains('PUT /api/v1/accounts/me/profile')));

    await tester.tap(find.byKey(const Key('profile-first-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saturday').last);
    await tester.pumpAndSettle();

    // No Save pressed: the choice saved itself, and the athlete fields are untouched.
    expect(server.requests, contains('PUT /api/v1/accounts/me/profile'));
    final profile = server.profiles['rider@example.com']!;
    expect(profile['firstDayOfWeek'], 'saturday');
    expect(profile['displayName'], 'Ada');
  });

  testWidgets('ProfileScreen_ShouldSaySo_WhenAPreferenceCannotBeSaved', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));
    server.failing.add('/api/v1/accounts/me/profile');

    await tester.tap(find.byKey(const Key('profile-first-day')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saturday').last);
    await tester.pumpAndSettle();

    // The error sits under the card that made the choice, not under the athlete fields.
    expect(find.byKey(const Key('preferences-error')), findsOneWidget);
    expect(find.byKey(const Key('profile-error')), findsNothing);
  });

  testWidgets('ProfileScreen_ShouldDrawLanguageAndUnitsAsSegments_WhenOpened', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    // Both choices are one tap, never a menu.
    expect(
      tester.widget<SegmentedButton<String>>(
        find.byKey(const Key('profile-language')),
      ),
      isA<SegmentedButton<String>>(),
    );
    expect(
      tester.widget<SegmentedButton<Units>>(
        find.byKey(const Key('profile-units')),
      ),
      isA<SegmentedButton<Units>>(),
    );
  });

  testWidgets('ProfileScreen_ShouldPutTheWorkshopRowBeforeTheName_WhenOpened', (
    tester,
  ) async {
    await openProfile(tester);

    // The kit draws the Workshop row right under the header, before the preferences.
    expect(
      tester.getTopLeft(find.byKey(const Key('profile-my-bikes'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('profile-name'))).dy),
    );
    expect(find.byKey(const Key('profile-ftp')), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldShowTheWorkshopRowFirstAndKeepPrivacyInPrivacyAndSharing_WhenOpened',
    (tester) async {
      server.bikes.add(bike('bike-1'));
      await openProfile(tester, size: const Size(1000, 4000));

      // The Workshop is the first row of Profile, under the header; the privacy row is in Privacy & sharing.
      expect(find.byKey(const Key('profile-my-bikes')), findsOneWidget);
      expect(
        find.text('Every bike you ride and what it needs.'),
        findsOneWidget,
      );
      expect(cardTitleOf(tester, 'profile-ride-privacy'), 'Privacy & sharing');
    },
  );

  testWidgets(
    'ProfileScreen_ShouldKeepTwoTelemetrySwitchesInAccountAndData_WhenTheServerCollectsIt',
    (tester) async {
      server.telemetryEnabled = true;
      server.sentryDsn = 'https://key@example.invalid/1';
      await openProfile(tester, size: const Size(1000, 4000));

      // Crash reports and usage data stay two switches, in the Account & data card.
      expect(cardTitleOf(tester, 'telemetry-crash'), 'Account & data');
      expect(cardTitleOf(tester, 'telemetry-usage'), 'Account & data');
    },
  );

  testWidgets(
    'ProfileScreen_ShouldWithdrawWellbeingConsent_WhenTheRiderConfirms',
    (tester) async {
      server.wellbeingConsent = true;
      await openProfile(tester, size: const Size(1000, 4000));

      await tester.ensureVisible(
        find.byKey(const Key('profile-withdraw-consent')),
      );
      await tester.tap(find.byKey(const Key('profile-withdraw-consent')));
      await tester.pumpAndSettle();
      // Withdrawing is asked first, in the same words as on the Wellbeing page.
      expect(find.text('Withdraw wellbeing consent?'), findsOneWidget);
      expect(server.wellbeingConsent, isTrue);

      await tester.tap(find.byKey(const Key('wellbeing-withdraw-confirm')));
      await tester.pumpAndSettle();

      expect(server.wellbeingConsent, isFalse);
      expect(find.byKey(const Key('profile-withdraw-consent')), findsNothing);
    },
  );

  testWidgets(
    'ProfileScreen_ShouldShowTheClubSwitchesAndWhoLooked_WhenInAClub',
    (tester) async {
      await openProfile(tester, size: const Size(1000, 4000));

      expect(find.text('Club sharing'), findsOneWidget);
      expect(find.byKey(const Key('share-rides')), findsOneWidget);
      expect(find.byKey(const Key('share-wellbeing')), findsOneWidget);
      expect(find.text('Who looked'), findsOneWidget);
      expect(find.byKey(const Key('profile-withdraw-consent')), findsNothing);
    },
  );

  testWidgets('ProfileScreen_ShouldDrawEveryEmailChoiceAsASwitch_WhenOpened', (
    tester,
  ) async {
    await openProfile(tester, size: const Size(1000, 4000));

    for (final key in [
      'profile-email',
      'profile-email-account',
      'profile-email-training',
    ]) {
      expect(tester.widget<SwitchListTile>(find.byKey(Key(key))), isNotNull);
    }
    expect(find.byType(CheckboxListTile), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldDownloadFromAButton_WhenTheDataCardIsShown',
    (tester) async {
      await openProfile(tester, size: const Size(1000, 4000));

      // A quiet button under the sentence, not a settings row with a chevron.
      expect(
        find.widgetWithText(OutlinedButton, 'Download my data'),
        findsOneWidget,
      );
    },
  );

  for (final width in [390.0, 1300.0]) {
    testWidgets('ProfileScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      server.bikes.add(bike('bike-1', due: 1));
      await openProfile(tester, size: Size(width, 2400));

      // The segmented choices are the widest thing on the page, so they are laid out before the check.
      await tester.ensureVisible(find.byKey(const Key('profile-units')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
