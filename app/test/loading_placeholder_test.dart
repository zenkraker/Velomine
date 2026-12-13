import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  testWidgets(
    'RidesScreen_ShouldNeverShowNoActivitiesYet_WhenItOpensBeforeTheLoadStarts',
    (tester) async {
      stillSkeletons(tester);
      final gate = server.client.delayNext('/api/v1/rides');
      await startApp(tester, server, as: rider, wait: false);
      await goTo(tester, '/home/activities');

      // Every frame from the first one, with the request still unanswered.
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byKey(const Key('no-rides')), findsNothing);
      }
      expect(find.byKey(const Key('rides-loading')), findsOneWidget);

      gate.complete();
      await settle(tester);
      expect(find.byKey(const Key('no-rides')), findsOneWidget);
    },
  );
}
