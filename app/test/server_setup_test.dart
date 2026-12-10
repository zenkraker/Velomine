import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/server_config.dart';
import 'package:velomine/features/auth/server_setup_screen.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine_api/api.dart';
import 'package:velomine/core/l10n.dart';
import 'package:velomine/root.dart';
import 'package:velomine/core/providers.dart';

import 'app_harness.dart';
import 'real_server.dart';

class _MemoryStore implements ServerConfigStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String? value) async => this.value = value;
}

void main() {
  late RealServer server;
  useRealServer((found) => server = found);

  /// The screen's own check, sent through the test's client so the server answers in real time.
  Future<ServerInfoResponse?> check(String url) =>
      ServerApi(ApiClient(basePath: url)..client = server.client)
          .getServerInfo();

  Future<_MemoryStore> pump(
    WidgetTester tester, {
    Future<ServerInfoResponse?> Function(String url)? check,
    String initialUrl = '',
  }) async {
    final store = _MemoryStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serverInfoCheckProvider.overrideWithValue(check ?? (_) async => null),
          serverConfigStoreProvider.overrideWithValue(store),
          isWebProvider.overrideWithValue(false),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ServerSetupScreen(initialUrl: initialUrl),
        ),
      ),
    );
    return store;
  }

  testWidgets(
    'ServerSetupScreen_ShouldCheckAndSaveAddress_WhenAddressIsValid',
    (tester) async {
      final store = await pump(tester, check: check);

      // A trailing slash is dropped before the address is checked and kept.
      await tester.enterText(
        find.byKey(const Key('server-url')),
        '${server.url}/',
      );
      await tester.ensureVisible(find.byKey(const Key('server-save')));
      await tester.tap(find.byKey(const Key('server-save')));
      await settle(tester);

      expect(store.value, server.url);
    },
  );

  testWidgets('ServerSetupScreen_ShouldRejectAddress_WhenItIsMalformed', (
    tester,
  ) async {
    final store = await pump(tester, check: check);

    await tester.enterText(find.byKey(const Key('server-url')), 'velo.example');
    await tester.ensureVisible(find.byKey(const Key('server-save')));
    await tester.tap(find.byKey(const Key('server-save')));
    await tester.pumpAndSettle();

    // Under the address field, where the mistake is; the banner is for a server that cannot be reached.
    expect(
      find.descendant(
        of: find.byKey(const Key('server-url')),
        matching: find.text(
          'Enter a valid server address, for example https://club.velomine.eu.',
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('server-error')), findsNothing);
    expect(server.client.requests, isEmpty);
    expect(store.value, isNull);
  });

  testWidgets('ServerSetupScreen_ShouldExplainUnreachable_WhenServerIsAbsent', (
    tester,
  ) async {
    server.client.unreachable = true;
    final store = await pump(tester, check: check);

    await tester.enterText(find.byKey(const Key('server-url')), server.url);
    await tester.ensureVisible(find.byKey(const Key('server-save')));
    await tester.tap(find.byKey(const Key('server-save')));
    await settle(tester);

    expect(find.textContaining('Could not reach'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets('ServerSetupScreen_ShouldTimeOut_WhenUnanswered', (tester) async {
    final store = await pump(
      tester,
      check: (_) => Completer<ServerInfoResponse?>().future,
    );

    await tester.enterText(
      find.byKey(const Key('server-url')),
      'http://192.168.10.193:8080',
    );
    await tester.ensureVisible(find.byKey(const Key('server-save')));
    await tester.tap(find.byKey(const Key('server-save')));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('server-save')),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('server-error')), findsOneWidget);
    expect(find.textContaining('Check the address'), findsOneWidget);
    expect(store.value, isNull);
  });

  testWidgets(
    'ServerSetupScreen_ShouldWarnAboutPlainHttp_WhenTheSchemeIsTyped',
    (tester) async {
      await pump(tester);
      final field = find.byKey(const Key('server-url'));

      await tester.enterText(field, 'http:');
      await tester.pump();
      expect(find.byKey(const Key('server-insecure')), findsOneWidget);

      await tester.enterText(field, 'https://velo.example');
      await tester.pump();
      expect(find.byKey(const Key('server-insecure')), findsNothing);
    },
  );

  testWidgets('ServerSetupScreen_ShouldBeSkipped_WhenTheWindowIsTheWeb', (
    tester,
  ) async {
    // The web app is served by its own server, so it never asks which one to use.
    final session = server.session();
    await tester.runAsync(session.restore);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isWebProvider.overrideWithValue(true),
          serverConfigStoreProvider.overrideWithValue(_MemoryStore()),
          sessionProvider.overrideWith((ref) => session),
        ],
        child: const VelomineRoot(),
      ),
    );
    await settle(tester);

    expect(find.byType(ServerSetupScreen), findsNothing);
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
  });

  testWidgets('ServerSetupScreen_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await pump(tester);

    await atWidths(tester, [390, 1300], (_) async {
      expect(find.byKey(const Key('server-save')), findsOneWidget);
    });
  });
}
