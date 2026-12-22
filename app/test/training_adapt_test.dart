import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/features/notifications/notifications_text.dart';
import 'package:velomine/features/training/training_text.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  group('Changing today on the Training screens', _trainingScreenTests);

  test('TrainingSkipReason_ShouldNameEveryReasonInTheRidersWords_WhenASessionWasSkipped', () {
    // The picker's own words, which the rider's screens and a coach's plan card share.
    const codes = ['tired', 'ill', 'no_time', 'other'];

    expect(
      codes.map(
        (code) => trainingSkipReason(
          lookupAppLocalizations(const Locale('en')),
          code,
        ),
      ),
      ['Tired', 'Ill or injured', 'No time', 'Other'],
    );
    expect(
      codes.map(
        (code) => trainingSkipReason(
          lookupAppLocalizations(const Locale('it')),
          code,
        ),
      ),
      ['Stanco', 'Malato o infortunato', 'Niente tempo', 'Altro'],
    );
  });

  test(
    'NotificationText_ShouldSayWhyTodayIsEasy_WhenTheNoticeCarriesTheReason',
    () async {
      await initializeDateFormatting('en');
      await initializeDateFormatting('it');
      NotificationResponse note(String type, TrainingSessionNotice notice) =>
          NotificationResponse(
            id: 'n1',
            type: type,
            subject: notice.easyReason ?? notice.englishName,
            rideId: null,
            plannedRideId: null,
            bikeId: null,
            componentId: null,
            aboutUserId: null,
            createdAt: DateTime.utc(2026, 11, 24),
            isRead: false,
            notice: Optional.present(notice),
          );
      final notice = TrainingSessionNotice(
        sessionId: 's-1',
        localDate: DateTime(2026, 11, 24),
        minutes: 60,
        recipe: 'R02',
        englishName: 'Easy ride',
        italianName: 'Giro tranquillo',
        state: 'easy',
        skipReason: null,
        easyReason: 'slept_poorly',
        easyMovedTo: DateTime(2026, 11, 26),
      );

      Intl.defaultLocale = 'en';
      final en = lookupAppLocalizations(const Locale('en'));
      expect(
        notificationText(en, note('training_easy', notice)),
        'Easy today: you slept poorly. The hard day moves to Thursday.',
      );
      expect(
        notificationText(en, note('training_today', notice)),
        'Today: Easy ride.',
      );
      expect(
        notificationTarget(note('training_easy', notice)),
        '/training/sessions/s-1',
      );
      expect(notificationTarget(note('training_today', notice)), '/training');

      Intl.defaultLocale = 'it';
      final it = lookupAppLocalizations(const Locale('it'));
      expect(
        notificationText(it, note('training_easy', notice)),
        'Oggi facile: hai dormito male. Il giorno duro si sposta a giovedì.',
      );
      expect(
        notificationText(it, note('training_today', notice)),
        'Oggi: Giro tranquillo.',
      );
      Intl.defaultLocale = null;
    },
  );
}

