import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/features/training/training_screen.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found, false, true);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<void> openTraining(WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/training');
  }

  testWidgets(
    'TrainingScreen_ShouldBeManualOnlyWithNoSwitch_WhenAutoTrainingIsOffOnTheServer',
    (tester) async {
      await openTraining(tester);

      // The page is the same Manual page, and the Plan menu still lists Training.
      expect(find.byType(TrainingScreen), findsOneWidget);
      expect(find.byKey(const Key('training-approach')), findsNothing);
      expect(find.byKey(const Key('training-menu')), findsNothing);
      expect(find.byKey(const Key('training-values')), findsOneWidget);
      expect(find.byKey(const Key('training-add-goal')), findsOneWidget);
      expect(find.text('Goals →'), findsWidgets);
      expect(find.text('Events →'), findsWidgets);
      expect(find.text('Experimental'), findsNothing);
      expect(find.byKey(const Key('training-today')), findsNothing);
    },
  );

  testWidgets(
    'TrainingScreen_ShouldStayOnTraining_WhenASessionAddressIsOpenedWithAutoOff',
    (tester) async {
      await openTraining(tester);

      await goTo(
        tester,
        '/training/sessions/00000000-0000-0000-0000-000000000000',
      );

      expect(find.byType(TrainingScreen), findsOneWidget);
    },
  );
}
