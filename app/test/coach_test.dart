import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/badge.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount coach;
  late TestAccount athlete;
  useRealServer((found) => server = found);

  const weekdays = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  // The athlete's clock is UTC; the API's dates are plain days.
  DateTime after(int days) {
    final now = DateTime.now().toUtc();
    return DateTime(now.year, now.month, now.day + days);
  }

  String day(DateTime date) => date.toIso8601String().substring(0, 10);

  // The club's owner is its coach: an owner or a coach sees what the members share with coaches.
  setUp(() async {
    coach = await server.add('coach@example.com', name: 'Owner Rina');
    athlete = await server.add('athlete@example.com', name: 'Athlete Luca');
    await server.club(coach, members: [athlete]);
  });

  /// What the athlete shares with the club's coaches; the rest stays theirs.
  Future<void> share(
    WidgetTester tester, {
    bool rides = false,
    bool analytics = false,
    bool routes = false,
    bool wellbeing = false,
  }) => tester.given(() async {
    String to(bool shared) => shared ? 'coaches' : 'none';
    final api = await server.as(athlete);
    if (wellbeing) {
      await WellbeingApi(api)
          .giveWellbeingConsent(WellbeingConsentRequest(accepted: true));
    }
    await SharingApi(api).updateSharing(
      UpdateSharingRequest(
        rides: to(rides),
        analytics: to(analytics),
        routes: to(routes),
        wellbeing: to(wellbeing),
      ),
    );
  });

  /// One ride of the athlete's, an hour ago with power, [minutes] long; its id.
  Future<String> ride(WidgetTester tester, {int minutes = 10}) => tester.given(
    () async => (await server.upload(
      athlete,
      file: gpxRide(
        start: DateTime.now().toUtc().subtract(const Duration(hours: 2)),
        seconds: minutes * 60 + 1,
        power: (_) => 190,
        heartRate: (_) => 150,
      ),
    )).id,
  );

  /// Today's check-in and a felt effort of 7 with a note on [rideId], from an athlete who agreed to keep them.
  Future<void> feelings(WidgetTester tester, String rideId) =>
      tester.given(() async {
        final api = await server.as(athlete);
        await WellbeingApi(api).saveCheckIn(
          SaveCheckInRequest(
            fatigue: 4,
            soreness: 2,
            mood: 4,
            stress: 2,
            motivation: 5,
          ),
        );
        await RidesApi(api).wellbeingSaveRideFeel(
          rideId,
          SaveRideFeelRequest(
            rpe: 7,
            notes: const Optional.present('A private note'),
          ),
        );
      });

  /// The coach's Athletes page, from the club.
  Future<void> openAthletes(WidgetTester tester, {double width = 1000}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: coach);
    await goTo(tester, '/club');
    await tester.ensureVisible(find.byKey(const Key('open-athletes')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('open-athletes')));
  }

  Future<void> openAthlete(WidgetTester tester, {double width = 1000}) async {
    await openAthletes(tester, width: width);
    await tapAndSettle(tester, find.byKey(Key('athlete-${athlete.id}')));
  }

  Future<void> openRide(WidgetTester tester, String id) async {
    await tester.ensureVisible(find.byKey(Key('coach-ride-$id')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(Key('coach-ride-$id')));
  }

  testWidgets('ProfileScreen_ShouldSaveSharing_WhenChosen', (tester) async {
    await startApp(tester, server, as: athlete);
    await goTo(tester, '/profile');

    await tester.ensureVisible(find.byKey(const Key('share-rides')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('share-rides')));
    // Sharing with a coach is told before it happens, so the rider agrees first.
    await tapAndSettle(tester, find.byKey(const Key('share-rides-confirm')));

    // The training comes with the rides; the route stays a choice of its own.
    final sharing = await tester.given(
      () async => (await SharingApi(await server.as(athlete)).getSharing())!,
    );
    expect(sharing.rides, 'coaches');
    expect(sharing.analytics, 'coaches');
    expect(sharing.routes, 'none');
  });

  testWidgets('CoachAthletesScreen_ShouldShowOnlySharedData_WhenOpened', (
    tester,
  ) async {
    // Wellbeing alone: the athlete is listed, but without training load. Sharing rides would bring the training
    // with it (DataTypes.GrantedBy), so it is not the case to check here.
    await ride(tester);
    await share(tester, wellbeing: true);
    await openAthletes(tester);

    final card = find.byKey(Key('athlete-${athlete.id}'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.textContaining('Effort score')),
      findsNothing,
    );

    // Training only: no ride date on the roster, but the load is there.
    await share(tester, analytics: true);
    // The Athletes page carries "Club" as its caption, so the destination is found by its key.
    await tapAndSettle(tester, find.byKey(const Key('rail-club')));
    await tapAndSettle(tester, find.byKey(const Key('open-athletes')));

    expect(
      find.descendant(of: card, matching: find.textContaining('Effort score')),
      findsWidgets,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('Last activity')),
      findsNothing,
    );
  });

  testWidgets('CoachAthletesScreen_ShouldRespectSharedRoutes_WhenOpened', (
    tester,
  ) async {
    final id = await ride(tester);
    await share(tester, rides: true, analytics: true);
    await openAthlete(tester);
    await openRide(tester, id);

    expect(find.byKey(const Key('coach-ride-not-found')), findsNothing);
    expect(find.byKey(const Key('route-not-shared')), findsOneWidget);
    expect(find.byKey(const Key('coach-ride-numbers')), findsOneWidget);

    // The athlete shares routes too: the same ride now has its map.
    await share(tester, rides: true, analytics: true, routes: true);
    await tapAndSettle(tester, find.byType(BackButton));
    await openRide(tester, id);

    expect(find.byKey(const Key('route-map')), findsOneWidget);
    expect(find.byKey(const Key('route-not-shared')), findsNothing);
  });

  testWidgets(
    'CoachAthleteScreen_ShouldShowScoresAndRpeButNotNotesOrReadiness_WhenWellbeingIsShared',
    (tester) async {
      await share(tester, analytics: true, wellbeing: true);
      await feelings(tester, await ride(tester));
      await openAthlete(tester);

      final card = find.byKey(const Key('coach-wellbeing'));
      for (final head in ['Day', 'Fatigue', 'Soreness', 'Mood', 'RPE']) {
        expect(
          find.descendant(of: card, matching: find.text(head)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: card, matching: find.textContaining('RPE 7/10')),
        findsOneWidget,
      );
      // The member's notes and their readiness never reach a coach.
      expect(find.textContaining('A private note'), findsNothing);
      expect(find.byKey(const Key('readiness-card')), findsNothing);
      expect(find.byKey(const Key('readiness-score')), findsNothing);
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldSayTheRiderSetTheirCriticalPower_WhenTheyHaveSetIt',
    (tester) async {
      await share(tester, analytics: true);
      await tester.given(
        () async => AccountsApi(await server.as(athlete)).setCriticalPower(
          SetCriticalPowerRequest(criticalPowerW: 262, wPrimeJ: 24500),
        ),
      );
      await openAthlete(tester);

      // 24500 J is shown as 24.5 kJ; the day is the one they set it, today.
      final card = find.byKey(const Key('critical-power-card'));
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('262', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.textContaining('W′ 24.5 kJ', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SourceNote>(find.byKey(const Key('critical-power-source')))
            .text,
        startsWith('Set by the rider on '),
      );
      // A coach reads it: no way to change it.
      expect(
        find.byKey(const Key('power-change-Critical power')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'CoachAthletesScreen_ShouldReturnToTheClub_WhenTheSystemBackIsPressed',
    (tester) async {
      await share(tester, rides: true);
      await openAthletes(tester);
      expect(find.byKey(const Key('open-athletes')), findsNothing);

      await tester.binding.handlePopRoute();
      await settle(tester);

      // Back goes to the club, not out of the app.
      expect(find.byKey(const Key('open-athletes')), findsOneWidget);
    },
  );

  testWidgets(
    'CoachAthletesScreen_ShouldCountActiveTraineesAndOpenOne_WhenTheWindowIsWide',
    (tester) async {
      await share(tester, rides: true);
      await openAthletes(tester);

      expect(find.byKey(const Key('athletes-active')), findsOneWidget);
      expect(find.text('Trainee roster'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(Key('athlete-open-${athlete.id}')));

      expect(find.byKey(Key('athlete-open-${athlete.id}')), findsNothing);
    },
  );

  testWidgets(
    'CoachAthletesScreen_ShouldBadgeWhatEachAthleteShares_WhenTheAthleteHasRides',
    (tester) async {
      await ride(tester);
      await share(tester, rides: true, analytics: true);
      await openAthletes(tester);

      // The sharing is a badge beside the name even when the line already says the last ride.
      final card = find.byKey(Key('athlete-${athlete.id}'));
      expect(
        find.descendant(of: card, matching: find.text('Activities')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Training')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Wellbeing')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldBadgeWhatIsSharedUnderTheName_WhenOpened',
    (tester) async {
      await share(
        tester,
        rides: true,
        analytics: true,
        routes: true,
        wellbeing: true,
      );
      await openAthlete(tester);

      // The share chips sit under the name in the design's order: rides, training, wellbeing, routes.
      final labels = tester
          .widgetList<AppBadge>(find.byType(AppBadge))
          .map((badge) => badge.label)
          .toList();
      expect(
        labels,
        containsAllInOrder(['Activities', 'Training', 'Wellbeing', 'Routes']),
      );
    },
  );

  testWidgets('CoachRideScreen_ShouldShowTheMapAndTheNumbersOnly_WhenShared', (
    tester,
  ) async {
    final id = await ride(tester);
    await share(tester, rides: true, routes: true);
    await openAthlete(tester);
    await openRide(tester, id);

    // The design's page draws the map and the Numbers card: no lap table and no chart per stream.
    final numbers = find.byKey(const Key('coach-ride-numbers'));
    expect(find.byKey(const Key('route-map')), findsOneWidget);
    expect(
      find.descendant(of: numbers, matching: find.text('Distance')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('chart-power')), findsNothing);
    expect(find.byKey(const Key('chart-heart-rate')), findsNothing);
  });

  testWidgets('CoachRideScreen_ShouldNameTheRideAndTheAthlete_WhenShared', (
    tester,
  ) async {
    final id = await ride(tester);
    await tester.given(() async {
      final rides = RidesApi(await server.as(athlete));
      await rides.setRideDetails(
        id,
        SetRideDetailsRequest(
          title: const Optional.present('Sunday long activity'),
          version: Optional.present((await rides.getRide(id))!.version),
        ),
      );
    });
    await share(tester, rides: true);
    await openAthlete(tester);
    await openRide(tester, id);

    // The ride's name is the title, the athlete the caption above it.
    expect(find.text('Sunday long activity'), findsOneWidget);
    expect(find.text('Athlete Luca'), findsWidgets);
  });

  testWidgets('CoachAthletesScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await share(tester, rides: true, analytics: true, wellbeing: true);
    await openAthletes(tester, width: 390);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(Key('athlete-${athlete.id}')), findsOneWidget);
      // The name keeps the row's width: the share badges sit under it and do not push it into a column.
      expect(tester.getSize(find.text('Athlete Luca')).height, lessThan(24));
    });
  });

  testWidgets('CoachRideScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    final id = await ride(tester);
    await share(tester, rides: true, analytics: true, routes: true);
    await openAthlete(tester, width: 390);
    await openRide(tester, id);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('coach-ride-numbers')), findsOneWidget);
    });
  });

  /// The athlete's plan this week, which starts today: today rode 64 minutes of its hour, the day after tomorrow is
  /// 75 minutes of "Strong and steady", and four days on an hour was skipped for [skipReason]. Rides are shared, and
  /// wellbeing only when [wellbeing].
  Future<void> plan(
    WidgetTester tester, {
    String skipReason = 'ill',
    bool wellbeing = false,
  }) async {
    await share(tester, rides: true, wellbeing: wellbeing);
    await tester.given(() async {
      await AccountsApi(await server.as(athlete)).updateProfile(
        UpdateProfileRequest(
          displayName: athlete.name,
          ftpW: null,
          weightKg: null,
          birthYear: null,
          timeZone: 'UTC',
          firstDayOfWeek: weekdays[after(0).weekday - 1],
        ),
      );
      await server.startTraining(
        athlete,
        days: [
          for (final d in [0, 2, 4]) weekdays[after(d).weekday - 1],
        ],
      );
    });
    // After the plan: a ride already done today leaves today out of a new plan.
    final rode = await ride(tester, minutes: 64);
    await tester.given(() async {
      String session(int days, String set) =>
          'update training.sessions set $set '
          "where local_date = '${day(after(days))}' and user_id = '${athlete.id}'";
      await server.sql(
        session(0, "state = 'done', minutes = 60, ride_id = '$rode'"),
      );
      await server.sql(
        session(
          2,
          "recipe = 'R05', minutes = 75, block_percents = '{62,91,48,48}'",
        ),
      );
      await server.sql(
        session(
          4,
          "state = 'skipped', skip_reason = '$skipReason', minutes = 60",
        ),
      );
    });
  }

  /// The card of the session [days] from today.
  Finder session(int days) =>
      find.byKey(Key('coach-session-${day(after(days))}'));

  Finder inSession(int days, Finder matching) =>
      find.descendant(of: session(days), matching: matching);

  testWidgets(
    'CoachAthleteScreen_ShouldShowThisWeeksSessions_WhenRidesAreShared',
    (tester) async {
      await plan(tester);
      await openAthlete(tester);

      expect(find.byKey(const Key('coach-sessions')), findsOneWidget);
      expect(find.text("This week's sessions"), findsOneWidget);
      // Today's hour was ridden in 64 minutes: planned beside done is the time, in the ridden ride's own words.
      expect(inSession(0, find.textContaining('Done')), findsOneWidget);
      expect(inSession(0, find.text('1 h')), findsOneWidget);
      // The day after tomorrow is 75 minutes of Strong and steady, still to ride.
      expect(inSession(2, find.text('Strong and steady')), findsOneWidget);
      expect(inSession(2, find.text('1 h 15')), findsOneWidget);
      // The reason was withheld (the illness case without the wellbeing grant): the day reads "Skipped" once, in its
      // caption, and keeps its length like every other day.
      expect(inSession(4, find.textContaining('Skipped')), findsOneWidget);
      expect(inSession(4, find.text('1 h')), findsOneWidget);
      // The score stays with the rider: nothing of the effort is on a session.
      expect(find.textContaining('RPE'), findsNothing);
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldShowTheWeekAgainstThePlan_WhenTheAthleteIsOnAuto',
    (tester) async {
      await plan(tester);
      await openAthlete(tester);

      // 64 minutes ridden of the plan's 3 h 15 (60 + 75 minutes; the skipped hour is not asked), 1 of 2 rides.
      final values = find.byKey(const Key('coach-values'));
      expect(values, findsOneWidget);
      expect(
        find.descendant(of: values, matching: find.text('set by the plan')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: values,
          matching: find.textContaining('1 of 2 rides'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: values,
          matching: find.textContaining('1 h 04 of 2 h 15'),
        ),
        findsOneWidget,
      );
    },
  );

  /// A short ride the athlete took outside the plan, after the planned one: the rider's own values count it, the week
  /// against the plan does not.
  Future<void> unplannedRide(WidgetTester tester) => tester.given(() async {
    await server.upload(
      athlete,
      file: gpxRide(
        start: DateTime.now().toUtc().subtract(const Duration(minutes: 50)),
        seconds: 20 * 60 + 1,
        power: (_) => 150,
        heartRate: (_) => 130,
      ),
    );
    // Both rides are read, so a count of every ride this week would say 2.
    final rides = (await RidesApi(await server.as(athlete)).listRides())!.rides;
    expect(rides.where((ride) => ride.status == 'ready'), hasLength(2));
  });

  testWidgets(
    'TrainingScreen_ShouldShowTheSameWeekAsTheCoach_WhenTheAthleteRodeOutsideThePlan',
    (tester) async {
      await plan(tester);
      await unplannedRide(tester);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: athlete);
      await goTo(tester, '/training');

      // The coach reads "1 h 04 of 2 h 15" and "1 of 2 rides" above: the 20 minutes outside the plan are not counted.
      final values = find.byKey(const Key('training-values'));
      expect(
        find.descendant(
          of: values,
          matching: find.textContaining('1 h 04 of 2 h 15'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: values,
          matching: find.textContaining('1 of 2 rides'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'HomeScreen_ShouldShowTheSameWeekAsTheCoach_WhenTheAthleteRodeOutsideThePlan',
    (tester) async {
      await plan(tester);
      await unplannedRide(tester);
      tester.view.physicalSize = const Size(1000, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: athlete);
      await goTo(tester, '/home');

      final week = find.byKey(const Key('home-week'));
      expect(
        find.descendant(
          of: week,
          matching: find.textContaining('1 h 04 min', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: week,
          matching: find.textContaining('of 2 h 15 min', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: week,
          matching: find.textContaining('1 of 2 rides'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldShowTheKpiStripAndTheValues_WhenTheAthleteHasGoalsAnEventAndValues',
    (tester) async {
      // The goals, the event the plan is built for and a yearly value, before the plan is made.
      await share(tester, rides: true);
      await tester.given(() async {
        final api = await server.as(athlete);
        await TrainingApi(api)
            .addLongTermGoal(AddLongTermGoalRequest(kind: 'fitter'));
        await TrainingApi(api).addEvent(
          EventRequest(
            name: 'Granfondo Bergamo',
            date: after(36),
            prepare: const Optional.present(true),
          ),
        );
        await AnalyticsApi(api).createGoal(
          CreateGoalRequest(period: 'year', metric: 'distance', target: 5e6),
        );
      });
      await plan(tester);
      await openAthlete(tester);

      // The tiles and the values card the athlete's Training page draws, with nothing to change.
      final strip = find.byKey(const Key('coach-kpi'));
      expect(strip, findsOneWidget);
      expect(
        find.descendant(of: strip, matching: find.text('Granfondo Bergamo')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: strip, matching: find.textContaining('36 days')),
        findsOneWidget,
      );
      // The share the athlete's own Events page shows: today's ride is the one session counted so far, and it is done.
      expect(
        find.descendant(
          of: strip,
          matching: find.textContaining('Preparation 100 %'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('coach-value-year-distance')),
          matching: find.textContaining('of 5'),
        ),
        findsOneWidget,
      );
      expect(find.byType(Slider), findsNothing);
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldShowNoSessionsButTheValues_WhenTheAthleteIsOnManual',
    (tester) async {
      await share(tester, rides: true);
      await tester.given(
        () async => AnalyticsApi(await server.as(athlete)).createGoal(
          CreateGoalRequest(period: 'week', metric: 'rides', target: 3),
        ),
      );
      await openAthlete(tester);

      expect(find.byKey(const Key('coach-sessions')), findsNothing);
      expect(find.byKey(const Key('coach-value-week-rides')), findsOneWidget);
      expect(find.text('set by the plan'), findsNothing);
    },
  );

  /// Today's session is made easy after the check-in; [wellbeing] shares the check-in with the coach.
  Future<void> madeEasy(WidgetTester tester, {required bool wellbeing}) async {
    await plan(tester, wellbeing: wellbeing);
    await tester.given(
      () => server.sql(
        "update training.sessions set state = 'easy', easy_reason = 'slept_poorly', ride_id = null "
        "where local_date = '${day(after(0))}' and user_id = '${athlete.id}'",
      ),
    );
  }

  testWidgets(
    'CoachAthleteScreen_ShouldSayMadeEasyWithoutWhy_WhenWellbeingIsNotShared',
    (tester) async {
      await madeEasy(tester, wellbeing: false);
      await openAthlete(tester);

      expect(
        inSession(0, find.text("Made easy after today's check-in")),
        findsOneWidget,
      );
      expect(find.textContaining('slept poorly'), findsNothing);
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldSayWhyItWasMadeEasy_WhenWellbeingIsShared',
    (tester) async {
      await madeEasy(tester, wellbeing: true);
      await openAthlete(tester);

      expect(
        inSession(
          0,
          find.text("Made easy after today's check-in: you slept poorly."),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldShowTheSkipReason_WhenTheRidesGrantCarriesIt',
    (tester) async {
      await plan(tester, skipReason: 'no_time');
      await openAthlete(tester);

      // The reason the rides grant carries reads in the card, in the rider's words.
      expect(find.text('Skipped · no time'), findsOneWidget);
    },
  );

  testWidgets(
    'CoachAthleteScreen_ShouldSayTheSkipReasonInTheRidersWords_WhenTheScreenIsItalian',
    (tester) async {
      // The rider's own picker says "Stanco", so the coach's card says it too, instead of a noun of its own.
      tester.platformDispatcher.localesTestValue = [const Locale('it')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await plan(tester, skipReason: 'tired');
      await openAthlete(tester);

      expect(find.text('Saltato · stanco'), findsOneWidget);
      expect(find.textContaining('Stanchezza'), findsNothing);
    },
  );

  testWidgets('CoachAthleteScreen_ShouldHideThePlan_WhenTheAthleteHasNone', (
    tester,
  ) async {
    await share(tester, rides: true);
    await openAthlete(tester);

    expect(find.byKey(const Key('coach-sessions')), findsNothing);
    expect(find.byKey(const Key('coach-kpi')), findsNothing);
  });

  testWidgets(
    'CoachAthleteScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await plan(tester, wellbeing: true);
      await openAthlete(tester, width: 390);

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.byKey(const Key('coach-wellbeing')), findsOneWidget);
        // The week's sessions sit above the rides, whatever the width.
        expect(find.byKey(const Key('coach-sessions')), findsOneWidget);
        expect(find.byKey(const Key('coach-values')), findsOneWidget);
      });
    },
  );
}
