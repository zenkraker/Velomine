import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';

Map<String, Object?> _route({
  required String ownerId,
  required String ownerName,
  String audience = 'club',
  String? hiddenBy,
}) => {
  'id': 'route-1',
  'name': 'Lake loop',
  'description': null,
  'surface': 'road',
  'distanceM': 48200.0,
  'climbingM': 620.0,
  'ownerId': ownerId,
  'ownerName': ownerName,
  'createdAt': '2026-11-01T09:00:00Z',
  'shared': audience != 'only_me',
  'audience': audience,
  'hiddenBy': hiddenBy,
  'latitude': [46.0, 46.01, 46.02],
  'longitude': [11.0, 11.01, 11.02],
  'elevation': [300.0, 350.0, 400.0],
};

Future<void> _tap(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> start(WidgetTester tester, FakeAccount who) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.signInBrowser(who);
    await startApp(tester, server.session(useCookies: true));
  }

  testWidgets(
    'RouteDetailScreen_ShouldSendTheReport_WhenAMemberReportsARoute',
    (tester) async {
      final owner = server.add('owner@example.com', name: 'Olga');
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(_route(ownerId: owner.id, ownerName: owner.name));
      await start(tester, rider);

      await goTo(tester, '/routes/route-1');
      await _tap(tester, const Key('route-actions'));
      await _tap(tester, const Key('report-route'));
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('route-report-send')))
            .onPressed,
        isNull,
      );
      await tester.enterText(
        find.byKey(const Key('route-report-reason')),
        'Private road',
      );
      await tester.pumpAndSettle();
      await _tap(tester, const Key('route-report-send'));

      expect(server.routeReports['route-1'], ['Private road']);
      expect(find.byKey(const Key('route-report-send')), findsNothing);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldOfferNoHide_WhenTheMemberModeratesNothing',
    (tester) async {
      final owner = server.add('owner@example.com', name: 'Olga');
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(_route(ownerId: owner.id, ownerName: owner.name));
      await start(tester, rider);

      await goTo(tester, '/routes/route-1');
      await _tap(tester, const Key('route-actions'));

      expect(find.byKey(const Key('report-route')), findsOneWidget);
      expect(find.byKey(const Key('hide-route')), findsNothing);
    },
  );

  testWidgets('RouteDetailScreen_ShouldHideTheRoute_WhenTheClubAdminConfirms', (
    tester,
  ) async {
    final rider = server.add('rider@example.com', name: 'Rita');
    final admin = server.add('admin@example.com', clubRole: 'owner');
    server.routeLibrary.add(_route(ownerId: rider.id, ownerName: rider.name));
    await start(tester, admin);

    await goTo(tester, '/routes/route-1');
    await _tap(tester, const Key('route-actions'));
    await _tap(tester, const Key('hide-route'));
    await _tap(tester, const Key('confirm-hide-route'));

    expect(server.routeLibrary.single['hiddenBy'], 'club');
  });

  testWidgets(
    'RouteDetailScreen_ShouldOfferNoHideForEveryoneRoutes_WhenTheMemberIsOnlyAClubAdmin',
    (tester) async {
      final rider = server.add('rider@example.com', name: 'Rita');
      final admin = server.add('admin@example.com', clubRole: 'owner');
      server.routeLibrary.add(
        _route(ownerId: rider.id, ownerName: rider.name, audience: 'everyone'),
      );
      await start(tester, admin);

      await goTo(tester, '/routes/route-1');
      await _tap(tester, const Key('route-actions'));

      expect(find.byKey(const Key('hide-route')), findsNothing);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldTellTheOwnerWhoHidIt_WhenTheRouteIsHidden',
    (tester) async {
      final rider = server.add('rider@example.com', name: 'Rita');
      server.routeLibrary.add(
        _route(ownerId: rider.id, ownerName: rider.name, hiddenBy: 'club'),
      );
      await start(tester, rider);

      await goTo(tester, '/routes/route-1');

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
      final rider = server.add('rider@example.com', name: 'Rita');
      server.routeLibrary.add(
        _route(ownerId: rider.id, ownerName: rider.name, hiddenBy: 'server'),
      );
      await start(tester, rider);

      await goTo(tester, '/routes');

      expect(find.byKey(const Key('route-hidden-route-1')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteReportsScreen_ShouldListReasonsAndHideAndShow_WhenAModeratorOpensIt',
    (tester) async {
      final rider = server.add('rider@example.com', name: 'Rita');
      final admin = server.add('admin@example.com', clubRole: 'owner');
      server.routeLibrary.add(_route(ownerId: rider.id, ownerName: rider.name));
      server.routeReports['route-1'] = ['Private road'];
      await start(tester, admin);

      await goTo(tester, '/routes');
      await _tap(tester, const Key('routes-actions'));
      await _tap(tester, const Key('open-route-reports'));

      expect(find.text('Lake loop'), findsOneWidget);
      expect(find.text('1 report'), findsOneWidget);
      expect(find.text('“Private road”'), findsOneWidget);

      await _tap(tester, const Key('hide-route-1'));
      expect(server.routeLibrary.single['hiddenBy'], 'club');
      expect(find.byKey(const Key('show-route-1')), findsOneWidget);

      await _tap(tester, const Key('show-route-1'));
      expect(server.routeLibrary.single['hiddenBy'], isNull);
      expect(find.byKey(const Key('hide-route-1')), findsOneWidget);
    },
  );

  testWidgets(
    'RouteDetailScreen_ShouldShowTheEstimateWithItsEffort_WhenTheRouteIsMeasured',
    (tester) async {
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        _route(ownerId: rider.id, ownerName: rider.name)
          ..['estimatedTimeS'] = 7500.0
          ..['isLoop'] = false,
      );
      await start(tester, rider);

      await goTo(tester, '/routes/route-1');

      expect(find.byKey(const Key('route-estimate')), findsOneWidget);
      expect(find.text('2 h 05 min'), findsOneWidget);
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
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        _route(ownerId: rider.id, ownerName: rider.name)..['isLoop'] = false,
      );
      await start(tester, rider);

      await goTo(tester, '/routes/route-1');

      expect(find.byKey(const Key('route-estimate')), findsNothing);
      expect(find.byKey(const Key('route-estimate-unknown')), findsOneWidget);
    },
  );

  testWidgets(
    'RoutesScreen_ShouldNotOfferReports_WhenTheMemberModeratesNothing',
    (tester) async {
      final rider = server.add('rider@example.com');
      await start(tester, rider);

      await goTo(tester, '/routes');

      expect(find.byKey(const Key('routes-actions')), findsNothing);
    },
  );

  testWidgets(
    'RouteReportsScreen_ShouldSayNothingWasReported_WhenThereAreNoReports',
    (tester) async {
      final admin = server.add('admin@example.com', clubRole: 'owner');
      await start(tester, admin);

      await goTo(tester, '/routes/reports');

      expect(find.byKey(const Key('no-route-reports')), findsOneWidget);
    },
  );
}
