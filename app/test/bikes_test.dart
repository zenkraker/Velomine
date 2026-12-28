import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  Future<BikesApi> api() async => BikesApi(await server.as(rider));

  Future<List<BikeResponse>> bikes(WidgetTester tester) =>
      tester.given(() async => (await (await api()).listBikes())!.bikes);

  Future<List<ComponentResponse>> parts(WidgetTester tester, String bikeId) =>
      tester.given(
        () async => (await (await api()).getBike(bikeId))!.components,
      );

  /// A bike made through the API; the rider's first one is their default. Its id.
  Future<String> bike(
    WidgetTester tester, {
    String name = 'Climber',
    String kind = 'road',
  }) => tester.given(
    () async => (await (await api()).createBike(
      CreateBikeRequest(
        name: name,
        kind: kind,
        wheelCircumferenceMm: 2105,
        initialDistanceM: 0,
      ),
    ))!.bike.id,
  );

  /// A part on [bikeId] whose limit is [months] months from [installedOn]; its id.
  Future<String> part(
    WidgetTester tester,
    String bikeId, {
    String type = 'chain',
    required DateTime installedOn,
    required int months,
  }) => tester.given(() async {
    final detail = (await (await api()).createComponent(
      bikeId,
      CreateComponentRequest(
        type: type,
        installedOn: installedOn,
        expectedMonths: Optional.present(months),
      ),
    ))!;
    return detail.components.firstWhere((c) => c.type == type).id;
  });

  DateTime daysAgo(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days);
  }

  Future<void> openBikes(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    // Tall enough that the forms and the parts list are on screen.
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await goTo(tester, '/bikes');
  }

  Future<void> openBike(WidgetTester tester, String id) async {
    await openBikes(tester);
    await tapAndSettle(tester, find.byKey(Key('bike-$id')));
  }

  /// Opens the bike's actions menu and picks one of its rare jobs.
  Future<void> chooseBikeAction(WidgetTester tester, String key) async {
    await tapAndSettle(tester, find.byKey(const Key('bike-actions')));
    await tapAndSettle(tester, find.byKey(Key(key)));
  }

  /// The Save button of a sheet, so a test can read whether it is enabled.
  FilledButton saveButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(find.byKey(Key(key)));

  Future<void> addBike(WidgetTester tester, String name) async {
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));
    await tester.enterText(find.byKey(const Key('bike-name')), name);
    await tester.enterText(find.byKey(const Key('bike-initial')), '1200');
    await tapAndSettle(tester, find.byKey(const Key('bike-save')));
  }

  /// Opens the part sheet and picks a chain, whose typical limit the sheet then offers.
  Future<void> startChain(WidgetTester tester) async {
    await tapAndSettle(tester, find.byKey(const Key('add-part')));
    await tapAndSettle(tester, find.byKey(const Key('part-type')));
    await tapAndSettle(tester, find.text('Chain (Drivetrain)').last);
  }

  testWidgets('BikesScreen_ShouldExplainBikes_WhenThereAreNone', (
    tester,
  ) async {
    await openBikes(tester);

    expect(find.byKey(const Key('no-bikes')), findsOneWidget);
  });

  testWidgets('BikesScreen_ShouldOpenNewBikeAsDefault_WhenBikeIsAdded', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');

    expect(find.text('Climber'), findsOneWidget);
    expect(find.text('Default'), findsOneWidget);
    expect(find.text('1200 km'), findsOneWidget);
    expect(find.byKey(const Key('no-parts')), findsOneWidget);
    final saved = (await bikes(tester)).single;
    expect(saved.initialDistanceM, 1200000);
    expect(saved.wheelCircumferenceMm, 2105);
    expect(saved.isDefault, isTrue);
  });

  testWidgets('BikesScreen_ShouldRejectBike_WhenNameEmpty', (tester) async {
    await openBikes(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));
    // Save is off until something is typed, so type a field other than the name first.
    await tester.enterText(find.byKey(const Key('bike-initial')), '1200');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('bike-save')));

    // Under the name field, where the problem is.
    expect(
      find.descendant(
        of: find.byKey(const Key('bike-name')),
        matching: find.text('Give the bike a name.'),
      ),
      findsOneWidget,
    );
    expect(await bikes(tester), isEmpty);
  });

  testWidgets('BikeForm_ShouldEnableSaveOnlyWhenChanged_WhenAddingABike', (
    tester,
  ) async {
    await openBikes(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await settle(tester);
    expect(saveButton(tester, 'bike-save').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('bike-name')), '  ');
    await settle(tester);
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('bike-save')));
    expect((await bikes(tester)).single.name, 'Climber');
  });

  testWidgets('BikeForm_ShouldEnableSaveOnlyWhenChanged_WhenEditingABike', (
    tester,
  ) async {
    final id = await bike(tester);
    await openBike(tester, id);
    await chooseBikeAction(tester, 'edit-bike');
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-brand')), 'Trek');
    await settle(tester);
    expect(saveButton(tester, 'bike-save').onPressed, isNotNull);

    // Back to the starting value (no brand): Save is off again.
    await tester.enterText(find.byKey(const Key('bike-brand')), '');
    await settle(tester);
    expect(saveButton(tester, 'bike-save').onPressed, isNull);
  });

  testWidgets('BikesScreen_ShouldFillWheelSize_WhenPicked', (tester) async {
    await openBikes(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));
    await tester.enterText(find.byKey(const Key('bike-name')), 'Gravel');
    await tapAndSettle(tester, find.text('700×40c gravel · 2200'));
    await tapAndSettle(tester, find.byKey(const Key('bike-save')));

    expect((await bikes(tester)).single.wheelCircumferenceMm, 2200);
  });

  testWidgets('BikesScreen_ShouldSaveTheBuildAndWeight_WhenFilled', (
    tester,
  ) async {
    await openBikes(tester);
    await tapAndSettle(tester, find.byKey(const Key('add-bike')));
    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await tester.enterText(find.byKey(const Key('bike-brand')), 'Trek');
    await tester.enterText(find.byKey(const Key('bike-model')), 'Domane');
    await tester.enterText(find.byKey(const Key('bike-year')), '2023');
    await tester.enterText(find.byKey(const Key('bike-spec')), 'SL 7');
    await tester.enterText(find.byKey(const Key('bike-size')), '56');
    await tester.enterText(find.byKey(const Key('bike-weight')), '9,4');
    await tapAndSettle(tester, find.byKey(const Key('bike-save')));

    final saved = (await bikes(tester)).single;
    expect(saved.brand, 'Trek');
    expect(saved.model, 'Domane');
    expect(saved.modelYear, 2023);
    expect(saved.buildSpec, 'SL 7');
    expect(saved.frameSize, '56');
    expect(saved.weightKg, 9.4);
  });

  testWidgets('BikeDetailScreen_ShouldAddPartAndShowWear_WhenAdded', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');
    final id = (await bikes(tester)).single.id;

    await startChain(tester);
    // The typical limit is offered; this chain is given 10 km so one ride wears it.
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('part-km')))
          .controller!
          .text,
      '4000',
    );
    await tester.enterText(find.byKey(const Key('part-km')), '10');
    await tapAndSettle(tester, find.byKey(const Key('part-save')));

    final saved = (await parts(tester, id)).single;
    expect(saved.type, 'chain');
    expect(saved.expectedDistanceM, 10000);
    expect(find.text('Chain'), findsOneWidget);

    final now = DateTime.now().toUtc();
    // A ride today on the default bike of (1126 - 1) × 8 m = 9 km (measured a few metres under,
    // still 9 km shown): about 90 % of the chain, past the 80 % that makes it getting worn.
    await tester.given(
      () => server.upload(
        rider,
        file: gpxRide(
          // Midnight: a few hours ago can be yesterday, before the chain was fitted.
          start: DateTime.utc(now.year, now.month, now.day),
          seconds: 1126,
        ),
      ),
    );
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.byKey(Key('bike-$id')));

    expect(find.text('Getting worn'), findsOneWidget);
    expect(find.text('9 of 10 km'), findsOneWidget);
  });

  testWidgets('PartForm_ShouldEnableSaveOnlyWhenChanged_WhenAddingAPart', (
    tester,
  ) async {
    await openBike(tester, await bike(tester));
    await tapAndSettle(tester, find.byKey(const Key('add-part')));
    expect(saveButton(tester, 'part-save').onPressed, isNull);

    await tapAndSettle(tester, find.byKey(const Key('part-type')));
    await tapAndSettle(tester, find.text('Chain (Drivetrain)').last);
    expect(saveButton(tester, 'part-save').onPressed, isNotNull);
  });

  testWidgets('BikeDetailScreen_ShouldRetireOldPartAndFitNewOne_WhenReplaced', (
    tester,
  ) async {
    // A month-long chain fitted on New Year's Day 2026 is long past its limit.
    final id = await bike(tester);
    final old = await part(
      tester,
      id,
      installedOn: DateTime(2026, 1, 1),
      months: 1,
    );
    await openBike(tester, id);
    expect(find.text('Replace it'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(Key('part-actions-$old')));
    await tapAndSettle(tester, find.byKey(Key('replace-$old')));
    expect(saveButton(tester, 'part-save').onPressed, isNull);
    await tester.enterText(find.byKey(const Key('part-model')), 'KMC X9');
    await settle(tester);
    expect(saveButton(tester, 'part-save').onPressed, isNotNull);
    await tapAndSettle(tester, find.byKey(const Key('part-save')));

    final list = await parts(tester, id);
    expect(list, hasLength(2));
    final retired = list.singleWhere((p) => p.id == old);
    expect(retired.removedOn, isNotNull);
    expect(retired.status, 'retired');
    final fitted = list.singleWhere((p) => p.id != old);
    expect(fitted.removedOn, isNull);
    expect(fitted.model, 'KMC X9');
    expect(fitted.expectedMonths, 1); // the same limit as before
    // The replaced part stays in its card with the word, instead of a card of its own.
    expect(find.text('Replaced parts'), findsNothing);
    expect(find.text('Replaced'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldAskFirst_WhenAPartIsRemoved', (
    tester,
  ) async {
    final id = await bike(tester);
    final chain = await part(
      tester,
      id,
      installedOn: DateTime(2026, 1, 1),
      months: 12,
    );
    await openBike(tester, id);

    // Remove is not a visible button: it sits behind the row's menu.
    expect(find.byKey(Key('remove-$chain')), findsNothing);
    await tapAndSettle(tester, find.byKey(Key('part-actions-$chain')));
    await tapAndSettle(tester, find.byKey(Key('remove-$chain')));
    expect(find.byKey(const Key('confirm-remove-part')), findsOneWidget);
    expect(await parts(tester, id), hasLength(1));

    await tapAndSettle(tester, find.byKey(const Key('confirm-remove-part')));
    expect(await parts(tester, id), isEmpty);
  });

  testWidgets('BikeDetailScreen_ShouldDefaultArchiveAndDelete_WhenUsed', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'First');
    await tapAndSettle(tester, find.byType(BackButton));
    await addBike(tester, 'Second');
    BikeResponse named(List<BikeResponse> all, String name) =>
        all.singleWhere((b) => b.name == name);

    await chooseBikeAction(tester, 'make-default');
    expect(named(await bikes(tester), 'Second').isDefault, isTrue);

    await chooseBikeAction(tester, 'toggle-archive');
    expect(find.text('Archived'), findsOneWidget);
    expect(named(await bikes(tester), 'Second').isActive, isFalse);

    await chooseBikeAction(tester, 'delete-bike');
    await tapAndSettle(tester, find.byKey(const Key('confirm-delete-bike')));

    final left = await bikes(tester);
    expect(left.map((b) => b.name), ['First']);
    expect(find.byKey(Key('bike-${left.single.id}')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldChangeBike_WhenAnotherPicked', (
    tester,
  ) async {
    await bike(tester);
    final gravel = await bike(tester, name: 'Gravel', kind: 'gravel');
    // A ride with no discipline is given the default bike, the Climber.
    final ride = await tester.given(() => server.upload(rider));
    await startApp(tester, server, as: rider);
    await goTo(tester, '/rides/${ride.id}');

    // The design draws the bike as a card with a Change action: it opens the picker sheet.
    final change = find.byKey(const Key('ride-bike-change'));
    await tester.scrollUntilVisible(
      change,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    expect(find.text('Climber'), findsOneWidget);
    await tapAndSettle(tester, change);
    await tapAndSettle(tester, find.byKey(Key('ride-bike-option-$gravel')));

    final saved = await tester.given(
      () async => (await RidesApi(await server.as(rider)).getRide(ride.id))!,
    );
    expect(saved.bikeId, gravel);
    expect(find.text('Gravel'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldShowNotFound_WhenBikeIsNotYours', (
    tester,
  ) async {
    // Another rider's bike: its id is real, and it is not this rider's.
    final theirs = await tester.given(() async {
      final other = await server.add('other@example.com');
      return (await BikesApi(await server.as(other)).createBike(
        CreateBikeRequest(
          name: 'Theirs',
          kind: 'road',
          wheelCircumferenceMm: 2105,
          initialDistanceM: 0,
        ),
      ))!.bike.id;
    });
    await startApp(tester, server, as: rider);
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .go('/bikes/$theirs');
    await settle(tester);

    expect(find.byKey(const Key('not-found')), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldKeepAPartCustom_WhenCustomIsChecked', (
    tester,
  ) async {
    final id = await bike(tester);
    await openBike(tester, id);
    await startChain(tester);
    await tapAndSettle(tester, find.byKey(const Key('part-custom')));
    await tapAndSettle(tester, find.byKey(const Key('part-save')));

    expect((await parts(tester, id)).single.isCustom, isTrue);
    expect(find.text('Custom'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldFillThePart_WhenAKnownPartIsPicked', (
    tester,
  ) async {
    // Shimano's CN-M8100 chain is in the catalogue every server starts with (parts-seed.json).
    final id = await bike(tester);
    await openBike(tester, id);

    await tapAndSettle(tester, find.byKey(const Key('add-part')));
    await tester.enterText(find.byKey(const Key('part-search')), 'CN-M8100');
    await settle(tester);
    await tapAndSettle(tester, find.text('Shimano CN-M8100').last);

    String field(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(field('part-brand'), 'Shimano');
    expect(field('part-model'), 'CN-M8100');
    expect(field('part-mpn'), 'CN-M8100');

    await tapAndSettle(tester, find.byKey(const Key('part-save')));

    final saved = (await parts(tester, id)).single;
    expect(saved.type, 'chain');
    expect(saved.mpn, 'CN-M8100');
  });

  testWidgets('BikeDetailScreen_ShouldSaveTheBuildAsATemplate_WhenNamed', (
    tester,
  ) async {
    final id = await bike(tester);
    await part(tester, id, installedOn: DateTime(2026, 1, 1), months: 12);
    await openBike(tester, id);

    await chooseBikeAction(tester, 'save-template');
    expect(saveButton(tester, 'template-save').onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('template-name')),
      'Gravel build',
    );
    await settle(tester);
    expect(saveButton(tester, 'template-save').onPressed, isNotNull);
    await tapAndSettle(tester, find.byKey(const Key('template-save')));

    final saved = (await tester.given(
      () async => (await (await api()).listTemplates())!.templates,
    )).single;
    expect(saved.name, 'Gravel build');
    expect(saved.parts.single.type, 'chain');
  });

  testWidgets(
    'BikeDetailScreen_ShouldFillOnlyMissingParts_WhenATemplateIsApplied',
    (tester) async {
      final template = await tester.given(
        () async => (await (await api()).createTemplate(
          CreateTemplateRequest(
            name: 'Gravel build',
            parts: [
              TemplatePartRequest(
                type: 'chain',
                brand: const Optional.present('Shimano'),
                model: const Optional.present('CN-M8100'),
                mpn: const Optional.present('CN-M8100'),
                expectedDistanceM: const Optional.present(4000000),
              ),
              TemplatePartRequest(
                type: 'cassette',
                brand: const Optional.present('Shimano'),
                model: const Optional.present('CS-M8100'),
                mpn: const Optional.present('CS-M8100'),
                expectedDistanceM: const Optional.present(12000000),
              ),
            ],
          ),
        ))!.id,
      );
      final id = await bike(tester);
      await part(tester, id, installedOn: DateTime(2026, 1, 1), months: 12);
      await openBike(tester, id);

      await chooseBikeAction(tester, 'apply-template');
      await tapAndSettle(tester, find.byKey(Key('template-$template')));

      final list = await parts(tester, id);
      expect(list, hasLength(2));
      expect(list.where((p) => p.type == 'chain'), hasLength(1));
      expect(list.singleWhere((p) => p.type == 'cassette').mpn, 'CS-M8100');
    },
  );

  testWidgets('BikeDetailScreen_ShouldExplainTemplates_WhenThereAreNone', (
    tester,
  ) async {
    await openBike(tester, await bike(tester));

    await chooseBikeAction(tester, 'apply-template');

    expect(find.byKey(const Key('no-templates')), findsOneWidget);
  });

  testWidgets(
    'BikeDetailScreen_ShouldGroupPartsAndShowWearWithWords_WhenPartsExist',
    (tester) async {
      // A two-month chain fitted 60 days ago: 60 / 30.4375 / 2 = 98 % worn. Three-month sealant put in 100 days ago:
      // 100 / 30.4375 / 3 = 109 %, past its limit.
      final id = await bike(tester);
      final chain = await part(tester, id, installedOn: daysAgo(60), months: 2);
      await part(
        tester,
        id,
        type: 'tubeless_sealant',
        installedOn: daysAgo(100),
        months: 3,
      );
      await openBike(tester, id);

      // The parts sit under the group their component type belongs to.
      expect(find.text('Drivetrain'), findsOneWidget);
      expect(find.text('Wheels'), findsOneWidget);
      // The wear colour never stands alone: the words are beside it.
      expect(find.text('98% worn'), findsOneWidget);
      expect(find.text('Replace it'), findsOneWidget);
      // Edit and Replace are the row's `⋯`, never two buttons on every row.
      expect(find.byKey(Key('edit-$chain')), findsNothing);
      await tapAndSettle(tester, find.byKey(Key('part-actions-$chain')));
      expect(find.byKey(Key('edit-$chain')), findsOneWidget);
      expect(find.byKey(Key('replace-$chain')), findsOneWidget);
    },
  );

  /// A bike with a part, a due job and a service entry: every card the detail page draws.
  Future<String> fullBike(WidgetTester tester) async {
    final id = await bike(tester);
    await part(tester, id, installedOn: DateTime(2026, 1, 1), months: 12);
    await tester.given(() async {
      final bikes = await api();
      await bikes.createReminder(
        id,
        CreateReminderRequest(
          name: 'Lube the chain',
          intervalMonths: const Optional.present(1),
          lastDoneOn: Optional.present(DateTime(2026, 10, 1)),
        ),
      );
      await bikes.createServiceEntry(
        id,
        CreateServiceEntryRequest(
          date: DateTime(2026, 10, 5),
          title: 'Full service',
        ),
      );
    });
    return id;
  }

  testWidgets('BikesScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300', (
    tester,
  ) async {
    const widths = [390.0, 600.0, 820.0, 1300.0];
    final id = await fullBike(tester);
    await openBikes(tester, size: const Size(390, 2400));

    await atWidths(tester, widths, (_) async {
      expect(find.byKey(Key('bike-$id')), findsOneWidget);
    });
    await tapAndSettle(tester, find.byKey(Key('bike-$id')));
    await atWidths(tester, widths, (_) async {
      expect(find.byKey(const Key('add-part')), findsOneWidget);
    });
  });

  testWidgets('BikesScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await fullBike(tester);
    await openBikes(tester, size: const Size(390, 2800));

    expect(find.byKey(const Key('service-due')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
