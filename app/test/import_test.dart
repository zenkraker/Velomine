import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  late XFile archive;
  useRealServer((found) => server = found);

  // Three rides on different mornings; the member uploaded the first one already.
  setUp(() async {
    rider = await server.add('rider@example.com');
    final rides = [
      for (final day in [2, 3, 4])
        gpxRide(start: DateTime.utc(2026, 11, day, 7)),
    ];
    await server.upload(rider, file: rides.first);
    archive = XFile.fromData(
      stravaArchive({'111': rides[0], '222': rides[1], '333': rides[2]}),
      // A picked file has a path; on the test machine the name is read from it.
      path: 'export_166520172.zip',
    );
  });

  Future<void> startImport(WidgetTester tester) async {
    await startApp(tester, server, as: rider, pickFile: () async => archive);
    await tapAndSettle(tester, find.byKey(const Key('upload')));
    await tapAndSettle(tester, find.byKey(const Key('import-strava')));
  }

  testWidgets('RidesScreen_ShouldOpenTheImport_WhenAStravaArchiveIsChosen', (
    tester,
  ) async {
    await startImport(tester);
    await waitFor(tester, find.byKey(const Key('import-back')));

    expect(server.client.requests, contains('POST /api/v1/rides/imports'));
    expect(find.byKey(const Key('import-imported')), findsOneWidget);
    expect(find.text('2 activities imported'), findsOneWidget);
    expect(find.text('1 activity was already here'), findsOneWidget);
    // The count read of the total is the card's number, and the way out is the quiet button under it.
    expect(find.byKey(const Key('import-progress')), findsOneWidget);
    expect(find.textContaining('of 3 activities read'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Back to activities'),
      findsOneWidget,
    );
  });

  // The reading page on a phone and on a desktop: the card and its number never overflow.
  testWidgets('ImportScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await startImport(tester);
    await waitFor(tester, find.byKey(const Key('import-back')));

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('import-status')), findsOneWidget);
    });
  });

  testWidgets('RidesScreen_ShouldSayWhy_WhenTheServerRefusesTheArchive', (
    tester,
  ) async {
    // A ride file where the export should be: the server answers 400 and opens no import.
    archive = XFile.fromData(gpxRide(), path: 'morning.gpx');
    await startImport(tester);

    expect(find.byKey(const Key('import-back')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(
          'This is not a Strava export: it has no activities.csv.',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RidesScreen_ShouldImportNothing_WhenThePickerIsCancelled', (
    tester,
  ) async {
    await startApp(tester, server, as: rider);

    await tapAndSettle(tester, find.byKey(const Key('upload')));
    await tapAndSettle(tester, find.byKey(const Key('import-strava')));

    expect(
      server.client.requests,
      isNot(contains('POST /api/v1/rides/imports')),
    );
  });
}
