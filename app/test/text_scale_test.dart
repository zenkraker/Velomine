import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'real_server.dart';

/// The five screens a member keeps open, at the largest text the system offers on a phone.
void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  // One read ride, which also leaves its notification.
  setUp(() async {
    rider = await server.add('rider@example.com');
    await server.upload(rider);
  });

  Future<void> open(
    WidgetTester tester, {
    String path = '',
    double textScale = 2,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await startApp(tester, server, as: rider);
    if (path.isNotEmpty) await goTo(tester, path);
  }

  for (final (path, name) in [
    ('', 'home'),
    ('/home/activities', 'activities'),
    ('/record', 'record'),
    ('/progress/totals', 'totals'),
    ('/bikes', 'bikes'),
  ]) {
    testWidgets('${name}_ShouldLayOutWithoutClipping_WhenTextIsTwiceTheSize', (
      tester,
    ) async {
      stillSkeletons(tester);
      await open(tester, path: path);

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('bikeForm_ShouldLayOutWithoutClipping_WhenTextIsTwiceTheSize', (
    tester,
  ) async {
    await open(tester, path: '/bikes');
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));

    expect(find.byKey(const Key('bike-name')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile_ShouldLayOutWithoutClipping_WhenTextIsTwiceTheSize', (
    tester,
  ) async {
    await open(tester);
    await openAccount(tester, 'profile');

    expect(find.byKey(const Key('profile-name')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
