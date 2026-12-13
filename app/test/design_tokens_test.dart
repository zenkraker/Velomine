import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/tokens.dart';

/// docs/design/tokens.json, read from the app folder where `flutter test` runs.
Map<String, dynamic> _tokens() =>
    jsonDecode(File('../docs/design/tokens.json').readAsStringSync())
        as Map<String, dynamic>;

/// `#rrggbb` or `rgba(r, g, b, a)` as a [Color].
Color _parse(String value) {
  final hex = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(value);
  if (hex != null) return Color(0xFF000000 | int.parse(hex[1]!, radix: 16));
  final rgba = RegExp(r'^rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)$')
      .firstMatch(value);
  if (rgba != null) {
    return Color.fromARGB(
      (double.parse(rgba[4]!) * 255).round(),
      int.parse(rgba[1]!),
      int.parse(rgba[2]!),
      int.parse(rgba[3]!),
    );
  }
  throw FormatException('Not a colour token', value);
}

/// Every colour token, as the theme built for [theme] carries it.
Map<String, Color> _themeColours(ThemeData theme) {
  final s = theme.colorScheme;
  final c = theme.extension<VelomineColors>()!;
  return {
    'canvas': s.surface,
    'card': s.surfaceContainer,
    'card-raised': c.cardRaised,
    'glass': c.glass,
    'hairline': s.outlineVariant,
    'track': c.track,
    'ink': s.onSurface,
    'ink-muted': s.onSurfaceVariant,
    'accent': c.accent,
    'on-accent': c.onAccent,
    'accent-strong': s.primary,
    'accent-soft': s.primaryContainer,
    'on-accent-soft': s.onPrimaryContainer,
    'bar-muted': c.barMuted,
    'signal': s.tertiary,
    'signal-soft': c.signalSoft,
    'warning': c.warning,
    'danger': s.error,
    'map-ground': c.mapGround,
    'map-road': c.mapRoad,
    'route-glow': c.routeGlow,
    for (final e in c.series.entries) 'series-${e.key}': e.value,
  };
}

void _expectThemeMatchesTokens(
  ThemeData theme,
  String themeId, {
  Map<String, dynamic> palette = const {},
}) {
  final colours = _themeColours(theme);
  final tokens = (_tokens()['color'] as Map)['tokens'] as List;
  for (final token in tokens.cast<Map<String, dynamic>>()) {
    final name = token['name'] as String;
    // A palette lists the tokens it changes; the rest keep Volt's value.
    final value = (palette[name] ?? (token['value'] as Map)[themeId]) as String;
    expect(
      colours.containsKey(name),
      isTrue,
      reason: '$name has no place in the theme',
    );
    expect(colours[name], _parse(value), reason: '$name ($themeId)');
  }
}

