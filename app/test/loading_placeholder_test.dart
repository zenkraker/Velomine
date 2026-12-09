import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/home_shell.dart';
import 'package:velomine/core/placeholder_block.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
  });

  testWidgets('RidesScreen_ShouldShowPlaceholderCards_WhenTheLoadIsRunning', (
    tester,
  ) async {
    stillSkeletons(tester);
    final gate = server.delayNext('/api/v1/rides');

    await startApp(tester, server.session(useCookies: true));

    expect(find.byKey(const Key('rides-loading')), findsOneWidget);
    expect(find.byType(PlaceholderBlock), findsNWidgets(5));

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('rides-loading')), findsNothing);
  });

  testWidgets(
    'RidesScreen_ShouldNeverShowNoActivitiesYet_WhenItOpensBeforeTheLoadStarts',
    (tester) async {
      stillSkeletons(tester);
      final gate = server.delayNext('/api/v1/rides');
      await startApp(tester, server.session(useCookies: true), settle: false);

      // Every frame from the first one, with the request still unanswered.
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.byKey(const Key('no-rides')), findsNothing);
      }
      expect(find.byKey(const Key('rides-loading')), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('no-rides')), findsOneWidget);
    },
  );

  testWidgets(
    'RideDetailScreen_ShouldShowPlaceholderStats_WhenTheLoadIsRunning',
    (tester) async {
      stillSkeletons(tester);
      server.rides.add(rideJson('ride-1', 'ready', distanceM: 24500));
      await startApp(tester, server.session(useCookies: true));

      final gate = server.delayNext('/api/v1/rides/ride-1');
      await tester.tap(find.byKey(const Key('ride-ride-1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('ride-loading')), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ride-loading')), findsNothing);
    },
  );

  testWidgets(
    'ProgressScreen_ShouldShowPlaceholderCharts_WhenTheLoadIsRunning',
    (tester) async {
      stillSkeletons(tester);
      tester.view.physicalSize = const Size(1000, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));

      final gate = server.delayNext('/api/v1/analytics/totals');
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/progress');

      expect(find.byKey(const Key('totals-loading')), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('totals-loading')), findsNothing);
    },
  );

  for (final (name, route, path, key) in [
    (
      'FitnessScreen',
      '/progress/fitness',
      '/api/v1/analytics/training',
      'fitness-loading',
    ),
    (
      'PowerScreen',
      '/progress/power',
      '/api/v1/analytics/power-curve',
      'power-loading',
    ),
  ]) {
    testWidgets('${name}_ShouldShowTheLoadingState_WhenTheFirstLoadIsRunning', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1000, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));

      final gate = server.delayNext(path);
      GoRouter.of(tester.element(find.byType(HomeShell))).go(route);
      // The spinner never settles, so the page is pumped by hand.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byKey(Key(key)), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(Key(key)), findsNothing);
    });
  }
}
