import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/loading_state.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/home_shell.dart';
import 'package:velomine/features/plan/my_condition_screen.dart';
import 'package:velomine/features/training/training_screen.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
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
  const names = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  setUp(() async => rider = await server.add('rider@example.com'));

  // The rider's clock is UTC; the API's dates are plain days.
  DateTime after(int days) {
    final now = DateTime.now().toUtc();
    return DateTime(now.year, now.month, now.day + days);
  }

  DateTime today() => after(0);
  String day(DateTime date) => date.toIso8601String().substring(0, 10);

  Future<List<TrainingWeekSession>> sessions() async => (await TrainingApi(
    await server.as(rider),
  ).getTrainingWeek())!.weeks.expand((w) => w.sessions).toList();

  /// A plan riding on the days [days] after today, in a week that begins [weekStarts] days after today (0: today is
  /// its first day, 1: today is its last). The planner gives a rider without weeks of riding easy days only, so today
  /// is made 75 minutes of "Strong and steady" here unless [hardToday] is false. FTP 250 W and a threshold of
  /// 165 bpm unless they are null; R05's main set is 88–94 % FTP and 91–97 % of the threshold: 220–235 W and
  /// 150–160 bpm.
  Future<void> plannedWeek(
    WidgetTester tester, {
    List<int> days = const [0, 2, 4],
    int weekStarts = 0,
    bool hardToday = true,
    String goal = 'fitter',
    int? ftp = 250,
    int? threshold = 165,
  }) => tester.given(() async {
    final api = await server.as(rider);
    await AccountsApi(api).updateProfile(
      UpdateProfileRequest(
        displayName: rider.name,
        ftpW: null,
        weightKg: null,
        birthYear: null,
        timeZone: 'UTC',
        firstDayOfWeek: weekdays[after(weekStarts).weekday - 1],
      ),
    );
    await server.startTraining(
      rider,
      goal: goal,
      ftp: ftp,
      days: [for (final d in days) weekdays[after(d).weekday - 1]],
    );
    if (threshold != null) {
      await AccountsApi(api)
          .setHeartRate('threshold', SetHeartRateRequest(bpm: threshold));
    }
    if (hardToday) {
      await server.sql(
        "update training.sessions set recipe = 'R05', minutes = 75, "
        "block_percents = '{62,91,48,48}' where local_date = '${day(today())}' "
        "and user_id = (select id from accounts.users where email = '${rider.email}')",
      );
    }
  });

  Future<void> openTraining(WidgetTester tester, {double width = 700}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training');
  }

  Future<void> openSession(WidgetTester tester) =>
      tapAndSettle(tester, find.byKey(Key('training-day-${day(today())}')));

  testWidgets(
    'TrainingScreen_ShouldShowTheSessionsNameLengthAndEffort_WhenTodayHasASession',
    (tester) async {
      await plannedWeek(tester);
      await openTraining(tester);

      expect(find.byKey(const Key('training-today')), findsOneWidget);
      expect(find.text('Today · ${names[today().weekday - 1]}'), findsWidgets);
      // The today card and today's card of the week both name it.
      expect(find.text('Strong and steady'), findsWidgets);
      expect(find.text('1 h 15'), findsWidgets);
      // R05's main set is 88-94 % of FTP 250 W: 220-235 W, the one target a session has. No speed, no route.
      expect(
        find.descendant(
          of: find.byKey(const Key('training-today-targets')),
          matching: find.text('220–235 W'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('training-make-easy')), findsOneWidget);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldShowTheServersItalianWords_WhenTheLanguageIsItalian',
    (tester) async {
      rider = await tester.given(
        () => server.add('rider@example.com', language: 'it'),
      );
      await plannedWeek(tester);
      await openTraining(tester);

      expect(find.text('Forte e costante'), findsWidgets);
      // The app's own words around them are Italian too.
      expect(find.text('Le sedute di questa settimana'), findsOneWidget);
      expect(find.textContaining('Oggi · '), findsWidgets);
      expect(find.text('Strong and steady'), findsNothing);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldShowTheLoadingState_WhenTheWeekHasNotAnsweredYet',
    (tester) async {
      await plannedWeek(tester);
      stillSkeletons(tester);
      final gate = server.client.delayNext('/api/v1/training/week');
      tester.view.physicalSize = const Size(700, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: rider, wait: false);
      // Not settle: it would wait for the held answer.
      while (find.byType(HomeShell).evaluate().isEmpty) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      GoRouter.of(tester.element(find.byType(HomeShell))).go('/training');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        find.descendant(
          of: find.byType(TrainingScreen),
          matching: find.byType(LoadingState),
        ),
        findsOneWidget,
      );

      gate.complete();
      await settle(tester);

      expect(find.byType(LoadingState), findsNothing);
      expect(find.byKey(const Key('training-today')), findsOneWidget);
    },
  );

  testWidgets('TrainingScreen_ShouldOfferToTryAgain_WhenTheWeekDidNotArrive', (
    tester,
  ) async {
    await plannedWeek(tester);
    server.client.broken.add('/api/v1/training/week');
    await openTraining(tester);

    expect(
      find.text('Could not load your training plan (500). Try again.'),
      findsOneWidget,
    );

    server.client.broken.remove('/api/v1/training/week');
    await tapAndSettle(tester, find.byKey(const Key('training-error')));

    expect(find.byKey(const Key('training-error')), findsNothing);
    expect(find.byKey(const Key('training-today')), findsOneWidget);
  });

  testWidgets('TrainingScreen_ShouldSayRestDay_WhenTodayHasNoSession', (
    tester,
  ) async {
    await plannedWeek(tester, days: [2, 4], hardToday: false);
    await openTraining(tester);

    expect(find.byKey(const Key('training-today-rest')), findsOneWidget);
    expect(find.text('Rest day'), findsOneWidget);
    expect(
      find.text('Nothing today. Rest is part of the plan.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('training-make-easy')), findsNothing);
  });

  testWidgets(
    'TrainingScreen_ShouldBadgeMovedAndSkippedDays_WhenTheRiderChangedThem',
    (tester) async {
      await plannedWeek(tester);
      await tester.given(() async {
        final api = TrainingApi(await server.as(rider));
        final week = await sessions();
        String id(int days) =>
            week.singleWhere((s) => s.localDate == after(days)).id;
        await api.skipTrainingSession(
          id(2),
          SkipTrainingSessionRequest(
            reason: const Optional.present('no_time'),
            restOfWeek: const Optional.present(false),
          ),
        );
        await api.moveTrainingSession(
          id(4),
          MoveTrainingSessionRequest(localDate: after(5)),
        );
      });
      await openTraining(tester);

      // A day's caption says the day and, once it changed, how: skipped, or moved from the day it left.
      String? caption(int days) => tester
          .widget<AppText>(
            find
                .descendant(
                  of: find.byKey(Key('training-day-${day(after(days))}')),
                  matching: find.byType(AppText),
                )
                .first,
          )
          .data;
      const short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      expect(caption(2), '${names[after(2).weekday - 1]} · Skipped');
      expect(
        find.descendant(
          of: find.byKey(Key('training-day-${day(after(5))}')),
          matching: find.textContaining(
            'Moved from ${short[after(4).weekday - 1]}',
          ),
        ),
        findsOneWidget,
      );
      // Today's planned day is the plan itself: no state beside the day.
      expect(caption(0), 'Today · ${names[today().weekday - 1]}');
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowTimeEffortAndWhatThePlanUsed_WhenTheSessionIsOpened',
    (tester) async {
      await plannedWeek(tester);
      await openTraining(tester);
      await openSession(tester);

      expect(find.byKey(const Key('session-shape')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('session-shape')),
          matching: find.text('1 h 15'),
        ),
        findsOneWidget,
      );
      // R05 carries no distance, so there is no "About" line; its own sentence says what it is.
      expect(find.byKey(const Key('session-about')), findsNothing);
      expect(find.text('Long efforts just below your limit.'), findsOneWidget);
      // The effort is the only target: watts at FTP 250 W, never a speed, a route or a block list.
      expect(
        find.descendant(
          of: find.byKey(const Key('session-effort-target')),
          matching: find.text('220–235 W'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('session-flat-alternative')), findsNothing);
      expect(find.textContaining('km/h'), findsNothing);
      expect(find.text('Why this session'), findsNothing);
      // What the plan used, with the way to My Condition; the session has no main action.
      expect(find.text('What the plan used'), findsOneWidget);
      expect(find.textContaining('Built from FTP 250 W'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await tapAndSettle(tester, find.byKey(const Key('training-used-link')));
      expect(find.byType(MyConditionScreen), findsOneWidget);
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowTheHeartRateRange_WhenTheRiderHasNoPowerMeter',
    (tester) async {
      await plannedWeek(tester, ftp: null);
      await openTraining(tester);
      await openSession(tester);

      // R05's main set is 91-97 % of the 165 bpm threshold the rider set: 150-160 bpm.
      expect(
        find.descendant(
          of: find.byKey(const Key('session-effort-target')),
          matching: find.text('150–160 bpm'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining(' W'), findsNothing);
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowEffortInWords_WhenTheRiderHasNeitherNumber',
    (tester) async {
      await plannedWeek(tester, ftp: null, threshold: null);
      await openTraining(tester);
      await openSession(tester);

      // The main set's feel is 5-6: steady.
      expect(
        find.descendant(
          of: find.byKey(const Key('session-effort-target')),
          matching: find.text('Steady: short sentences only'),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('bpm'), findsNothing);
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowAboutAndTheFlatAreaLine_WhenTheSessionIsHillRepeats',
    (tester) async {
      await plannedWeek(tester);
      await tester.given(() async {
        // A ride gives the usual speed the about line is read from: 8 m/s over 20 minutes.
        await server.upload(
          rider,
          file: gpxRide(
            start: DateTime.utc(
              today().year,
              today().month,
              today().day - 3,
              6,
            ),
            seconds: 1200,
            climb: 0.1,
          ),
        );
        await server.sql(
          "update training.sessions set recipe = 'R07', minutes = 100, "
          "block_percents = '{50,50,50,50}' where local_date = '${day(today())}' "
          "and user_id = (select id from accounts.users where email = '${rider.email}')",
        );
      });
      await openTraining(tester);
      await openSession(tester);

      expect(find.byKey(const Key('session-about')), findsOneWidget);
      expect(
        find.textContaining('About '),
        findsWidgets,
        reason: 'the about line leads the shape card',
      );
      // 100 minutes less the 35 fixed ones is 3 x 22, held to the 20-minute ceiling; climbing effort is 80-90 % of FTP
      // 250 W: 200-225 W.
      expect(
        find.text(
          'No climbs near you? Ride 3 × 20 min at climbing effort '
          '(200–225 W) on the flat or indoors.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('session-shaped-from')), findsOneWidget);
    },
  );

  testWidgets('HomeScreen_ShouldShowTodaysSession_WhenAutoTrainingIsOn', (
    tester,
  ) async {
    await plannedWeek(tester);
    await openTraining(tester);
    await goTo(tester, '/home');

    expect(
      find.descendant(
        of: find.byKey(const Key('home-today-training')),
        matching: find.text('Strong and steady'),
      ),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.byKey(const Key('home-today-training')));
    expect(find.byKey(const Key('session-menu')), findsOneWidget);
  });

  testWidgets('HomeScreen_ShouldHideTheSessionCard_WhenTheRiderHasNoPlan', (
    tester,
  ) async {
    await openTraining(tester);
    await goTo(tester, '/home');

    expect(find.byKey(const Key('home-today-training')), findsNothing);
    expect(find.byKey(const Key('home-today-empty')), findsOneWidget);
  });

  testWidgets(
    'TrainingAndSessionScreens_ShouldNotOverflow_WhenWidthIs360_390_600_820And1300',
    (tester) async {
      // 360: every weekday's name fills today's line there; at 390 only Wednesday's did.
      const widths = [360.0, 390.0, 600.0, 820.0, 1300.0];
      await plannedWeek(tester, ftp: null, threshold: null);
      await openTraining(tester, width: 390);
      await atWidths(tester, widths);

      await openSession(tester);
      await atWidths(tester, widths);
    },
  );
}
