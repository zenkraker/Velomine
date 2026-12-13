import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

Map<String, Object?> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, Object?>;

/// The messages, without the "@key" metadata entries.
Map<String, Object?> _messages(Map<String, Object?> arb) => {
  for (final e in arb.entries)
    if (!e.key.startsWith('@')) e.key: e.value,
};

void main() {
  late RealServer server;
  useRealServer((found) => server = found);

  test('L10n_ShouldHaveSameKeysAndNoEmptyValues_WhenComparingLocales', () {
    final en = _arb('en');
    final it = _arb('it');

    final enKeys = _messages(en).keys.toSet();
    final itKeys = _messages(it).keys.toSet();
    expect(
      itKeys,
      enKeys,
      reason: 'app_it.arb must have every key of app_en.arb',
    );
    for (final e in _messages(it).entries) {
      expect(e.value, isA<String>());
      expect((e.value! as String).trim(), isNotEmpty, reason: e.key);
    }
  });

  test('L10n_ShouldKeepEveryPlaceholder_WhenTranslatingToItalian', () {
    final en = _arb('en');
    final it = _messages(_arb('it'));

    for (final entry in en.entries) {
      if (!entry.key.startsWith('@') || entry.key == '@@locale') continue;
      final metadata = entry.value! as Map<String, Object?>;
      final placeholders =
          (metadata['placeholders'] as Map<String, Object?>?)?.keys ?? const [];
      final message = it[entry.key.substring(1)]! as String;
      for (final placeholder in placeholders) {
        expect(
          message,
          contains('{$placeholder'),
          reason: '${entry.key.substring(1)} lost {$placeholder}',
        );
      }
    }
  });

  testWidgets('AppLocalizations_ShouldFollowDeviceLanguage_WhenNoneIsChosen', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('it')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final rider = await tester.given(() => server.add('rider@example.com'));
    await startApp(tester, server, as: rider);
    await goTo(tester, '/home/activities');

    expect(find.text('Attività'), findsWidgets);
    expect(find.text('Activities'), findsNothing);
  });

  testWidgets('ProfileScreen_ShouldSwitchTheLanguage_WhenOneIsChosen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final rider = await tester.given(() => server.add('rider@example.com'));
    await startApp(tester, server, as: rider);

    expect(find.text('Plan'), findsWidgets);

    await openAccount(tester, 'profile');
    await tester.ensureVisible(find.byKey(const Key('profile-language')));
    await tapAndSettle(tester, find.byKey(const Key('profile-language')));
    await tapAndSettle(tester, find.text('Italiano').last);

    expect(find.text('Piano'), findsWidgets);
    expect(find.text('Plan'), findsNothing);
    final me = await tester.given(
      () async => (await AccountsApi(await server.as(rider)).getMe())!,
    );
    expect(me.language, 'it');
  });
}
