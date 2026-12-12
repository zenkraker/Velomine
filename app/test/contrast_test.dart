import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/theme.dart';

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void _expectBodyTextReadable(ThemeData theme, String name) {
  final scheme = theme.colorScheme;
  final pairs = {
    'onSurface on surface': (scheme.onSurface, scheme.surface),
    'onSurfaceVariant on surface': (scheme.onSurfaceVariant, scheme.surface),
    'onPrimary on primary': (scheme.onPrimary, scheme.primary),
    'error on surface': (scheme.error, scheme.surface),
    'onPrimaryContainer on primaryContainer': (
      scheme.onPrimaryContainer,
      scheme.primaryContainer,
    ),
    'onSurface on surfaceContainerLow': (
      scheme.onSurface,
      scheme.surfaceContainerLow,
    ),
    'onSurface on surfaceContainer': (
      scheme.onSurface,
      scheme.surfaceContainer,
    ),
    'onSurface on surfaceContainerHigh': (
      scheme.onSurface,
      scheme.surfaceContainerHigh,
    ),
    'onSurface on surfaceContainerHighest': (
      scheme.onSurface,
      scheme.surfaceContainerHighest,
    ),
    'onSurfaceVariant on surfaceContainer': (
      scheme.onSurfaceVariant,
      scheme.surfaceContainer,
    ),
  };
  pairs.forEach((label, colors) {
    expect(
      _contrast(colors.$1, colors.$2),
      greaterThanOrEqualTo(4.5),
      reason: '$label ($name)',
    );
  });
}

void main() {
  test('Theme_ShouldKeepBodyTextReadable_WhenBuiltForDay', () {
    for (final p in Palette.values) {
      _expectBodyTextReadable(dayTheme(p), 'day, ${p.name}');
    }
  });

  test('Theme_ShouldKeepBodyTextReadable_WhenBuiltForNight', () {
    for (final p in Palette.values) {
      _expectBodyTextReadable(nightTheme(p), 'night, ${p.name}');
    }
  });
}
