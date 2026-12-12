import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/back_guard.dart';
import 'core/language_choice.dart';
import 'core/server_config.dart';
import 'core/theme.dart';
import 'core/theme_choice.dart';
import 'features/auth/server_setup_screen.dart';
import 'l10n/generated/app_localizations.dart';
import 'core/l10n.dart';

/// The top of the app: the setup screen on a phone until a server is chosen,
/// then the session app for that address.
class VelomineRoot extends ConsumerWidget {
  const VelomineRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(serverConfigViewModelProvider);
    final theme =
        ref.watch(themeChoiceViewModelProvider).value ?? ThemeMode.system;
    final palette =
        ref.watch(paletteChoiceViewModelProvider).value ?? Palette.volt;
    final language = ref.watch(languageChoiceViewModelProvider);
    final value = config.value;

    // The web app is served by its own server, so it never asks which one to use.
    if (ref.watch(isWebProvider) || value?.baseUrl != null) {
      return const VelomineApp();
    }

    return MaterialApp(
      title: 'Velomine',
      theme: dayTheme(palette),
      darkTheme: nightTheme(palette),
      themeMode: theme,
      locale: language == null ? null : Locale(language),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: config.isLoading && value == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : BackGuard(
              location: '/setup',
              child: ServerSetupScreen(
                initialUrl: value?.previousUrl ?? suggestedServerUrl(),
              ),
            ),
    );
  }
}
