import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/tokens.dart';
import 'package:velomine/core/widgets/kit_switch.dart';

void main() {
  Widget host(Widget child) => MaterialApp(
    theme: nightTheme(),
    home: Scaffold(body: Center(child: child)),
  );

  Rect track(WidgetTester tester) => tester.getRect(
    find
        .descendant(
          of: find.byType(KitSwitch),
          matching: find.byType(AnimatedContainer),
        )
        .first,
  );

  Rect thumb(WidgetTester tester) =>
      tester.getRect(find.byKey(const Key('kit-switch-thumb')));

  Color? colorOf(Finder f, WidgetTester tester) =>
      ((tester.widget<AnimatedContainer>(f).decoration) as BoxDecoration).color;

  testWidgets('KitSwitch_ShouldDraw48By28WithA20ThumbInset4_WhenOff', (
    tester,
  ) async {
    await tester.pumpWidget(host(KitSwitch(value: false, onChanged: (_) {})));

    final t = track(tester);
    final h = thumb(tester);
    expect(t.size, const Size(48, 28));
    // The tap area is 48 high around the 28 drawn.
    expect(tester.getSize(find.byType(KitSwitch)).height, 48);
    expect(h.size, const Size(20, 20));
    expect(h.left - t.left, 4);
    expect(h.top - t.top, 4);
    final colors = nightTheme().extension<VelomineColors>()!;
    final track0 = find.descendant(
      of: find.byType(KitSwitch),
      matching: find.byType(AnimatedContainer),
    );
    expect(colorOf(track0, tester), colors.track);
  });

  testWidgets('KitSwitch_ShouldSlideTheThumbToTheEndOnTheAccent_WhenOn', (
    tester,
  ) async {
    await tester.pumpWidget(host(KitSwitch(value: true, onChanged: (_) {})));
    await tester.pumpAndSettle();

    final t = track(tester);
    final h = thumb(tester);
    expect(t.right - h.right, 4);
    final colors = nightTheme().extension<VelomineColors>()!;
    expect(
      colorOf(
        find.descendant(
          of: find.byType(KitSwitch),
          matching: find.byType(AnimatedContainer),
        ),
        tester,
      ),
      colors.accent,
    );
  });

  testWidgets('KitSwitch_ShouldReportTheOppositeValue_WhenTapped', (
    tester,
  ) async {
    bool? seen;
    await tester.pumpWidget(
      host(KitSwitch(value: false, onChanged: (v) => seen = v)),
    );

    await tester.tap(find.byType(KitSwitch));

    expect(seen, isTrue);
  });

  testWidgets('KitSwitchListTile_ShouldBe48HighAndToggle_WhenTheRowIsTapped', (
    tester,
  ) async {
    bool? seen;
    await tester.pumpWidget(
      host(
        KitSwitchListTile(
          value: true,
          onChanged: (v) => seen = v,
          title: const Text('Auto-pause'),
        ),
      ),
    );

    expect(tester.getSize(find.byType(ListTile)).height, 48);
    await tester.tap(find.text('Auto-pause'));
    expect(seen, isFalse);
  });

  testWidgets(
    'KitSwitchListTile_ShouldReadAsOneToggledNodeNamedByItsTitle_WhenAScreenReaderLooksAtTheRow',
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          KitSwitchListTile(
            value: true,
            onChanged: (_) {},
            title: const Text('Auto-pause'),
            subtitle: const Text('When you stop'),
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(KitSwitchListTile));
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isToggled, ui.Tristate.isTrue);
      expect(data.label, contains('Auto-pause'));
      expect(data.label, contains('When you stop'));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      // Nothing is left under it: not a second switch, not a second tap.
      var children = 0;
      node.visitChildren((c) {
        if (!c.isMergedIntoParent) children++;
        return true;
      });
      expect(children, 0);
      handle.dispose();
    },
  );

  testWidgets(
    'KitSwitch_ShouldShowAFocusRingAndToggleOnSpace_WhenFocusedByKeyboard',
    (tester) async {
      bool? seen;
      await tester.pumpWidget(
        host(KitSwitch(value: false, onChanged: (v) => seen = v)),
      );
      const ring = Key('kit-switch-focus-ring');
      expect(find.byKey(ring), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byKey(ring), findsOneWidget);
      // 2 thick, 2 outside the 48 x 28 track: 56 x 36.
      expect(tester.getSize(find.byKey(ring)), const Size(56, 36));

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(seen, isTrue);
    },
  );

  testWidgets('KitSwitchListTile_ShouldBeOneTabStop_WhenTheRowIsFocused', (
    tester,
  ) async {
    bool? seen;
    var pressed = false;
    await tester.pumpWidget(
      host(
        Column(
          children: [
            KitSwitchListTile(
              value: false,
              onChanged: (v) => seen = v,
              title: const Text('Auto-pause'),
            ),
            TextButton(
              key: const Key('after'),
              onPressed: () => pressed = true,
              child: const Text('After'),
            ),
          ],
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(seen, isTrue);
    // The next stop is the button after the row, not a switch inside it.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(pressed, isTrue);
    expect(seen, isTrue);
    expect(find.byKey(const Key('kit-switch-focus-ring')), findsNothing);
  });

  testWidgets(
    'KitSwitch_ShouldDrawAtTheDisabledOpacity_WhenThereIsNoCallback',
    (tester) async {
      await tester.pumpWidget(
        host(const KitSwitch(value: true, onChanged: null)),
      );

      expect(
        tester.widget<Opacity>(find.byType(Opacity)).opacity,
        AppOpacity.disabled,
      );
    },
  );
}
