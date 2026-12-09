import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/l10n.dart';
import 'package:velomine/core/widgets/app_text.dart';
import 'package:velomine/core/location_service.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/features/club/location_picker.dart';

import 'fake_server.dart';

void main() {
  FilledButton useButton(WidgetTester tester) => tester.widget<FilledButton>(
    find.descendant(
      of: find.byKey(const Key('location-use')),
      matching: find.byType(FilledButton),
      matchRoot: true,
    ),
  );

  Future<void> openPicker(
    WidgetTester tester,
    GeoPoint? position, {
    GeoPoint? initial,
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationServiceProvider.overrideWithValue(
            FakeLocationService(position),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: const [Locale('en')],
          home: LocationPickerScreen(
            initial: initial,
            tileUrl: 'https://tiles.example/{z}/{x}/{y}.png',
            attribution: 'OpenStreetMap',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'LocationPickerScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        await openPicker(tester, (
          latitude: 45.0,
          longitude: 9.0,
        ), size: Size(width, 900));
        expect(tester.takeException(), isNull);
        expect(find.byType(LocationPickerScreen), findsOneWidget);
      },
    );
  }

  testWidgets('LocationPickerScreen_ShouldShowInlineError_WhenLocationFails', (
    tester,
  ) async {
    await openPicker(tester, null);

    expect(find.byKey(const Key('location-error')), findsOneWidget);
    expect(
      find.text('Your device did not share its position.'),
      findsOneWidget,
    );
    // No snackbar: the line under the map is the message.
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('LocationPickerScreen_ShouldKeepUseOff_WhenTheMapIsNotMovedYet', (
    tester,
  ) async {
    await openPicker(tester, null);

    expect(useButton(tester).onPressed, isNull);
    expect(find.text('Drag the map to the place first.'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('LocationPickerScreen_ShouldKeepUseOff_WhenThePointIsUnchanged', (
    tester,
  ) async {
    await openPicker(tester, null, initial: (latitude: 46.0, longitude: 11.0));

    expect(useButton(tester).onPressed, isNull);
  });

  testWidgets('LocationPickerScreen_ShouldEnableUse_WhenTheMapIsDragged', (
    tester,
  ) async {
    await openPicker(tester, null, initial: (latitude: 46.0, longitude: 11.0));

    await tester.drag(
      find.byKey(const Key('location-map')),
      const Offset(150, 0),
    );
    await tester.pumpAndSettle();

    expect(useButton(tester).onPressed, isNotNull);
  });

  testWidgets(
    'LocationPickerScreen_ShouldKeepUseOff_WhenTheDeviceGivesTheStartPoint',
    (tester) async {
      await openPicker(
        tester,
        (latitude: 46.0, longitude: 11.0),
        initial: (latitude: 46.0, longitude: 11.0),
      );

      await tester.tap(find.byKey(const Key('location-current')));
      await tester.pumpAndSettle();

      expect(useButton(tester).onPressed, isNull);
    },
  );

  testWidgets(
    'LocationPickerScreen_ShouldMoveToTheDevice_WhenTheCurrentLocationIsAsked',
    (tester) async {
      await openPicker(tester, (latitude: 46.07, longitude: 11.12));

      await tester.tap(find.byKey(const Key('location-current')));
      await tester.pumpAndSettle();

      expect(find.text('46.07000, 11.12000'), findsOneWidget);
      expect(find.byKey(const Key('location-error')), findsNothing);
    },
  );

  testWidgets(
    'LocationPickerScreen_ShouldReadTheNewPoint_WhenTheMapIsDragged',
    (tester) async {
      await openPicker(tester, (latitude: 46.0, longitude: 11.0));
      final before = tester.widget<AppText>(
        find.byKey(const Key('location-readout')),
      );

      await tester.drag(
        find.byKey(const Key('location-map')),
        const Offset(150, 0),
      );
      await tester.pumpAndSettle();
      final after = tester.widget<AppText>(
        find.byKey(const Key('location-readout')),
      );
      expect(after.data, isNot(before.data));
    },
  );
}
