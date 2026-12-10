import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  // Each test searches its own patch of the map, which no other test of the shared server has routes in.
  late double homeLat, homeLon;
  final places = Random();
  useRealServer((found) => server = found);

  setUp(() async {
    rider = await server.add('rider@example.com');
    homeLat = -50 + places.nextDouble() * 100;
    homeLon = -170 + places.nextDouble() * 340;
  });

  /// A route of [points] points going north from [northOf] degrees above the home, about 111 m apart.
  Future<String> route(
    TestAccount owner, {
    String name = 'Lake loop',
    String surface = 'road',
    String audience = 'only_me',
    double northOf = 0,
    int points = 20,
    bool heights = true,
  }) async => (await RoutesApi(await server.as(owner)).createRoute(
    CreateRouteRequest(
      name: name,
      surface: surface,
      audience: Optional.present(audience),
      latitude: Optional.present([
        for (var i = 0; i < points; i++) homeLat + northOf + i * 0.001,
      ]),
      longitude: Optional.present([for (var i = 0; i < points; i++) homeLon]),
      elevation: Optional.present(
        heights ? [for (var i = 0; i < points; i++) 300.0 + i * 2] : null,
      ),
    ),
  ))!.id;

  Iterable<String> searches() =>
      server.client.requests.where((r) => r == 'GET /api/v1/routes/search');

  Map<String, String> lastSearch() => server.client.sent
      .lastWhere((u) => u.path == '/api/v1/routes/search')
      .queryParameters;

  Future<void> openSearch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: rider,
      homeLocationStore: MemoryHomeLocationStore()
        ..value = (latitude: homeLat, longitude: homeLon),
    );
    await goTo(tester, '/routes?scope=search');
    // The map is ready and still: the search asks once.
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
  }

  testWidgets('RouteSearch_ShouldShowPinsAndCards_WhenTheMapOpens', (
    tester,
  ) async {
    final (olgas, mine) = await tester.given(() async {
      final olga = await server.add('olga@example.com', name: 'Olga');
      await server.club(olga, members: [rider]);
      // The rider's own estimate needs an FTP and a weight.
      await AccountsApi(await server.as(rider)).updateProfile(
        UpdateProfileRequest(
          displayName: rider.name,
          ftpW: 200,
          weightKg: 70,
          birthYear: null,
          timeZone: 'UTC',
          firstDayOfWeek: 'monday',
        ),
      );
      return (
        await route(olga, audience: 'club'),
        await route(rider, northOf: 0.02),
      );
    });
    await openSearch(tester);

    for (final id in [olgas, mine]) {
      expect(find.byKey(Key('map-pin-$id')), findsOneWidget);
      expect(find.byKey(Key('search-route-$id')), findsOneWidget);
    }
    expect(find.textContaining('Added by Olga'), findsOneWidget);
    // Each estimate is the rider's own, at 65 % of their 200 W.
    expect(find.textContaining('for you, at 130 W.'), findsNWidgets(2));
    expect(searches(), hasLength(1));
  });

  testWidgets(
    'RouteSearch_ShouldLabelTheReferenceEstimate_WhenTheRiderHasNoFtp',
    (tester) async {
      await tester.given(() => route(rider));
      await openSearch(tester);

      expect(find.textContaining('for a reference rider, at'), findsOneWidget);
      expect(find.textContaining('for you, at'), findsNothing);
    },
  );

  testWidgets('RouteSearch_ShouldSayThereIsNoTime_WhenTheLineHasNoElevation', (
    tester,
  ) async {
    await tester.given(() => route(rider, heights: false));
    await openSearch(tester);

    expect(find.text('No elevation, so no time estimate.'), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldOpenTheRoute_WhenItsPinIsChosen', (
    tester,
  ) async {
    final id = await tester.given(() => route(rider));
    await openSearch(tester);

    await tapAndSettle(tester, find.byKey(Key('map-pin-$id')));
    await tester.ensureVisible(find.text('Open route'));
    await tapAndSettle(tester, find.text('Open route'));

    expect(find.byKey(const Key('route-title')), findsOneWidget);
    expect(server.client.requests, contains('GET /api/v1/routes/$id'));
  });

  testWidgets('RouteSearch_ShouldOpenTheRoute_WhenItsCardIsChosen', (
    tester,
  ) async {
    final id = await tester.given(() => route(rider));
    await openSearch(tester);

    await tapAndSettle(tester, find.byKey(Key('search-route-$id')));
    await tester.ensureVisible(find.text('Open route'));
    await tapAndSettle(tester, find.text('Open route'));

    expect(find.byKey(const Key('route-title')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldAskWithTheExactControls_WhenTheyAreChosen', (
    tester,
  ) async {
    final id = await tester.given(() => route(rider, surface: 'gravel'));
    await openSearch(tester);

    await tapAndSettle(tester, find.byKey(const Key('routes-surface')));
    await tapAndSettle(tester, find.byKey(const Key('routes-surface-gravel')));
    expect(lastSearch()['surface'], 'gravel');
    expect(find.byKey(Key('search-route-$id')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('routes-surface')));
    await tapAndSettle(tester, find.byKey(const Key('routes-surface-road')));
    expect(lastSearch()['surface'], 'road');
    expect(find.byKey(Key('search-route-$id')), findsNothing);
    expect(find.byKey(const Key('route-search-empty')), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('route-search-easy')));
    expect(lastSearch()['easy'], 'true');

    await tapAndSettle(tester, find.text('Up to 2 h'));
    expect(lastSearch()['maxTimeS'], '7200.0');

    await tapAndSettle(tester, find.text('Up to 30 km'));
    expect(lastSearch()['maxDistanceM'], '30000.0');
  });

  testWidgets('RouteSearch_ShouldAskOnceTheMapIsStill_WhenItIsPanned', (
    tester,
  ) async {
    await openSearch(tester);
    final before = searches().length;

    await tester.drag(
      find.byKey(const Key('route-search-map')),
      const Offset(-120, 40),
    );
    await tester.pump(const Duration(milliseconds: 100));
    // Still moving: nothing is asked yet.
    expect(searches(), hasLength(before));

    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);

    expect(searches(), hasLength(before + 1));
  });

  Future<void> typeSentence(WidgetTester tester, String text) async {
    await tester.enterText(
      find.byKey(const Key('route-search-sentence')),
      text,
    );
    await tapAndSettle(
      tester,
      find.byKey(const Key('route-search-sentence-send')),
    );
  }

  testWidgets('RouteSearch_ShouldApplyTheWishes_WhenASentenceIsTyped', (
    tester,
  ) async {
    await openSearch(tester);

    // "steep climb" and "sweat" are on the server's word list (the test server has no model).
    await typeSentence(tester, 'a steep climb and I want to sweat');

    expect(find.byKey(const Key('wish-steep')), findsOneWidget);
    expect(find.byKey(const Key('wish-hard')), findsOneWidget);
    expect(lastSearch()['intents']?.split(',').toSet(), {'steep', 'hard'});
    // The word list answered, and the rider is told.
    expect(find.byKey(const Key('route-search-words')), findsOneWidget);

    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byKey(const Key('wish-hard')),
        matching: find.byIcon(Icons.clear),
      ),
    );
    expect(find.byKey(const Key('wish-hard')), findsNothing);
    expect(lastSearch()['intents'], 'steep');

    await typeSentence(tester, '');
    expect(find.byKey(const Key('wish-steep')), findsNothing);
    expect(lastSearch().containsKey('intents'), isFalse);
  });

  testWidgets('RouteSearch_ShouldAskWhichWishWasMeant_WhenTwoPullApart', (
    tester,
  ) async {
    await openSearch(tester);

    await typeSentence(tester, 'easy but hard and a loop');

    // Neither of the two applies yet; the loop does.
    expect(find.byKey(const Key('wish-conflict-easy-hard')), findsOneWidget);
    expect(find.byKey(const Key('wish-loop')), findsOneWidget);
    expect(find.byKey(const Key('wish-easy')), findsNothing);
    expect(lastSearch()['intents'], 'loop');

    await tapAndSettle(tester, find.byKey(const Key('choose-easy')));

    expect(find.byKey(const Key('wish-conflict-easy-hard')), findsNothing);
    expect(find.byKey(const Key('wish-easy')), findsOneWidget);
    expect(find.byKey(const Key('wish-hard')), findsNothing);
    expect(lastSearch()['intents'], 'loop,easy');
  });

  testWidgets(
    'RouteSearch_ShouldNameWhatItCouldNotUse_WhenAWishCannotBeMeasured',
    (tester) async {
      await openSearch(tester);

      await typeSentence(tester, 'scenic and easy');

      expect(find.text("Couldn't use: scenic"), findsOneWidget);
      // The rest of the sentence still applies.
      expect(find.byKey(const Key('wish-easy')), findsOneWidget);
      expect(lastSearch()['intents'], 'easy');
    },
  );

  testWidgets(
    'RouteSearch_ShouldKeepTheSearchAsItWas_WhenTheSentenceCannotBeRead',
    (tester) async {
      await openSearch(tester);
      final before = searches().length;
      server.client.failing.add('/api/v1/routes/intents');

      await typeSentence(tester, 'easy');

      expect(find.byKey(const Key('wish-easy')), findsNothing);
      expect(searches(), hasLength(before));
    },
  );

  testWidgets('RouteSearch_ShouldSayThereAreMore_WhenTheServerHasMore', (
    tester,
  ) async {
    // The server answers fifty at most.
    await tester.given(() async {
      for (var i = 0; i < 51; i++) {
        await route(rider, northOf: i * 0.0005, points: 2);
      }
    });
    await openSearch(tester);

    expect(find.byKey(const Key('route-search-more')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldOfferARetry_WhenTheSearchFails', (
    tester,
  ) async {
    server.client.failing.add('/api/v1/routes/search');
    await openSearch(tester);

    expect(find.byKey(const Key('retry-route-search')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldListTheShortestFirst_WhenSortedShortest', (
    tester,
  ) async {
    final (long, short) = await tester.given(
      () async => (
        await route(rider, points: 40),
        await route(rider, northOf: 0.05, points: 5),
      ),
    );
    await openSearch(tester);

    await tapAndSettle(tester, find.byKey(const Key('routes-sort')));
    await tapAndSettle(tester, find.byKey(const Key('routes-sort-shortest')));

    expect(
      tester.getTopLeft(find.byKey(Key('search-route-$short'))).dy,
      lessThan(tester.getTopLeft(find.byKey(Key('search-route-$long'))).dy),
    );
  });
}