void main() {
  test('DesignTokens_ShouldMatchTheTheme_WhenBuiltForNight', () {
    _expectThemeMatchesTokens(nightTheme(), 'night');
  });

  test('DesignTokens_ShouldMatchTheTheme_WhenBuiltForDay', () {
    _expectThemeMatchesTokens(dayTheme(), 'day');
  });

  test('DesignTokens_ShouldMatchEveryPalette_WhenBuiltForNightAndDay', () {
    final color = _tokens()['color'] as Map;
    final names = {
      for (final t in (color['tokens'] as List).cast<Map>()) t['name'],
    };
    final palettes = (color['palettes'] as List).cast<Map<String, dynamic>>();
    // Volt is the tokens themselves; every other palette has its entry.
    expect(
      palettes.map((p) => p['id']).toSet(),
      Palette.values.where((p) => p != Palette.volt).map((p) => p.name).toSet(),
    );
    for (final p in palettes) {
      final palette = Palette.values.byName(p['id'] as String);
      final values = p['values'] as Map;
      for (final (themeId, theme) in [
        ('night', nightTheme(palette)),
        ('day', dayTheme(palette)),
      ]) {
        final own = (values[themeId] as Map).cast<String, dynamic>();
        expect(names, containsAll(own.keys), reason: '${p['id']} ($themeId)');
        _expectThemeMatchesTokens(theme, themeId, palette: own);
      }
    }
  });

  test(
    'DesignTokens_ShouldMatchTheLayoutConstants_WhenSpacingAndRadiiAreRead',
    () {
      final tokens = _tokens();
      double px(String family, String name) {
        final list = (tokens[family] as Map)['tokens'] as List;
        final value =
            list.cast<Map<String, dynamic>>().firstWhere(
                  (t) => t['name'] == name,
                )['value']
                as String;
        return double.parse(value.replaceAll('px', ''));
      }

      expect(
        [
          AppSpacing.xs,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xxxl,
        ],
        [
          for (final n in ['xs', 'sm', 'md', 'lg', 'xl', 'xxl', 'xxxl'])
            px('spacing', 'space-$n'),
        ],
      );
      expect(
        [AppRadius.small, AppRadius.medium, AppRadius.large, AppRadius.xlarge],
        [
          for (final n in ['sm', 'md', 'lg', 'xl']) px('radius', 'radius-$n'),
        ],
      );
    },
  );

  test('VelomineText_ShouldFollowTheTypeScale_WhenTheThemeIsBuilt', () {
    final numbers = nightTheme().extension<VelomineText>()!;
    expect(numbers.kpi.fontSize, 40);
    expect(numbers.kpi.fontWeight, FontWeight.w400);
    // kpi-mobile and page-title-mobile: 32/36 below 600 dp.
    expect(numbers.kpiMobile.fontSize, 32);
    expect(numbers.kpiMobile.height, closeTo(36 / 32, 0.001));
    expect(numbers.kpiMobile.letterSpacing, closeTo(-0.64, 0.001));
    expect(numbers.pageTitleMobile.fontSize, 32);
    expect(numbers.pageTitleMobile.fontFamily, "Afacad Flux");
    expect(numbers.kpiFor(400), numbers.kpiMobile);
    expect(numbers.kpiFor(900), numbers.kpi);
    expect(numbers.stat.fontSize, 24);
    // nav-label 15/500: the pill and the sidebar never wear Material's labelLarge 14.
    expect(numbers.navLabel.fontSize, 15);
    expect(numbers.navLabel.fontWeight, FontWeight.w500);
    // brand 26/28: the sidebar wordmark.
    expect(numbers.brand.fontSize, 26);
    expect(numbers.brand.height, closeTo(28 / 26, 0.001));
    final text = dayTheme().textTheme;
    // card-title 17/24, semibold: the slot a card's title is written in.
    expect(text.titleMedium!.fontSize, 17);
    expect(text.titleMedium!.fontWeight, FontWeight.w600);
    expect(text.titleMedium!.height, closeTo(24 / 17, 0.001));
    // Material's titleSmall is 14 and the scale has no 14: the slot carries body-strong (15/600), so a
    // row's main line or a chart's title never renders off-scale.
    expect(text.titleSmall!.fontSize, 15);
    expect(text.titleSmall!.fontWeight, FontWeight.w600);
    // Every slot a screen reaches for is a size the scale names: no Material 22, 14 or 11 in the app.
    const scale = {40, 24, 17, 15, 13, 12};
    for (final (name, style) in [
      ('headlineLarge', text.headlineLarge),
      ('headlineSmall', text.headlineSmall),
      ('titleLarge', text.titleLarge),
      ('titleMedium', text.titleMedium),
      ('titleSmall', text.titleSmall),
      ('bodyLarge', text.bodyLarge),
      ('bodyMedium', text.bodyMedium),
      ('bodySmall', text.bodySmall),
      ('labelLarge', text.labelLarge),
      ('labelMedium', text.labelMedium),
      ('labelSmall', text.labelSmall),
    ]) {
      expect(scale, contains(style!.fontSize!.round()), reason: name);
    }
    expect(text.bodyLarge!.fontSize, 15);
    // The design has one body size, so the default body slot carries it too:
    // a widget that reaches for bodyMedium must never render an off-scale 14.
    expect(text.bodyMedium!.fontSize, 15);
    expect(text.bodySmall!.fontSize, 13);
    expect(text.labelSmall!.fontSize, 12);
  });

  test('Type_ShouldMatchTheTokens_WhenTheThemeIsBuilt', () {
    final styles = {
      for (final group in (_tokens()['type'] as Map)['groups'] as List)
        for (final style in (group as Map)['styles'] as List)
          (style as Map)['name'] as String: style,
    };
    expect(styles, hasLength(13));
    final families = (_tokens()['type'] as Map)['families'] as Map;
    expect(families['display'], startsWith('"Afacad Flux"'));
    expect(families['sans'], startsWith('Geist'));

    for (final theme in [dayTheme(), nightTheme()]) {
      final text = theme.textTheme;
      final v = theme.extension<VelomineText>()!;
      final filled = theme.filledButtonTheme.style!.textStyle!.resolve({})!;
      final outlined = theme.outlinedButtonTheme.style!.textStyle!.resolve({})!;
      final nav = theme.navigationBarTheme.labelTextStyle!.resolve({})!;
      final rail = theme.navigationRailTheme.selectedLabelTextStyle!;
      final tabs = theme.tabBarTheme.labelStyle!;
      final segmented = theme.segmentedButtonTheme.style!.textStyle!.resolve(
        {},
      )!;
      final menuItem = theme.menuButtonTheme.style!.textStyle!.resolve({})!;
      final chip = theme.chipTheme.labelStyle!;
      final input = theme.inputDecorationTheme;
      final actual = <String, TextStyle>{
        'page-title': text.headlineLarge!,
        'page-title-mobile': v.pageTitleMobile,
        'brand': v.brand,
        'kpi': v.kpi,
        'kpi-mobile': v.kpiMobile,
        'stat': v.stat,
        'card-title': text.titleMedium!,
        'body': text.bodyLarge!,
        'body-strong': text.titleSmall!,
        'nav-label': v.navLabel,
        'button-label': filled,
        'caption': text.bodySmall!,
        'axis': text.labelSmall!,
      };
      // Component themes carry the token that names them.
      for (final (token, style) in [
        ('button-label', outlined),
        ('nav-label', nav),
        ('nav-label', rail),
        ('nav-label', tabs),
        ('caption', segmented),
        ('caption', menuItem),
        ('caption', chip),
        ('caption', input.labelStyle!),
        ('caption', input.helperStyle!),
        ('caption', input.errorStyle!),
      ]) {
        final s = styles[token]!;
        expect(
          style.fontSize,
          double.parse((s['fontSize'] as String).replaceAll('px', '')),
          reason: token,
        );
        expect(
          style.fontWeight,
          FontWeight.values[(s['fontWeight'] as int) ~/ 100 - 1],
          reason: token,
        );
        expect(style.fontFamily, 'Geist', reason: token);
      }
      for (final MapEntry(key: name, value: style) in actual.entries) {
        final token = styles[name]!;
        final size = double.parse(
          (token['fontSize'] as String).replaceAll('px', ''),
        );
        final line = double.parse(
          (token['lineHeight'] as String).replaceAll('px', ''),
        );
        expect(style.fontSize, size, reason: name);
        expect(style.height! * size, closeTo(line, 0.01), reason: name);
        final weight = token['fontWeight'] as int;
        expect(
          style.fontWeight,
          FontWeight.values[weight ~/ 100 - 1],
          reason: name,
        );
        final spacing = token['letterSpacing'] as String?;
        final expected = spacing == null
            ? 0.0
            : spacing.endsWith('em')
            ? double.parse(spacing.replaceAll('em', '')) * size
            : double.parse(spacing.replaceAll('px', ''));
        expect(style.letterSpacing, closeTo(expected, 0.001), reason: name);
        final display = [
          'page-title',
          'page-title-mobile',
          'brand',
        ].contains(name);
        expect(
          style.fontFamily,
          display ? 'Afacad Flux' : isNot('Afacad Flux'),
          reason: name,
        );
        // The variable font's weight is its wght axis, so 500 and 600 render as 500 and 600.
        if (display) {
          expect(style.fontVariations, [
            FontVariation('wght', weight.toDouble()),
          ], reason: name);
        }
      }
    }
  });

  test('Sizes_ShouldMatchTheTokens_WhenIconsLinesAndShadowAreRead', () {
    double px(String group, String name) {
      final token = ((_tokens()[group] as Map)['tokens'] as List).firstWhere(
        (t) => (t as Map)['name'] == name,
      );
      return double.parse(
        ((token as Map)['value'] as String).replaceAll('px', ''),
      );
    }

    expect(
      [
        AppIconSize.small,
        AppIconSize.compact,
        AppIconSize.medium,
        AppIconSize.nav,
        AppIconSize.standard,
        AppIconSize.plain,
        AppIconSize.large,
        AppIconSize.marker,
        AppIconSize.xlarge,
      ],
      [
        for (final n in [
          'sm',
          'compact',
          'md',
          'nav',
          'standard',
          'plain',
          'lg',
          'marker',
          'xl',
        ])
          px('icon', 'icon-$n'),
      ],
    );
    expect(
      [
        AppStroke.hairline,
        AppStroke.reference,
        AppStroke.line,
        AppStroke.heavy,
        AppStroke.route,
        AppStroke.routeBold,
      ],
      [
        for (final n in [
          'hairline',
          'reference',
          'line',
          'heavy',
          'route',
          'route-bold',
        ])
          px('stroke', 'stroke-$n'),
      ],
    );
    // shadow-float: `0 12px 32px rgba(..., alpha)` by night and by day.
    final shadow =
        (((_tokens()['shadow'] as Map)['tokens'] as List).single
                as Map)['value']
            as Map;
    for (final (theme, alpha) in [
      ('night', AppShadow.nightAlpha),
      ('day', AppShadow.dayAlpha),
    ]) {
      final m = RegExp(r'^0 (\d+)px (\d+)px rgba\(.*, ([\d.]+)\)$')
          .firstMatch(shadow[theme] as String)!;
      expect(double.parse(m[1]!), AppShadow.offsetY);
      expect(double.parse(m[2]!), AppShadow.blur);
      expect(double.parse(m[3]!), alpha);
    }
  });

  test('Theme_ShouldPadTapTargets_WhenTheWebResolvesThePlatform', () {
    // linux/macOS/windows (what the web build reports) resolve an unset target to shrinkWrap, so a
    // 32 dp chip would have a 32 dp tap area under the design's 48 dp minimum.
    expect(dayTheme().materialTapTargetSize, MaterialTapTargetSize.padded);
    expect(nightTheme().materialTapTargetSize, MaterialTapTargetSize.padded);
  });

  test('TextTheme_ShouldCarryTabularFigures_WhenANumberSitsInAColumn', () {
    for (final theme in [dayTheme(), nightTheme()]) {
      final text = theme.textTheme;
      for (final style in [
        text.bodyMedium,
        text.bodySmall,
        text.labelSmall,
        text.titleMedium,
        text.titleSmall,
      ]) {
        expect(
          style!.fontFeatures,
          contains(const FontFeature.tabularFigures()),
          reason: '${style.fontSize}',
        );
      }
    }
    expect(tabularFigures, contains(const FontFeature.tabularFigures()));
  });

  test('VelomineText_ShouldSetTheBrandInInk_WhenAThemeIsBuilt', () {
    final theme = dayTheme();
    final brand = theme.extension<VelomineText>()!.brand;
    expect(brand.fontFamily, 'Afacad Flux');
    expect(brand.color, theme.colorScheme.onSurface);
    expect(AppAuth.width, 440);
  });

  test('AppMotion_ShouldMatchTheMotionTokens_WhenTokensJsonChanges', () {
    final tokens = {
      for (final t
          in ((_tokens()['motion'] as Map)['tokens'] as List)
              .cast<Map<String, dynamic>>())
        t['name'] as String: t,
    };
    Duration ms(String name) => Duration(
      milliseconds: int.parse(
        (tokens[name]!['duration'] as String).replaceAll('ms', ''),
      ),
    );
    // A [Cubic] has no equality: compare its four control values.
    List<double> points(Cubic c) => [c.a, c.b, c.c, c.d];
    List<double> cubic(String name) {
      final m = RegExp(
        r'^cubic-bezier\(([\d.]+), ([\d.]+), ([\d.]+), ([\d.]+)\)$',
      ).firstMatch(tokens[name]!['curve'] as String)!;
      return [for (var i = 1; i <= 4; i++) double.parse(m[i]!)];
    }

    expect(tokens.keys, [
      'motion-state-change',
      'motion-surface-enter',
      'motion-surface-exit',
      'motion-layout-transition',
    ]);
    expect(tokens['motion-state-change']!['curve'], 'ease-out');
    expect(AppMotion.fast, ms('motion-state-change'));
    expect(AppMotion.standard, ms('motion-surface-enter'));
    expect(
      points(AppMotion.emphasized as Cubic),
      cubic('motion-surface-enter'),
    );
    expect(AppMotion.exit, ms('motion-surface-exit'));
    expect(points(AppMotion.exitCurve as Cubic), cubic('motion-surface-exit'));
    expect(AppMotion.slow, ms('motion-layout-transition'));
    expect(
      points(AppMotion.layoutCurve as Cubic),
      cubic('motion-layout-transition'),
    );
  });

  test('AppOpacity_ShouldMatchTheOpacityTokens_WhenTokensJsonChanges', () {
    final tokens = {
      for (final t in ((_tokens()['opacity'] as Map)['tokens'] as List))
        (t as Map)['name']: t['value'],
    };
    expect(
      double.parse(tokens['opacity-disabled'] as String),
      AppOpacity.disabled,
    );
  });

  test('Theme_ShouldDrawCheckboxAndRadioInTheKitColours_WhenBuilt', () {
    for (final theme in [dayTheme(), nightTheme()]) {
      final colors = theme.extension<VelomineColors>()!;
      final scheme = theme.colorScheme;
      final checkbox = theme.checkboxTheme;
      final chosen = {WidgetState.selected};
      expect(checkbox.fillColor!.resolve(chosen), colors.accent);
      expect(checkbox.fillColor!.resolve({}), scheme.surface);
      expect(checkbox.checkColor!.resolve(chosen), colors.onAccent);
      expect(
        (checkbox.shape! as RoundedRectangleBorder).borderRadius,
        BorderRadius.circular(AppRadius.small),
      );
      expect(
        (checkbox.side! as WidgetStateBorderSide).resolve({})!.color,
        scheme.outlineVariant,
      );
      expect(theme.radioTheme.fillColor!.resolve(chosen), colors.accent);
      expect(theme.radioTheme.fillColor!.resolve({}), scheme.onSurfaceVariant);
      expect(theme.listTileTheme.minTileHeight, 48);
    }
  });
}
