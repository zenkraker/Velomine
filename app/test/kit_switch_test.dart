import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';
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
}
