import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The zones: My Condition lists the zones in use and lets the rider move their limits by hand, or go back to
/// automatic. The list shows power and the heart-rate set in use; the sheet edits the top of each zone in watts or
/// bpm and the app sends fractions of the reference.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  Future<AccountsApi> accounts() async => AccountsApi(await server.as(rider));

  /// An FTP of 250 W and a typed maximum and threshold: the heart-rate zones come from the threshold.
  Future<void> withZones(WidgetTester tester) => tester.given(() async {
    final api = await accounts();
    await api.setFtp(SetFtpRequest(ftpW: 250));
    await api.setHeartRate('max', SetHeartRateRequest(bpm: 185));
    await api.setHeartRate('threshold', SetHeartRateRequest(bpm: 160));
  });

  Future<ZoneSetResponse> zoneSet(WidgetTester tester, String set) =>
      tester.given(
        () async => (await (await accounts()).getZones())!.sets.firstWhere(
          (s) => s.set_ == set,
        ),
      );

  Future<void> openCondition(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/condition');
  }

  Future<void> openSheet(WidgetTester tester) async {
    final edit = find.byKey(const Key('zones-edit'));
    await tester.ensureVisible(edit);
    await settle(tester);
    await tapAndSettle(tester, edit);
  }

  testWidgets(
    'MyConditionScreen_ShouldListTheZones_WhenTheRiderHasPowerAndAThreshold',
    (tester) async {
      await withZones(tester);
      await openCondition(tester);

      // The power zones, from the standard bounds of an FTP of 250 W: zone 1 ends at 55 %, 137.5 so 138 W; zone 7
      // starts at 150 %, 375 W.
      expect(find.text('Power · 7 zones from FTP 250 W'), findsOneWidget);
      expect(find.text('< 138 W'), findsOneWidget);
      expect(find.text('> 375 W'), findsOneWidget);
      // The heart-rate zones come from the typed threshold, and the heading says so: zone 1 ends at 81 % of 160,
      // 129.6 so 130 bpm.
      expect(
        find.text('Heart rate · 5 zones from threshold 160 bpm'),
        findsOneWidget,
      );
      expect(find.text('< 130 bpm'), findsOneWidget);
    },
  );

  testWidgets(
    'MyConditionScreen_ShouldShowNoZones_WhenTheRiderHasNeitherNumber',
    (tester) async {
      await openCondition(tester);

      expect(find.text('Zones'), findsNothing);
    },
  );

  testWidgets('ZonesSheet_ShouldSendFractions_WhenTheRiderEditsALimit', (
    tester,
  ) async {
    await withZones(tester);
    await openCondition(tester);
    await openSheet(tester);

    final power = find.byKey(const Key('zone-limit-power-1'));
    expect(tester.widget<TextField>(power).controller!.text, '138');
    await tester.enterText(power, '150');
    await tester.enterText(
      find.byKey(const Key('zone-limit-heart-rate-threshold-1')),
      '120',
    );
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('zones-save')));

    // 150 W of 250 is 0.60 and 120 bpm of 160 is 0.75; the sheet then shows the value the server kept.
    expect((await zoneSet(tester, 'power')).bounds.first, 0.6);
    expect((await zoneSet(tester, 'heart-rate-threshold')).bounds.first, 0.75);
    expect(tester.widget<TextField>(power).controller!.text, '150');
  });

  testWidgets(
    'ZonesSheet_ShouldRefuseToSave_WhenALimitIsNotHigherThanTheOneBefore',
    (tester) async {
      await withZones(tester);
      await openCondition(tester);
      await openSheet(tester);

      await tester.enterText(
        find.byKey(const Key('zone-limit-power-2')),
        '100',
      );
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('zones-save')));

      expect(
        find.text('Each zone\'s limit must be higher than the one before it.'),
        findsOneWidget,
      );
      expect((await zoneSet(tester, 'power')).custom, isFalse);
    },
  );

  testWidgets('ZonesSheet_ShouldKeepSaveInactive_UntilALimitDiffers', (
    tester,
  ) async {
    await withZones(tester);
    await openCondition(tester);
    await openSheet(tester);

    bool saveEnabled() =>
        tester
            .widget<FilledButton>(find.byKey(const Key('zones-save')))
            .onPressed !=
        null;
    final first = find.byKey(const Key('zone-limit-power-1'));

    expect(saveEnabled(), isFalse);

    await tester.enterText(first, '150');
    await tester.pump();
    expect(saveEnabled(), isTrue);

    await tester.enterText(first, '138');
    await tester.pump();
    expect(saveEnabled(), isFalse);
  });

  testWidgets(
    'MyConditionScreen_ShouldResetEverySet_WhenBackToAutomaticIsChosen',
    (tester) async {
      await withZones(tester);
      await tester.given(
        () async => (await accounts()).setZones(
          'power',
          SetZonesRequest(bounds: [0.6, 0.9, 1.05, 1.2, 1.4, 1.7]),
        ),
      );
      await openCondition(tester);

      await tapAndSettle(tester, find.byKey(const Key('zones-actions')));
      await tapAndSettle(tester, find.byKey(const Key('zones-reset')));
      expect(find.text('Use the standard zones?'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('confirm-zones-reset')));

      expect((await zoneSet(tester, 'power')).custom, isFalse);
      expect(find.text('< 138 W'), findsOneWidget);
    },
  );
}
