import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velomine/core/theme.dart';
import 'package:velomine/features/auth/auth_page.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';

void main() {
  Widget app(Widget child, {ThemeData? theme}) => ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? dayTheme(),
      home: child,
    ),
  );

  testWidgets('AuthPage_ShouldShowSpinnerAndGerund_WhenThePrimaryIsBusy', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        AuthPage(
          title: 'Welcome back',
          primaryLabel: 'Sign in',
          primaryKey: const Key('go'),
          primaryBusy: true,
          primaryBusyLabel: 'Signing in…',
          onPrimary: () {},
          children: const [],
        ),
      ),
    );
    expect(find.text('Signing in…'), findsOneWidget);
    expect(find.text('Sign in'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('go'))).onPressed,
      isNull,
    );
  });

  testWidgets('AuthBanner_ShouldDrawATonalSurfaceWithoutOutline_WhenShown', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const Scaffold(
          body: AuthBanner(message: 'Email or password is incorrect.'),
        ),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(AuthBanner),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, VelomineColors.day.cardRaised);
    expect(decoration.border, isNull);
    expect(decoration.boxShadow, isNull);
  });

  testWidgets('AuthLink_ShouldBeAtLeast48High_WhenShown', (tester) async {
    await tester.pumpWidget(
      app(
        Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthLink(
                buttonKey: const Key('link'),
                label: 'Back to sign in',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    final rect = tester.getRect(find.byKey(const Key('link')));
    expect(rect.height, greaterThanOrEqualTo(48));
    expect(rect.left, lessThan(40));
  });

  testWidgets('AuthPage_ShouldShowThePhotoForTheTheme_WhenSignedOut', (
    tester,
  ) async {
    for (final (theme, asset) in [
      (dayTheme(), 'assets/images/auth_backdrop_light.jpg'),
      (nightTheme(), 'assets/images/auth_backdrop_dark.jpg'),
    ]) {
      await tester.pumpWidget(
        app(
          const AuthPage(title: 'Welcome back', children: []),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, asset);
    }
  });
}
