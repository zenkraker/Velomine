import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/core/theme_choice.dart';
import 'package:velomine/features/auth/auth_page.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

import 'app_harness.dart';

void main() {
  testWidgets('AuthPage_ShouldDrawA40ToggleSixteenFromTheTopEnd_WhenShown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeChoiceStoreProvider.overrideWithValue(MemoryThemeStore()),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: nightTheme(),
          home: const AuthPage(title: 'Welcome back', children: []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The button is drawn 40 round inside its 48 tap area: 16 from the top and from the end.
    final drawn = tester.getRect(
      find
          .descendant(
            of: find.byKey(const Key('auth-theme-toggle')),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Container &&
                  (w.decoration as BoxDecoration?)?.shape == BoxShape.circle,
            ),
          )
          .first,
    );
    expect(drawn.size, const Size(40, 40));
    expect(drawn.top, 16);
    expect(390 - drawn.right, 16);
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });

  testWidgets('ThemeToggleButton_ShouldSaveTheOtherTheme_WhenTapped', (
    tester,
  ) async {
    final store = MemoryThemeStore('dark');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [themeChoiceStoreProvider.overrideWithValue(store)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: nightTheme(),
          home: const Scaffold(body: Center(child: ThemeToggleButton())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('auth-theme-toggle')));
    await tester.pumpAndSettle();

    expect(store.value, 'light');
  });
}
