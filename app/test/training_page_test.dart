import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/loading_state.dart';
import 'package:velomine/core/widgets/week_day_row.dart';
import 'package:velomine/home_shell.dart';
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
      tapAndSettle(tester, find.byKey(const Key('training-open-session')));

  testWidgets(
    'TrainingScreen_ShouldShowTheSessionsNameLengthAndTargets_WhenTodayHasASession',
    (tester) async {
      await plannedWeek(tester);
      await openTraining(tester);

      expect(find.byKey(const Key('training-today')), findsOneWidget);
      expect(
        find.text('Today · ${names[today().weekday - 1]}'),
        findsOneWidget,
      );
      // The today card and today's row of the week both name it.
      expect(find.text('Strong and steady'), findsWidgets);
      expect(find.text('1 h 15'), findsOneWidget);
      expect(find.text('Long efforts just below your limit.'), findsOneWidget);
      // The main set's three targets, the watts leading.
      expect(find.text('220–235 W · 150–160 bpm · feel 5–6'), findsOneWidget);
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
      expect(
        find.text('Sforzi lunghi appena sotto il limite.'),
        findsOneWidget,
      );
      // The app's own words around them are Italian too.
      expect(find.text('Questa settimana'), findsOneWidget);
      expect(find.textContaining('Oggi · '), findsOneWidget);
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
    expect(find.byKey(const Key('training-open-session')), findsNothing);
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

      expect(find.text('Skipped'), findsOneWidget);
      // The moved day says where it came from.
      const short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      expect(
        find.text('Moved from ${short[after(4).weekday - 1]}'),
        findsOneWidget,
      );
      // Today's planned day carries no badge, and a day without a session says Rest.
      expect(find.text('Planned'), findsNothing);
      expect(find.text('Rest'), findsWidgets);
    },
  );

  testWidgets('TrainingScreen_ShouldSayWhenTheGoalWasSet_WhenThePlanIsSaved', (
    tester,
  ) async {
    await plannedWeek(tester);
    await openTraining(tester);

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    expect(
      find.text('Set on ${months[today().month - 1]} ${today().day}'),
      findsOneWidget,
    );
  });

  testWidgets(
    'TrainingScreen_ShouldPreviewNextWeekWithPlainRows_WhenTodayIsTheLastDayOfTheWeek',
    (tester) async {
      // The week begins tomorrow, so today ends this one and the day after tomorrow is in the next.
      await plannedWeek(tester, days: [0, 2], weekStarts: 1);
      await openTraining(tester);

      expect(find.text('Next week (preview)'), findsOneWidget);
      Iterable<WeekDayRow> rows(String week) => tester.widgetList<WeekDayRow>(
        find.descendant(
          of: find.byKey(Key(week)),
          matching: find.byType(WeekDayRow),
        ),
      );
      // This week's own rows open their session: only the preview is plain.
      expect(
        rows('training-this-week')
            .singleWhere((row) => row.title == 'Strong and steady')
            .onTap,
        isNotNull,
      );
      expect(
        rows('training-next-week').where((row) => row.onTap != null),
        isEmpty,
      );
    },
  );

  testWidgets(
    'TrainingScreen_ShouldShowTheReason_WhenTheGoalInForceIsTheSuggestedOne',
    (tester) async {
      // A new account has not ridden: the server suggests riding regularly, for that reason.
      await plannedWeek(tester, goal: 'aerobic', hardToday: false);
      await openTraining(tester);

      expect(
        find.text(
          'We have not seen enough of your riding yet, so we start easy and steady.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'TrainingScreen_ShouldSayTheGoalsOwnLine_WhenTheGoalChosenIsAnother',
    (tester) async {
      await plannedWeek(tester, goal: 'faster');
      await openTraining(tester);

      expect(find.text('Get faster'), findsOneWidget);
      // The goal card is "the goal's name, its one-line reason".
      expect(find.text('On climbs and on the flat'), findsOneWidget);
      expect(find.textContaining('We have not seen enough'), findsNothing);
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowEveryBlockAndExplainFeelOnce_WhenTheSessionIsOpened',
    (tester) async {
      await plannedWeek(tester);
      await openTraining(tester);
      await openSession(tester);

      expect(find.text('Why this session'), findsOneWidget);
      expect(find.text('Coaches call this Sweet spot.'), findsOneWidget);
      for (final role in ['Warm-up', 'Main set', 'Cool-down']) {
        expect(find.text(role), findsOneWidget, reason: role);
      }
      expect(find.text('220–235 W'), findsOneWidget);
      expect(find.text(' · 150–160 bpm · feel 5–6'), findsOneWidget);
      expect(
        find.text('Feel 7: hard, you could hold it about an hour.'),
        findsOneWidget,
      );
      // The heart rate is the threshold the rider set, not an estimate.
      expect(find.byKey(const Key('session-heart-estimated')), findsNothing);
    },
  );

  testWidgets(
    'SessionScreen_ShouldShowNoWattTargetAndThePowerMeterLine_WhenTheRiderHasNoPowerMeter',
    (tester) async {
      await plannedWeek(tester, ftp: null);
      await openTraining(tester);
      await openSession(tester);

      expect(find.textContaining(' W'), findsNothing);
      expect(find.text('Add a power meter for watt targets'), findsOneWidget);
      // The line the rider can follow leads instead: heart rate, then feel.
      expect(find.text('150–160 bpm'), findsOneWidget);
    },
  );

  testWidgets(
    'SessionScreen_ShouldMarkHeartRateAsEstimated_WhenNoThresholdIsKnown',
    (tester) async {
      await plannedWeek(tester, threshold: null);
      await openTraining(tester);
      await openSession(tester);

      expect(find.textContaining('bpm (estimated)'), findsWidgets);
      expect(
        find.text('Heart rate estimated from your maximum.'),
        findsOneWidget,
      );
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
    'TrainingAndSessionScreens_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      const widths = [390.0, 600.0, 820.0, 1300.0];
      await plannedWeek(tester, ftp: null, threshold: null);
      await openTraining(tester, width: 390);
      await atWidths(tester, widths);

      await openSession(tester);
      await atWidths(tester, widths);
    },
  );
}
