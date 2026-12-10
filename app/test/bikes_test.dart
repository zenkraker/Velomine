import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/widgets/app_card.dart';
import 'package:velomine/core/widgets/stat_card.dart';
import 'package:velomine/features/bikes/bikes_view_models.dart';
import 'package:velomine_api/api.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
  });

  Future<void> openBikes(WidgetTester tester) async {
    // Tall enough that the forms and the parts list are on screen.
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/bikes');
  }

  /// Opens the bike's actions menu and picks one of its rare jobs.
  Future<void> chooseBikeAction(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(const Key('bike-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  /// Opens a part row's `⋯`, where Edit and Replace sit.
  Future<void> openPartMenu(WidgetTester tester, String id) async {
    await tester.tap(find.byKey(Key('part-actions-$id')));
    await tester.pumpAndSettle();
  }

  /// The Save button of a sheet, so a test can read whether it is enabled.
  FilledButton saveButton(WidgetTester tester, String key) =>
      tester.widget<FilledButton>(find.byKey(Key(key)));

  Future<void> addBike(WidgetTester tester, String name) async {
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bike-name')), name);
    await tester.enterText(find.byKey(const Key('bike-initial')), '1200');
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();
  }

  testWidgets('BikeDetailScreen_ShouldOfferTheBikeJobs_WhenTheScreenIsAPhone', (
    tester,
  ) async {
    server.bikes.add({
      'id': 'bike-1',
      'name': 'Climber',
      'kind': 'road',
      'wheelCircumferenceMm': 2105,
      'initialDistanceM': 0.0,
      'isDefault': true,
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/bikes');
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();

    // The page header shows on a phone too: Add part is its one action, the rest is in the menu.
    expect(find.byKey(const Key('add-part')), findsOneWidget);
    expect(find.byKey(const Key('edit-bike')), findsNothing);

    await tester.tap(find.byKey(const Key('bike-actions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-bike')), findsOneWidget);
    expect(find.byKey(const Key('delete-bike')), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldListDeleteLastInRed_WhenTheMenuIsOpen', (
    tester,
  ) async {
    server.bikes.add(_bike());
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bike-actions')));
    await tester.pumpAndSettle();

    final archive = tester.getTopLeft(find.byKey(const Key('toggle-archive')));
    final delete = tester.getTopLeft(find.byKey(const Key('delete-bike')));
    expect(delete.dy, greaterThan(archive.dy));
    final error = Theme.of(tester.element(find.byKey(const Key('delete-bike'))))
        .colorScheme
        .error;
    final button = tester.widget<MenuItemButton>(
      find.byKey(const Key('delete-bike')),
    );
    expect(button.style?.foregroundColor?.resolve(<WidgetState>{}), error);
  });

  testWidgets('BikeDetailScreen_ShouldAskFirstInARowMenu_WhenAPartIsRemoved', (
    tester,
  ) async {
    server.bikes.add(_bike());
    server.parts['bike-1'] = [_part()];
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();

    // Remove is not a visible button: it sits behind the row's menu, in red.
    expect(find.byKey(const Key('remove-part-1')), findsNothing);
    await tester.tap(find.byKey(const Key('part-actions-part-1')));
    await tester.pumpAndSettle();
    final remove = tester.widget<MenuItemButton>(
      find.byKey(const Key('remove-part-1')),
    );
    expect(
      remove.style?.foregroundColor?.resolve(<WidgetState>{}),
      Theme.of(tester.element(find.byKey(const Key('remove-part-1'))))
          .colorScheme
          .error,
    );

    await tester.tap(find.byKey(const Key('remove-part-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('confirm-remove-part')), findsOneWidget);
    expect(server.parts['bike-1']!.single['removedOn'], isNull);

    await tester.tap(find.byKey(const Key('confirm-remove-part')));
    await tester.pumpAndSettle();
    expect(server.parts['bike-1'], isEmpty);
  });

  testWidgets(
    'BikeDetailScreen_ShouldOpenThePickerAsASheet_WhenApplyingATemplate',
    (tester) async {
      server.bikes.add(_bike());
      await openBikes(tester);
      await tester.tap(find.byKey(const Key('bike-bike-1')));
      await tester.pumpAndSettle();
      await chooseBikeAction(tester, 'apply-template');

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SimpleDialog), findsNothing);
    },
  );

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
    expect(server.bikes.single['initialDistanceM'], 1200000.0);
    expect(server.bikes.single['wheelCircumferenceMm'], 2105);
    expect(find.byKey(const Key('no-parts')), findsOneWidget);
  });

  testWidgets('BikesScreen_ShouldRejectBike_WhenNameEmpty', (tester) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    // Save is off until something is typed, so type a field other than the name first.
    await tester.enterText(find.byKey(const Key('bike-initial')), '1200');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();

    // Under the name field, where the problem is.
    expect(
      find.descendant(
        of: find.byKey(const Key('bike-name')),
        matching: find.text('Give the bike a name.'),
      ),
      findsOneWidget,
    );
    expect(server.bikes, isEmpty);
  });

  testWidgets('BikeForm_ShouldEnableSaveOnlyWhenChanged_WhenAddingABike', (
    tester,
  ) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'bike-save').onPressed, isNotNull);

    await tester.enterText(find.byKey(const Key('bike-name')), '  ');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();
    expect(server.bikes.single['name'], 'Climber');
  });

  testWidgets('BikeForm_ShouldEnableSaveOnlyWhenChanged_WhenEditingABike', (
    tester,
  ) async {
    server.bikes.add(_bike());
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();
    await chooseBikeAction(tester, 'edit-bike');
    expect(saveButton(tester, 'bike-save').onPressed, isNull);

    await tester.enterText(find.byKey(const Key('bike-brand')), 'Trek');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'bike-save').onPressed, isNotNull);

    // Back to the starting value (no brand): Save is off again.
    await tester.enterText(find.byKey(const Key('bike-brand')), '');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'bike-save').onPressed, isNull);
  });

  testWidgets('BikeForm_ShouldOpenAsASheet_WhenAddingABike', (tester) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byKey(const Key('bike-name')), findsOneWidget);
    expect(find.byKey(const Key('bike-save')), findsOneWidget);
  });

  testWidgets('BikesScreen_ShouldFillWheelSize_WhenPicked', (tester) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bike-name')), 'Gravel');
    await tester.tap(find.text('700×40c gravel · 2200'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();

    expect(server.bikes.single['wheelCircumferenceMm'], 2200);
  });

  testWidgets('BikeDetailScreen_ShouldAddPartAndShowWear_WhenAdded', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');

    await tester.tap(find.byKey(const Key('add-part')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chain (Drivetrain)').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('part-km')))
          .controller!
          .text,
      '4000',
    ); // the typical limit is offered
    await tester.tap(find.byKey(const Key('part-save')));
    await tester.pumpAndSettle();

    final part = server.parts['bike-1']!.single;
    expect(part['type'], 'chain');
    expect(part['expectedDistanceM'], 4000000.0);
    expect(find.text('Chain'), findsOneWidget);

    // The server computes the wear; the screen shows it.
    part
      ..['usedDistanceM'] = 3400000.0
      ..['wearPercent'] = 85
      ..['status'] = 'soon';
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();

    expect(find.text('Getting worn'), findsOneWidget);
    expect(find.text('3400 of 4000 km'), findsOneWidget);
  });

  testWidgets('PartForm_ShouldEnableSaveOnlyWhenChanged_WhenAddingAPart', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');
    await tester.tap(find.byKey(const Key('add-part')));
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'part-save').onPressed, isNull);

    await tester.tap(find.byKey(const Key('part-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chain (Drivetrain)').last);
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'part-save').onPressed, isNotNull);
  });

  testWidgets('BikeDetailScreen_ShouldRetireOldPartAndFitNewOne_WhenReplaced', (
    tester,
  ) async {
    server.bikes.add({
      'id': 'bike-1',
      'name': 'Climber',
      'kind': 'road',
      'wheelCircumferenceMm': 2105,
      'initialDistanceM': 0.0,
      'isDefault': true,
    });
    server.parts['bike-1'] = [
      {
        'id': 'part-1',
        'type': 'chain',
        'typeName': 'Chain',
        'brand': null,
        'model': null,
        'installedOn': '2026-01-01',
        'removedOn': null,
        'expectedDistanceM': 4000000.0,
        'expectedHours': null,
        'expectedMonths': null,
        'usedDistanceM': 4200000.0,
        'usedHours': 150.0,
        'usedMonths': 10.0,
        'wearPercent': 105,
        'status': 'worn',
      },
    ];
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('bike-bike-1')));
    await tester.pumpAndSettle();
    expect(find.text('Replace it'), findsOneWidget);

    await openPartMenu(tester, 'part-1');
    await tester.tap(find.byKey(const Key('replace-part-1')));
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'part-save').onPressed, isNull);
    await tester.enterText(find.byKey(const Key('part-model')), 'KMC X9');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'part-save').onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('part-save')));
    await tester.pumpAndSettle();

    final list = server.parts['bike-1']!;
    expect(list, hasLength(2));
    expect(list[0]['removedOn'], isNotNull);
    expect(list[0]['status'], 'retired');
    expect(list[1]['removedOn'], isNull);
    expect(list[1]['expectedDistanceM'], 4000000.0); // same limit as before
    // The replaced part stays in its card with the word, instead of a card of its own.
    expect(find.text('Replaced parts'), findsNothing);
    expect(find.text('Replaced'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldDefaultArchiveAndDelete_WhenUsed', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'First');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await addBike(tester, 'Second');
    await tester.tap(find.byKey(const Key('bike-actions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('make-default')), findsOneWidget);
    await tester.tap(find.byKey(const Key('make-default')));
    await tester.pumpAndSettle();
    expect(server.bikes.last['isDefault'], isTrue);

    await chooseBikeAction(tester, 'toggle-archive');
    expect(find.text('Archived'), findsOneWidget);
    expect(server.bikes.last['isActive'], isFalse);

    await chooseBikeAction(tester, 'delete-bike');
    await tester.tap(find.byKey(const Key('confirm-delete-bike')));
    await tester.pumpAndSettle();

    expect(server.bikes.map((b) => b['name']), ['First']);
    expect(find.byKey(const Key('bike-bike-1')), findsOneWidget);
  });

  testWidgets('RideDetailScreen_ShouldChangeBike_WhenAnotherPicked', (
    tester,
  ) async {
    server.bikes.addAll([
      {
        'id': 'b1',
        'name': 'Climber',
        'kind': 'road',
        'wheelCircumferenceMm': 2105,
        'initialDistanceM': 0.0,
        'isDefault': true,
      },
      {
        'id': 'b2',
        'name': 'Gravel',
        'kind': 'gravel',
        'wheelCircumferenceMm': 2200,
        'initialDistanceM': 0.0,
        'isDefault': false,
      },
    ]);
    server.rides.add(
      rideJson('r1', 'ready', distanceM: 20000, movingS: 3000, bikeId: 'b1'),
    );
    server.streams['r1'] = streamsJson();
    await startApp(tester, server.session(useCookies: true));
    await tester.tap(find.byKey(const Key('ride-r1')));
    await tester.pumpAndSettle();

    expect(
      find.text('Climber'),
      findsOneWidget,
    ); // the dropdown's current value

    // The design draws the bike as a card with a Change action, not a dropdown: the card's
    // action opens the picker sheet, and the choice is the bike's key.
    await tester.scrollUntilVisible(
      find.byKey(const Key('ride-bike-change')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-bike-change')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ride-bike-option-b2')));
    await tester.pumpAndSettle();

    expect(server.rides.first['bikeId'], 'b2');
    expect(find.text('Gravel'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldShowNotFound_WhenBikeIsNotYours', (
    tester,
  ) async {
    await startApp(tester, server.session(useCookies: true));
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/bikes/nope');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('not-found')), findsOneWidget);
  });

  testWidgets('BikesScreen_ShouldSaveTheModelYearAndSize_WhenFilled', (
    tester,
  ) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await tester.enterText(find.byKey(const Key('bike-brand')), 'Trek');
    await tester.enterText(find.byKey(const Key('bike-model')), 'Domane');
    await tester.enterText(find.byKey(const Key('bike-year')), '2023');
    await tester.enterText(find.byKey(const Key('bike-spec')), 'SL 7');
    await tester.enterText(find.byKey(const Key('bike-size')), '56');
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();

    final bike = server.bikes.single;
    expect(bike['brand'], 'Trek');
    expect(bike['model'], 'Domane');
    expect(bike['modelYear'], 2023);
    expect(bike['buildSpec'], 'SL 7');
    expect(bike['frameSize'], '56');
  });

  testWidgets('BikesScreen_ShouldSaveTheWeight_WhenItIsFilled', (tester) async {
    await openBikes(tester);
    await tester.tap(find.byKey(const Key('add-bike')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('bike-name')), 'Climber');
    await tester.enterText(find.byKey(const Key('bike-weight')), '9,4');
    await tester.tap(find.byKey(const Key('bike-save')));
    await tester.pumpAndSettle();

    expect(server.bikes.single['weightKg'], 9.4);
  });

  testWidgets('BikeDetailScreen_ShouldKeepAPartCustom_WhenCustomIsChecked', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');
    await tester.tap(find.byKey(const Key('add-part')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chain (Drivetrain)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-custom')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-save')));
    await tester.pumpAndSettle();

    final part = server.parts['bike-1']!.single;
    expect(part['isCustom'], isTrue);
    expect(find.text('Custom'), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldSaveTheBuildAsATemplate_WhenNamed', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');
    await tester.tap(find.byKey(const Key('add-part')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chain (Drivetrain)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('part-save')));
    await tester.pumpAndSettle();

    await chooseBikeAction(tester, 'save-template');
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'template-save').onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('template-name')),
      'Gravel build',
    );
    await tester.pumpAndSettle();
    expect(saveButton(tester, 'template-save').onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('template-save')));
    await tester.pumpAndSettle();

    expect(server.templates.single['name'], 'Gravel build');
    expect((server.templates.single['parts'] as List), hasLength(1));
    expect((server.templates.single['parts'] as List).single['type'], 'chain');
  });

  testWidgets(
    'BikeDetailScreen_ShouldFillOnlyMissingParts_WhenATemplateIsApplied',
    (tester) async {
      server.templates.add({
        'id': 'template-1',
        'name': 'Gravel build',
        'createdAt': '2026-11-09T08:00:00Z',
        'parts': [
          {
            'id': 'tplpart-1',
            'type': 'chain',
            'typeName': 'Chain',
            'brand': 'Shimano',
            'model': 'CN-M8100',
            'mpn': 'CN-M8100',
            'gtin': null,
            'expectedDistanceM': 4000000.0,
            'expectedHours': null,
            'expectedMonths': null,
          },
          {
            'id': 'tplpart-2',
            'type': 'cassette',
            'typeName': 'Cassette',
            'brand': 'Shimano',
            'model': 'CS-M8100',
            'mpn': 'CS-M8100',
            'gtin': null,
            'expectedDistanceM': 12000000.0,
            'expectedHours': null,
            'expectedMonths': null,
          },
        ],
      });
      await openBikes(tester);
      await addBike(tester, 'Climber');
      await tester.tap(find.byKey(const Key('add-part')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part-type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chain (Drivetrain)').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('part-save')));
      await tester.pumpAndSettle();

      await chooseBikeAction(tester, 'apply-template');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('template-template-1')));
      await tester.pumpAndSettle();

      final parts = server.parts['bike-1']!;
      expect(parts, hasLength(2));
      expect(parts.where((p) => p['type'] == 'chain'), hasLength(1));
      expect(
        parts.singleWhere((p) => p['type'] == 'cassette')['mpn'],
        'CS-M8100',
      );
    },
  );

  testWidgets('BikeDetailScreen_ShouldExplainTemplates_WhenThereAreNone', (
    tester,
  ) async {
    await openBikes(tester);
    await addBike(tester, 'Climber');

    await chooseBikeAction(tester, 'apply-template');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('no-templates')), findsOneWidget);
  });

  testWidgets('BikeDetailScreen_ShouldFillThePart_WhenAKnownPartIsPicked', (
    tester,
  ) async {
    server.partCatalogue.add({
      'id': 'part-known',
      'type': 'chain',
      'brand': 'Shimano',
      'model': 'Ultegra CN-M8100',
      'mpn': 'CN-M8100',
      'gtin': null,
      'confirmations': 2,
    });
    await openBikes(tester);
    await addBike(tester, 'Climber');

    await tester.tap(find.byKey(const Key('add-part')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('part-search')), 'Shimano');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shimano Ultegra CN-M8100').last);
    await tester.pumpAndSettle();

    String field(String key) =>
        tester.widget<TextField>(find.byKey(Key(key))).controller!.text;
    expect(field('part-brand'), 'Shimano');
    expect(field('part-model'), 'Ultegra CN-M8100');
    expect(field('part-mpn'), 'CN-M8100');

    await tester.tap(find.byKey(const Key('part-save')));
    await tester.pumpAndSettle();

    final part = server.parts['bike-1']!.single;
    expect(part['type'], 'chain');
    expect(part['mpn'], 'CN-M8100');
  });

  testWidgets('BikesScreen_ShouldShowTheServiceMarker_WhenAJobIsDue', (
    tester,
  ) async {
    server.bikes.add({..._bike(), 'serviceDueCount': 2, 'serviceSoonCount': 1});
    await openBikes(tester);

    final card = find.byKey(const Key('bike-bike-1'));
    expect(
      find.descendant(of: card, matching: find.byKey(const Key('service-due'))),
      findsOneWidget,
    );
  });

  testWidgets(
    'BikesScreen_ShouldSayServiceDueSoonInWords_WhenOnlyAServiceIsComing',
    (tester) async {
      server.bikes.add({
        ..._bike(),
        'serviceDueCount': 0,
        'serviceSoonCount': 1,
      });
      await openBikes(tester);

      final card = find.byKey(const Key('bike-bike-1'));
      // The mock-up's badge: the words are on the card, not only in a tooltip.
      expect(
        find.descendant(of: card, matching: find.text('Service due soon')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const Key('service-due')),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'BikeDetailScreen_ShouldGroupPartsAndShowWearWithWords_WhenPartsExist',
    (tester) async {
      server.bikes.add(_bike());
      server.parts['bike-1'] = [
        _part(),
        {
          ..._part(),
          'id': 'part-2',
          'type': 'tubeless_sealant',
          'typeName': 'Tubeless sealant',
          'expectedDistanceM': null,
          'expectedMonths': 3,
          'usedMonths': 2.6,
          'wearPercent': 87,
          'status': 'worn',
        },
      ];
      await openBikes(tester);
      await tester.tap(find.byKey(const Key('bike-bike-1')));
      await tester.pumpAndSettle();

      // The parts sit under the group their component type belongs to.
      expect(find.text('Drivetrain'), findsOneWidget);
      expect(find.text('Wheels'), findsOneWidget);
      // The wear colour never stands alone: the word is beside it.
      expect(find.text('Replace it'), findsOneWidget);
      // Edit and Replace are the row's `⋯`, never two buttons on every row.
      expect(find.byKey(const Key('edit-part-1')), findsNothing);
      expect(find.byKey(const Key('replace-part-1')), findsNothing);
      await tester.tap(find.byKey(const Key('part-actions-part-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-part-1')), findsOneWidget);
      expect(find.byKey(const Key('replace-part-1')), findsOneWidget);
      await tester.tap(find.byKey(const Key('part-actions-part-1')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('part-part-2')),
          matching: find.byKey(const Key('wear-part-2')),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BikeDetailScreen_ShouldShowTheFourTotalsInOneCard_WhenTheBikeHasAPart',
    (tester) async {
      server.bikes.add(_bike());
      server.parts['bike-1'] = [_part()];
      await openBikes(tester);
      await tester.tap(find.byKey(const Key('bike-bike-1')));
      await tester.pumpAndSettle();

      final totals = find.ancestor(
        of: find.text('Totals'),
        matching: find.byType(AppCard),
      );
      expect(totals, findsOneWidget);
      expect(
        find.descendant(of: totals, matching: find.byType(StatFigure)),
        findsNWidgets(4),
      );
      // The part count is the fourth figure.
      expect(
        find.descendant(of: totals, matching: find.text('Parts')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: totals, matching: find.text('1')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'BikeDetailScreen_ShouldDrawAGroupAsOneCard_WhenTwoPartsShareIt',
    (tester) async {
      server.bikes.add(_bike());
      server.parts['bike-1'] = [
        _part(),
        {..._part(), 'id': 'part-2', 'wearPercent': 85, 'status': 'soon'},
      ];
      await openBikes(tester);
      await tester.tap(find.byKey(const Key('bike-bike-1')));
      await tester.pumpAndSettle();

      final group = find.ancestor(
        of: find.byKey(const Key('part-part-1')),
        matching: find.byType(AppCard),
      );
      expect(group, findsOneWidget);
      // Both rows sit in that one card.
      expect(
        find.descendant(
          of: group,
          matching: find.byKey(const Key('part-part-2')),
        ),
        findsOneWidget,
      );
      // The wear is in words above the bar, not only in its colour.
      expect(
        find.descendant(of: group, matching: find.text('3% worn')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: group, matching: find.text('85% worn')),
        findsOneWidget,
      );
    },
  );

  for (final width in [390.0, 600.0, 1300.0]) {
    testWidgets('BikesScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}', (
      tester,
    ) async {
      server.bikes.add(_bike());
      server.parts['bike-1'] = [_part()];
      server.reminders['bike-1'] = [
        {
          'id': 'r1',
          'name': 'Lube the chain',
          'intervalDistanceM': 300000.0,
          'lastDoneOn': '2026-10-01',
          'usedDistanceM': 312000.0,
          'percent': 104,
          'status': 'due',
        },
      ];
      server.serviceLog['bike-1'] = [
        {
          'id': 'e1',
          'date': '2026-10-05',
          'title': 'Full service',
          'bikeDistanceM': 1200000.0,
        },
      ];
      tester.view.physicalSize = Size(width, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await startApp(tester, server.session(useCookies: true));
      await goTo(tester, '/bikes');

      expect(find.byKey(const Key('bike-bike-1')), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('bike-bike-1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-part')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'BikeDetailScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        server.bikes.add(_bike());
        server.parts['bike-1'] = [_part()];
        server.reminders['bike-1'] = [
          {
            'id': 'r1',
            'name': 'Lube the chain',
            'intervalDistanceM': 300000.0,
            'lastDoneOn': '2026-10-01',
            'usedDistanceM': 312000.0,
            'percent': 104,
            'status': 'due',
          },
        ];
        server.serviceLog['bike-1'] = [
          {
            'id': 'e1',
            'date': '2026-10-05',
            'title': 'Full service',
            'bikeDistanceM': 1200000.0,
          },
        ];
        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await startApp(tester, server.session(useCookies: true));
        await goTo(tester, '/bikes/bike-1');

        expect(find.byKey(const Key('add-part')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('BikesScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    server.bikes.add(_bike());
    server.parts['bike-1'] = [_part()];
    tester.view.physicalSize = const Size(390, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/bikes');

    expect(tester.takeException(), isNull);
  });

  /// The ViewModels without a screen: the bikes list and a bike's detail, kept alive by a listener.
  Future<ProviderContainer> signedInBikes() async {
    final session = server.session(useCookies: true);
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    container.listen(bikesViewModelProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 1));
    return container;
  }

  /// Loads the detail of bike [id], the way the detail screen does.
  Future<BikeDetailViewModel> detailOf(
    ProviderContainer container,
    String id,
  ) async {
    container.listen(bikeDetailViewModelProvider(id), (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return container.read(bikeDetailViewModelProvider(id).notifier);
  }

  CreateBikeRequest newBike(String name) => CreateBikeRequest(
    name: name,
    kind: 'road',
    wheelCircumferenceMm: 2105,
    initialDistanceM: 1200,
  );

  test('BikesViewModel_ShouldNotShowSavedMark_WhenBikeIsSaved', () async {
    final container = await signedInBikes();
    final id = await container
        .read(bikesViewModelProvider.notifier)
        .add(newBike('Ribble'));
    expect(id, isNotNull);
    expect(container.read(savedMarkViewModelProvider), isFalse);
  });

  test(
    'BikesViewModel_ShouldKeepEarlierSavedMark_WhenAddFailsAfterAMenuSave',
    () async {
      final container = await signedInBikes();
      final bikes = container.read(bikesViewModelProvider.notifier);
      await bikes.add(newBike('Ribble'));
      await bikes.add(newBike('Brompton'));
      final detail = await detailOf(container, 'bike-2');
      expect(await detail.makeDefault(), isTrue);
      expect(container.read(savedMarkViewModelProvider), isTrue);

      server.failing.add('/api/v1/bikes');
      expect(await bikes.add(newBike('Giant')), isNull);
      expect(container.read(savedMarkViewModelProvider), isTrue);
    },
  );

  test('BikeDetailViewModel_ShouldShowSavedMark_WhenBikeIsArchived', () async {
    final container = await signedInBikes();
    await container
        .read(bikesViewModelProvider.notifier)
        .add(newBike('Ribble'));
    final detail = await detailOf(container, 'bike-1');

    expect(await detail.setActive(false), isTrue);
    expect(container.read(savedMarkViewModelProvider), isTrue);
    await Future<void>.delayed(const Duration(seconds: 3));
    expect(container.read(savedMarkViewModelProvider), isFalse);

    server.failing.add('/api/v1/bikes/bike-1');
    expect(await detail.setActive(true), isFalse);
    expect(container.read(savedMarkViewModelProvider), isFalse);
  });

  test(
    'BikeDetailViewModel_ShouldShowSavedMark_WhenBikeIsMadeDefault',
    () async {
      final container = await signedInBikes();
      final bikes = container.read(bikesViewModelProvider.notifier);
      await bikes.add(newBike('Ribble'));
      await bikes.add(newBike('Brompton'));
      final detail = await detailOf(container, 'bike-2');

      expect(await detail.makeDefault(), isTrue);
      expect(container.read(savedMarkViewModelProvider), isTrue);
      await Future<void>.delayed(const Duration(seconds: 3));
      expect(container.read(savedMarkViewModelProvider), isFalse);

      server.failing.add('/api/v1/bikes/bike-2/default');
      expect(await detail.makeDefault(), isFalse);
      expect(container.read(savedMarkViewModelProvider), isFalse);
    },
  );

  test(
    'BikeDetailViewModel_ShouldShowSavedMark_WhenReminderIsPaused',
    () async {
      final container = await signedInBikes();
      await container
          .read(bikesViewModelProvider.notifier)
          .add(newBike('Ribble'));
      final detail = await detailOf(container, 'bike-1');
      await detail.addReminder(
        CreateReminderRequest(
          name: 'Chain',
          intervalMonths: Optional.present(6),
        ),
      );
      final reminder = container
          .read(bikeDetailViewModelProvider('bike-1'))
          .detail!
          .reminders
          .single;

      expect(await detail.setReminderPaused(reminder, true), isTrue);
      expect(container.read(savedMarkViewModelProvider), isTrue);
      await Future<void>.delayed(const Duration(seconds: 3));
      expect(container.read(savedMarkViewModelProvider), isFalse);

      server.failing.add('/api/v1/bikes/bike-1/reminders/');
      expect(await detail.setReminderPaused(reminder, false), isFalse);
      expect(container.read(savedMarkViewModelProvider), isFalse);
    },
  );

  test('BikeDetailViewModel_ShouldNotShowSavedMark_WhenPartIsAdded', () async {
    final container = await signedInBikes();
    await container
        .read(bikesViewModelProvider.notifier)
        .add(newBike('Ribble'));
    final detail = await detailOf(container, 'bike-1');
    final chain = CreateComponentRequest(
      type: 'chain',
      installedOn: DateTime(2026, 1, 1),
    );

    expect(await detail.addPart(chain), isTrue);
    expect(container.read(savedMarkViewModelProvider), isFalse);

    server.failing.add('/api/v1/bikes/bike-1/components');
    expect(await detail.addPart(chain), isFalse);
    expect(container.read(savedMarkViewModelProvider), isFalse);
  });

  test(
    'BikeDetailViewModel_ShouldNotShowSavedMark_WhenServiceEntryIsAdded',
    () async {
      final container = await signedInBikes();
      await container
          .read(bikesViewModelProvider.notifier)
          .add(newBike('Ribble'));
      final detail = await detailOf(container, 'bike-1');

      expect(
        await detail.addServiceEntry(
          CreateServiceEntryRequest(date: DateTime(2026, 1, 2), title: 'Oil'),
        ),
        isTrue,
      );
      expect(container.read(savedMarkViewModelProvider), isFalse);
    },
  );

  test(
    'BikeDetailViewModel_ShouldNotShowSavedMark_WhenTemplateIsSaved',
    () async {
      final container = await signedInBikes();
      await container
          .read(bikesViewModelProvider.notifier)
          .add(newBike('Ribble'));
      final detail = await detailOf(container, 'bike-1');
      await detail.addPart(
        CreateComponentRequest(
          type: 'chain',
          installedOn: DateTime(2026, 1, 1),
        ),
      );

      expect(await detail.saveTemplateFromBike('Race set'), isTrue);
      expect(container.read(savedMarkViewModelProvider), isFalse);
    },
  );

  test(
    'BikeDetailViewModel_ShouldNotShowSavedMark_WhenReminderIsMarkedDone',
    () async {
      final container = await signedInBikes();
      await container
          .read(bikesViewModelProvider.notifier)
          .add(newBike('Ribble'));
      final detail = await detailOf(container, 'bike-1');
      await detail.addReminder(
        CreateReminderRequest(
          name: 'Chain',
          intervalMonths: Optional.present(6),
        ),
      );
      // The reminder's own save shows the mark; this test is about the done action alone.
      container.read(savedMarkViewModelProvider.notifier).hide();

      expect(
        await detail.completeReminder('reminder-1', DateTime(2026, 11, 20)),
        isTrue,
      );
      expect(container.read(savedMarkViewModelProvider), isFalse);
    },
  );
}

Map<String, Object?> _bike() => {
  'id': 'bike-1',
  'name': 'Climber',
  'kind': 'road',
  'wheelCircumferenceMm': 2105,
  'initialDistanceM': 0.0,
  'isDefault': true,
};

Map<String, Object?> _part() => {
  'id': 'part-1',
  'type': 'chain',
  'typeName': 'Chain',
  'brand': null,
  'model': null,
  'installedOn': '2026-01-01',
  'removedOn': null,
  'expectedDistanceM': 4000000.0,
  'expectedHours': null,
  'expectedMonths': null,
  'usedDistanceM': 100000.0,
  'usedHours': 5.0,
  'usedMonths': 1.0,
  'wearPercent': 3,
  'status': 'ok',
};
