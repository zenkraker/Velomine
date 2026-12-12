import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/theme_choice.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  setUp(() async => rider = await server.add('rider@example.com'));

  ThemeData current(WidgetTester tester) =>
      Theme.of(tester.element(find.byKey(const Key('account-menu'))));

  // The theme is chosen in Profile's Preferences, as the kit's account button only opens Profile.
  Future<void> choose(WidgetTester tester, String key) async {
    if (find.byKey(const Key('profile-theme')).evaluate().isEmpty) {
      await openAccountMenu(tester);
    }
    final name = key == 'theme-dark' ? 'Night' : 'Day';
    final segment = find.descendant(
      of: find.byKey(const Key('profile-theme')),
      matching: find.text(name),
    );
    // Centred in the window, clear of the floating pill at the bottom edge.
    await Scrollable.ensureVisible(tester.element(segment), alignment: 0.5);
    await settle(tester);
    await tapAndSettle(tester, segment);
  }

  testWidgets('ThemeController_ShouldFollowDeviceTheme_WhenNoneIsChosen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await startApp(tester, server, as: rider);

    expect(current(tester).colorScheme.surface, asphalt);
  });

  testWidgets('ThemeController_ShouldSwitchAndKeepTheme_WhenNightOrDayChosen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = MemoryThemeStore();
    await startApp(tester, server, as: rider, themeChoiceStore: store);
    expect(current(tester).colorScheme.surface, cloudDancer);

    await choose(tester, 'theme-dark');
    expect(current(tester).colorScheme.primary, volt);
    expect(current(tester).extension<VelomineColors>()!.route, volt);
    expect(store.value, 'dark');

    await choose(tester, 'theme-light');
    expect(current(tester).colorScheme.primary, olive);
    expect(store.value, 'light');
  });

  testWidgets('PaletteChoice_ShouldRecolourAppAndKeepIt_WhenRoadChosen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final palettes = MemoryThemeStore();
    await startApp(
      tester,
      server,
      as: rider,
      themeChoiceStore: MemoryThemeStore('dark'),
      paletteChoiceStore: palettes,
    );
    // Volt until a palette is chosen.
    expect(current(tester).colorScheme.surface, asphalt);

    await openAccountMenu(tester);
    final road = find.descendant(
      of: find.byKey(const Key('profile-palette')),
      matching: find.text('Road'),
    );
    await Scrollable.ensureVisible(tester.element(road), alignment: 0.5);
    await settle(tester);
    await tapAndSettle(tester, road);

    // Road by night (tokens.json): canvas #061224, accent-strong #5cf7e8, the route on its accent-strong.
    final theme = current(tester);
    expect(theme.colorScheme.surface, const Color(0xFF061224));
    expect(theme.colorScheme.primary, const Color(0xFF5CF7E8));
    expect(theme.extension<VelomineColors>()!.route, const Color(0xFF5CF7E8));
    expect(palettes.value, 'road');
  });

  test(
    'PaletteChoiceViewModel_ShouldFallBackToVolt_WhenNothingOrUnknownSaved',
    () async {
      Future<Palette> loaded(String? saved) async {
        final container = ProviderContainer(
          overrides: [
            paletteChoiceStoreProvider.overrideWithValue(
              MemoryThemeStore(saved),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container.read(paletteChoiceViewModelProvider.future);
      }

      expect(await loaded('gravel'), Palette.gravel);
      expect(await loaded(null), Palette.volt);
      expect(await loaded('purple'), Palette.volt);
    },
  );

  test(
    'ThemeChoiceViewModel_ShouldReadSavedChoiceAndFallBackToDevice_WhenLoaded',
    () async {
      final night = ProviderContainer(
        overrides: [
          themeChoiceStoreProvider.overrideWithValue(MemoryThemeStore('dark')),
        ],
      );
      addTearDown(night.dispose);
      expect(
        await night.read(themeChoiceViewModelProvider.future),
        ThemeMode.dark,
      );

      final odd = ProviderContainer(
        overrides: [
          themeChoiceStoreProvider.overrideWithValue(
            MemoryThemeStore('purple'),
          ),
        ],
      );
      addTearDown(odd.dispose);
      expect(
        await odd.read(themeChoiceViewModelProvider.future),
        ThemeMode.system,
      );
    },
  );
}
