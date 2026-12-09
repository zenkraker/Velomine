import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Text takes its type token from the theme as it is (docs/rules/app.md). Only the theme builds styles.
const _allowed = {'lib/core/theme.dart', 'lib/core/tokens.dart'};

/// Hand-set text properties still in lib/ when the rule came in. Lower it as they are fixed; it ends at 0.
const _budget = 0;

// shortcut: a line scan, so `height:` (shared with SizedBox and friends) is not counted; parse the syntax tree like ui_duplicates_test if it is ever needed.
final _property = RegExp(
  r'\b(fontSize|fontWeight|fontFamily|letterSpacing|fontFeatures|fontVariations)\s*:',
);

void main() {
  test('TextStyles_ShouldComeFromTheTheme_WhenAWidgetShowsText', () {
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
        if (_property.hasMatch(lines[i])) {
          found.add('$path:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(
      found.length,
      lessThanOrEqualTo(_budget),
      reason:
          'Use a type token from the theme instead of setting text properties by hand:\n${found.join('\n')}',
    );
    if (found.length < _budget) {
      fail(
        '${found.length} hand-set text properties left: lower _budget to ${found.length}.',
      );
    }
  });
}
