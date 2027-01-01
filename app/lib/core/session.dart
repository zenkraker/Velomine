import 'dart:async';
import 'dart:convert';

import 'package:velomine_api/api.dart';

import 'app_sso.dart';
import 'session_auth.dart';
import 'telemetry.dart';

enum SessionStatus { loading, signedOut, signedIn }

/// Why a sign-in or sign-up did not work, for the screens to explain.
enum AuthProblem {
  wrongPassword,
  wrongCode,
  notApproved,
  emailNotConfirmed,
  lockedOut,
  signUpClosed,
  weakPassword,
  emailTaken,
  unavailable,
}

/// The session fields a screen or the router reacts to.
class SessionState {
  const SessionState({
    required this.status,
    this.me,
    this.sso,
    this.serverInfo,
    this.restoreProblem,
    this.pendingJoinCode,
    this.ssoError,
  });

  final SessionStatus status;
  final MeResponse? me;
  final SsoInfoResponse? sso;
  final ServerInfoResponse? serverInfo;

  /// Set when a saved session could not be brought back because the server was
  /// unreachable.
  final AuthProblem? restoreProblem;

  final String? pendingJoinCode;
  final String? ssoError;

  bool get isAdmin => me?.roles.contains('admin') ?? false;
}

/// Who is signed in, and the calls that change that.
///
/// The web app keeps its session in a cookie the server sets (the browser sends it by itself). The phone app keeps
/// the refresh token in the platform's secure storage, so it can come back after a restart without the password.
///
/// The work is imperative and long-lived, so this is a plain repository object:
/// it emits [states] and Riverpod exposes that stream as [sessionViewModelProvider].
class Session {
  Session({
    required ApiClient client,
    required this.auth,
    required this.appSso,
    required this.useCookies,
    required this.serverUrl,
    required this.telemetry,
    this.ssoError,
  }) : accounts = AccountsApi(client),
       rides = RidesApi(client),
       bikes = BikesApi(client),
       analytics = AnalyticsApi(client),
       admin = AdminApi(client),
       clubs = ClubApi(client),
       coach = ClubsApi(client),
       sharing = SharingApi(client),
       privacy = PrivacyApi(client),
       connections = ConnectionsApi(client),
       wellbeing = WellbeingApi(client),
       supporter = SupporterApi(client),
       notifications = NotificationsApi(client),
       routes = RoutesApi(client),
       next = NextApi(client),
       server = ServerApi(client),
       training = TrainingApi(client),
       riders = RidersApi(client),
       earlyAccess = EarlyAccessApi(client) {
    auth.onSignedOut = sessionExpired;
  }

  final AccountsApi accounts;
  final RidesApi rides;
  final BikesApi bikes;
  final AnalyticsApi analytics;
  final AdminApi admin;
  final ClubApi clubs;

  /// The club-scoped endpoints a coach uses: athletes, their training and their rides.
  final ClubsApi coach;
  final SharingApi sharing;

  /// The member's own privacy choices: stream switches, trimming and saved zones.
  final PrivacyApi privacy;

  /// The services the member lets Velomine fetch activities from.
  final ConnectionsApi connections;

  /// Check-ins, ride RPE and notes.
  final WellbeingApi wellbeing;

  /// The member's optional supporter licence, and its badge.
  final SupporterApi supporter;
  final NotificationsApi notifications;

  /// The club's route library and the draft of a ride's line.
  final RoutesApi routes;

  /// What the rider can start today: the Next page.
  final NextApi next;
  final ServerApi server;

  /// The rider's races and other events.
  final TrainingApi training;

  /// Blocking and reporting another rider.
  final RidersApi riders;

  /// Offering to test the Android app.
  final EarlyAccessApi earlyAccess;
  final SessionAuth auth;
  final AppSso appSso;
  final bool useCookies;
  final TelemetryRuntime telemetry;

  /// The address this session belongs to, without a trailing slash.
  final String serverUrl;

  /// The reason single sign-on did not work: the server's `?sso_error=...` on the web, or the code the phone's
  /// exchange returned. The sign-in screen explains it.
  String? ssoError;

  /// Clears that reason once the member tries to sign in again.
  void clearSsoError() {
    if (ssoError == null) return;
    ssoError = null;
    _notify();
  }

  /// Records why single sign-on came back without a session, so the sign-in
  /// screen can explain it.
  void reportSsoError(String reason) {
    ssoError = reason;
    _notify();
  }

  /// A join code from an invite link, kept while a signed-out visitor signs in, so the link still works afterwards.
  String? pendingJoinCode;

