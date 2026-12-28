import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/session_auth.dart';
import 'package:velomine_api/api.dart';

import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  late MemoryTokenStore store;
  useRealServer((found) => server = found);

  setUp(() async {
    rider = await server.add('rider@example.com');
    store = MemoryTokenStore();
  });

  SessionAuth auth({DateTime Function()? now}) => SessionAuth(
    baseUrl: server.url,
    store: store,
    useCookies: false,
    refreshClient: server.client,
    now: now,
  );

  int refreshes() => server.client.requests
      .where((r) => r == 'POST /api/v1/accounts/refresh')
      .length;

  /// The server's own answer to signing in, with [expiresIn] in place of its lifetime where a test needs it.
  Future<TokenResponse> signIn({int? expiresIn}) async {
    final tokens = await server.login(rider);
    return expiresIn == null ? tokens : tokens.copyWith(expiresIn: expiresIn);
  }

  test('SessionAuth_ShouldRestoreSavedSession_WhenTokenIsStored', () async {
    store.token = (await signIn()).refreshToken;
    final saved = store.token;

    final result = await auth().restore();

    expect(result, SessionRestore.restored);
    expect(refreshes(), 1);
    // The server hands out a new refresh token each time, and the new one is kept.
    expect(store.token, allOf(isNotNull, isNot(saved)));
  });

  test('SessionAuth_ShouldStoreTheRefreshToken_WhenPersisting', () async {
    final tokens = await signIn();
    final session = auth();

    await session.accept(tokens);

    expect(store.token, tokens.refreshToken);
    expect(session.accessToken, tokens.accessToken);
  });

  test('SessionAuth_ShouldNotStoreTheRefreshToken_WhenNotPersisting', () async {
    store.token = 'an-older-refresh-token';
    final tokens = await signIn();
    final session = auth();

    await session.accept(tokens, persist: false);

    expect(store.token, isNull);
    expect(session.accessToken, tokens.accessToken);
  });

  test(
    'SessionAuth_ShouldKeepTheRefreshedTokenInMemory_WhenNotPersisting',
    () async {
      final session = auth();
      await session.accept(await signIn(expiresIn: 0), persist: false);

      await session.applyToParams([], {});

      expect(refreshes(), 1);
      expect(session.accessToken, isNotNull);
      expect(store.token, isNull);
    },
  );

  test('SessionAuth_ShouldClearTokenAndSignOut_WhenRefused', () async {
    store.token = 'a-token-the-server-never-gave';
    var signedOut = false;

    final session = auth()..onSignedOut = () => signedOut = true;
    final result = await session.restore();

    expect(result, SessionRestore.signedOut);
    expect(store.token, isNull);
    expect(signedOut, isTrue);
  });

  test('SessionAuth_ShouldKeepToken_WhenServerIsUnreachable', () async {
    store.token = (await signIn()).refreshToken;
    final saved = store.token;
    server.client.unreachable = true;

    final result = await auth().restore();

    expect(result, SessionRestore.unavailable);
    expect(store.token, saved);
  });

  test(
    'SessionAuth_ShouldWaitForUnavailableRefresh_WhenApplyingToParams',
    () async {
      store.token = (await signIn()).refreshToken;
      server.client.unreachable = true;
      final session = auth();
      await session.restore();

      await expectLater(
        session.applyToParams([], {}),
        throwsA(isA<SessionUnavailable>()),
      );
    },
  );

  test(
    'SessionAuth_ShouldRefreshBeforeRequest_WhenAccessTokenHasExpired',
    () async {
      var now = DateTime.utc(2026, 11, 6, 8);
      final tokens = await signIn(expiresIn: 3600);
      final session = auth(now: () => now);
      await session.accept(tokens);

      final headers = <String, String>{};
      await session.applyToParams([], headers);
      expect(headers['Authorization'], 'Bearer ${tokens.accessToken}');
      expect(refreshes(), 0);

      now = now.add(const Duration(hours: 2));
      final later = <String, String>{};
      await session.applyToParams([], later);

      expect(refreshes(), 1);
      expect(later['Authorization'], 'Bearer ${session.accessToken}');
      expect(session.accessToken, isNot(tokens.accessToken));
    },
  );

  test(
    'SessionAuth_ShouldShareOneRefresh_WhenTwoRequestsExpireAtOnce',
    () async {
      final session = auth();
      await session.accept(await signIn(expiresIn: 0));

      await Future.wait([
        session.applyToParams([], {}),
        session.applyToParams([], {}),
      ]);

      expect(refreshes(), 1);
    },
  );
}
