import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Where each number on the progress power card came from (Story 2).
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  // Three days ago, 25 minutes at 280 W: the best 5 and 20 minutes are both 280 W.
  final rideDay = DateTime.now().toUtc().subtract(const Duration(days: 3));
  final rideDate = DateFormat.yMMMd().format(rideDay);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  Future<RideResponse> hardRide(WidgetTester tester) => tester.given(
    () => server.upload(
      rider,
      file: gpxRide(start: rideDay, seconds: 1500, power: (_) => 280),
    ),
  );

  Future<void> openPower(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/power');
  }

  /// The notes under the FTP and VO2max cards, in order.
  List<String> notes(WidgetTester tester) => [
    for (final card in ['power-ftp-card', 'vo2max-card'])
      for (final note in tester.widgetList<SourceNote>(
        find.descendant(
          of: find.byKey(Key(card)),
          matching: find.byType(SourceNote),
        ),
      ))
        note.text,
  ];

  testWidgets(
    'PowerSummary_ShouldDateTheFtpByItsRideAndOpenIt_WhenTheRidesSuggestionWasAccepted',
    (tester) async {
      // With an FTP of 200 W, the ride's 95 % of 280 W is a suggestion; the rider takes it today.
      final ride = await tester.given(() async {
        await AccountsApi(await server.as(rider))
            .setFtp(SetFtpRequest(ftpW: 200));
        return server.upload(
          rider,
          file: gpxRide(start: rideDay, seconds: 1500, power: (_) => 280),
        );
      });
      await tester.given(() async {
        final analytics = AnalyticsApi(await server.as(rider));
        final suggestion = (await analytics.getFtpSuggestion())!;
        await analytics.acceptFtpSuggestion(suggestion.id);
      });
      await openPower(tester);

      // The day of the effort, not the day the number was accepted.
      final note = 'From your activity on $rideDate';
      expect(notes(tester).first, note);

      // The note is a way back to the ride it names.
      await tester.scrollUntilVisible(
        find.text(note),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tapAndSettle(tester, find.text(note));

      expect(find.byKey(const Key('ride-title')), findsOneWidget);
      expect(server.client.requests, contains('GET /api/v1/rides/${ride.id}'));
    },
  );

  testWidgets('PowerSummary_ShouldExplainTheEstimate_WhenAnEstimateExists', (
    tester,
  ) async {
    await hardRide(tester);

    await openPower(tester);

    // The rider has no FTP of their own, so the estimate's note is the first.
    expect(notes(tester).first, '95 % of your best 20 minutes, on $rideDate');
  });

  testWidgets('PowerSummary_ShouldExplainTheVo2Max_WhenThereIsOne', (
    tester,
  ) async {
    await hardRide(tester);
    await tester.given(
      () async => AccountsApi(await server.as(rider)).updateProfile(
        UpdateProfileRequest(
          displayName: rider.name,
          ftpW: null,
          weightKg: 70,
          birthYear: null,
          timeZone: 'UTC',
          firstDayOfWeek: 'monday',
        ),
      ),
    );

    await openPower(tester);

    // The best 5 minutes are 280 W (the ride holds 280 W throughout) and the weight is 70 kg.
    expect(notes(tester).last, 'From your best 5 minutes (280 W) at 70.0 kg.');
  });
}