  /// The page a signed-out visitor opened, kept while they sign in, so the link still works afterwards.
  String? pendingLocation;

  SessionStatus status = SessionStatus.loading;
  MeResponse? me;
  SsoInfoResponse? sso;
  ServerInfoResponse? serverInfo;

  /// Set when a saved session could not be brought back because the server was unreachable.
  AuthProblem? restoreProblem;

  bool _disposed = false;
  final _states = StreamController<SessionState>.broadcast(sync: true);

  /// Every change a screen, the router or a ViewModel reacts to.
  Stream<SessionState> get states => _states.stream;

  /// What [states] last emitted: the value a new listener starts from.
  SessionState get snapshot => SessionState(
    status: status,
    me: me,
    sso: sso,
    serverInfo: serverInfo,
    restoreProblem: restoreProblem,
    pendingJoinCode: pendingJoinCode,
    ssoError: ssoError,
  );

  bool get isAdmin => me?.roles.contains('admin') ?? false;

  void _notify() {
    if (!_disposed) _states.add(snapshot);
  }

  void dispose() {
    _disposed = true;
    unawaited(_states.close());
  }

  /// Called once at start: find out whether a session is saved, and whether SSO is offered.
  Future<void> restore() async {
    status = SessionStatus.loading;
    restoreProblem = null;
    _notify();

    try {
      serverInfo = await server.getServerInfo();
    } on Object {
      serverInfo = null; // no map background; everything else works
    }
    try {
      sso = await accounts.getSsoInfo();
    } on Object {
      sso = null;
    }

    if (useCookies) {
      await _restoreCookie();
    } else {
      await _restoreToken();
    }

    telemetry.count(
      'session_restore',
      1,
      attributes: {
        'result': switch (status) {
          SessionStatus.signedIn => 'signed_in',
          SessionStatus.signedOut =>
            restoreProblem == null ? 'signed_out' : 'unavailable',
          SessionStatus.loading => 'loading',
        },
      },
    );
    _notify();
  }

  /// Tries again after [restoreProblem] said the server was unreachable.
  Future<void> retryRestore() => restore();

  Future<void> _restoreCookie() async {
    try {
      me = await accounts.getMe();
      status = me == null ? SessionStatus.signedOut : SessionStatus.signedIn;
    } on ApiException {
      status = SessionStatus.signedOut;
    } on Object {
      status = SessionStatus.signedOut;
    }
  }

  Future<void> _restoreToken() async {
    final restored = await auth.restore();
    if (restored == SessionRestore.unavailable) {
      status = SessionStatus.signedOut;
      restoreProblem = AuthProblem.unavailable;
      return;
    }
    if (restored != SessionRestore.restored) {
      status = SessionStatus.signedOut;
      return;
    }

    try {
      me = await accounts.getMe();
      status = me == null ? SessionStatus.signedOut : SessionStatus.signedIn;
    } on ApiException catch (e) {
      if (e.code == 401) {
        await auth.clear();
      } else {
        restoreProblem = AuthProblem.unavailable;
      }
      status = SessionStatus.signedOut;
    } on Object {
      restoreProblem = AuthProblem.unavailable;
      status = SessionStatus.signedOut;
    }
  }

  /// Signs in directly against the provider as a public client, then exchanges its ID token for Velomine tokens.
  Future<void> signInWithSso() async {
    await _signInWithSso();
    final success = status == SessionStatus.signedIn;
    final result = success
        ? 'success'
        : ssoError == null
        ? 'cancelled'
        : 'failed';
    telemetry.count(
      'sso_sign_in',
      1,
      attributes: {'result': result, 'reason': ?ssoError},
    );
    if (success) {
      telemetry.log(TelemetryLevel.info, 'sso sign-in succeeded');
    } else if (result == 'failed') {
      telemetry.log(
        TelemetryLevel.warning,
        'sso sign-in failed',
        attributes: {'reason': ssoError ?? 'unknown'},
      );
    }
  }

