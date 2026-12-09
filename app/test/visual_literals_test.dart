import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Colours, sizes, spacing, radii, icon sizes, line widths and animation durations come from
/// docs/design/tokens.json through `lib/core/tokens.dart`, `theme.dart`; a wait that is not an animation is in `timing.dart`, an animation's duration in `motion.dart`
/// (docs/rules/app.md).
/// Text properties have their own test, `text_style_literals_test.dart`.
const _allowed = {
  'lib/core/theme.dart',
  'lib/core/tokens.dart',
  'lib/core/motion.dart',
  'lib/core/timing.dart',
};

/// Hand-set visual literals still in lib/ when the rule came in. Lower it as they are fixed; it ends at 0.
const _budget = 0;

// shortcut: a line scan on the code with its `//` comment cut off; a literal that a line break separates from its
// property name is missed. No colour is `AppColor.none`, and 0 is no size.
final _rules = <String, RegExp>{
  'colour': RegExp(r'\bColors\.\w+|\bColor\(0x|\bColor\.from(ARGB|RGBO)\b'),
  'spacing': RegExp(
    r'EdgeInsets(Directional)?\.(all|symmetric|only|fromLTRB)\([^)]*\b[1-9]|\b(spacing|runSpacing)\s*:\s*[1-9]',
  ),
  'size': RegExp(
    r'\b(width|height|minWidth|minHeight|maxWidth|maxHeight|dimension)\s*:\s*[1-9]',
  ),
  'radius': RegExp(r'Radius\.circular\(\s*[1-9]'),
  'icon size': RegExp(r'\bsize\s*:\s*[1-9]'),
  'line or shadow': RegExp(
    r'\b(strokeWidth|ringWidth|blurRadius|spreadRadius|elevation|thickness)\s*:\s*[1-9]',
  ),
  // Fields take `inputDecorationTheme` or `signedOutFieldTheme`; a screen sets only a field's words (label, hint).
  'field style': RegExp(
    r'\bInputDecorationTheme\(|\b(fillColor|enabledBorder|focusedBorder|errorBorder|focusedErrorBorder|disabledBorder)\s*:',
  ),
  // Date arithmetic (`.add(Duration(...))`, a day count, a UTC offset) is not a wait.
  'duration': RegExp(
    r'(?<!\.add\()(?<!\.add\(const )(?<!\.subtract\()(?<!\.subtract\(const )\bDuration\((?!days:|minutes:)',
  ),
};

void main() {
  test('VisualValues_ShouldComeFromTheTokens_WhenAWidgetDraws', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      final path = file.path.replaceAll(r'\', '/');
      if (file is! File || !path.endsWith('.dart')) continue;
      if (_allowed.contains(path) ||
          path.endsWith('.g.dart') ||
          path.startsWith('lib/l10n/')) {
        continue;
      }
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final code = lines[i].split('//').first;
        for (final MapEntry(key: name, value: rule) in _rules.entries) {
          if (rule.hasMatch(code)) {
            found.add('$path:${i + 1}: [$name] ${lines[i].trim()}');
          }
        }
      }
    }
    expect(
      found.length,
      lessThanOrEqualTo(_budget),
      reason:
          'Use a token (AppSpacing, AppRadius, AppIconSize, AppStroke, AppControl, theme colours) instead of a literal, and a field style from the theme:\n${found.join('\n')}',
    );
    if (found.length < _budget) {
      fail(
        '${found.length} hand-set visual literals left: lower _budget to ${found.length}.',
      );
    }
  });
}
