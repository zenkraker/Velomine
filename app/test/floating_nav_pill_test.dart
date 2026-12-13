import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/tokens.dart';
import 'package:velomine/core/widgets/floating_nav_pill.dart';

void main() {
  Future<double> blurOn(
    WidgetTester tester,
    TargetPlatform platform, {
    bool highContrast = false,
  }) async {
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    late double blur;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(highContrast: highContrast),
        child: Builder(
          builder: (context) {
            blur = pillBlurOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return blur;
  }

  testWidgets('pillBlurOf_ShouldKeepTheBlur_WhenTheDeviceIsAnAndroidPhone', (
    tester,
  ) async {
    expect(await blurOn(tester, TargetPlatform.android), AppNav.pillBlur);
  });

  testWidgets('pillBlurOf_ShouldKeepTheBlur_WhenTheDeviceIsAnIPhone', (
    tester,
  ) async {
    expect(await blurOn(tester, TargetPlatform.iOS), AppNav.pillBlur);
  });

  testWidgets('pillBlurOf_ShouldBeZero_WhenTheSystemAsksForHighContrast', (
    tester,
  ) async {
    expect(await blurOn(tester, TargetPlatform.iOS, highContrast: true), 0);
  });

  testWidgets(
    'FloatingNavPill_ShouldFillWithTheGlassColourAndBlur_WhenTheSystemAllowsBoth',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: nightTheme(),
          home: Scaffold(
            body: Stack(
              children: [
                FloatingNavPill(
                  items: [
                    (
                      key: null,
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: 'One',
                    ),
                  ],
                  selected: 0,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final context = tester.element(find.byType(FloatingNavPill));
      final surface = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(FloatingNavPill),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(surface.color, VelomineColors.of(context).glass);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.text('One'), findsOneWidget);
    },
  );

  testWidgets(
    'FloatingNavPill_ShouldFillWithNearlySolidGlass_WhenTheSystemAsksForHighContrast',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: nightTheme(),
          home: Scaffold(
            body: Stack(
              children: [
                FloatingNavPill(
                  items: [
                    (
                      key: null,
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: 'One',
                    ),
                  ],
                  selected: 0,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final context = tester.element(find.byType(FloatingNavPill));
      final surface = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(FloatingNavPill),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(
        surface.color,
        VelomineColors.of(context).glass
            .withValues(alpha: AppNav.pillOpacityNoBlur),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    },
  );

  testWidgets(
    'FloatingNavPill_ShouldPaintSelectedItemOnAccentSoft_WhenSelected',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        MaterialApp(
          theme: nightTheme(),
          home: Scaffold(
            body: Stack(
              children: [
                FloatingNavPill(
                  items: const [
                    (
                      key: Key('one'),
                      icon: Icon(Icons.flag_outlined),
                      selectedIcon: Icon(Icons.flag),
                      label: 'One',
                    ),
                    (
                      key: Key('two'),
                      icon: Icon(Icons.groups_outlined),
                      selectedIcon: Icon(Icons.groups),
                      label: 'Two',
                    ),
                  ],
                  selected: 0,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      final scheme = Theme.of(tester.element(find.byType(FloatingNavPill)))
          .colorScheme;
      ShapeDecoration decorationOf(String key) =>
          tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: find.byKey(Key(key)),
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as ShapeDecoration;

      expect(decorationOf('one').color, scheme.primaryContainer);
      expect(decorationOf('two').color, Colors.transparent);
      // The chosen one is filled, the other outlined.
      expect(find.byIcon(Icons.flag), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsNothing);
      expect(find.byIcon(Icons.groups_outlined), findsOneWidget);
    },
  );

  Future<void> pumpPill(
    WidgetTester tester,
    List<String> labels,
    int selected,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: nightTheme(),
      home: Scaffold(
        body: Stack(
          children: [
            FloatingNavPill(
              items: [
                for (final (i, label) in labels.indexed)
                  (
                    key: Key('item-$i'),
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home),
                    label: label,
                  ),
              ],
              selected: selected,
              onSelected: (_) {},
            ),
          ],
        ),
      ),
    ),
  );

  testWidgets('FloatingNavPill_ShouldDrawTheKitPill_WhenOneItemIsSelected', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpPill(tester, ['Home', 'Routes', 'Plan', 'Progress', 'Club'], 2);
    await tester.pumpAndSettle();

    // 4 of padding round a 48 item: 56 high, 16 above the bottom edge.
    final pill = tester.getRect(
      find.descendant(
        of: find.byType(FloatingNavPill),
        matching: find.byType(ClipPath),
      ),
    );
    expect(pill.height, 56);
    expect(844 - pill.bottom, 16);
    // An unselected item is an icon alone, 48 square, 4 from the next; the glyph is 24.
    final first = tester.getRect(find.byKey(const Key('item-0')));
    final next = tester.getRect(find.byKey(const Key('item-1')));
    expect(first.size, const Size(48, 48));
    expect(next.left - first.right, 4);
    expect(
      tester.getSize(find.byIcon(Icons.home_outlined).first),
      const Size(24, 24),
    );
    // Only the chosen item shows its label, in a row beside the filled icon: 16, 24, 4, text, 16 wide.
    expect(find.text('Plan'), findsOneWidget);
    for (final other in ['Home', 'Routes', 'Progress', 'Club']) {
      expect(find.text(other), findsNothing);
    }
    final chosen = tester.getRect(find.byKey(const Key('item-2')));
    final label = tester.getRect(find.text('Plan'));
    final glyph = tester.getRect(find.byIcon(Icons.home));
    expect(chosen.height, 48);
    expect(glyph.left - chosen.left, 16);
    expect(label.left - glyph.right, 4);
    expect(chosen.right - label.right, 16);
    expect(label.center.dy, closeTo(glyph.center.dy, 0.5));
  });

  for (final labels in [
    ['Home', 'Routes', 'Plan', 'Progress', 'Club'],
    ['Home', 'Percorsi', 'Piano', 'Progressi', 'Club'],
  ]) {
    testWidgets(
      'FloatingNavPill_ShouldKeepTheLabelWhole_WhenAnyOfFiveDestinationsIsSelectedAt390Wide(${labels.first})',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final (i, label) in labels.indexed) {
          await pumpPill(tester, labels, i);
          await tester.pumpAndSettle();
          final pill = tester.getRect(find.byType(FloatingNavPill));
          final text = tester.getRect(find.text(label));
          expect(text.left, greaterThanOrEqualTo(pill.left));
          expect(text.right, lessThanOrEqualTo(pill.right));
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  testWidgets(
    'FloatingNavPill_ShouldLeaveOverMotionFasterThanArrival_WhenItHides',
    (tester) async {
      Future<void> pump(bool visible) => tester.pumpWidget(
        MaterialApp(
          theme: nightTheme(),
          home: Scaffold(
            body: Stack(
              children: [
                FloatingNavPill(
                  items: const [
                    (
                      key: null,
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'One',
                    ),
                  ],
                  selected: 0,
                  onSelected: (_) {},
                  visible: visible,
                ),
              ],
            ),
          ),
        ),
      );
      AnimatedOpacity fade() =>
          tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity));

      await pump(true);
      expect(fade().duration, AppMotion.standard);
      expect(fade().curve, AppMotion.emphasized);
      await pump(false);
      expect(fade().duration, AppMotion.exit);
      expect(fade().curve, AppMotion.exitCurve);
    },
  );
}