  Future<void> _signInWithSso() async {
    final info = sso;
    if (info == null ||
        !info.appSsoEnabled ||
        info.appAuthority == null ||
        info.appClientId == null ||
        info.appRedirectUri == null) {
      reportSsoError('failed');
      return;
    }

    clearSsoError();
    final AppSsoResult result;
    try {
      result = await appSso.signIn(
        AppSsoConfig(
          authority: info.appAuthority!,
          clientId: info.appClientId!,
          redirectUri: info.appRedirectUri!,
          scopes: info.appScopes,
        ),
      );
    } on Object {
      reportSsoError('failed');
      return;
    }
    if (result.outcome == AppSsoOutcome.cancelled) return;
    final idToken = result.idToken;
    if (result.outcome != AppSsoOutcome.success || idToken == null) {
      reportSsoError('failed');
      return;
    }

    TokenResponse? token;
    try {
      token = await accounts.exchangeSsoToken(
        ExchangeSsoTokenRequest(
          idToken: idToken,
          accessToken: result.accessToken,
        ),
      );
    } on ApiException catch (e) {
      reportSsoError(_ssoErrorCode(e) ?? 'failed');
      return;
    } on Object {
      reportSsoError('failed');
      return;
    }
    if (token == null) {
      reportSsoError('failed');
      return;
    }

    await auth.accept(token);
    if (await _finishSignIn() != null) reportSsoError('unavailable');
  }

  /// The server's `{ "error": "..." }` body, so the screen shows the same words as the web callback.
  static String? _ssoErrorCode(ApiException error) {
    final body = error.message;
    if (body == null || body.isEmpty) return null;
    try {
      final json = jsonDecode(body);
      return json is Map && json['error'] is String
          ? json['error'] as String
          : null;
    } on FormatException {
      return null;
    }
  }

  /// Saves the chosen language on the account so every device follows it. Null means "follow the device".
  /// True when the account saved it, false when the request failed, null when nobody is signed in and nothing was sent.
  Future<bool?> setLanguage(String? language) async {
    if (status != SessionStatus.signedIn) return null;
    try {
      me =
          await accounts.setMyLanguage(
            SetMyLanguageRequest(language: Optional.present(language)),
          ) ??
          me;
      _notify();
      return true;
    } on Object {
      // The caller puts the previous choice back; the next change tries again.
      return false;
    }
  }

  /// Saves the chosen units on the account so every device follows them. Same answer as [setLanguage].
  Future<bool?> setUnits(String units) async {
    if (status != SessionStatus.signedIn) return null;
    try {
      me = await accounts.setMyUnits(SetMyUnitsRequest(units: units)) ?? me;
      _notify();
      return true;
    } on Object {
      // The caller puts the previous choice back; the next change tries again.
      return false;
    }
  }

  /// Reads the signed-in member again, after they changed something shown elsewhere (their name).
  Future<void> refreshMe() async {
    try {
      me = await accounts.getMe() ?? me;
      _notify();
    } on Object {
      // Keeps the name it had; the next start reads it again.
    }
  }

  /// Applies the member the server just returned, after a setting was saved. The caller already has the answer,
  /// so nothing is read again and a failed save never reaches here.
  void adoptMe(MeResponse updated) {
    me = updated;
    _notify();
  }

  /// Returns null on success, or the reason it failed. [needsCode] means the account has a second factor: the screen
  /// asks for the code and calls this again with it, as the server's one-call sign-in takes the password and the code
  /// together. A six-digit [code] is the authenticator's; anything else is a recovery code.
  Future<({AuthProblem? problem, bool needsCode})> signIn(
    String email,
    String password, {
    bool rememberMe = true,
    String? code,
  }) async {
    final result = await _signIn(
      email,
      password,
      rememberMe: rememberMe,
      code: code,
    );
    final problem = result.problem;
    final resultName =
        problem?.name ?? (result.needsCode ? 'two_factor' : 'success');
    telemetry.count('sign_in', 1, attributes: {'result': resultName});
    if (problem == null) {
      telemetry.log(
        TelemetryLevel.info,
        result.needsCode
            ? 'sign-in needs a second factor'
            : 'sign-in succeeded',
      );
    } else {
      telemetry.log(
        TelemetryLevel.warning,
        'sign-in failed',
        attributes: {'reason': problem.name},
      );
    }
    return result;
  }

