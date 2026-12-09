import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';

/// The width `text` takes in the real Afacad Flux file at `style`.
double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width;
}

void main() {
  testWidgets(
    'Typography_ShouldRenderAfacadFluxAt500And600_WhenTheThemeSetsTheWghtAxis',
    (tester) async {
      final bytes = File('assets/fonts/AfacadFlux.ttf').readAsBytesSync();
      final loader = FontLoader('Afacad Flux')
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      // A tree on screen takes the system-fonts change the load announces.
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(loader.load);
      await tester.pump();

      final theme = nightTheme();
      final title = theme.textTheme.headlineLarge!;
      final brand = theme.extension<VelomineText>()!.brand;
      expect(title.fontFamily, 'Afacad Flux');
      expect(brand.fontFamily, 'Afacad Flux');
      expect(title.fontVariations, [const FontVariation('wght', 600)]);
      expect(brand.fontVariations, [const FontVariation('wght', 500)]);

      // The axis is live: the same word is wider the heavier it is, so 400, 500 and 600 are three faces.
      TextStyle at(double wght) => title.copyWith(
        fontVariations: [FontVariation('wght', wght)],
        letterSpacing: 0,
      );
      final w400 = _width('Progress', at(400));
      final w500 = _width('Progress', at(500));
      final w600 = _width('Progress', at(600));
      expect(w400, lessThan(w500));
      expect(w500, lessThan(w600));
    },
  );

  testWidgets('Typography_ShouldSetButtonsInGeist600_WhenAPillButtonIsBuilt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: dayTheme(),
        home: Scaffold(
          body: Center(
            child: FilledButton(onPressed: () {}, child: const Text('Save')),
          ),
        ),
      ),
    );
    final style = tester
        .widget<DefaultTextStyle>(
          find
              .descendant(
                of: find.byType(FilledButton),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        )
        .style;
    expect(style.fontFamily, 'Geist');
    expect(style.fontWeight, FontWeight.w600);
    expect(style.fontSize, 15);
    expect(style.letterSpacing, 0);
  });
}
