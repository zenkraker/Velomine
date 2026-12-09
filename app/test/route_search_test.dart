import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/features/routes/routes_view_model.dart';

import 'fake_server.dart';

Map<String, Object?> _route(
  String id, {
  required String ownerId,
  required String ownerName,
  double latitude = 46.0,
  String surface = 'road',
  double? estimatedTimeS = 7500,
  bool reference = false,
  bool? isEasy = true,
  bool shared = true,
}) => {
  'id': id,
  'name': 'Route $id',
  'description': null,
  'surface': surface,
  'distanceM': 48200.0,
  'climbingM': 620.0,
  'ownerId': ownerId,
  'ownerName': ownerName,
  'createdAt': '2026-11-01T09:00:00Z',
  'shared': shared,
  'audience': shared ? 'club' : 'only_me',
  'hiddenBy': null,
  'latitude': [latitude, latitude + 0.01],
  'longitude': [11.0, 11.01],
  'elevation': [300.0, 350.0],
  'estimatedTimeS': estimatedTimeS,
  'reference': reference,
  'isEasy': isEasy,
};

void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<void> openSearch(WidgetTester tester, FakeAccount who) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    server.signInBrowser(who);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/routes?scope=search');
    // The map is ready and still: the search asks once.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  testWidgets('RouteSearch_ShouldShowPinsAndCards_WhenTheMapOpens', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    final olga = server.add('olga@example.com', name: 'Olga');
    server.routeLibrary.addAll([
      _route('1', ownerId: olga.id, ownerName: olga.name),
      _route('2', ownerId: rider.id, ownerName: rider.name, latitude: 46.2),
    ]);
    await openSearch(tester, rider);

    expect(find.byKey(const Key('route-search-map')), findsOneWidget);
    expect(find.byKey(const Key('map-pin-1')), findsOneWidget);
    expect(find.byKey(const Key('map-pin-2')), findsOneWidget);
    expect(find.byKey(const Key('search-route-1')), findsOneWidget);
    expect(find.text('Yours'), findsNothing);
    expect(find.textContaining('Added by Olga'), findsOneWidget);
    expect(find.text('About 2 h 05 min for you, at 122 W.'), findsNWidgets(2));
    expect(server.routeSearches, hasLength(1));
  });

  testWidgets(
    'RouteSearch_ShouldLabelTheReferenceEstimate_WhenTheRiderHasNoFtp',
    (tester) async {
      final rider = server.add('rider@example.com');
      server.routeLibrary.add(
        _route('1', ownerId: rider.id, ownerName: rider.name, reference: true),
      );
      await openSearch(tester, rider);

      expect(
        find.textContaining('for a reference rider, at 122 W'),
        findsOneWidget,
      );
      expect(find.textContaining('for you, at'), findsNothing);
    },
  );

  testWidgets('RouteSearch_ShouldSayThereIsNoTime_WhenTheLineHasNoElevation', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      _route(
        '1',
        ownerId: rider.id,
        ownerName: rider.name,
        estimatedTimeS: null,
        isEasy: null,
      ),
    );
    await openSearch(tester, rider);

    expect(find.text('No elevation, so no time estimate.'), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldChooseTheRoute_WhenItsPinIsTapped', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      _route('1', ownerId: rider.id, ownerName: rider.name),
    );
    await openSearch(tester, rider);

    await tester.tap(find.byKey(const Key('map-pin-1')));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(
      tester.element(find.byKey(const Key('route-search-map'))),
    );
    expect(container.read(routeSearchViewModelProvider).selectedId, '1');
    expect(
      container.read(routeSearchViewModelProvider).selected?.name,
      'Route 1',
    );
  });

  testWidgets('RouteSearch_ShouldAskWithTheExactControls_WhenTheyAreChosen', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      _route('1', ownerId: rider.id, ownerName: rider.name, surface: 'gravel'),
    );
    await openSearch(tester, rider);

    await tester.tap(find.byKey(const Key('routes-surface')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routes-surface-gravel')));
    await tester.pumpAndSettle();
    expect(server.routeSearches.last['surface'], 'gravel');
    expect(find.byKey(const Key('search-route-1')), findsOneWidget);

    await tester.tap(find.byKey(const Key('routes-surface')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('routes-surface-road')));
    await tester.pumpAndSettle();
    expect(server.routeSearches.last['surface'], 'road');
    expect(find.byKey(const Key('search-route-1')), findsNothing);
    expect(find.byKey(const Key('route-search-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('route-search-easy')));
    await tester.pumpAndSettle();
    expect(server.routeSearches.last['easy'], 'true');

    await tester.tap(find.text('Up to 2 h'));
    await tester.pumpAndSettle();
    expect(server.routeSearches.last['maxTimeS'], '7200.0');

    await tester.tap(find.text('Up to 30 km'));
    await tester.pumpAndSettle();
    expect(server.routeSearches.last['maxDistanceM'], '30000.0');
  });

  testWidgets('RouteSearch_ShouldAskOnceTheMapIsStill_WhenItIsPanned', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    await openSearch(tester, rider);
    final before = server.routeSearches.length;

    await tester.drag(
      find.byKey(const Key('route-search-map')),
      const Offset(-120, 40),
    );
    await tester.pump(const Duration(milliseconds: 100));
    // Still moving: nothing is asked yet.
    expect(server.routeSearches, hasLength(before));

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(server.routeSearches, hasLength(before + 1));
  });

  Future<void> typeSentence(WidgetTester tester, String text) async {
    await tester.enterText(
      find.byKey(const Key('route-search-sentence')),
      text,
    );
    await tester.tap(find.byKey(const Key('route-search-sentence-send')));
    await tester.pumpAndSettle();
  }

  testWidgets('RouteSearch_ShouldApplyTheWishes_WhenASentenceIsTyped', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    await openSearch(tester, rider);

    await typeSentence(tester, 'a steep climb and I want to sweat');

    expect(server.routeIntentTexts, ['a steep climb and I want to sweat']);
    expect(find.byKey(const Key('wish-steep')), findsOneWidget);
    expect(find.byKey(const Key('wish-hard')), findsOneWidget);
    expect(server.routeSearches.last['intents'], 'steep,hard');
    // The word list answered, and the rider is told.
    expect(find.byKey(const Key('route-search-words')), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('wish-hard')),
        matching: find.byIcon(Icons.clear),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('wish-hard')), findsNothing);
    expect(server.routeSearches.last['intents'], 'steep');

    await typeSentence(tester, '');
    expect(find.byKey(const Key('wish-steep')), findsNothing);
    expect(server.routeSearches.last.containsKey('intents'), isFalse);
  });

  testWidgets('RouteSearch_ShouldAskWhichWishWasMeant_WhenTwoPullApart', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    await openSearch(tester, rider);

    await typeSentence(tester, 'easy but hard and a loop');

    // Neither of the two applies yet; the loop does.
    expect(find.byKey(const Key('wish-conflict-easy-hard')), findsOneWidget);
    expect(find.byKey(const Key('wish-loop')), findsOneWidget);
    expect(find.byKey(const Key('wish-easy')), findsNothing);
    expect(server.routeSearches.last['intents'], 'loop');

    await tester.tap(find.byKey(const Key('choose-easy')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wish-conflict-easy-hard')), findsNothing);
    expect(find.byKey(const Key('wish-easy')), findsOneWidget);
    expect(find.byKey(const Key('wish-hard')), findsNothing);
    expect(server.routeSearches.last['intents'], 'loop,easy');
  });

  testWidgets(
    'RouteSearch_ShouldNameWhatItCouldNotUse_WhenAWishCannotBeMeasured',
    (tester) async {
      final rider = server.add('rider@example.com');
      await openSearch(tester, rider);

      await typeSentence(tester, 'scenic and easy');

      expect(find.text("Couldn't use: scenic"), findsOneWidget);
      // The rest of the sentence still applies.
      expect(find.byKey(const Key('wish-easy')), findsOneWidget);
      expect(server.routeSearches.last['intents'], 'easy');
    },
  );

  testWidgets(
    'RouteSearch_ShouldKeepTheSearchAsItWas_WhenTheSentenceCannotBeRead',
    (tester) async {
      final rider = server.add('rider@example.com');
      await openSearch(tester, rider);
      final before = server.routeSearches.length;
      server.failing.add('/api/v1/routes/intents');

      await typeSentence(tester, 'easy');

      expect(find.byKey(const Key('wish-easy')), findsNothing);
      expect(server.routeSearches, hasLength(before));
    },
  );

  testWidgets('RouteSearch_ShouldOpenTheRoute_WhenOpenRouteIsTapped', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      _route('1', ownerId: rider.id, ownerName: rider.name),
    );
    await openSearch(tester, rider);

    await tester.tap(find.byKey(const Key('search-route-1')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Open route'));
    await tester.tap(find.text('Open route'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('route-title')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldSayThereAreMore_WhenTheServerHasMore', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    for (var i = 0; i < 51; i++) {
      server.routeLibrary.add(
        _route(
          'r$i',
          ownerId: rider.id,
          ownerName: rider.name,
          latitude: 46 + i * 0.001,
        ),
      );
    }
    await openSearch(tester, rider);

    expect(find.byKey(const Key('route-search-more')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldOfferARetry_WhenTheSearchFails', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.failing.add('/api/v1/routes/search');
    await openSearch(tester, rider);

    expect(find.byKey(const Key('retry-route-search')), findsOneWidget);
  });

  testWidgets('RouteSearch_ShouldListTheShortestFirst_WhenSortedShortest', (
    tester,
  ) async {
    final rider = server.add('rider@example.com');
    server.routeLibrary.add(
      _route('1', ownerId: rider.id, ownerName: rider.name),
    );
    await openSearch(tester, rider);
    expect(find.byKey(const Key('route-search-rail')), findsOneWidget);
    await tester.tap(find.byKey(const Key('routes-sort')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('routes-sort-newest')), findsNothing);
    await tester.tap(find.byKey(const Key('routes-sort-shortest')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('search-route-1')), findsOneWidget);
  });
}
