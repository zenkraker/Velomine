import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:velomine/core/widgets/source_note.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// Where the FTP came from: the line under the My Condition field, and the history sheet from the progress menu.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  final today = DateFormat.yMMMd().format(DateTime.now().toUtc());

  Future<void> setFtp(WidgetTester tester, int watts, [String? source]) =>
      tester.given(
        () async => AccountsApi(await server.as(rider)).setFtp(
          source == null
              ? SetFtpRequest(ftpW: watts)
              : SetFtpRequest(ftpW: watts, source_: Optional.present(source)),
        ),
      );

  Future<void> openPower(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/progress/power');
  }

  Future<void> openHistory(WidgetTester tester) async {
    await openPower(tester);
    await tapAndSettle(tester, find.byKey(const Key('power-actions')));
    await tapAndSettle(tester, find.byKey(const Key('power-ftp-history')));
  }

  testWidgets('MyConditionScreen_ShouldSayWhereTheFtpCameFrom_WhenItWasTyped', (
    tester,
  ) async {
    await setFtp(tester, 250);
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await startApp(tester, server, as: rider);
    await goTo(tester, '/condition');

    expect(
      tester
          .widget<TextField>(find.byKey(const Key('condition-ftp')))
          .controller!
          .text,
      '250',
    );
    expect(
      tester
          .widget<SourceNote>(find.byKey(const Key('condition-ftp-source')))
          .text,
      'Set by you on $today',
    );
  });

  testWidgets(
    'PowerSummary_ShouldRecordTheEstimate_WhenTheSuggestionIsAdopted',
    (tester) async {
      // 25 minutes at 280 W: the best 20 minutes × 0.95 = 266 W (P6).
      await tester.given(
        () => server.upload(
          rider,
          file: gpxRide(
            start: DateTime.now().toUtc().subtract(const Duration(days: 2)),
            seconds: 1500,
            power: (_) => 280,
          ),
        ),
      );
      await openPower(tester);

      final useFtp = find.byKey(const Key('use-ftp'));
      await tester.scrollUntilVisible(
        useFtp,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tapAndSettle(tester, useFtp);

      final (profile, history) = await tester.given(() async {
        final api = AccountsApi(await server.as(rider));
        return ((await api.getProfile())!, (await api.getFtpHistory())!);
      });
      expect(profile.ftpW, 266);
      expect(history.entries.first.source_, 'estimate');
    },
  );

  testWidgets('FtpHistorySheet_ShouldListDateWattsAndSource_WhenThereAreTwo', (
    tester,
  ) async {
    await setFtp(tester, 250);
    await setFtp(tester, 266, 'estimate');

    await openHistory(tester);

    ListTile row(int i) =>
        tester.widget<ListTile>(find.byKey(Key('ftp-history-$i')));
    expect((row(0).title! as AppText).data, '266 W');
    expect((row(1).title! as AppText).data, '250 W');
    expect((row(0).subtitle! as AppText).data, '$today · From the estimate');
    expect((row(1).subtitle! as AppText).data, '$today · You typed it');
    expect(find.byKey(const Key('ftp-history-empty')), findsNothing);
  });

  testWidgets('FtpHistorySheet_ShouldSayThereIsNothingToCompare_WhenOnlyOne', (
    tester,
  ) async {
    await setFtp(tester, 250);

    await openHistory(tester);

    expect(find.byKey(const Key('ftp-history-empty')), findsOneWidget);
    expect(find.byKey(const Key('ftp-history-0')), findsNothing);
  });
}
