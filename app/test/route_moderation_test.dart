import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await settle(tester);
  await tapAndSettle(tester, find.byKey(key));
}

void main() {
  late RealServer server;
  // Olga's route, in the club Ada runs and Rita rides in.
  late TestAccount olga, rita, ada;
  useRealServer((found) => server = found);

  setUp(() async {
    olga = await server.add('owner@example.com', name: 'Olga');
    rita = await server.add('rider@example.com', name: 'Rita');
    ada = await server.add('admin@example.com', name: 'Ada');
    await server.club(ada, members: [olga, rita]);
  });

  /// Olga's "Lake loop": 20 points north, about 2.2 km, climbing 100 m when it has heights.
  Future<String> route(
    WidgetTester tester, {
    String audience = 'club',
    bool heights = true,
  }) => tester.given(
    () async => (await RoutesApi(await server.as(olga)).createRoute(
      CreateRouteRequest(
        name: 'Lake loop',
        surface: 'road',
        audience: Optional.present(audience),
        latitude: Optional.present([
          for (var i = 0; i < 20; i++) 46 + i * 0.001,
        ]),
        longitude: Optional.present([for (var i = 0; i < 20; i++) 11.0]),
        elevation: Optional.present(
          heights ? [for (var i = 0; i < 20; i++) 300.0 + i * 100 / 19] : null,
        ),
      ),
    ))!.id,
  );

  Future<RoutesApi> routesAs(TestAccount account) async =>
      RoutesApi(await server.as(account));

  Future<void> start(WidgetTester tester, TestAccount who) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: who);
  }

  testWidgets(
    'RouteDetailScreen_ShouldSendTheReport_WhenAMemberReportsARoute',
    (tester) async {
      final id = await route(tester);
      await start(tester, rita);

      await goTo(tester, '/routes/$id');
      await _tap(tester, const Key('route-actions'));
      await _tap(tester, const Key('report-route'));
      // Nothing to send until there is a reason.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('report-send')))
            .onPressed,
        isNull,
      );
      await tester.enterText(
        find.byKey(const Key('report-reason')),
        'Private road',
      );
      await settle(tester);
      await _tap(tester, const Key('report-send'));

      expect(find.byKey(const Key('report-send')), findsNothing);
      final reports = await tester.given(
        () async => (await (await routesAs(ada)).listRouteReports())!.routes,
      );
      expect(reports.single.reasons, ['Private road']);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldOfferNoHide_WhenTheMemberModeratesNothing',
    (tester) async {
      final id = await route(tester);
      await start(tester, rita);

      await goTo(tester, '/routes/$id');
      await _tap(tester, const Key('route-actions'));

      expect(find.byKey(const Key('report-route')), findsOneWidget);
      expect(find.byKey(const Key('hide-route')), findsNothing);
    },
  );

  testWidgets('RouteDetailScreen_ShouldHideTheRoute_WhenTheClubAdminConfirms', (
    tester,
  ) async {
    final id = await route(tester);
    await start(tester, ada);

    await goTo(tester, '/routes/$id');
    await _tap(tester, const Key('route-actions'));
    await _tap(tester, const Key('hide-route'));
    await _tap(tester, const Key('confirm-hide-route'));

    final hidden = await tester.given(
      () async => (await (await routesAs(olga)).getRoute(id))!.hiddenBy,
    );
    expect(hidden, 'club');
  });

  testWidgets(
    'RouteDetailScreen_ShouldOfferNoHideForEveryoneRoutes_WhenTheMemberIsOnlyAClubAdmin',
    (tester) async {
      final id = await route(tester, audience: 'everyone');
      await start(tester, ada);

      await goTo(tester, '/routes/$id');
      await _tap(tester, const Key('route-actions'));

      expect(find.byKey(const Key('hide-route')), findsNothing);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldTellTheOwnerWhoHidIt_WhenTheRouteIsHidden',
    (tester) async {
      final id = await route(tester);
      await tester.given(() async => (await routesAs(ada)).hideRoute(id));
      await start(tester, olga);

      await goTo(tester, '/routes/$id');

      expect(find.byKey(const Key('route-hidden')), findsOneWidget);
      expect(
        find.textContaining('A club admin hid this route'),
        findsOneWidget,
      );
      // The owner cannot report their own route: there is no entry for it.
      await _tap(tester, const Key('route-actions'));
      expect(find.byKey(const Key('report-route')), findsNothing);
    },
  );

  testWidgets(
    'RoutesScreen_ShouldBadgeAHiddenRoute_WhenTheOwnerListsTheirRoutes',
    (tester) async {
      final id = await route(tester, audience: 'everyone');
      await tester.given(
        () async => RoutesApi(await server.admin()).hideRoute(id),
      );
      await start(tester, olga);

      await goTo(tester, '/routes?scope=mine');

      expect(find.byKey(Key('route-hidden-$id')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteReportsScreen_ShouldListReasonsAndHideAndShow_WhenAModeratorOpensIt',
    (tester) async {
      final id = await route(tester);
      await tester.given(
        () async =>
            (await routesAs(rita))
                .reportRoute(id, ReportRouteRequest(reason: 'Private road')),
      );
      await start(tester, ada);

      await goTo(tester, '/routes?scope=mine');
      await _tap(tester, const Key('open-route-reports'));

      expect(find.text('Lake loop'), findsOneWidget);
      expect(find.text('1 report'), findsOneWidget);
      expect(find.text('“Private road”'), findsOneWidget);

      Future<String?> hiddenBy() => tester.given(
        () async => (await (await routesAs(olga)).getRoute(id))!.hiddenBy,
      );
      await _tap(tester, Key('hide-$id'));
      expect(await hiddenBy(), 'club');

      await _tap(tester, Key('show-$id'));
      expect(await hiddenBy(), isNull);
      expect(find.byKey(Key('hide-$id')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldShowTheEstimateWithItsEffort_WhenTheRouteIsMeasured',
    (tester) async {
      final id = await route(tester);
      await start(tester, olga);

      await goTo(tester, '/routes/$id');

      expect(find.byKey(const Key('route-estimate')), findsOneWidget);
      expect(
        find.text(
          'An estimate for a 75 kg rider at an easy effort, 65 % of FTP. It is the same for every rider.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldSayThereIsNoEstimate_WhenTheLineHasNoElevation',
    (tester) async {
      final id = await route(tester, heights: false);
      await start(tester, olga);

      await goTo(tester, '/routes/$id');

      expect(find.byKey(const Key('route-estimate')), findsNothing);
      expect(find.byKey(const Key('route-estimate-unknown')), findsOneWidget);
    },
  );

  testWidgets(
    'RoutesScreen_ShouldNotOfferReports_WhenTheMemberModeratesNothing',
    (tester) async {
      await start(tester, rita);

      await goTo(tester, '/routes?scope=mine');

      expect(find.byKey(const Key('open-route-reports')), findsNothing);
    },
  );

  testWidgets(
    'RouteReportsScreen_ShouldSayNothingWasReported_WhenThereAreNoReports',
    (tester) async {
      await start(tester, ada);

      await goTo(tester, '/routes/reports');

      expect(find.byKey(const Key('no-route-reports')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldTakeTheRoutesAway_WhenTheMemberBlocksTheirOwner',
    (tester) async {
      final id = await route(tester);
      await start(tester, rita);
      await goTo(tester, '/routes/$id');
      await _tap(tester, const Key('route-actions'));
      await _tap(tester, Key('block-rider-${olga.id}'));
      await _tap(tester, const Key('confirm-block-rider'));

      expect(find.byKey(const Key('route-title')), findsNothing);
      expect(find.text('Lake loop'), findsNothing);

      // Undone where the message said.
      await goTo(tester, '/privacy');
      expect(find.text('Olga'), findsOneWidget);
      await _tap(tester, Key('unblock-${olga.id}'));
      expect(find.text('You have not blocked anyone.'), findsOneWidget);
      await goTo(tester, '/routes/$id');
      expect(find.byKey(const Key('route-title')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldOfferNothingAboutTheRider_WhenTheRouteIsTheirOwn',
    (tester) async {
      final id = await route(tester);
      await start(tester, olga);

      await goTo(tester, '/routes/$id');
      await _tap(tester, const Key('route-actions'));

      expect(find.byKey(Key('report-rider-${olga.id}')), findsNothing);
      expect(find.byKey(Key('block-rider-${olga.id}')), findsNothing);
    },
  );
}
