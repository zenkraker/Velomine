import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/widgets/page_scaffold.dart';
import 'package:velomine/core/widgets/section_card.dart';
import 'package:velomine/features/calendar/club_ride_widgets.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';
import 'recording_test.dart' show FakeRecorder, MemoryRecorderSettings;

void main() {
  late RealServer server;
  // Rina owns the club and plans its rides; Luca and Olga ride in it.
  late TestAccount owner, rider, olga;
  useRealServer((found) => server = found);

  setUp(() async {
    owner = await server.add('owner@example.com', name: 'Owner Rina');
    rider = await server.add('rider@example.com', name: 'Rider Luca');
    olga = await server.add('other@example.com', name: 'Olga');
    await server.club(owner, members: [rider, olga]);
  });

  Future<ClubApi> clubAs(TestAccount account) async =>
      ClubApi(await server.as(account));

  Future<RoutesApi> routesAs(TestAccount account) async =>
      RoutesApi(await server.as(account));

  /// A ride the owner plans: three days ahead at the club's +01:00 unless [startsAt] says otherwise; its id.
  Future<String> clubRide(
    WidgetTester tester, {
    String title = 'Sunday activity',
    DateTime? startsAt,
    int? maxRiders,
    String? routeId,
  }) => tester.given(
    () async => (await (await clubAs(owner)).planClubRide(
      PlanClubRideRequest(
        title: title,
        startsAt:
            startsAt ?? DateTime.now().toUtc().add(const Duration(days: 3)),
        utcOffsetMinutes: 60,
        meetingName: 'Fountain, Piazza Garibaldi',
        latitude: 46,
        longitude: 11,
        pace: 'steady',
        noDrop: const Optional.present(true),
        maxRiders: Optional.present(maxRiders),
        routeId: Optional.present(routeId),
      ),
    ))!.ride.id,
  );

  /// [who]'s "Lake loop", 20 points north; its id.
  Future<String> route(
    WidgetTester tester,
    TestAccount who, {
    String audience = 'club',
  }) => tester.given(
    () async => (await (await routesAs(who)).createRoute(
      CreateRouteRequest(
        name: 'Lake loop',
        surface: 'road',
        audience: Optional.present(audience),
        latitude: Optional.present([
          for (var i = 0; i < 20; i++) 46 + i * 0.001,
        ]),
        longitude: Optional.present([for (var i = 0; i < 20; i++) 11.0]),
        elevation: Optional.present([
          for (var i = 0; i < 20; i++) 300.0 + i * 5,
        ]),
      ),
    ))!.id,
  );

  /// One of [who]'s rides, named [name]; its id.
  Future<String> ride(
    WidgetTester tester,
    TestAccount who, {
    String name = 'Morning ride',
  }) => tester.given(
    () async => (await server.upload(who, file: gpxRide(name: name))).id,
  );

  Future<List<RouteSummaryResponse>> myRoutes(
    WidgetTester tester,
    TestAccount who,
  ) => tester.given(
    () async => (await (await routesAs(who)).listMyRoutes())!.routes,
  );

  Future<ClubRideDetailResponse> clubRideAs(
    WidgetTester tester,
    TestAccount who,
    String id,
  ) => tester.given(() async => (await (await clubAs(who)).getClubRide(id))!);

  Future<void> open(
    WidgetTester tester,
    TestAccount who,
    String path, {
    Size size = const Size(1000, 2400),
    FakeRecorder? recorder,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: who,
      recorder: recorder,
      overrides: [
        if (recorder != null) ...[
          recorderSettingsStoreProvider.overrideWithValue(
            MemoryRecorderSettings(),
          ),
          uploadQueueProvider.overrideWithValue(null),
        ],
      ],
    );
    await goTo(tester, path);
  }

  Future<void> tapVisible(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(key));
  }

  /// The Save button inside a bottom action bar, found by the bar's key.
  FilledButton barButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(FilledButton),
          matchRoot: true,
        ),
      );

  testWidgets('ClubScreen_ShouldShowTheClubsRidesAndRoutes_WhenItHasThem', (
    tester,
  ) async {
    final routeId = await route(tester, rider);
    // The owner's route is the club's too; the rider's own private one is not.
    final ownersId = await route(tester, owner);
    final privateId = await route(tester, rider, audience: 'only_me');
    final rideId = await clubRide(tester, routeId: routeId);
    await open(tester, rider, '/club');

    expect(find.byKey(Key('club-ride-$rideId')), findsOneWidget);
    expect(find.byKey(Key('club-route-$routeId')), findsOneWidget);
    expect(find.byKey(Key('club-route-$ownersId')), findsOneWidget);
    expect(find.byKey(Key('club-route-$privateId')), findsNothing);
    expect(find.byKey(const Key('open-club-rides')), findsOneWidget);
    expect(find.byKey(const Key('open-club-routes')), findsOneWidget);

    // The route says how many of the club's rides follow it.
    await goTo(tester, '/routes/$routeId');
    final fact = find.byKey(const Key('route-club-rides'));
    expect(find.descendant(of: fact, matching: find.text('1')), findsOneWidget);
  });

  testWidgets(
    'RouteDetailScreen_ShouldOfferOnlyAReport_WhenTheRouteIsSomeoneElses',
    (tester) async {
      final id = await route(tester, rider);
      await open(tester, owner, '/routes/$id');

      // Only the member who added the route edits it or decides who sees it; anyone else may report it.
      await tapVisible(tester, const Key('route-actions'));
      expect(find.byKey(const Key('edit-route')), findsNothing);
      expect(find.byKey(const Key('route-audience-menu')), findsNothing);
      expect(find.byKey(const Key('delete-route')), findsNothing);
      expect(find.byKey(const Key('report-route')), findsOneWidget);
    },
  );

  testWidgets('RoutesScreen_ShouldExplainTheSectionAndOfferAdding_WhenEmpty', (
    tester,
  ) async {
    await open(tester, rider, '/routes?scope=mine');

    expect(find.byKey(const Key('no-routes')), findsOneWidget);
    expect(find.textContaining('No routes yet'), findsOneWidget);
    expect(find.byKey(const Key('add-route')), findsOneWidget);
    expect(find.byKey(const Key('add-route-empty')), findsOneWidget);
  });

  testWidgets('RoutesScreen_ShouldListMyRoutesApartFromShared_WhenScoped', (
    tester,
  ) async {
    final mine = await route(tester, rider, audience: 'only_me');
    final hers = await route(tester, olga);
    await open(tester, rider, '/routes?scope=mine');

    expect(find.byKey(Key('route-$mine')), findsOneWidget);
    expect(find.byKey(Key('route-$hers')), findsNothing);

    await tapAndSettle(tester, find.byKey(const Key('routes-scope')));
    await tapAndSettle(tester, find.byKey(const Key('routes-scope-shared')));

    expect(find.byKey(Key('route-$mine')), findsNothing);
    final card = find.byKey(Key('route-$hers'));
    await tester.scrollUntilVisible(
      card,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: card, matching: find.textContaining('Added by Olga')),
      findsOneWidget,
    );
  });

  testWidgets(
    'AddRouteScreen_ShouldKeepTheRouteOnlyMine_WhenTheRiderHasNoClub',
    (tester) async {
      final solo = await tester.given(() => server.add('solo@example.com'));
      final rideId = await ride(tester, solo);
      await open(tester, solo, '/routes?scope=mine');

      await tapVisible(tester, const Key('add-route'));
      await tapVisible(tester, Key('route-ride-$rideId'));

      final choice = tester.widget<SegmentedButton<String>>(
        find.byKey(const Key('route-audience')),
      );
      expect(choice.selected, {'only_me'});
      expect(
        choice.segments.singleWhere((s) => s.value == 'club').enabled,
        isFalse,
      );

      await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
      await settle(tester);
      await tapVisible(tester, const Key('save-route'));

      final saved = (await myRoutes(tester, solo)).single;
      expect(saved.audience, 'only_me');
      expect(saved.isShared, isFalse);
    },
  );

  testWidgets('AddRouteScreen_ShouldSaveTheRidesLine_WhenARideIsChosen', (
    tester,
  ) async {
    final rideId = await ride(tester, rider, name: 'Tuesday hills');
    await open(tester, rider, '/club');
    await tapVisible(tester, const Key('add-route-from-club'));
    expect(find.byKey(const Key('save-route')), findsNothing);

    await tapVisible(tester, Key('route-ride-$rideId'));
    expect(find.text('This is the line others will see'), findsOneWidget);
    // The ride's own name is the suggestion, so there is already something to save.
    expect(find.text('Tuesday hills'), findsWidgets);
    expect(barButton(tester, 'save-route').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('route-name')), '');
    await settle(tester);
    expect(barButton(tester, 'save-route').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('route-name')), 'Lake loop');
    await tester.ensureVisible(find.text('Gravel'));
    await tapAndSettle(tester, find.text('Gravel'));
    await tester.ensureVisible(find.text('Everyone'));
    await tapAndSettle(tester, find.text('Everyone'));
    expect(
      find.text(
        'Every rider on this server can see this route and who added it.',
      ),
      findsOneWidget,
    );
    await tapVisible(tester, const Key('save-route'));

    final saved = (await myRoutes(tester, rider)).single;
    expect(saved.name, 'Lake loop');
    expect(saved.surface, 'gravel');
    expect(saved.audience, 'everyone');
    expect(saved.ownerId, rider.id);
  });

  testWidgets('AddRouteScreen_ShouldLeaveOutVirtualRides_WhenRidesAreListed', (
    tester,
  ) async {
    final outdoor = await ride(tester, rider);
    final virtual = await ride(tester, rider, name: 'Indoor');
    await tester.given(
      () async => RidesApi(await server.as(rider)).setRideType(
        virtual,
        SetRideTypeRequest(environment: const Optional.present('virtual')),
      ),
    );
    await open(tester, rider, '/routes/new');

    expect(find.byKey(Key('route-ride-$outdoor')), findsOneWidget);
    expect(find.byKey(Key('route-ride-$virtual')), findsNothing);
  });

  testWidgets('AddRouteScreen_ShouldSayTheLoadFailed_WhenTheRidesDoNotArrive', (
    tester,
  ) async {
    await ride(tester, rider);
    server.client.broken.add('/api/v1/rides');
    await open(tester, rider, '/routes/new');

    expect(find.byKey(const Key('add-route-rides-error')), findsOneWidget);
    expect(find.byKey(const Key('no-rides-for-route')), findsNothing);
  });

  testWidgets(
    'RouteDetailScreen_ShouldWithdrawTheRoute_WhenTheOwnerChoosesOnlyMe',
    (tester) async {
      final id = await route(tester, rider);
      await open(tester, rider, '/routes/$id');

      await tapVisible(tester, const Key('route-actions'));
      await tapVisible(tester, const Key('route-audience-menu'));
      await tapAndSettle(tester, find.text('Only me'));

      final saved = (await myRoutes(tester, rider)).single;
      expect(saved.audience, 'only_me');
      expect(saved.isShared, isFalse);
      expect(find.byKey(const Key('route-audience-figure')), findsOneWidget);
    },
  );

  testWidgets('RouteDetailScreen_ShouldAskFirst_WhenTheOwnerDeletesTheRoute', (
    tester,
  ) async {
    final id = await route(tester, rider);
    await open(tester, rider, '/routes/$id');

    await tapVisible(tester, const Key('route-actions'));
    await tapAndSettle(tester, find.byKey(const Key('delete-route')));
    expect(find.byKey(const Key('confirm-delete-route')), findsOneWidget);
    expect(await myRoutes(tester, rider), hasLength(1));

    await tapAndSettle(tester, find.byKey(const Key('confirm-delete-route')));
    expect(await myRoutes(tester, rider), isEmpty);
  });

  testWidgets('EditRouteScreen_ShouldSaveTheName_WhenItChanges', (
    tester,
  ) async {
    final id = await route(tester, rider);
    await open(tester, rider, '/routes/$id/edit');

    expect(barButton(tester, 'save-route-edit').onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop south',
    );
    await settle(tester);
    expect(barButton(tester, 'save-route-edit').onPressed, isNotNull);
    // Back to what is saved: nothing to save again.
    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop',
    );
    await settle(tester);
    expect(barButton(tester, 'save-route-edit').onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('edit-route-name')),
      'Lake loop south',
    );
    await settle(tester);
    await tapVisible(tester, const Key('save-route-edit'));

    expect((await myRoutes(tester, rider)).single.name, 'Lake loop south');
  });

  testWidgets(
    'RouteDetailScreen_ShouldKeepAMissingRouteInThePage_WhenThereIsNone',
    (tester) async {
      await open(tester, rider, '/routes/00000000-0000-7000-8000-000000000000');

      expect(find.byKey(const Key('route-missing')), findsOneWidget);
      expect(find.byType(PageScaffold), findsOneWidget);
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldLetAMemberJoin_WhenTheRideHasPlaces',
    (tester) async {
      final id = await clubRide(tester);
      await open(tester, rider, '/club');
      await tapVisible(tester, const Key('open-club-rides'));
      await tapVisible(tester, Key('club-ride-$id'));

      await tapVisible(tester, const Key('join-ride'));

      expect(find.byKey(const Key('leave-ride')), findsOneWidget);
      expect((await clubRideAs(tester, rider, id)).ride.isSignedUp, isTrue);
      expect(
        find.descendant(
          of: find.byKey(Key('participant-${rider.id}')),
          matching: find.text('Rider Luca'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('ClubRideDetailScreen_ShouldSayWhy_WhenTheRideIsFull', (
    tester,
  ) async {
    final id = await clubRide(tester, maxRiders: 1);
    await tester.given(() async => (await clubAs(olga)).joinClubRide(id));
    await open(tester, rider, '/club/rides/$id');

    expect(find.byKey(const Key('ride-full-reason')), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('join-ride'))).onPressed,
      isNull,
    );
  });

  testWidgets('ClubRideDetailScreen_ShouldSayCancelled_WhenThePlannerCancels', (
    tester,
  ) async {
    final id = await clubRide(tester);
    await open(tester, owner, '/club/rides');
    await tapVisible(tester, Key('club-ride-$id'));

    // The planner's actions are in the menu, not on the page.
    expect(find.byKey(const Key('cancel-ride')), findsNothing);
    await tapVisible(tester, const Key('club-ride-actions'));
    await tapAndSettle(tester, find.byKey(const Key('cancel-ride')));
    await tapAndSettle(tester, find.byKey(const Key('confirm-cancel-ride')));

    expect(find.byKey(const Key('ride-cancelled-reason')), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('join-ride'))).onPressed,
      isNull,
    );
    expect((await clubRideAs(tester, rider, id)).ride.isCancelled, isTrue);

    await tapAndSettle(tester, find.byType(BackButton));
    expect(
      find.descendant(
        of: find.byKey(Key('club-ride-$id')),
        matching: find.text('Cancelled'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'ClubRideDetailScreen_ShouldStateTheStartAndPlannerOnce_WhenOpened',
    (tester) async {
      final startsAt = DateTime.utc(2027, 3, 20, 8);
      final id = await clubRide(tester, startsAt: startsAt);
      await open(tester, rider, '/club/rides/$id');

      final start = rideStartText(
        tester.element(find.byKey(const Key('club-ride-title'))),
        startsAt,
        60,
      );
      expect(find.text('$start · Planned by Owner Rina'), findsOneWidget);
      expect(find.text(start), findsNothing);
    },
  );

  testWidgets(
    'ClubRidesScreen_ShouldShowTheRideAtTheMeetingPointsOffset_WhenListed',
    (tester) async {
      // 23:30 UTC is 00:30 the next day at the club's +01:00: the row shows the 21st wherever the phone is.
      final id = await clubRide(
        tester,
        startsAt: DateTime.utc(2027, 3, 20, 23, 30),
        maxRiders: 12,
      );
      await open(tester, rider, '/club/rides');

      final row = find.byKey(Key('club-ride-$id'));
      final block = find.byKey(Key('club-ride-date-$id'));
      expect(find.descendant(of: block, matching: find.text('21')), findsOne);
      expect(find.descendant(of: block, matching: find.text('Mar')), findsOne);
      // The pace, the meeting point and the room left are on the row.
      for (final fact in ['Steady', 'Piazza Garibaldi']) {
        expect(
          find.descendant(of: row, matching: find.textContaining(fact)),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(of: row, matching: find.text('12 of 12 places left')),
        findsOneWidget,
      );
    },
  );

  testWidgets('ClubRidesScreen_ShouldListPastRidesApart_WhenARideIsOver', (
    tester,
  ) async {
    final coming = await clubRide(tester);
    final over = await clubRide(tester, title: 'Old activity');
    // No endpoint plans a ride in the past: this one is moved back to five days ago.
    await tester.given(
      () => server.sql(
        "UPDATE calendar.planned_rides SET starts_at = now() - interval '5 days' "
        "WHERE id = '$over'",
      ),
    );
    await open(tester, rider, '/club/rides');

    expect(
      find.descendant(
        of: find.byKey(const Key('club-rides-upcoming')),
        matching: find.byKey(Key('club-ride-$coming')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('club-rides-past')),
        matching: find.byKey(Key('club-ride-$over')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ClubRidesScreen_ShouldListTheNewRide_WhenARideIsPlanned', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(
      tester,
      server,
      as: owner,
      locationService: FakeLocationService((latitude: 46.07, longitude: 11.12)),
    );
    await goTo(tester, '/club/rides');

    await tapVisible(tester, const Key('plan-ride'));
    await tester.enterText(find.byKey(const Key('ride-title')), 'Evening loop');
    await tester.enterText(find.byKey(const Key('ride-meeting')), 'Bridge');
    await tapVisible(tester, const Key('ride-meeting-point'));
    await tapVisible(tester, const Key('location-use'));
    expect(find.byKey(const Key('ride-meeting-map')), findsOneWidget);
    await tapVisible(tester, const Key('save-ride'));
    expect(find.byKey(const Key('club-ride-title')), findsOneWidget);

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.text('Evening loop'), findsOneWidget);
    final planned = (await tester.given(
      () async => (await (await clubAs(rider)).listClubRides())!.upcoming,
    )).single;
    expect(planned.title, 'Evening loop');
    expect(planned.meetingName, 'Bridge');
  });

  testWidgets('PlanRideScreen_ShouldPointAtWhatIsMissing_WhenSavedIncomplete', (
    tester,
  ) async {
    // A phone, so the meeting field starts below the fold.
    await open(tester, owner, '/club/rides/new', size: const Size(390, 700));
    await tester.enterText(find.byKey(const Key('ride-title')), 'Evening loop');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('save-ride')));

    final meeting = find.byKey(const Key('ride-meeting'));
    final field = tester.widget<TextField>(meeting);
    expect(field.decoration?.errorText, 'Name the meeting point.');
    expect(field.focusNode?.hasFocus, isTrue);
    expect(tester.getRect(meeting).top, greaterThanOrEqualTo(0));
    expect(tester.getRect(meeting).bottom, lessThanOrEqualTo(700));

    await tester.enterText(meeting, 'Bridge');
    await settle(tester);
    expect(tester.widget<TextField>(meeting).decoration?.errorText, isNull);

    // Named but not placed: the meeting card says so.
    await tapVisible(tester, const Key('save-ride'));
    expect(
      find.descendant(
        of: find.widgetWithText(SectionCard, 'Meeting point'),
        matching: find.byKey(const Key('plan-ride-point-problem')),
      ),
      findsOneWidget,
    );
    expect(
      await tester.given(
        () async => (await (await clubAs(owner)).listClubRides())!.upcoming,
      ),
      isEmpty,
    );
  });

  testWidgets('PlanRideScreen_ShouldSaveTheEdit_WhenTheTitleChanges', (
    tester,
  ) async {
    final id = await clubRide(tester);
    await open(tester, owner, '/club/rides/$id/edit');

    expect(barButton(tester, 'save-ride').onPressed, isNull);
    await tester.enterText(find.byKey(const Key('ride-title')), 'Sunday hills');
    await settle(tester);
    expect(barButton(tester, 'save-ride').onPressed, isNotNull);
    await tester.enterText(
      find.byKey(const Key('ride-title')),
      'Sunday activity',
    );
    await settle(tester);
    expect(barButton(tester, 'save-ride').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('ride-title')), 'Sunday hills');
    await settle(tester);
    await tapVisible(tester, const Key('save-ride'));

    expect((await clubRideAs(tester, rider, id)).ride.title, 'Sunday hills');
  });

  const widths = [390.0, 600.0, 820.0, 1300.0];

  testWidgets(
    'ClubRidesScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      final id = await clubRide(tester);
      await open(tester, rider, '/club/rides', size: const Size(390, 2400));

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(Key('club-ride-$id')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'ClubRideDetailScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      final id = await clubRide(tester);
      await open(tester, rider, '/club/rides/$id', size: const Size(390, 2400));

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(const Key('club-ride-title')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'PlanRideScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await open(tester, owner, '/club/rides/new', size: const Size(390, 2400));

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(const Key('save-ride')), findsOneWidget);
      });
    },
  );

  /// The ids of the routes [who] has picked.
  Future<List<String>> picksOf(WidgetTester tester, TestAccount who) =>
      tester.given(
        () async => [
          for (final r in (await (await routesAs(
            who,
          )).listRoutes(picked: true))!.routes)
            r.id,
        ],
      );

  testWidgets(
    'RoutesScreen_ShouldPickTheRouteAndSayWhere_WhenRideThisIsTappedWithoutARecorder',
    (tester) async {
      final id = await route(tester, olga);
      await open(tester, rider, '/routes?scope=shared');

      await tapVisible(tester, Key('ride-this-$id'));

      // Nothing to record with here, so the route is only picked, and the page says so.
      expect(await picksOf(tester, rider), [id]);
      expect(find.text('Added to Picked'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(Key('ride-this-$id')),
          matching: find.text('Picked'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('record-start')), findsNothing);
    },
  );

  testWidgets(
    'RoutesScreen_ShouldPickTheRouteAndOpenTheRecorderWithIt_WhenRideThisIsTappedOnAndroid',
    (tester) async {
      final id = await route(tester, olga);
      await open(
        tester,
        rider,
        '/routes?scope=shared',
        recorder: FakeRecorder(),
      );

      await tapVisible(tester, Key('ride-this-$id'));

      expect(await picksOf(tester, rider), [id]);
      expect(find.byKey(const Key('record-start')), findsOneWidget);
      expect(find.byKey(const Key('record-route-badge')), findsOneWidget);
    },
  );

  testWidgets(
    'RoutesScreen_ShouldListThePicksAndLetTheRiderRemoveOne_WhenPicked',
    (tester) async {
      final first = await route(tester, olga);
      final second = await route(tester, olga);
      final third = await route(tester, olga);
      await tester.given(() async {
        final api = await routesAs(rider);
        await api.pickRoute(first);
        await api.pickRoute(second);
      });
      await open(tester, rider, '/routes');

      await tapAndSettle(tester, find.byKey(const Key('routes-scope')));
      expect(find.text('Picked (2)'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('routes-scope-picked')));

      expect(find.byKey(Key('route-$first')), findsOneWidget);
      expect(find.byKey(Key('route-$second')), findsOneWidget);
      expect(find.byKey(Key('route-$third')), findsNothing);

      await tapVisible(tester, Key('ride-this-$first'));

      expect(find.byKey(Key('route-$first')), findsNothing);
      expect(find.byKey(Key('route-$second')), findsOneWidget);
      expect(await picksOf(tester, rider), [second]);
      await tapAndSettle(tester, find.byKey(const Key('routes-scope')));
      expect(
        find.descendant(
          of: find.byKey(const Key('routes-scope-picked')),
          matching: find.text('Picked (1)'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('RouteDetailScreen_ShouldPickTheRoute_WhenRideThisIsTapped', (
    tester,
  ) async {
    final id = await route(tester, olga);
    await open(tester, rider, '/routes/$id');

    await tapVisible(tester, const Key('ride-this'));

    expect(await picksOf(tester, rider), [id]);
    expect(
      find.descendant(
        of: find.byKey(const Key('ride-this')),
        matching: find.text('Picked'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('RoutesScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300', (
    tester,
  ) async {
    final id = await route(tester, rider);
    await open(
      tester,
      rider,
      '/routes?scope=mine',
      size: const Size(390, 2400),
    );

    await atWidths(tester, widths, (width) async {
      expect(find.byKey(Key('route-$id')), findsOneWidget);
      // The phone folds Source, Surface and Sort behind one Filters button.
      expect(
        find.byKey(Key(width < 600 ? 'routes-filter' : 'routes-surface')),
        findsOneWidget,
      );
    });
  });

  testWidgets(
    'RouteDetailScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      final id = await route(tester, rider);
      await open(tester, rider, '/routes/$id', size: const Size(390, 2400));

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(const Key('route-title')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'EditRouteScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      final id = await route(tester, rider);
      await open(
        tester,
        rider,
        '/routes/$id/edit',
        size: const Size(390, 2400),
      );

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(const Key('edit-route-name')), findsOneWidget);
      });
    },
  );

  testWidgets(
    'AddRouteScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await ride(tester, rider);
      await open(tester, rider, '/routes/new', size: const Size(390, 2400));

      await atWidths(tester, widths, (_) async {
        expect(find.byKey(const Key('route-source')), findsOneWidget);
      });
    },
  );
}