  Future<({AuthProblem? problem, bool needsCode})> _signIn(
    String email,
    String password, {
    bool rememberMe = true,
    String? code,
  }) async {
    // Keys and autofill can add a space at either end; it must not decide whether
    // an account matches.
    email = email.trim();
    password = password.trim();
    code = code?.trim();
    restoreProblem = null;

    late final int statusCode;
    String? body;
    TokenResponse? token;
    try {
      final isAuthenticatorCode =
          code != null && RegExp(r'^\d{6}$').hasMatch(code);
      final response = await accounts.loginWithHttpInfo(
        LoginRequest(
          email: email,
          password: password,
          useCookies: Optional.present(useCookies),
          rememberMe: Optional.present(rememberMe),
          twoFactorCode: Optional.present(isAuthenticatorCode ? code : null),
          twoFactorRecoveryCode: Optional.present(
            code != null && !isAuthenticatorCode && code.isNotEmpty
                ? code
                : null,
          ),
        ),
      );
      statusCode = response.statusCode;
      body = response.body;
      if (statusCode < 400 && body.isNotEmpty) {
        token = TokenResponse.fromJson(
          jsonDecode(body) as Map<String, dynamic>,
        );
      }
    } on Object {
      return (problem: AuthProblem.unavailable, needsCode: false);
    }

    if (statusCode >= 400) {
      // The server says a second factor is wanted with a 401 that carries this code.
      if (statusCode == 401 && body.contains('two_factor_required')) {
        return (problem: null, needsCode: true);
      }
      if (statusCode == 401) await auth.clear();
      // A 403 is the server's word for why: the account waits for approval, or its address is unconfirmed.
      final refusedForEmail = body.contains('email_not_confirmed');
      return (
        problem: switch (statusCode) {
          401 when code != null => AuthProblem.wrongCode,
          401 => AuthProblem.wrongPassword,
          403 when refusedForEmail => AuthProblem.emailNotConfirmed,
          403 => AuthProblem.notApproved,
          423 => AuthProblem.lockedOut,
          _ => AuthProblem.unavailable,
        },
        needsCode: false,
      );
    }

    if (!useCookies) {
      if (token == null) {
        return (problem: AuthProblem.unavailable, needsCode: false);
      }
      await auth.accept(token, persist: rememberMe);
    }

    final problem = await _finishSignIn();
    return (problem: problem, needsCode: false);
  }

  /// Reads the member after the server accepted the sign-in.
  Future<AuthProblem?> _finishSignIn() async {
    try {
      me = await accounts.getMe();
    } on ApiException catch (e) {
      if (e.code == 401) await auth.clear();
      return AuthProblem.unavailable;
    } on Object {
      return AuthProblem.unavailable;
    }
    if (me == null) return AuthProblem.unavailable;

    status = SessionStatus.signedIn;
    _notify();
    return null;
  }

  /// Returns null on success. [approved] says whether the new account can sign in right away.
  Future<({AuthProblem? problem, bool approved, bool needsConfirmation})>
  signUp(String email, String displayName, String password) async {
    final result = await _signUp(email, displayName, password);
    final problem = result.problem;
    telemetry.count(
      'sign_up',
      1,
      attributes: {
        'result': problem?.name ?? 'success',
        'approved': result.approved,
      },
    );
    if (problem == null) {
      telemetry.log(TelemetryLevel.info, 'sign-up succeeded');
    } else {
      telemetry.log(
        TelemetryLevel.warning,
        'sign-up failed',
        attributes: {'reason': problem.name},
      );
    }
    return result;
  }

  Future<({AuthProblem? problem, bool approved, bool needsConfirmation})>
  _signUp(String email, String displayName, String password) async {
    email = email.trim();
    displayName = displayName.trim();
    password = password.trim();
    try {
      final created = await accounts.register(
        RegisterRequest(
          email: email,
          displayName: displayName,
          password: password,
        ),
      );
      return (
        problem: null,
        approved: created?.isApproved ?? false,
        needsConfirmation: created?.emailConfirmationRequired ?? false,
      );
    } on ApiException catch (e) {
      final problem = switch (e.code) {
        403 => AuthProblem.signUpClosed,
        400 =>
          e.message?.contains('already') ?? false
              ? AuthProblem.emailTaken
              : AuthProblem.weakPassword,
        _ => AuthProblem.unavailable,
      };
      return (problem: problem, approved: false, needsConfirmation: false);
    } on Object {
      return (
        problem: AuthProblem.unavailable,
        approved: false,
        needsConfirmation: false,
      );
    }
  }

  Future<void> signOut() async {
    try {
      // Ending the session on the server also removes it from the member's device list; a token on its own would
      // simply expire.
      await accounts.logout();
    } on Object {
      // The session is dropped on this side either way.
    }
    await auth.clear();
    me = null;
    status = SessionStatus.signedOut;
    restoreProblem = null;
    // Report before the app closes the SDK for the signed-out state.
    telemetry.count('sign_out', 1);
    telemetry.log(TelemetryLevel.info, 'signed out');
    _notify();
  }

  /// A call came back 401: the session ended (expired token, revoked token or cookie). Back to the sign-in screen.
  void sessionExpired() {
    if (status != SessionStatus.signedIn) return;
    unawaited(auth.clear());
    me = null;
    status = SessionStatus.signedOut;
    telemetry.count('session_expired', 1);
    _notify();
  }
}
