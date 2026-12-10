import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/notifications/notifications_text.dart';
import 'package:velomine/l10n/generated/app_localizations_en.dart';
import 'package:velomine/l10n/generated/app_localizations_it.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  late String bikeId;
  useRealServer((found) => server = found);

  Future<BikesApi> bikes() async => BikesApi(await server.as(rider));

  Future<String> addBike(String name, String kind) async =>
      (await (await bikes()).createBike(
        CreateBikeRequest(
          name: name,
          kind: kind,
          wheelCircumferenceMm: 2105,
          initialDistanceM: 1200000,
        ),
      ))!.bike.id;

  // The rider's first bike is their default, so their uploads are given it.
  setUp(() async {
    rider = await server.add('rider@example.com');
    bikeId = await addBike('Climber', 'road');
  });

  /// A reminder on [bike] (the Climber by default), counting from [lastDoneOn] (today when null).
  Future<String> reminder(
    WidgetTester tester,
    String name, {
    double? km,
    int? months,
    DateTime? lastDoneOn,
    String? bike,
  }) => tester.given(() async {
    final detail = (await (await bikes()).createReminder(
      bike ?? bikeId,
      CreateReminderRequest(
        name: name,
        intervalDistanceM: Optional.present(km == null ? null : km * 1000),
        intervalMonths: Optional.present(months),
        lastDoneOn: Optional.present(lastDoneOn),
      ),
    ))!;
    return detail.reminders.singleWhere((r) => r.name == name).id;
  });

  Future<List<MaintenanceReminderResponse>> reminders(WidgetTester tester) =>
      tester.given(
        () async => (await (await bikes()).getBike(bikeId))!.reminders,
      );

  Future<List<ServiceEntryResponse>> entries(WidgetTester tester) =>
      tester.given(
        () async => (await (await bikes()).listServiceEntries(bikeId))!.entries,
      );

  Future<String> entry(WidgetTester tester, String title, {String? partId}) =>
      tester.given(
        () async => (await (await bikes()).createServiceEntry(
          bikeId,
          CreateServiceEntryRequest(
            date: DateTime(2026, 10, 5),
            title: title,
            componentId: Optional.present(partId),
          ),
        ))!.id,
      );

  /// A chain fitted on New Year's Day 2026, its id.
  Future<String> chain(WidgetTester tester) => tester.given(() async {
    final detail = (await (await bikes()).createComponent(
      bikeId,
      CreateComponentRequest(
        type: 'chain',
        installedOn: DateTime(2026, 1, 1),
        expectedDistanceM: const Optional.present(4000000),
      ),
    ))!;
    return detail.components.single.id;
  });

  Future<void> openBike(
    WidgetTester tester, {
    Size size = const Size(1000, 4000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/bikes');
    await tapAndSettle(tester, find.byKey(Key('bike-$bikeId')));
  }

  /// The Save button of a sheet, so a test can read whether it is enabled.
  FilledButton saveButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(find.byKey(Key(key)));

  testWidgets(
    'ServiceSection_ShouldShowProgressAndState_WhenTheBikeHasReminders',
    (tester) async {
      // Both counted since Oct 1, 2026: a month-long job is past its month, and a 10 km check has had one ride of
      // (876 - 1) × 8 m = 7 km, 70 %, so fine.
      final lastDone = DateTime(2026, 10, 1);
      await reminder(tester, 'Lube the chain', months: 1, lastDoneOn: lastDone);
      await reminder(tester, 'Bolt check', km: 10, lastDoneOn: lastDone);
      await tester.given(
        () => server.upload(rider, file: gpxRide(seconds: 876)),
      );
      await openBike(tester);

      expect(find.text('Lube the chain'), findsOneWidget);
      expect(find.text('Due'), findsOneWidget);
      expect(find.text('Fine'), findsOneWidget);
      expect(find.text('7 of 10 km'), findsOneWidget);
      expect(find.text('Last done Oct 1, 2026'), findsNWidgets(2));
    },
  );

  testWidgets(
    'ServiceSection_ShouldOfferCommonJobsAndStartFromTheirInterval_WhenThereAreNoReminders',
    (tester) async {
      await openBike(tester);

      expect(find.byKey(const Key('no-reminders')), findsOneWidget);
      expect(find.byKey(const Key('no-entries')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('suggest-chain_lube')));

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('reminder-name')))
            .controller!
            .text,
        'Lube the chain',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('reminder-km')))
            .controller!
            .text,
        '300',
      );
      await tapAndSettle(tester, find.byKey(const Key('reminder-save')));

      final saved = (await reminders(tester)).single;
      expect(saved.name, 'Lube the chain');
      expect(saved.intervalDistanceM, 300000);
      expect(find.byKey(const Key('no-reminders')), findsNothing);
    },
  );

  testWidgets('ReminderForm_ShouldEnableSaveOnlyWhenChanged_WhenAdding', (
    tester,
  ) async {
    await openBike(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-reminder')));
    expect(saveButton(tester, 'reminder-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('reminder-name')), 'Wax');
    await settle(tester);
    expect(saveButton(tester, 'reminder-save').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('reminder-name')), '');
    await settle(tester);
    expect(saveButton(tester, 'reminder-save').onPressed, isNull);
  });

  testWidgets('ReminderForm_ShouldExplainWhatIsMissing_WhenNoIntervalIsSet', (
    tester,
  ) async {
    await openBike(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-reminder')));
    await tester.enterText(
      find.byKey(const Key('reminder-name')),
      'Wax the chain',
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('reminder-save')));

    expect(find.text('Set a distance, hours or months.'), findsOneWidget);
    expect(await reminders(tester), isEmpty);
  });

  testWidgets(
    'ServiceSection_ShouldRestartTheJobAndShowItInTheLog_WhenMarkedDone',
    (tester) async {
      final id = await reminder(
        tester,
        'Lube the chain',
        months: 1,
        lastDoneOn: DateTime(2026, 10, 1),
      );
      await openBike(tester);

      await tapAndSettle(tester, find.byKey(Key('reminder-done-$id')));
      await tapAndSettle(tester, find.byKey(const Key('confirm-done')));

      expect((await reminders(tester)).single.status, 'ok');
      expect(find.text('Fine'), findsOneWidget);
      final logged = (await entries(tester)).single;
      expect(logged.reminderId, id);
      expect(find.byKey(Key('entry-${logged.id}')), findsOneWidget);
      // The bike came with 1,200 km and has no rides.
      expect(
        find.textContaining('at 1,200 km', findRichText: true),
        findsOneWidget,
      );
    },
  );

  testWidgets('ServiceSection_ShouldPauseAndResume_WhenTheButtonIsTapped', (
    tester,
  ) async {
    final id = await reminder(tester, 'Lube the chain', km: 300);
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(Key('reminder-actions-$id')));
    await tapAndSettle(tester, find.byKey(Key('reminder-pause-$id')));

    expect((await reminders(tester)).single.isPaused, isTrue);
    expect(find.text('Paused'), findsOneWidget);
    // Paused, so the row's menu offers Resume instead.
    await tapAndSettle(tester, find.byKey(Key('reminder-actions-$id')));
    expect(find.text('Resume'), findsOneWidget);
  });

  testWidgets('ServiceSection_ShouldDeleteTheReminder_WhenConfirmed', (
    tester,
  ) async {
    final id = await reminder(tester, 'Lube the chain', km: 300);
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(Key('reminder-actions-$id')));
    await tapAndSettle(tester, find.byKey(Key('reminder-remove-$id')));
    await tapAndSettle(
      tester,
      find.byKey(const Key('confirm-remove-reminder')),
    );

    expect(await reminders(tester), isEmpty);
    expect(find.byKey(Key('reminder-$id')), findsNothing);
  });

  testWidgets('ServiceSection_ShouldEditTheReminder_WhenTheFormIsSaved', (
    tester,
  ) async {
    final id = await reminder(tester, 'Lube the chain', km: 300);
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(Key('reminder-actions-$id')));
    await tapAndSettle(tester, find.byKey(Key('reminder-edit-$id')));
    await tester.enterText(
      find.byKey(const Key('reminder-name')),
      'Wax the chain',
    );
    await tester.enterText(find.byKey(const Key('reminder-km')), '500');
    await tapAndSettle(tester, find.byKey(const Key('reminder-save')));

    final saved = (await reminders(tester)).single;
    expect(saved.name, 'Wax the chain');
    expect(saved.intervalDistanceM, 500000);
    expect(find.text('Wax the chain'), findsOneWidget);
  });

  testWidgets('ServiceSection_ShouldAddAndRemoveAnEntry_WhenUsedByHand', (
    tester,
  ) async {
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-entry')));
    await tester.enterText(
      find.byKey(const Key('entry-title')),
      'New brake pads',
    );
    await tester.enterText(find.byKey(const Key('entry-place')), 'Bici Rossi');
    await tester.enterText(find.byKey(const Key('entry-cost')), '85,5');
    await tester.enterText(find.byKey(const Key('entry-currency')), 'eur');
    await tapAndSettle(tester, find.byKey(const Key('entry-save')));

    final saved = (await entries(tester)).single;
    expect(saved.title, 'New brake pads');
    expect(saved.place, 'Bici Rossi');
    expect(saved.costAmount, 85.5);
    expect(saved.costCurrency, 'EUR');
    expect(find.text('New brake pads'), findsOneWidget);
    expect(find.textContaining('Bici Rossi'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(Key('entry-actions-${saved.id}')));
    await tapAndSettle(tester, find.byKey(Key('entry-remove-${saved.id}')));
    await tapAndSettle(tester, find.byKey(const Key('confirm-remove-entry')));

    expect(await entries(tester), isEmpty);
  });

  testWidgets('EntryForm_ShouldEnableSaveOnlyWhenChanged_WhenAdding', (
    tester,
  ) async {
    await openBike(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-entry')));
    expect(saveButton(tester, 'entry-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('entry-title')), 'Service');
    await settle(tester);
    expect(saveButton(tester, 'entry-save').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('entry-title')), '');
    await settle(tester);
    expect(saveButton(tester, 'entry-save').onPressed, isNull);
  });

  testWidgets('EntryForm_ShouldNeedACurrency_WhenACostIsGiven', (tester) async {
    await openBike(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-entry')));
    await tester.enterText(find.byKey(const Key('entry-title')), 'Service');
    await tester.enterText(find.byKey(const Key('entry-cost')), '40');
    await tester.enterText(find.byKey(const Key('entry-currency')), 'E');
    await tapAndSettle(tester, find.byKey(const Key('entry-save')));

    // The cost is a number, so the problem is the currency's and sits under it.
    expect(
      find.descendant(
        of: find.byKey(const Key('entry-currency')),
        matching: find.text(
          'Enter the cost as a number, with a three-letter currency like EUR.',
        ),
      ),
      findsOneWidget,
    );
    expect(await entries(tester), isEmpty);
  });

  testWidgets('ServiceSection_ShouldLinkTheEntryToAReminder_WhenOneIsPicked', (
    tester,
  ) async {
    final id = await reminder(tester, 'Lube the chain', km: 300);
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(const Key('add-entry')));
    await tester.enterText(
      find.byKey(const Key('entry-title')),
      'Shop service',
    );
    await tapAndSettle(tester, find.byKey(const Key('entry-reminder')));
    await tapAndSettle(tester, find.text('Lube the chain').last);
    await tapAndSettle(tester, find.byKey(const Key('entry-save')));

    expect((await entries(tester)).single.reminderId, id);
  });

  testWidgets('ServiceSection_ShouldFilterTheLogByPart_WhenAPartIsPicked', (
    tester,
  ) async {
    final part = await chain(tester);
    await entry(tester, 'Replaced chain', partId: part);
    await entry(tester, 'Cleaned the bike');
    await openBike(tester);
    expect(find.text('Cleaned the bike'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('log-filter')));
    await tapAndSettle(tester, find.text('Chain').last);

    expect(find.text('Replaced chain'), findsOneWidget);
    expect(find.text('Cleaned the bike'), findsNothing);
  });

  testWidgets('BikeDetailScreen_ShouldLogTheReplacement_WhenAPartIsReplaced', (
    tester,
  ) async {
    final part = await chain(tester);
    await openBike(tester);

    await tapAndSettle(tester, find.byKey(Key('part-actions-$part')));
    await tapAndSettle(tester, find.byKey(Key('replace-$part')));
    await tester.enterText(find.byKey(const Key('part-brand')), 'Shimano');
    await tester.enterText(find.byKey(const Key('part-model')), 'CN-HG701');
    await tapAndSettle(tester, find.byKey(const Key('part-save')));

    final logged = (await entries(tester)).single;
    expect(logged.title, 'Replaced chain: Shimano CN-HG701');
    expect(logged.origin, 'part');
    expect(find.text('Replaced chain: Shimano CN-HG701'), findsOneWidget);
    final parts = await tester.given(
      () async => (await (await bikes()).getBike(bikeId))!.components,
    );
    expect(parts.singleWhere((c) => c.id == part).status, 'retired');
  });

  testWidgets(
    'ServiceSection_ShouldFitThePhoneLayout_WhenThereAreRemindersAndEntries',
    (tester) async {
      final id = await reminder(
        tester,
        'Lube the chain',
        months: 1,
        lastDoneOn: DateTime(2026, 10, 1),
      );
      final logged = await entry(tester, 'Full service');
      await openBike(tester, size: const Size(390, 2400));

      expect(tester.takeException(), isNull);
      expect(find.byKey(Key('reminder-$id')), findsOneWidget);
      expect(find.byKey(Key('entry-$logged')), findsOneWidget);
    },
  );

  testWidgets('BikesScreen_ShouldMarkTheBike_WhenSomethingIsDueOrNearlyDue', (
    tester,
  ) async {
    // A month-long job done 27 days ago is 27 / 30.4375 = 88 % used: nearly due.
    final now = DateTime.now().toUtc();
    final gravel = await tester.given(() => addBike('Gravel', 'gravel'));
    await reminder(
      tester,
      'Top up sealant',
      months: 1,
      lastDoneOn: DateTime(now.year, now.month, now.day - 27),
      bike: gravel,
    );
    await reminder(
      tester,
      'Lube the chain',
      months: 1,
      lastDoneOn: DateTime(2026, 10, 1),
    );
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/bikes');

    expect(
      find.descendant(
        of: find.byKey(Key('bike-$bikeId')),
        matching: find.byKey(const Key('service-due')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(Key('bike-$gravel')),
        matching: find.byKey(const Key('service-soon')),
      ),
      findsOneWidget,
    );
  });

  NotificationResponse notification(
    String type,
    String subject, {
    String? rideId,
    String? bikeId,
  }) => NotificationResponse(
    id: 'n-1',
    type: type,
    subject: subject,
    rideId: rideId,
    plannedRideId: null,
    bikeId: bikeId,
    componentId: null,
    aboutUserId: null,
    createdAt: DateTime.utc(2026, 10, 1),
    isRead: false,
  );

  test(
    'NotificationText_ShouldNameTheJobAndOpenTheBike_WhenAReminderIsDue',
    () {
      final due = notification(
        'reminder_due',
        'Lube the chain on Road bike',
        bikeId: 'bike-1',
      );

      expect(
        notificationText(AppLocalizationsEn(), due),
        'Maintenance due: Lube the chain on Road bike.',
      );
      expect(
        notificationText(AppLocalizationsIt(), due),
        'Manutenzione da fare: Lube the chain on Road bike.',
      );
      expect(notificationTarget(due), '/bikes/bike-1');
    },
  );

  test('NotificationText_ShouldWordAMeasuredMax_WhenTheSubjectIsMaximum', () {
    final measured = notification(
      'heart_rate_measured',
      'Maximum 192 bpm',
      rideId: 'ride-1',
    );

    expect(
      notificationText(AppLocalizationsEn(), measured),
      'Your maximum heart rate is now 192 bpm, measured on an activity.',
    );
    expect(
      notificationText(AppLocalizationsIt(), measured),
      "La tua frequenza cardiaca massima ora è 192 bpm, misurata in un'attività.",
    );
    expect(notificationTarget(measured), '/rides/ride-1');
  });

  test(
    'NotificationText_ShouldWordASuggestedThreshold_WhenTheSubjectIsThreshold',
    () {
      final suggested = notification(
        'heart_rate_suggested',
        'Threshold 165 bpm',
        rideId: 'ride-2',
      );

      expect(
        notificationText(AppLocalizationsEn(), suggested),
        'An activity suggests a threshold heart rate of 165 bpm.',
      );
      expect(
        notificationText(AppLocalizationsIt(), suggested),
        "Un'attività suggerisce una frequenza cardiaca di soglia di 165 bpm.",
      );
      expect(notificationTarget(suggested), '/rides/ride-2');
    },
  );

  test('NotificationText_ShouldShowTheSubject_WhenItCannotBeRead', () {
    final odd = notification('heart_rate_measured', 'Something else');

    expect(notificationText(AppLocalizationsEn(), odd), 'Something else');
  });
}
