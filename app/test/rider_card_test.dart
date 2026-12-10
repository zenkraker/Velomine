import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/rides/detail/ride_detail_screen.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Progress → Power, where the rider's own numbers lead the page.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  /// FTP 250 W, 70 kg, born 1990, threshold heart rate typed in, and a ride with a 900 W sprint.
  Future<RideResponse> setUpNumbers(WidgetTester tester) =>
      tester.given(() async {
        await AccountsApi(await server.as(rider)).updateProfile(
          UpdateProfileRequest(
            displayName: rider.name,
            ftpW: 250,
            weightKg: 70,
            birthYear: 1990,
            timeZone: 'UTC',
            firstDayOfWeek: 'monday',
            thresholdHeartRate: const Optional.present(165),
          ),
        );
        return server.upload(
          rider,
          file: gpxRide(
            start: DateTime.now().toUtc().subtract(const Duration(days: 2)),
            power: (s) => s < 5 ? 900 : 200,
          ),
        );
      });

  Future<void> openPower(WidgetTester tester, {double width = 1000}) async {
    tester.view.physicalSize = Size(width, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/power');
  }

  testWidgets('PowerScreen_ShouldNotShowYourNumbers_WhenTheScreenIsAPhone', (
    tester,
  ) async {
    await setUpNumbers(tester);

    await openPower(tester, width: 390);

    // The phone's kit has the FTP card and the power profile, and no "Your numbers".
    expect(find.byKey(const Key('rider-card')), findsNothing);
    expect(find.text('Your numbers'), findsNothing);
  });

  testWidgets('PowerScreen_ShouldShowYourNumbers_WhenTheRiderCardLoads', (
    tester,
  ) async {
    await setUpNumbers(tester);
    final card = await tester.given(
      () async => (await AnalyticsApi(await server.as(rider)).getRiderCard())!,
    );

    await openPower(tester);

    final shown = find.byKey(const Key('rider-card'));
    // The four numbers no other card on the page shows.
    for (final key in [
      'rider-card-max-hr',
      'rider-card-threshold-hr',
      'rider-card-wkg',
      'rider-card-peak',
    ]) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    // The server's estimate from the year of birth.
    expect(
      find.descendant(
        of: shown,
        matching: find.text('${card.maxHeartRate} bpm'),
      ),
      findsOneWidget,
    );
    // 250 W / 70 kg = 3.57 W/kg.
    expect(
      find.descendant(of: shown, matching: find.text('3.6 W/kg')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: shown, matching: find.text('250 W at 70 kg')),
      findsOneWidget,
    );
  });

  testWidgets(
    'PowerScreen_ShouldSayWhereEachNumberCameFrom_WhenTheWholeCardIsOpen',
    (tester) async {
      await setUpNumbers(tester);
      await openPower(tester);

      await tapAndSettle(tester, find.byKey(const Key('rider-card-more')));

      final today = DateFormat.yMMMd('en').format(DateTime.now().toUtc());
      for (final row in ['ftp', 'threshold-hr']) {
        expect(
          find.descendant(
            of: find.byKey(Key('rider-card-row-$row')),
            matching: find.text('Set by you on $today'),
          ),
          findsOneWidget,
          reason: row,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const Key('rider-card-row-max-hr')),
          matching: find.text('Estimated from your age (208 − 0.7 × age)'),
        ),
        findsOneWidget,
      );
      expect(find.text('5s 900 W'), findsOneWidget);
    },
  );

  testWidgets('RiderCard_ShouldShowDashes_WhenTheRiderHasNoNumbers', (
    tester,
  ) async {
    await openPower(tester);

    await tapAndSettle(tester, find.byKey(const Key('rider-card-more')));

    // Every row says a dash rather than a zero the rider never earned.
    expect(find.text('–'), findsWidgets);
    for (final best in [5, 60, 300, 1200]) {
      final button = tester.widget<TextButton>(
        find.byKey(Key('rider-card-best-$best')),
      );
      expect(button.onPressed, isNull);
    }
  });

  testWidgets('RiderCard_ShouldOpenTheRide_WhenABestIsTapped', (tester) async {
    await setUpNumbers(tester);
    await openPower(tester);

    await tapAndSettle(tester, find.byKey(const Key('rider-card-more')));
    await tapAndSettle(tester, find.byKey(const Key('rider-card-best-5')));

    expect(find.byType(RideDetailScreen), findsOneWidget);
  });
}
