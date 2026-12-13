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

  testWidgets(
    'KitCheckbox_ShouldDrawA20BoxWithA16CheckOnTheAccent_WhenChecked',
    (tester) async {
      await tester.pumpWidget(
        host(KitCheckbox(value: true, onChanged: (_) {})),
      );
      await tester.pumpAndSettle();

      const box = Key('kit-checkbox-box');
      expect(tester.getSize(find.byKey(box)), const Size(20, 20));
      expect(tester.getSize(find.byType(KitCheckbox)), const Size(48, 48));
      final decoration =
          tester.widget<AnimatedContainer>(find.byKey(box)).decoration!
              as BoxDecoration;
      final colors = nightTheme().extension<VelomineColors>()!;
      expect(decoration.color, colors.accent);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.small));
      final check = tester.widget<Icon>(find.byIcon(Icons.check));
      expect(check.size, 16);
      expect(check.color, colors.onAccent);
    },
  );

  testWidgets(
    'KitCheckbox_ShouldDrawAHairlineOnTheSurfaceWithNoCheck_WhenUnchecked',
    (tester) async {
      await tester.pumpWidget(
        host(KitCheckbox(value: false, onChanged: (_) {})),
      );

      final decoration =
          tester
                  .widget<AnimatedContainer>(
                    find.byKey(const Key('kit-checkbox-box')),
                  )
                  .decoration!
              as BoxDecoration;
      final scheme = nightTheme().colorScheme;
      expect(decoration.color, scheme.surface);
      expect(decoration.border!.top.color, scheme.outlineVariant);
      expect(decoration.border!.top.width, AppStroke.hairline);
      expect(find.byIcon(Icons.check), findsNothing);
    },
  );

  testWidgets('KitRadio_ShouldDrawA20RingWith2LineAndA10Dot_WhenChosen', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(KitRadio<String>(value: 'a', groupValue: 'a', onChanged: (_) {})),
    );
    await tester.pumpAndSettle();

    const ring = Key('kit-radio-ring');
    expect(tester.getSize(find.byKey(ring)), const Size(20, 20));
    final border =
        (tester.widget<AnimatedContainer>(find.byKey(ring)).decoration!
                as BoxDecoration)
            .border!
            .top;
    final colors = nightTheme().extension<VelomineColors>()!;
    expect(border.width, 2);
    expect(border.color, colors.accent);
    expect(
      tester.getSize(find.byKey(const Key('kit-radio-dot'))),
      const Size(10, 10),
    );
  });

  testWidgets('KitRadio_ShouldDrawAnInkMutedRingWithNoDot_WhenNotChosen', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(KitRadio<String>(value: 'a', groupValue: 'b', onChanged: (_) {})),
    );

    final border =
        (tester
                    .widget<AnimatedContainer>(
                      find.byKey(const Key('kit-radio-ring')),
                    )
                    .decoration!
                as BoxDecoration)
            .border!
            .top;
    expect(border.color, nightTheme().colorScheme.onSurfaceVariant);
    expect(find.byKey(const Key('kit-radio-dot')), findsNothing);
  });

  testWidgets(
    'KitCheckboxListTile_ShouldReadAsOneCheckedNodeAndBeOneTabStop_WhenFocusedByKeyboard',
    (tester) async {
      final handle = tester.ensureSemantics();
      bool? seen;
      var pressed = false;
      await tester.pumpWidget(
        host(
          Column(
            children: [
              KitCheckboxListTile(
                value: true,
                onChanged: (v) => seen = v,
                title: const Text('E-bike'),
              ),
              TextButton(
                onPressed: () => pressed = true,
                child: const Text('After'),
              ),
            ],
          ),
        ),
      );

      final node = tester.getSemantics(find.byType(KitCheckboxListTile));
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isChecked, ui.CheckedState.isTrue);
      expect(data.label, contains('E-bike'));
      var children = 0;
      node.visitChildren((c) {
        if (!c.isMergedIntoParent) children++;
        return true;
      });
      expect(children, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(seen, isFalse);
      // The next stop is the button after the row, not the checkbox inside it.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(pressed, isTrue);
      handle.dispose();
    },
  );

  testWidgets(
    'KitRadioListTile_ShouldChooseItsValueAndReadAsInAGroup_WhenTheRowIsTapped',
    (tester) async {
      final handle = tester.ensureSemantics();
      String? seen;
      await tester.pumpWidget(
        host(
          KitRadioListTile<String>(
            value: 'coach',
            groupValue: 'member',
            onChanged: (v) => seen = v,
            title: const Text('Coach'),
          ),
        ),
      );

      final data = tester
          .getSemantics(find.byType(KitRadioListTile<String>))
          .getSemanticsData();
      expect(data.flagsCollection.isChecked, ui.CheckedState.isFalse);
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(data.label, contains('Coach'));
      await tester.tap(find.text('Coach'));
      expect(seen, 'coach');
      handle.dispose();
    },
  );
}