/// The Training screens against a week the rider's own clock starts today, so every test has the same six days after
/// today whichever day the suite runs on.
void _trainingScreenTests() {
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

  /// Rides on today, in two days and in four, with a week that starts today. The planner gives a rider without
  /// weeks of riding behind them easy days only, so today is made "Strong and steady" here, and the day in two
  /// the week's only long ride when [longRide]. Returns today's session.
  Future<TrainingWeekSession> plannedWeek(
    WidgetTester tester, {
    bool longRide = false,
  }) => tester.given(() async {
    await AccountsApi(await server.as(rider)).updateProfile(
      UpdateProfileRequest(
        displayName: rider.name,
        ftpW: null,
        weightKg: null,
        birthYear: null,
        timeZone: 'UTC',
        firstDayOfWeek: weekdays[today().weekday - 1],
      ),
    );
    await server.startTraining(
      rider,
      ftp: 250,
      days: [
        for (final d in [0, 2, 4]) weekdays[after(d).weekday - 1],
      ],
    );
    Future<void> write(
      DateTime date,
      String recipe,
      int minutes,
      String percents,
    ) => server.sql(
      "update training.sessions set recipe = '$recipe', minutes = $minutes, "
      "block_percents = '$percents' where local_date = '${day(date)}' "
      "and user_id = (select id from accounts.users where email = '${rider.email}')",
    );
    // The middle of each block's band, as the server stores it (Recipes.cs).
    await write(today(), 'R05', 60, '{62,91,48,48}');
    if (longRide) {
      await write(after(2), 'R03', 120, '{52,66,75}');
      // From Monday to Wednesday the planner puts its own long ride on this day; the week has only one.
      await write(after(4), 'R02', 60, '{52,66}');
    }
    return (await sessions()).singleWhere((s) => s.localDate == today());
  });

  Future<void> openTraining(WidgetTester tester, {double width = 390}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training');
  }

  Future<void> openSessionMenu(WidgetTester tester) async {
    await tapAndSettle(tester, find.byKey(Key('training-day-${day(today())}')));
    await tapAndSettle(tester, find.byKey(const Key('session-menu')));
  }

  Future<TrainingWeekSession> read(String id) =>
      (() async => (await sessions()).singleWhere((s) => s.id == id))();

  testWidgets(
    'TrainingScreen_ShouldMakeTodayEasyAndSayWhy_WhenTheRiderTapsTheButton',
    (tester) async {
      final session = await plannedWeek(tester);
      await openTraining(tester, width: 1300);
      // As planned, today says nothing about itself.
      expect(find.byKey(const Key('training-today-reason')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('training-make-easy')));

      final easy = await tester.given(() => read(session.id));
      expect(easy.state, 'easy');
      expect(easy.easyReason, 'asked');
      expect(find.byKey(const Key('training-today-reason')), findsOneWidget);
      expect(find.byKey(const Key('training-make-easy')), findsNothing);
      expect(find.byKey(Key('training-day-${day(today())}')), findsOneWidget);
    },
  );

  testWidgets(
    'SessionScreen_ShouldOfferMakeEasyMoveAndSkip_WhenTheSessionIsStillToBeRidden',
    (tester) async {
      await plannedWeek(tester);
      await openTraining(tester);

      await openSessionMenu(tester);

      expect(find.text('Make today easy'), findsOneWidget);
      expect(find.text('Move'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Back to the plan'), findsNothing);
    },
  );

  testWidgets(
    'SessionScreen_ShouldPutTheHardDayBack_WhenTheRiderAsksForThePlan',
    (tester) async {
      final session = await plannedWeek(tester);
      await tester.given(
        () async =>
            TrainingApi(await server.as(rider)).makeSessionEasy(session.id),
      );
      await openTraining(tester);
      await openSessionMenu(tester);

      await tapAndSettle(tester, find.text('Back to the plan'));

      final back = await tester.given(() => read(session.id));
      expect(back.state, 'planned');
      expect(back.recipe, 'R05');
    },
  );

  testWidgets(
    'SessionScreen_ShouldMoveToTheNearestDayThatWorks_WhenTheDayBesideTheLongRideCannot',
    (tester) async {
      final session = await plannedWeek(tester, longRide: true);
      await openTraining(tester);
      await openSessionMenu(tester);

      await tapAndSettle(tester, find.text('Move'));

      // Tomorrow and the day after the long ride are beside it; the days in two and four hold sessions.
      expect(find.text('Next to the long activity'), findsNWidgets(2));
      await tapAndSettle(tester, find.byKey(const Key('move-nearest')));

      final moved = await tester.given(() => read(session.id));
      expect(moved.state, 'moved');
      expect(moved.localDate, after(5));
    },
  );

  testWidgets('SessionScreen_ShouldSkipWithTheReason_WhenTheRiderPicksTired', (
    tester,
  ) async {
    final session = await plannedWeek(tester);
    await openTraining(tester);
    await openSessionMenu(tester);
    await tapAndSettle(tester, find.text('Skip'));

    // The first skip of a week is one session: nothing is offered about the rest of it.
    expect(find.byKey(const Key('skip-rest-of-week')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('skip-tired')));
    await tapAndSettle(tester, find.byKey(const Key('skip-session')));

    final skipped = await tester.given(() async => await sessions());
    expect(
      [for (final s in skipped) (s.localDate, s.state, s.skipReason)],
      [
        (session.localDate, 'skipped', 'tired'),
        (after(2), 'planned', null),
        (after(4), 'planned', null),
      ],
    );
  });

  testWidgets(
    'SessionScreen_ShouldSkipTheRestOfTheWeek_WhenTheWeekAlreadySkippedOneAndTheRiderSaysSo',
    (tester) async {
      await plannedWeek(tester);
      await tester.given(() async {
        final later = (await sessions()).singleWhere(
          (s) => s.localDate == after(4),
        );
        await TrainingApi(await server.as(rider)).skipTrainingSession(
          later.id,
          SkipTrainingSessionRequest(
            reason: const Optional.present('no_time'),
            restOfWeek: const Optional.present(false),
          ),
        );
      });
      await openTraining(tester);
      await openSessionMenu(tester);
      await tapAndSettle(tester, find.text('Skip'));

      // The sheet itself asks "Skip the rest of this week?", and saying yes sends it with the skip.
      expect(find.text('Skip the rest of this week?'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('skip-rest-of-week')));
      await tapAndSettle(tester, find.byKey(const Key('skip-session')));

      final week = await tester.given(() async => await sessions());
      expect(
        [for (final s in week) s.state],
        ['skipped', 'skipped', 'skipped'],
      );
    },
  );
}
