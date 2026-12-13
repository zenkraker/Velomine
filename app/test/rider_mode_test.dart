import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/rider_mode.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/widgets/fact_grid.dart';
import 'package:velomine/features/profile/rider_mode_view_model.dart';
import 'package:velomine/features/rides/detail/effort_word.dart';
import 'package:velomine/features/rides/detail/series_chart.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// An account as `GET /accounts/me` returns it, with only the fields these tests care about set.
MeResponse me({String? riderMode, bool? supported = true}) => MeResponse(
  id: 'id-1',
  email: 'rider@example.com',
  displayName: 'Ada',
  roles: const ['member'],
  language: null,
  telemetryConsentRequired: false,
  telemetryCrash: false,
  telemetryUsage: false,
  units: 'metric',
  riderMode: riderMode,
  riderModeSupported: supported,
);

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  /// Signs in and returns the container, without an app on screen.
  Future<ProviderContainer> signedIn({String? mode}) async {
    rider = await server.add('rider@example.com', riderMode: mode);
    final session = server.session(tokenStore: await server.signedIn(rider));
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    container.listen(riderModeViewModelProvider, (_, _) {});
    return container;
  }

  group('situation', () {
    test(
      'RiderModeSituation_ShouldGiveJustRidingAndPrompt_WhenAccountNeverChose',
      () {
        final situation = RiderModeSituation.of(me());

        expect(situation.layout, RiderModeLayout.of(defaultRiderMode));
        expect(situation.prompt, isTrue);
        expect(situation.settings, isTrue);
        expect(situation.mode, isNull);
      },
    );

    test('RiderModeSituation_ShouldGiveFullLayoutAndNoPrompt_WhenServerDoesNotSupportModes', () {
      final situation = RiderModeSituation.of(me(supported: null));

      expect(situation.layout, RiderModeLayout.full);
      expect(situation.prompt, isFalse);
      expect(situation.settings, isFalse);
    });

    test(
      'RiderModeSituation_ShouldGiveFullLayoutAndNoPrompt_WhenMeIsNotLoaded',
      () {
        final situation = RiderModeSituation.of(null);

        expect(situation.layout, RiderModeLayout.full);
        expect(situation.prompt, isFalse);
        expect(situation.settings, isFalse);
      },
    );

    test(
      'RiderModeSituation_ShouldGiveFullLayoutAndNoPrompt_WhenSlugIsUnknown',
      () {
        final situation = RiderModeSituation.of(me(riderMode: 'racing'));

        expect(situation.layout, RiderModeLayout.full);
        expect(situation.prompt, isFalse);
        // The member still changes it from Settings, where nothing is marked.
        expect(situation.settings, isTrue);
        expect(situation.mode, isNull);
      },
    );

    test('RiderModeSituation_ShouldGiveTheChosenMode_WhenTheAccountHasOne', () {
      final situation = RiderModeSituation.of(me(riderMode: 'with_goals'));

      expect(situation.layout, RiderModeLayout.of(RiderMode.withGoals));
      expect(situation.prompt, isFalse);
      expect(situation.mode, RiderMode.withGoals);
    });
  });

  group('view model', () {
    test('RiderModeViewModel_ShouldKeepOldMode_WhenSaveFails', () async {
      final container = await signedIn(mode: 'training');
      server.client.unreachable = true;

      final saved = await container
          .read(riderModeViewModelProvider.notifier)
          .choose(RiderMode.justRiding);

      expect(saved, isFalse);
      expect(
        container.read(sessionViewModelProvider).me?.riderMode,
        'training',
      );
      expect(container.read(riderModeViewModelProvider).save.failed, isTrue);
    });

    test('RiderModeViewModel_ShouldStartEmpty_WhenAnotherMemberSignsInAfterSignOut', () async {
      final container = await signedIn();
      container.read(riderModeViewModelProvider.notifier).promptShown();
      expect(container.read(riderModeViewModelProvider).promptHandled, isTrue);

      await container.read(sessionProvider).signOut();
      final other = await server.add('other@example.com', riderMode: null);
      await container.read(sessionProvider).signIn(other.email, other.password);

      expect(container.read(riderModeViewModelProvider).promptHandled, isFalse);
      expect(container.read(riderModeViewModelProvider).save.idle, isTrue);
    });

    test(
      'RiderModeViewModel_ShouldSkipDismissSave_WhenModeWasChosenMeanwhile',
      () async {
        final container = await signedIn();
        await container
            .read(riderModeViewModelProvider.notifier)
            .choose(RiderMode.withGoals);
        server.client.requests.clear();

        // The dismissal's save runs after the member chose: it must not write just riding over it.
        final saved = await container
            .read(riderModeViewModelProvider.notifier)
            .choose(defaultRiderMode, onlyIfUnset: true);

        expect(saved, isTrue);
        expect(server.client.requests, isEmpty);
        expect(
          container.read(sessionViewModelProvider).me?.riderMode,
          'with_goals',
        );
      },
    );
  });

  group('prompt', () {
    /// A registered account has no mode until it chooses, which is what the first sign-in sees.
    Future<void> start(WidgetTester tester, {String? mode}) async {
      rider = await tester.given(
        () => server.add('rider@example.com', riderMode: mode),
      );
      await startApp(tester, server, as: rider);
      await goTo(tester, '/home/activities');
    }

    Future<String?> savedMode(WidgetTester tester) => tester.given(
      () async =>
          (await AccountsApi(await server.as(rider)).getMe())!.riderMode,
    );

    bool savedMarkVisible(WidgetTester tester) =>
        ProviderScope.containerOf(tester.element(find.byType(Scaffold).first))
            .read(savedMarkViewModelProvider);

    testWidgets('RiderModePrompt_ShouldAskOnce_WhenAccountJustRegistered', (
      tester,
    ) async {
      await start(tester);

      expect(find.byKey(const Key('rider-mode-prompt')), findsOneWidget);
      expect(find.byKey(const Key('rider-mode-just_riding')), findsOneWidget);
      expect(find.byKey(const Key('rider-mode-with_goals')), findsOneWidget);
      expect(find.byKey(const Key('rider-mode-training')), findsOneWidget);

      // It stays open until the member answers, and asking again changes nothing.
      await settle(tester);
      expect(find.byKey(const Key('rider-mode-prompt')), findsOneWidget);
    });

    testWidgets(
      'RiderModePrompt_ShouldNotAsk_WhenModeWasChosenOnAnotherDevice',
      (tester) async {
        await start(tester, mode: 'training');

        expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
      },
    );

    testWidgets('RiderModePrompt_ShouldShowSavedMark_WhenModeIsChosen', (
      tester,
    ) async {
      await start(tester);

      await tester.tap(find.byKey(const Key('rider-mode-training')));
      await settle(tester);

      expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
      expect(savedMarkVisible(tester), isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(savedMarkVisible(tester), isFalse);
    });

    testWidgets('RiderModePrompt_ShouldHideSavedMark_WhenChoiceFails', (
      tester,
    ) async {
      await start(tester);
      server.client.unreachable = true;

      await tester.tap(find.byKey(const Key('rider-mode-training')));
      await settle(tester);

      expect(find.byKey(const Key('rider-mode-prompt')), findsOneWidget);
      expect(savedMarkVisible(tester), isFalse);
    });

    testWidgets(
      'RiderModePrompt_ShouldSaveJustRiding_WhenDecideLaterIsTapped',
      (tester) async {
        await start(tester);

        await tester.tap(find.byKey(const Key('rider-mode-later')));
        await settle(tester);

        expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
        expect(await savedMode(tester), 'just_riding');
      },
    );

    testWidgets('RiderModePrompt_ShouldSaveJustRiding_WhenSheetIsDismissed', (
      tester,
    ) async {
      await start(tester);

      // A tap outside the sheet closes it at once.
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);

      expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
      expect(await savedMode(tester), 'just_riding');
    });

    testWidgets(
      'RiderModePrompt_ShouldKeepSheetOpenWithError_WhenDecideLaterFails',
      (tester) async {
        await start(tester);
        server.client.unreachable = true;

        await tester.tap(find.byKey(const Key('rider-mode-later')));
        await settle(tester);

        expect(find.byKey(const Key('rider-mode-prompt')), findsOneWidget);
        expect(find.byKey(const Key('rider-mode-error')), findsOneWidget);
        expect(await savedMode(tester), isNull);

        // Saying it again once the server is back works.
        server.client.unreachable = false;
        await tester.tap(find.byKey(const Key('rider-mode-later')));
        await settle(tester);
        expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
        expect(await savedMode(tester), 'just_riding');
      },
    );

    testWidgets(
      'RiderModePrompt_ShouldNotReopenThisSession_WhenDismissSaveFails',
      (tester) async {
        await start(tester);
        server.client.unreachable = true;

        await tester.tapAt(const Offset(20, 20));
        await settle(tester);

        // Closed at once; the failed save is invisible and the question stays away for this session.
        expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
        await goTo(tester, '/home/activities');
        expect(find.byKey(const Key('rider-mode-prompt')), findsNothing);
        expect(await savedMode(tester), isNull);

        // The next app start asks again, because the account still has no mode.
        server.client.unreachable = false;
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        await startApp(tester, server, as: rider);
        expect(find.byKey(const Key('rider-mode-prompt')), findsOneWidget);
      },
    );
  });

  group('sheet', () {
    /// A wide window, so the account menu is in the rail, and an account that already chose.
    Future<void> openFromSettings(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      rider = await tester.given(() => server.add('rider@example.com'));
      await startApp(tester, server, as: rider);
      await goTo(tester, '/condition');
      await tapAndSettle(tester, find.byKey(const Key('profile-rider-mode')));
    }

    Future<String?> savedMode(WidgetTester tester) => tester.given(
      () async =>
          (await AccountsApi(await server.as(rider)).getMe())!.riderMode,
    );

    testWidgets('ProfileScreen_ShouldMarkCurrentMode_WhenSheetOpens', (
      tester,
    ) async {
      await openFromSettings(tester);

      expect(
        find.descendant(
          of: find.byKey(const Key('rider-mode-training')),
          matching: find.byKey(const Key('rider-mode-selected')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('rider-mode-just_riding')),
          matching: find.byKey(const Key('rider-mode-selected')),
        ),
        findsNothing,
      );
    });

    testWidgets('RiderModeSheet_ShouldShowInlineError_WhenSaveFails', (
      tester,
    ) async {
      await openFromSettings(tester);
      server.client.unreachable = true;

      await tester.tap(find.byKey(const Key('rider-mode-with_goals')));
      await settle(tester);

      expect(find.byKey(const Key('rider-mode-error')), findsOneWidget);
      // The sheet stays open on the mode the account still holds.
      expect(await savedMode(tester), 'training');
    });

    testWidgets(
      'RiderModeSheet_ShouldNotShowOldError_WhenReopenedAfterFailedSave',
      (tester) async {
        await openFromSettings(tester);
        server.client.unreachable = true;

        await tester.tap(find.byKey(const Key('rider-mode-with_goals')));
        await settle(tester);
        expect(find.byKey(const Key('rider-mode-error')), findsOneWidget);

        // Closing and opening it again starts clean: the old failure is not shown as if it just happened.
        Navigator.of(tester.element(find.byKey(const Key('rider-mode-later'))))
            .pop();
        await settle(tester);
        await tester.tap(find.byKey(const Key('profile-rider-mode')));
        await settle(tester);

        expect(find.byKey(const Key('rider-mode-error')), findsNothing);
      },
    );
  });

  group('effort', () {
    List<ZoneTime> zones(List<(int, double)> seconds) => [
      for (final (zone, s) in seconds)
        ZoneTime(zone: zone, from: 0, to: null, seconds: s),
    ];

    test('EffortWord_ShouldBeEasy_WhenMostTimeIsInZonesOneToThree', () {
      expect(
        effortWord(zones([(1, 600), (2, 1200), (3, 900), (4, 300), (5, 60)])),
        EffortWord.easy,
      );
    });

    test('EffortWord_ShouldBeHard_WhenTieBetweenModerateAndHard', () {
      expect(effortWord(zones([(4, 500), (5, 500)])), EffortWord.hard);
    });

    test('EffortWord_ShouldBeNull_WhenNoZones', () {
      expect(effortWord(const []), isNull);
    });
  });

  group('home', () {
    /// Home as the member opens it, in [mode], with this week's ride.
    Future<void> openHome(
      WidgetTester tester, {
      String mode = 'training',
    }) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      rider = await tester.given(() async {
        final account = await server.add('rider@example.com', riderMode: mode);
        await server.upload(
          account,
          file: gpxRide(
            start: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
          ),
        );
        return account;
      });
      await startApp(tester, server, as: rider);
    }

    testWidgets('HomeScreen_ShouldShowTheSameCards_WhenTheRiderModeChanges', (
      tester,
    ) async {
      await openHome(tester, mode: 'just_riding');

      // Home answers one question in every mode: the analysis lives on the Progress pages.
      for (final key in [
        'home-latest',
        'home-week',
        'home-readiness',
        'home-next-event',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('more-details')), findsNothing);
      expect(find.byKey(const Key('rider-card')), findsNothing);
      expect(find.byKey(const Key('intensity-card')), findsNothing);
      expect(find.byKey(const Key('wellbeing-card')), findsNothing);
    });

    testWidgets('HomeScreen_ShouldNotAskForTheAnalysis_WhenHomeOpens', (
      tester,
    ) async {
      await openHome(tester);

      // The analysis cards are not on Home, so they are not fetched either.
      expect(
        server.client.requests,
        isNot(contains('GET /api/v1/analytics/rider-card')),
      );
      expect(
        server.client.requests,
        isNot(contains('GET /api/v1/analytics/power-curve')),
      );
    });
  });

  /// A rider in [mode] with an FTP of 250 W and a maximum of 185 bpm, and one ride of an hour and a half at 190 W:
  /// at 120 bpm (65 % of the maximum, an easy zone) unless [heartRate] is false. Its id.
  Future<String> rideIn(
    WidgetTester tester, {
    required String mode,
    bool heartRate = true,
  }) => tester.given(() async {
    rider = await server.add('rider@example.com', riderMode: mode);
    final accounts = AccountsApi(await server.as(rider));
    await accounts.setFtp(SetFtpRequest(ftpW: 250));
    await accounts.setHeartRate('max', SetHeartRateRequest(bpm: 185));
    return (await server.upload(
      rider,
      file: gpxRide(
        seconds: 5401,
        climb: 0.1,
        power: (_) => 190,
        heartRate: heartRate ? (_) => 120 : null,
      ),
    )).id;
  });

  group('activity detail', () {
    Future<void> openRide(
      WidgetTester tester, {
      required String mode,
      bool heartRate = true,
    }) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final id = await rideIn(tester, mode: mode, heartRate: heartRate);
      await startApp(tester, server, as: rider);
      await goTo(tester, '/rides/$id');
    }

    testWidgets(
      'RideDetailScreen_ShouldFoldTheLoadUnderAnEffortWord_WhenModeIsJustRiding',
      (tester) async {
        await openRide(tester, mode: 'just_riding');

        expect(find.byKey(const Key('ride-effort')), findsOneWidget);
        expect(find.text('mostly easy'), findsOneWidget);
        expect(
          find.byKey(const Key('stat-average-heart-rate')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('stat-distance')), findsOneWidget);
        expect(find.byKey(const Key('stat-tss')), findsNothing);
        expect(find.byKey(const Key('stat-normalized-power')), findsNothing);
        expect(find.byKey(const Key('zones')), findsNothing);
        expect(find.byType(SeriesChart), findsNothing);

        await tester.ensureVisible(find.byKey(const Key('more-details')));
        await settle(tester);
        await tapAndSettle(tester, find.byKey(const Key('more-details')));

        expect(find.byKey(const Key('stat-tss')), findsOneWidget);
        expect(find.byKey(const Key('stat-normalized-power')), findsOneWidget);
        expect(find.byKey(const Key('zones')), findsOneWidget);
        expect(find.byType(SeriesChart), findsWidgets);

        // Editing and deleting stay in the simple mode.
        await tester.ensureVisible(find.byKey(const Key('ride-actions')));
        await settle(tester);
        await tapAndSettle(tester, find.byKey(const Key('ride-actions')));
        expect(find.byKey(const Key('edit-ride-text')), findsOneWidget);
        expect(find.byKey(const Key('delete')), findsOneWidget);
      },
    );

    testWidgets(
      'RideDetailScreen_ShouldNotShowEmptyHeartRate_WhenRideHasNone',
      (tester) async {
        await openRide(tester, mode: 'just_riding', heartRate: false);

        // No heart rate is no effort word and no heart-rate tile, not "easy" by default.
        expect(find.byKey(const Key('ride-effort')), findsNothing);
        expect(find.byKey(const Key('stat-average-heart-rate')), findsNothing);
        expect(find.byKey(const Key('zones')), findsNothing);
      },
    );

    testWidgets(
      'RideDetailScreen_ShouldShowZonesAndMainCharts_WhenModeIsWithGoals',
      (tester) async {
        await openRide(tester, mode: 'with_goals');

        // This mode keeps the main charts (elevation, speed and heart rate) and folds the power analysis; the zones
        // are technical, so they wait behind Show all details with the rest.
        expect(find.byKey(const Key('zones')), findsNothing);
        expect(
          find.byKey(const Key('stat-average-heart-rate')),
          findsOneWidget,
        );
        expect(find.byType(SeriesChart), findsNWidgets(3));
        expect(find.byKey(const Key('more-details')), findsOneWidget);
        expect(find.byKey(const Key('stat-tss')), findsNothing);

        await tester.ensureVisible(find.byKey(const Key('more-details')));
        await settle(tester);
        await tapAndSettle(tester, find.byKey(const Key('more-details')));

        expect(find.byKey(const Key('zones')), findsOneWidget);
        expect(find.text('Heart rate zones'), findsWidgets);
      },
    );

    testWidgets(
      'RideDetailScreen_ShouldFoldOnlyTheTechnicalParts_WhenModeIsTraining',
      (tester) async {
        await openRide(tester, mode: 'training');

        // Training folds the analysis of nothing else and guesses no effort word: every plain number is on the page,
        // and the technical ones (zones, TRIMP) wait behind Show all details like in every mode.
        expect(find.byKey(const Key('ride-effort')), findsNothing);
        expect(find.byKey(const Key('stat-tss')), findsOneWidget);
        expect(find.byKey(const Key('stat-trimp')), findsNothing);
        expect(find.byKey(const Key('zones')), findsNothing);
        expect(find.byType(SeriesChart), findsWidgets);

        await tester.ensureVisible(find.byKey(const Key('more-details')));
        await settle(tester);
        await tapAndSettle(tester, find.byKey(const Key('more-details')));

        expect(find.byKey(const Key('stat-trimp')), findsOneWidget);
        expect(find.byKey(const Key('zones')), findsOneWidget);
      },
    );
  });

  group('activities list', () {
    Finder card(String id) => find.byKey(Key('ride-$id'));

    int facts(WidgetTester tester, String id) => tester
        .widget<FactGrid>(
          find.descendant(of: card(id), matching: find.byType(FactGrid)),
        )
        .facts
        .length;

    Future<String> openRides(WidgetTester tester, String mode) async {
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final id = await rideIn(tester, mode: mode);
      await startApp(tester, server, as: rider);
      await goTo(tester, '/home/activities');
      return id;
    }

    testWidgets(
      'RideCard_ShouldShowOnlyDistanceAndTime_WhenLayoutIsJustRiding',
      (tester) async {
        final id = await openRides(tester, 'just_riding');

        expect(facts(tester, id), 2);
        expect(
          find.descendant(of: card(id), matching: find.text('120 bpm')),
          findsNothing,
        );
      },
    );

    testWidgets('RideCard_ShouldAddHeartRate_WhenLayoutIsWithGoals', (
      tester,
    ) async {
      final id = await openRides(tester, 'with_goals');

      expect(facts(tester, id), 3);
      expect(
        find.descendant(of: card(id), matching: find.text('120 bpm')),
        findsOneWidget,
      );
    });

    testWidgets('RideCard_ShouldRebuildWithoutReload_WhenModeChanges', (
      tester,
    ) async {
      final id = await rideIn(tester, mode: 'just_riding');
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final session = server.session(
        tokenStore: (await tester.runAsync(() => server.signedIn(rider)))!,
      );
      await startApp(tester, server, session: session);
      await goTo(tester, '/home/activities');
      expect(
        find.descendant(of: card(id), matching: find.text('120 bpm')),
        findsNothing,
      );
      int listed() =>
          server.client.requests.where((r) => r == 'GET /api/v1/rides').length;
      final before = listed();

      // The account changes its mode elsewhere: /me is read again, the cards follow, the rides are not reloaded.
      await tester.given(
        () async =>
            AccountsApi(await server.as(rider))
                .setMyRiderMode(SetMyRiderModeRequest(riderMode: 'training')),
      );
      final refreshed = session.refreshMe();
      await settle(tester);
      await refreshed;

      expect(
        find.descendant(of: card(id), matching: find.text('120 bpm')),
        findsOneWidget,
      );
      expect(listed(), before);
    });
  });
}
