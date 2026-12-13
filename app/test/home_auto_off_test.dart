import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found, false, true);

  setUp(() async => rider = await server.add('rider@example.com'));

  testWidgets(
    'HomeScreen_ShouldShowNoSessionCard_WhenAutoTrainingIsOffOnTheServer',
    (tester) async {
      await tester.given(
        () => server.startTraining(
          rider,
          days: [
            const [
              'monday',
              'tuesday',
              'wednesday',
              'thursday',
              'friday',
              'saturday',
              'sunday',
            ][DateTime.now().toUtc().weekday - 1],
          ],
        ),
      );
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server, as: rider);

      expect(find.byKey(const Key('home-today-training')), findsNothing);
      expect(find.byKey(const Key('home-today-empty')), findsOneWidget);
    },
  );
}
