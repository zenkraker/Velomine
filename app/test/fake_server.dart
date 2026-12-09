import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/profile/profile_screen.dart';
import 'package:velomine/home_shell.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:velomine/app.dart';
import 'package:velomine/core/app_sso.dart';
import 'package:velomine/core/home_location.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/location_service.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/session.dart';
import 'package:velomine/core/session_auth.dart';
import 'package:velomine/core/solo_hint.dart';
import 'package:velomine/core/telemetry.dart';
import 'package:velomine/core/telemetry_http_client.dart';
import 'package:velomine/core/theme_choice.dart';
import 'package:velomine/core/token_store.dart';
import 'package:velomine_api/api.dart';

import 'fake_telemetry.dart';

class FakeAccount {
  FakeAccount(
    this.email,
    this.password, {
    this.name = 'Test Rider',
    this.approved = true,
    List<String> roles = const ['member'],
    this.language,
    this.units = 'metric',
    this.riderMode,
    this.soloTrialEndsAt,
  }) : id = 'id-${email.hashCode.abs()}',
       roles = [...roles];

  final String id;
  final String email;
  String password;
  final String name;
  bool approved;
  bool locked = false;
  bool twoFactorEnabled = false;
  List<String> roles;
  String? language;
  String units;

  /// The rider mode slug on the account; null means never chosen, as on the real server.
  String? riderMode;
  bool telemetryCrash = false;
  bool telemetryUsage = false;

  /// The last day of the solo trial, the way the profile reports it.
  String? soloTrialEndsAt;
}

/// A tiny stand-in for the Velomine server, answering the calls the app makes.
/// It checks the same things the real one does: the bearer token or session cookie, approval, and admin-only calls.
class FakeServer {
  final accounts = <String, FakeAccount>{};
  final rides = <Map<String, Object?>>[];
  final requests = <String>[]; // "METHOD /path", in order
  bool ssoEnabled = false;

  /// A server that does not know rider modes. It says so with the flag rather than by leaving the keys out: the
  /// generated client asserts in debug builds that a required key is there, so an older server answers
  /// `riderModeSupported: false`. A release build reads a missing key as null, which the app treats the same way.
  bool riderModeSupported = true;
  bool appSsoEnabled = true;
  bool telemetryEnabled = false;
  String? sentryDsn;
  String tileUrl = 'https://tiles.example/{z}/{x}/{y}.png'; // what GET /server offers as the map
  final bikes = <Map<String, Object?>>[];
  final parts =
      <String, List<Map<String, Object?>>>{}; // a bike's parts, by bike id
  /// A bike's maintenance reminders, by bike id (each as the server would return it), and its service log.
  final reminders = <String, List<Map<String, Object?>>>{};
  final serviceLog = <String, List<Map<String, Object?>>>{};

  /// The common jobs the server offers every bike.
  final serviceJobs = <Map<String, Object?>>[
    {
      'id': 'chain_lube',
      'intervalDistanceM': 300000.0,
      'intervalHours': null,
      'intervalMonths': null,
    },
    {
      'id': 'sealant_top_up',
      'intervalDistanceM': null,
      'intervalHours': null,
      'intervalMonths': 3,
    },
  ];

  /// What the "find a known part" field offers, as the server would return it.
  final partCatalogue = <Map<String, Object?>>[];

  /// Build templates, as the server would return them.
  final templates = <Map<String, Object?>>[];

  /// The shared catalogue as the admin page sees it.
  bool catalogueConfigured = true;
  final streams =
      <String, Map<String, Object?>>{}; // a ride's samples, by ride id
  final rideLaps =
      <String, List<Map<String, Object?>>>{}; // a ride's laps, by ride id
  /// Profiles by email; a missing one is the default (nothing set, weeks from Monday).
  final profiles = <String, Map<String, Object?>>{};

  /// The rider's own zone bounds by email and set, as fractions of the reference.
  final zoneBounds = <String, Map<String, List<double>>>{};

  /// FTP history entries by email, newest first, as the server keeps them.
  final ftpHistory = <String, List<Map<String, Object?>>>{};

  /// What GET /analytics/ftp-check answers, by email; a missing one says nothing.
  final ftpCheck = <String, Map<String, Object?>>{};

  /// How many times the member hid the FTP reminder.
  int snoozeRequests = 0;

  /// The FTP a ride suggests, by email; a missing one is none.
  final ftpSuggestions = <String, Map<String, Object?>>{};

  /// The suggestions the member accepted and dismissed, in order.
  final acceptedSuggestions = <String>[];
  final dismissedSuggestions = <String>[];

  /// What GET /analytics/totals answers, by period; a missing period has no rides.
  final totals = <String, List<Map<String, Object?>>>{};

  /// What GET /analytics/training answers; null uses [trainingJson].
  Map<String, Object?>? training;

  /// What GET /analytics/rider-card answers; null uses [riderCardJson].
  Map<String, Object?>? riderCard;

  /// The day counts asked for by GET /analytics/training, in order.
  final trainingRequests = <int>[];

  /// The discipline each totals or training request asked for, in order; null means every ride.
  final analyticsFilters = <String?>[];

  final goals = <Map<String, Object?>>[];

  /// The rider's events, as the server sends them, and the writes they made to them, in order.
  final events = <Map<String, Object?>>[];
  final eventWrites = <String>[];

  /// How far each goal metric has got this period, for goal progress.
  final goalCurrent = <String, double>{};

  final notifications = <Map<String, Object?>>[];

  /// Club memberships by email, and the one club this fake hosts.
  final clubRoles = <String, String>{};
  String clubName = 'Test Club';
  String joinCode = 'JOIN1234';
  bool clubActive = true;
  double? clubLatitude;
  double? clubLongitude;
  bool clubDiscoverable = false;
  String? clubHomeBase;
  String? clubDiscipline;
  String clubJoinPolicy = 'request';

  /// The last bodies the start-club and nearby calls sent, for a test to read.
  Map<String, Object?>? lastStartClubBody;

  /// The body of the last owner edit of the club's details.
  Map<String, Object?>? lastClubDetailsBody;
  Map<String, Object?>? lastNearbyBody;

  /// The plan the fake club is on: null means no limit, and a null day means it never ends.
  int? clubMemberLimit;
  String? clubPaidUntil;

  /// The last plan the admin screen sent, for a test to read.
  Map<String, Object?>? lastPlanBody;

  /// Pending asks to join, with the same shape the real server sends.
  final joinRequests = <Map<String, Object?>>[];

  /// What the (single) fake club member shares, and who looked.
  final sharingChoices = <String, String>{
    'rides': 'none',
    'analytics': 'none',
    'routes': 'none',
    'wellbeing': 'none',
  };
  final shareViews = <Map<String, Object?>>[];

  /// The athlete's auto plan for this week as the coach's endpoint sends it, and the goal it plans for.
  Map<String, Object?>? coachPlan;

  /// What the member hides from every non-owner, and the places whose surroundings are hidden.
  final privacyStreams = <String, bool>{
    'hideHeartRate': false,
    'hidePower': false,
    'hideCadence': false,
    'hideSpeed': false,
    'hideElevation': false,
    'hideTemperature': false,
  };
  int privacyTrimStartM = 0;
  int privacyTrimEndM = 0;
  final privacyZones = <Map<String, Object?>>[];

  /// The club's route library and planned rides, as the app sees them.
  final routeLibrary = <Map<String, Object?>>[];

  /// What riders typed in the route search's sentence box, in order.
  final routeIntentTexts = <String>[];

  /// The query of every map search the app sent, in order.
  final routeSearches = <Map<String, String>>[];

  /// What riders reported about each route, by the route's id.
  final routeReports = <Object?, List<String>>{};
  final clubRides = <Map<String, Object?>>[];

  /// Who said "I'm in", by ride id.
  final rideSignUps = <String, List<String>>{};

  /// The private calendar address, once the member made one.
  String? calendarAddress;
  DateTime? calendarAddressCreatedAt;

  /// Whether the fake member accepted the wellbeing terms, today's check-in and its history.
  bool wellbeingConsent = false;
  Map<String, Object?>? wellbeingToday;
  final checkIns = <Map<String, Object?>>[];

  /// The member's RPE and note per ride id.
  final rideFeels = <String, Map<String, Object?>>{};

  /// Every feel body the app sent, in order, and whether the next save is refused.
  final feelSaves = <Map<String, Object?>>[];
  bool failFeelSave = false;

  /// Whether the fake server can take a supporter key, and the keys it accepts.
  /// Any other key is refused as invalid.
  bool supporterAvailable = true;
  final supporterKeys = <String>{'SUPPORTER-1-ADA'};

  /// The supporter licence by the account's email, as the server keeps it.
  final supporterLicences = <String, Map<String, Object?>>{};

  /// What the admin settings screen is told, and the read-only status of what only the environment sets.
  final adminSettings = <String, Object?>{
    'signUpEnabled': true,
    'requireAdminApproval': true,
    'clubCreationEnabled': false,
  };
  bool smtpConfigured = false;

  /// The operator's switch for auto training, as GET /server says it.
  bool autoTrainingEnabled = true;

  /// The member's auto-training plan as the server would return it, or null when they have none.
  Map<String, Object?>? trainingPlan;

  /// This week's sessions as GET /training/week answers them, or null when the rider has no plan.
  Map<String, Object?>? trainingWeek;

  /// The Next page as GET /next answers it: today's plan. Empty when a test does not set one.
  Map<String, Object?> next = const {
    'day': '2026-11-24',
    'training': null,
    'clubActivities': [],
    'routes': [],
  };

  /// Every answer the app posted to a session's question, newest last: session, ride and yes/no.
  final sessionAnswers = <Map<String, Object?>>[];

  /// Every change the rider made to a session by hand: its id, what was asked and what was sent with it.
  final sessionActions = <Map<String, Object?>>[];

  /// The week a change answers with; null answers the week the test set up, unchanged.
  Map<String, Object?>? trainingChangeAnswer;

  /// The last setup the app sent, so a test can check what Start saved.
  Map<String, Object?>? lastTrainingSave;

  /// The weeks GET /training/week answers: this week, and next week as the preview on the week's last day.
  List<Map<String, Object?>> trainingWeeks = const [];

  /// The goal the server suggests, and the reason code it gives for it.
  String suggestedTrainingGoal = 'fitter';
  String trainingSuggestionReason = 'regular_rider';

  /// The two heart-rate numbers in use, with where they came from.
  int? trainingMaxHeartRate;
  String? trainingMaxHeartRateSource;

  /// Whether a new account waits for an admin; off is the server's default now.
  bool requireApproval = false;

  /// Addresses that the confirmation email went to, and the ones that opened the link.
  final List<String> verificationEmails = [];
  final Set<String> confirmedEmails = {};

  /// How many export download links were asked for.
  int exportLinks = 0;

  /// Addresses that asked for a password reset link.
  final passwordResetEmails = <String>[];

  /// Tokens the fake accepts for a reset; any other token is refused.
  final passwordResetTokens = <String>{'good'};

  /// Simulates a server that cannot be reached: every request fails before it is handled.
  bool unreachable = false;

  /// Path prefixes that answer 500 on their own, so a test can fail one source of a page and leave the rest.
  final failing = <String>{};

  /// How long the access tokens the fake hands out last.
  int tokenExpiresIn = 3600;

  /// How many refresh-token exchanges were made.
  int refreshCount = 0; // how many times the app refreshed its token
  bool? lastRememberMe; // the stay-signed-in choice of the last login

  /// The code the fake accepts for the second factor.
  String twoFactorCode = '123456';

  /// Who a test email was sent to, and what the mail server answered.
  final testEmails = <String>[];
  int testEmailStatus = 204;
  bool ssoConfigured = false;

  /// Provider ID tokens the app may exchange, and canned exchange responses for failure cases.
  final ssoTokens = <String, FakeAccount>{};
  final ssoTokenResponses = <String, http.Response>{};
  FakeAccount? _cookieUser;
  int _pollsLeft = 1;
  int importPolls = 0;

  /// Responses held for a test, in order, by path.
  final _replyGates = <String, List<Completer<void>>>{};

  /// Paths that answer 401, to prove every failed call ends the session.
  final unauthorized = <String>{};

  /// Paths that answer 500, to prove a failed read never looks like an empty one.
  final broken = <String>{};

  /// Holds the next answer to [path] until the returned completer completes.
  Completer<void> delayNext(String path) {
    final gate = Completer<void>();
    (_replyGates[path] ??= []).add(gate);
    return gate;
  }

  late final http.Client client = MockClient(_handle);

  FakeAccount add(
    String email, {
    String password = 'Rider-pass-123',
    bool approved = true,
    List<String> roles = const ['member'],
    String name = 'Test Rider',
    String? clubRole = 'member',
    String? language,
    String units = 'metric',
    // The shared fixtures are settled riders, so no test is surprised by the first-launch question. A test
    // about the question passes null, which is what registering gives.
    String? riderMode = 'training',
    String? soloTrialEndsAt,
  }) {
    final account = FakeAccount(
      email,
      password,
      approved: approved,
      roles: roles,
      name: name,
      language: language,
      units: units,
      riderMode: riderMode,
      soloTrialEndsAt: soloTrialEndsAt,
    );
    accounts[email] = account;
    if (clubRole != null) clubRoles[email] = clubRole;
    return account;
  }

  /// Pretend the browser already holds a session cookie for this account.
  void signInBrowser(FakeAccount account) => _cookieUser = account;

  Session session({
    required bool useCookies,
    String? ssoError,
    TokenStore? tokenStore,
    DateTime Function()? now,
    String serverUrl = 'http://server',
    AppSso? appSso,
    TelemetryRuntime? telemetry,
  }) {
    final baseUrl = serverUrl;
    final auth = SessionAuth(
      baseUrl: baseUrl,
      store: tokenStore ?? MemoryTokenStore(),
      useCookies: useCookies,
      refreshClient: client,
      now: now,
    );
    final telemetryRuntime = telemetry ?? FakeTelemetryRuntime();
    final httpClient = TelemetryHttpClient(
      inner: client,
      telemetry: telemetryRuntime,
    );
    final api = ApiClient(basePath: baseUrl, authentication: auth)
      ..client = httpClient;
    final session = Session(
      client: api,
      auth: auth,
      appSso: appSso ?? FakeAppSso(),
      useCookies: useCookies,
      serverUrl: baseUrl,
      ssoError: ssoError,
      telemetry: telemetryRuntime,
    );
    httpClient.onUnauthorized = session.sessionExpired;
    return session;
  }

  FakeAccount? _caller(http.Request request) {
    final header = request.headers['Authorization'];
    if (header != null && header.startsWith('Bearer t-')) {
      return accounts[header.substring('Bearer t-'.length)];
    }
    return _cookieUser;
  }

  /// The year of birth the profile holds, as the plan endpoint reports it.
  int? trainingBirthYearFor(FakeAccount? caller) =>
      caller == null ? null : profiles[caller.email]?['birthYear'] as int?;

  Future<http.Response> _handle(http.Request request) async {
    if (unreachable) {
      throw http.ClientException('The server is unreachable.', request.url);
    }
    final path = request.url.path;
    requests.add('${request.method} $path');
    if (unauthorized.contains(path)) return http.Response('', 401);
    if (broken.contains(path)) return http.Response('', 500);
    // A prefix, so a test can fail one source of a page and leave the rest.
    if (failing.any(path.startsWith)) {
      return http.Response('{"title":"Failed."}', 500);
    }
    final waiting = _replyGates[path];
    if (waiting != null && waiting.isNotEmpty) {
      await waiting.removeAt(0).future;
    }
    http.Response json(Object? body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );
    final caller = _caller(request);

    if (path == '/api/v1/server') {
      return json({
        'name': 'Velomine',
        'version': '0.0.0',
        'mapTileUrl': tileUrl,
        'mapAttribution': '© Test Maps',
        'emailAvailable': smtpConfigured,
        'telemetryEnabled': telemetryEnabled,
        'sentryDsn': telemetryEnabled ? sentryDsn : null,
        'telemetryTermsVersion': 1,
        'demo': false,
        'autoTrainingEnabled': autoTrainingEnabled,
      });
    }

    if (path == '/api/v1/training/plan') {
      Map<String, Object?> plan() => {
        'on': trainingPlan?['on'] ?? false,
        'goal': trainingPlan?['goal'],
        'suggestedGoal': suggestedTrainingGoal,
        'suggestionReason': trainingSuggestionReason,
        'days': trainingPlan?['days'] ?? <String>[],
        'hoursPerWeek': trainingPlan?['hoursPerWeek'],
        'longRideDay': trainingPlan?['longRideDay'],
        'lastPlannedFor': trainingPlan?['lastPlannedFor'],
        'maxHeartRate': trainingMaxHeartRate,
        'maxHeartRateSource': trainingMaxHeartRateSource,
        'birthYear': trainingPlan?['birthYear'] ?? trainingBirthYearFor(caller),
        'nextEventName': null,
        'nextEventDate': null,
        'firstDayOfWeek':
            profiles[caller?.email]?['firstDayOfWeek'] as String? ?? 'monday',
        'goalSetOn': trainingPlan?['goalSetOn'],
      };
      if (request.method == 'GET') return json(plan());
      if (request.method == 'PUT') {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        lastTrainingSave = body;
        trainingPlan = {
          'on': true,
          'goal': body['goal'],
          'days': body['days'],
          'hoursPerWeek': body['hoursPerWeek'],
          'longRideDay': body['longRideDay'],
          'birthYear': body['birthYear'] ?? trainingBirthYearFor(caller),
          'lastPlannedFor': null,
          'goalSetOn': trainingPlan?['goalSetOn'] ?? fakeDay(DateTime.now()),
        };
        if (body['maxHeartRate'] is int) {
          trainingMaxHeartRate = body['maxHeartRate'] as int;
          trainingMaxHeartRateSource = 'manual';
        } else if (body['maxHeartRateKnown'] == false) {
          trainingMaxHeartRateSource = 'estimate';
        }
        return json(plan());
      }
      if (request.method == 'DELETE') {
        if (trainingPlan == null) {
          return http.Response('{"title":"Not found."}', 404);
        }
        trainingPlan = {...trainingPlan!, 'on': false};
        return json(plan());
      }
      return http.Response('', 405);
    }

    if (path == '/api/v1/next') return json(next);

    if (path == '/api/v1/training/week') {
      // A rider with auto training off has no week: the endpoint answers 404, as the server does.
      if (trainingPlan?['on'] != true) {
        return http.Response('{"title":"Not found."}', 404);
      }
      return json(trainingWeek ?? {'weeks': trainingWeeks});
    }

    // A session made easy, put back, moved or skipped. The answer is the week as it now stands.
    final sessionAction = RegExp(
      r'^/api/v1/training/sessions/([^/]+)/(easy|move|skip)$',
    ).firstMatch(path);
    if (sessionAction != null) {
      final body = request.body.isEmpty
          ? <String, Object?>{}
          : jsonDecode(request.body) as Map<String, Object?>;
      final what = sessionAction.group(2)!;
      sessionActions.add({
        'sessionId': sessionAction.group(1),
        if (request.method == 'DELETE') ...{'what': 'back'},
        if (request.method == 'POST') ...{'what': what},
        ...body,
      });
      return json(trainingChangeAnswer ?? {'weeks': trainingWeeks});
    }

    final sessionMatch = RegExp(r'^/api/v1/training/sessions/([^/]+)/match$')
        .firstMatch(path);
    if (sessionMatch != null && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      sessionAnswers.add({
        'sessionId': sessionMatch.group(1),
        'rideId': body['rideId'],
        'answer': body['answer'],
      });
      return http.Response('', 204);
    }

    if (path == '/api/v1/accounts/sso') {
      final app = ssoEnabled && appSsoEnabled;
      return json({
        'enabled': ssoEnabled,
        'displayName': ssoEnabled ? 'Test IdP' : null,
        'loginUrl': ssoEnabled ? '/api/v1/accounts/sso/login' : null,
        'appSsoEnabled': app,
        'appAuthority': app ? 'http://idp.test' : null,
        'appClientId': app ? 'velomine-app' : null,
        'appScopes': app ? ['openid', 'profile', 'email'] : <String>[],
        'appRedirectUri': app ? 'com.velomine.app:/sso-callback' : null,
      });
    }

    if (path == '/api/v1/accounts/refresh') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final saved = body['refreshToken'] as String?;
      final email = saved != null && saved.startsWith('r-')
          ? saved.substring(2)
          : null;
      final account = email == null ? null : accounts[email];
      if (account == null || !account.approved || account.locked) {
        return http.Response('', 401);
      }
      refreshCount++;
      return json({
        'tokenType': 'Bearer',
        'accessToken': 't-${account.email}',
        'expiresIn': tokenExpiresIn,
        'refreshToken': 'r-${account.email}',
      });
    }

    if (path == '/api/v1/accounts/login') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      lastRememberMe = body['rememberMe'] as bool?;
      final account = accounts[body['email']];
      if (account == null || account.password != body['password']) {
        return http.Response('', 401);
      }
      if (!account.approved) {
        return http.Response('{"error":"not_approved"}', 403);
      }
      if (smtpConfigured && !confirmedEmails.contains(account.email)) {
        return http.Response('{"error":"email_not_confirmed"}', 403);
      }
      if (account.twoFactorEnabled) {
        final code = body['twoFactorCode'] ?? body['twoFactorRecoveryCode'];
        if (code == null) {
          return http.Response('{"error":"two_factor_required"}', 401);
        }
        if (code != twoFactorCode) return http.Response('', 401);
      }
      if (body['useCookies'] == true) {
        _cookieUser = account;
        return http.Response('', 204);
      }
      return json({
        'tokenType': 'Bearer',
        'accessToken': 't-${account.email}',
        'expiresIn': tokenExpiresIn,
        'refreshToken': 'r-${account.email}',
      });
    }
    if (path == '/api/v1/accounts/sso/token') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final idToken = body['idToken'] as String?;
      final canned = idToken == null ? null : ssoTokenResponses[idToken];
      if (canned != null) return canned;
      final account = idToken == null ? null : ssoTokens[idToken];
      if (account == null) return http.Response('', 401);
      if (!account.approved) {
        return http.Response('{"error":"not_approved"}', 403);
      }
      if (account.locked) {
        return http.Response('{"error":"locked_out"}', 423);
      }
      return json({
        'tokenType': 'Bearer',
        'accessToken': 't-${account.email}',
        'expiresIn': tokenExpiresIn,
        'refreshToken': 'r-${account.email}',
      });
    }
    if (path == '/api/v1/accounts/logout') {
      _cookieUser = null;
      return http.Response('', 204);
    }
    if (path == '/api/v1/accounts/register') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      if ((body['password'] as String).length < 10) {
        return http.Response(
          '{"detail":"Passwords must be at least 10 characters."}',
          400,
        );
      }
      if (accounts.containsKey(body['email'])) {
        return http.Response(
          '{"detail":"Email \'${body['email']}\' is already taken."}',
          400,
        );
      }
      final account = add(
        body['email']! as String,
        password: body['password']! as String,
        approved: !requireApproval,
        name: body['displayName']! as String,
        clubRole: null,
        riderMode: null,
      );
      // Email on means a confirmation email went out and the address is not confirmed yet.
      if (smtpConfigured) verificationEmails.add(account.email);
      return json({
        'id': account.id,
        'isApproved': account.approved,
        'emailConfirmationRequired': smtpConfigured,
      }, 201);
    }
    if (path == '/api/v1/accounts/email/verify') {
      if (!smtpConfigured) {
        return http.Response('{"error":"email_not_configured"}', 503);
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final email = body['email']! as String;
      if (accounts[email] == null || body['token'] != 'good-token') {
        return http.Response('{"error":"invalid_token"}', 400);
      }
      confirmedEmails.add(email);
      return http.Response('', 204);
    }
    if (path == '/api/v1/accounts/email/resend') {
      if (!smtpConfigured) {
        return http.Response('{"error":"email_not_configured"}', 503);
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final email = body['email']! as String;
      if (accounts[email] != null) verificationEmails.add(email);
      return http.Response('', 202);
    }
    if (path == '/api/v1/accounts/password/forgot') {
      if (!smtpConfigured) {
        return http.Response('{"detail":"email not configured"}', 503);
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      passwordResetEmails.add(body['email']! as String);
      return http.Response('', 202);
    }
    if (path == '/api/v1/accounts/password/reset') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final account = accounts[body['email']];
      final token = body['token'] as String?;
      if (account == null ||
          token == null ||
          !passwordResetTokens.remove(token)) {
        return http.Response('{"detail":"invalid token"}', 400);
      }
      account.password = body['newPassword']! as String;
      return http.Response('', 204);
    }

    if (caller == null) return http.Response('', 401);

    if (path == '/api/v1/accounts/me/two-factor' && request.method == 'GET') {
      return json({
        'enabled': caller.twoFactorEnabled,
        'hasPassword': caller.password.isNotEmpty,
      });
    }
    if (path == '/api/v1/accounts/me/two-factor/start' &&
        request.method == 'POST') {
      return json({
        'key': 'JBSWY3DPEHPK3PXP',
        'otpauthUri':
            'otpauth://totp/Velomine:${caller.email}?secret=JBSWY3DPEHPK3PXP',
      });
    }
    if (path == '/api/v1/accounts/me/two-factor/enable' &&
        request.method == 'POST') {
      caller.twoFactorEnabled = true;
      return json({
        'recoveryCodes': ['AAAA-1111', 'BBBB-2222'],
      });
    }
    if (path == '/api/v1/accounts/me/two-factor/disable' &&
        request.method == 'POST') {
      caller.twoFactorEnabled = false;
      return http.Response('', 204);
    }
    if (path == '/api/v1/accounts/me/two-factor/recovery-codes' &&
        request.method == 'POST') {
      return json({
        'recoveryCodes': ['CCCC-3333'],
      });
    }

    if (path == '/api/v1/accounts/me/password' && request.method == 'PUT') {
      if (caller.password.isEmpty) {
        return http.Response('{"detail":"no password"}', 409);
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      if (body['currentPassword'] != caller.password) {
        return http.Response('{"detail":"wrong password"}', 400);
      }
      caller.password = body['newPassword']! as String;
      return http.Response('', 204);
    }

    if (path == '/api/v1/accounts/me') {
      return json({
        'id': caller.id,
        'email': caller.email,
        'displayName': caller.name,
        'roles': caller.roles,
        'language': caller.language,
        'units': caller.units,
        'riderMode': riderModeSupported ? caller.riderMode : null,
        'riderModeSupported': riderModeSupported,
        'telemetryConsentRequired': false,
        'telemetryCrash': caller.telemetryCrash,
        'telemetryUsage': caller.telemetryUsage,
      });
    }

    if (path == '/api/v1/accounts/users') {
      if (!caller.roles.contains('admin')) return http.Response('', 403);
      final pending = accounts.values.where((a) => !a.approved);
      return json([
        for (final a in pending)
          {
            'id': a.id,
            'email': a.email,
            'displayName': a.name,
            'isApproved': false,
            'createdAt': '2026-11-02T08:00:00Z',
          },
      ]);
    }
    final approve = RegExp(r'^/api/v1/accounts/users/([^/]+)/approve$')
        .firstMatch(path);
    if (approve != null) {
      accounts.values.firstWhere((a) => a.id == approve.group(1)).approved =
          true;
      return http.Response('', 204);
    }

    final eventReply = _events(request, path, json);
    if (eventReply != null) return eventReply;
    final bikeReply = _bikes(request, path, json);
    if (bikeReply != null) return bikeReply;
    final libraryReply = _library(request, path, caller, json);
    if (libraryReply != null) return libraryReply;
    final moreReply = _more(request, path, caller, json);
    if (moreReply != null) return moreReply;

    if (path == '/api/v1/rides' && request.method == 'GET') {
      final params = request.url.queryParameters;
      final discipline = params['discipline'];
      final query = params['q']?.trim().toLowerCase() ?? '';
      final from = params['from'];
      final to = params['to'];
      final found = rides.where((r) {
        if (discipline != null && r['discipline'] != discipline) return false;
        if (query.isNotEmpty) {
          final title = (r['title'] as String?)?.toLowerCase() ?? '';
          final description =
              (r['description'] as String?)?.toLowerCase() ?? '';
          if (!title.contains(query) && !description.contains(query)) {
            return false;
          }
        }
        // A ride before the first day or after the last one drops out.
        final start = r['startTime'] as String?;
        final day = start?.substring(0, 10);
        if (from != null && (day == null || day.compareTo(from) < 0)) {
          return false;
        }
        if (to != null && (day == null || day.compareTo(to) > 0)) {
          return false;
        }
        return true;
      }).toList();
      // Paged like the server: 50 at a time, the cursor naming the last ride of the page before.
      final limit = int.tryParse(params['limit'] ?? '') ?? 50;
      final cursor = params['cursor'];
      final start = cursor == null
          ? 0
          : found.indexWhere((r) => r['id'] == cursor) + 1;
      final page = found.skip(start).take(limit).toList();
      final next = page.isNotEmpty && start + page.length < found.length
          ? page.last['id']
          : null;
      return json({'rides': page, 'next': next});
    }
    if (path == '/api/v1/rides/uploads') {
      rides.insert(
        0,
        rideJson('ride-new', 'processing', fileName: 'morning.gpx'),
      );
      _pollsLeft = 1;
      return json({'rideId': 'ride-new', 'status': 'processing'}, 202);
    }
    if (path == '/api/v1/rides/imports' && request.method == 'POST') {
      importPolls = 0;
      return json({'importId': 'import-1', 'status': 'processing'}, 202);
    }
    final importStatus = RegExp(r'^/api/v1/rides/imports/([^/]+)$')
        .firstMatch(path);
    if (importStatus != null) {
      importPolls++;
      final done = importPolls > 1;
      return json({
        'id': importStatus.group(1),
        'status': done ? 'completed' : 'processing',
        'total': 3,
        'imported': done ? 2 : 1,
        'duplicates': done ? 1 : 0,
        'failed': 0,
        'skipped': 0,
        'pending': done ? 0 : 1,
        'createdAt': '2026-11-11T10:00:00Z',
        'finishedAt': done ? '2026-11-11T10:01:00Z' : null,
        'error': null,
      });
    }
    final samples = RegExp(r'^/api/v1/rides/([^/]+)/streams$').firstMatch(path);
    if (samples != null) {
      final body = streams[samples.group(1)];
      return body == null ? http.Response('', 409) : json(body);
    }
    final fileLink = RegExp(r'^/api/v1/rides/([^/]+)/file-link$')
        .firstMatch(path);
    if (fileLink != null && request.method == 'POST') {
      final format = (jsonDecode(request.body) as Map)['format'] ?? 'original';
      return json({
        'path':
            '/api/v1/rides/${fileLink.group(1)}/file/test-token'
            '?format=$format',
        'expiresAt': '2026-11-01T10:00:00Z',
      });
    }
    final laps = RegExp(r'^/api/v1/rides/([^/]+)/laps$').firstMatch(path);
    if (laps != null) {
      return json({'laps': rideLaps[laps.group(1)] ?? []});
    }
    final rideBike = RegExp(r'^/api/v1/rides/([^/]+)/bike$').firstMatch(path);
    if (rideBike != null && request.method == 'PUT') {
      final ride = rides.firstWhere((r) => r['id'] == rideBike.group(1));
      ride['bikeId'] = (jsonDecode(request.body) as Map)['bikeId'];
      return json(ride);
    }
    final rideDetails = RegExp(r'^/api/v1/rides/([^/]+)/details$')
        .firstMatch(path);
    if (rideDetails != null && request.method == 'PUT') {
      final ride = rides.firstWhere((r) => r['id'] == rideDetails.group(1));
      final body = jsonDecode(request.body) as Map<String, Object?>;
      // The same token the server keeps: an older version loses instead of overwriting.
      if (body['version'] != ride['version']) {
        return json({
          'errors': {
            'version': ['The activity changed since you opened it.'],
          },
        }, 409);
      }
      ride['title'] = body['title'];
      ride['description'] = body['description'];
      ride['version'] = (ride['version'] as int) + 1;
      return json(ride);
    }
    final rideType = RegExp(r'^/api/v1/rides/([^/]+)/type$').firstMatch(path);
    if (rideType != null && request.method == 'PUT') {
      final ride = rides.firstWhere((r) => r['id'] == rideType.group(1));
      final body = jsonDecode(request.body) as Map<String, Object?>;
      for (final key in ['discipline', 'assist', 'environment', 'commute']) {
        ride[key] = body[key];
      }
      return json(ride);
    }
    final rideFeel = RegExp(r'^/api/v1/rides/([^/]+)/feel$').firstMatch(path);
    if (rideFeel != null) {
      final rideId = rideFeel.group(1)!;
      if (!wellbeingConsent) {
        return json({'consentRequired': true, 'rpe': null, 'notes': null});
      }
      if (request.method == 'DELETE') {
        rideFeels.remove(rideId);
        return http.Response('', 204);
      }
      if (request.method == 'PUT') {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        feelSaves.add(body);
        if (failFeelSave) {
          return http.Response('{"detail":"Try again."}', 500);
        }
        rideFeels[rideId] = body;
      }
      final feel = rideFeels[rideId];
      return json({
        'consentRequired': false,
        'rpe': feel?['rpe'],
        'notes': feel?['notes'],
      });
    }
    final one = RegExp(r'^/api/v1/rides/([^/]+)$').firstMatch(path);
    if (one != null && request.method == 'DELETE') {
      rides.removeWhere((r) => r['id'] == one.group(1));
      return http.Response('', 204);
    }
    if (one != null && request.method == 'GET') {
      if (one.group(1) == 'ride-new' && _pollsLeft-- > 0) {
        return json(rides.first);
      }
      if (one.group(1) == 'ride-new') {
        rides[0] = rideJson(
          'ride-new',
          'ready',
          fileName: 'morning.gpx',
          distanceM: 24500,
          movingS: 3720,
          avgPowerW: 205,
          normalizedPowerW: 212,
        );
        return json(rides.first);
      }
      final found = rides.where((r) => r['id'] == one.group(1));
      return found.isEmpty ? http.Response('', 404) : json(found.first);
    }
    return http.Response('', 404);
  }
}

extension on FakeServer {
  /// The training events: list, add, change, delete and the ride that was one.
  http.Response? _events(
    http.Request request,
    String path,
    http.Response Function(Object?, [int]) json,
  ) {
    if (!path.startsWith('/api/v1/training/events')) return null;
    final body = request.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(request.body) as Map<String, Object?>;
    if (path == '/api/v1/training/events' && request.method == 'GET') {
      return json({'events': events});
    }
    if (path == '/api/v1/training/events' && request.method == 'POST') {
      final name = (body['name'] as String? ?? '').trim();
      if (name.isEmpty) {
        return http.Response(
          '{"errors":{"Name":["Give the event a name."]}}',
          400,
        );
      }
      final event = {
        'id': 'event-${events.length + 1}',
        'name': name,
        'date': body['date'],
        'kind': body['kind'] ?? 'race',
        'distanceM': body['distanceM'],
        'elevationGainM': body['elevationGainM'],
        'notes': body['notes'],
        'rideId': null,
        'createdAt': '2026-11-10T09:00:00Z',
      };
      events.add(event);
      final created = event['id'];
      eventWrites.add('add $created');
      return json(event, 201);
    }
    final ride = RegExp(r'^/api/v1/training/events/([^/]+)/ride$')
        .firstMatch(path);
    if (ride != null && request.method == 'PUT') {
      final event = events.where((e) => e['id'] == ride.group(1)).firstOrNull;
      if (event == null) return http.Response('', 404);
      event['rideId'] = body['rideId'];
      final set = event['id'];
      eventWrites.add('ride $set');
      return json(event);
    }
    final one = RegExp(r'^/api/v1/training/events/([^/]+)$').firstMatch(path);
    if (one != null) {
      final event = events.where((e) => e['id'] == one.group(1)).firstOrNull;
      if (event == null) return http.Response('', 404);
      if (request.method == 'DELETE') {
        events.remove(event);
        final gone = event['id'];
        eventWrites.add('delete $gone');
        return http.Response('', 204);
      }
      event.addAll({
        'name': body['name'] ?? event['name'],
        'date': body['date'] ?? event['date'],
        'kind': body['kind'] ?? event['kind'],
        'distanceM': body['distanceM'],
        'elevationGainM': body['elevationGainM'],
        'notes': body['notes'],
      });
      final changed = event['id'];
      eventWrites.add('update $changed');
      return json(event);
    }
    return null;
  }
}

/// One notification as the server sends it.
Map<String, Object?> notificationJson(
  String id,
  String type,
  String subject, {
  String? rideId,
  String? bikeId,
  bool isRead = false,
  Map<String, Object?>? training,
}) => {
  'id': id,
  'type': type,
  'subject': subject,
  'rideId': rideId,
  'bikeId': bikeId,
  'componentId': null,
  'aboutUserId': null,
  'plannedRideId': null,
  'createdAt': '2026-11-04T09:00:00Z',
  'isRead': isRead,
  'training': training,
};

/// One period's totals as the server sends them.
Map<String, Object?> totalsJson(
  String start,
  String end, {
  int rides = 0,
  double distanceM = 0,
  double movingS = 0,
  double elevationGainM = 0,
}) => {
  'start': start,
  'end': end,
  'rides': rides,
  'distanceM': distanceM,
  'movingS': movingS,
  'elevationGainM': elevationGainM,
};

extension on FakeServer {
  /// Profile, totals, goals and notifications.
  http.Response? _more(
    http.Request request,
    String path,
    FakeAccount caller,
    http.Response Function(Object?, [int]) json,
  ) {
    if (path == '/api/v1/accounts/me/export-link') {
      exportLinks++;
      return json({
        'path': '/api/v1/accounts/export/token-$exportLinks',
        'expiresAt': '2026-11-05T12:02:00Z',
      });
    }
    if (path == '/api/v1/accounts/me/delete') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final confirmed = caller.password.isNotEmpty
          ? body['password'] == caller.password
          : (body['confirmEmail'] as String?)?.toLowerCase() == caller.email;
      if (!confirmed) return http.Response('{"detail":"no"}', 403);
      if (caller.roles.contains('admin') &&
          accounts.values.where((a) => a.roles.contains('admin')).length < 2) {
        return http.Response('{"detail":"only admin"}', 409);
      }
      accounts.remove(caller.email);
      _cookieUser = null;
      return http.Response('', 204);
    }
    if (!path.startsWith('/api/v1/accounts/me/profile') &&
        !path.startsWith('/api/v1/accounts/me/ftp') &&
        !path.startsWith('/api/v1/accounts/me/heart-rate') &&
        !path.startsWith('/api/v1/accounts/me/zones') &&
        !path.startsWith('/api/v1/accounts/me/language') &&
        !path.startsWith('/api/v1/accounts/me/units') &&
        !path.startsWith('/api/v1/accounts/me/rider-mode') &&
        !path.startsWith('/api/v1/accounts/me/telemetry') &&
        !path.startsWith('/api/v1/analytics') &&
        !path.startsWith('/api/v1/notifications') &&
        !path.startsWith('/api/v1/club') &&
        !path.startsWith('/api/v1/clubs') &&
        !path.startsWith('/api/v1/sharing') &&
        !path.startsWith('/api/v1/privacy') &&
        !path.startsWith('/api/v1/wellbeing') &&
        !path.startsWith('/api/v1/supporter') &&
        !path.startsWith('/api/v1/admin')) {
      return null;
    }
    if (path.startsWith('/api/v1/wellbeing')) {
      return _wellbeing(request, path, json);
    }
    if (path.startsWith('/api/v1/supporter')) {
      return _supporter(request, path, caller, json);
    }
    if (path.startsWith('/api/v1/clubs')) {
      return _coach(request, path, caller, json);
    }
    if (path == '/api/v1/club' || path.startsWith('/api/v1/club/')) {
      return _club(request, path, caller, json);
    }
    if (path.startsWith('/api/v1/sharing')) {
      return _sharing(request, path, json);
    }
    if (path.startsWith('/api/v1/privacy')) {
      return _privacy(request, path, json);
    }
    if (path.startsWith('/api/v1/admin')) {
      if (!caller.roles.contains('admin')) return http.Response('', 403);
      return _admin(request, path, caller, json);
    }
    final body = request.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(request.body) as Map<String, Object?>;

    if (path == '/api/v1/accounts/me/rider-mode' && request.method == 'PUT') {
      final mode = body['riderMode'] as String?;
      if (mode != 'just_riding' && mode != 'with_goals' && mode != 'training') {
        return http.Response(
          '{"detail":"Use just_riding, with_goals or training."}',
          400,
        );
      }
      caller.riderMode = mode;
      return json({
        'id': caller.id,
        'email': caller.email,
        'displayName': caller.name,
        'roles': caller.roles,
        'language': caller.language,
        'units': caller.units,
        'riderMode': caller.riderMode,
        'riderModeSupported': true,
        'telemetryConsentRequired': false,
        'telemetryCrash': caller.telemetryCrash,
        'telemetryUsage': caller.telemetryUsage,
      });
    }

    if (path == '/api/v1/accounts/me/units' && request.method == 'PUT') {
      final units = body['units'] as String?;
      if (units != 'metric' && units != 'imperial') {
        return http.Response('{"detail":"use metric or imperial"}', 400);
      }
      caller.units = units!;
      return json({
        'id': caller.id,
        'email': caller.email,
        'displayName': caller.name,
        'roles': caller.roles,
        'language': caller.language,
        'units': caller.units,
        'riderMode': riderModeSupported ? caller.riderMode : null,
        'riderModeSupported': riderModeSupported,
        'telemetryConsentRequired': false,
        'telemetryCrash': caller.telemetryCrash,
        'telemetryUsage': caller.telemetryUsage,
      });
    }

    if (path == '/api/v1/accounts/me/language' && request.method == 'PUT') {
      caller.language = body['language'] as String?;
      return json({
        'id': caller.id,
        'email': caller.email,
        'displayName': caller.name,
        'roles': caller.roles,
        'language': caller.language,
        'units': caller.units,
        'riderMode': riderModeSupported ? caller.riderMode : null,
        'riderModeSupported': riderModeSupported,
        'telemetryConsentRequired': false,
        'telemetryCrash': caller.telemetryCrash,
        'telemetryUsage': caller.telemetryUsage,
      });
    }

    if (path == '/api/v1/accounts/me/telemetry') {
      if (request.method == 'PUT') {
        caller.telemetryCrash = body['crash'] as bool? ?? false;
        caller.telemetryUsage = body['usage'] as bool? ?? false;
      }
      return json({
        'consentRequired': false,
        'crash': caller.telemetryCrash,
        'usage': caller.telemetryUsage,
        'version': 1,
      });
    }

    if (path == '/api/v1/accounts/me/profile') {
      final profile = profiles.putIfAbsent(
        caller.email,
        () => {
          'displayName': caller.name,
          'ftpW': null,
          'weightKg': null,
          'birthYear': null,
          'timeZone': null,
          'firstDayOfWeek': 'monday',
          'emailNotifications': true,
          'emailAccountNotifications': true,
          'emailTrainingNotifications': false,
          'hasPassword': caller.password.isNotEmpty,
        },
      );
      if (request.method == 'PUT') {
        final before = profile['ftpW'];
        profile.addAll(body);
        if (profile['ftpW'] != before && profile['ftpW'] != null) {
          ftpHistory.putIfAbsent(caller.email, () => []).insert(0, {
            'watts': profile['ftpW'],
            'setAt': '2026-11-12T09:00:00Z',
            'source': 'manual',
            'rideId': null,
          });
        }
      }
      return json({
        ..._profileWithEstimate(profile),
        'soloTrialEndsAt': caller.soloTrialEndsAt,
      });
    }

    if (path == '/api/v1/accounts/me/ftp') {
      final profile = profiles.putIfAbsent(
        caller.email,
        () => {
          'displayName': caller.name,
          'ftpW': null,
          'weightKg': null,
          'birthYear': null,
          'timeZone': null,
          'firstDayOfWeek': 'monday',
          'emailNotifications': true,
          'emailAccountNotifications': true,
          'emailTrainingNotifications': false,
          'hasPassword': caller.password.isNotEmpty,
        },
      );
      if (request.method == 'PUT') {
        final source = (body['source'] as String?) ?? 'manual';
        if (source != 'manual' && source != 'estimate') {
          return http.Response('{"detail":"use manual or estimate"}', 400);
        }
        final history = ftpHistory.putIfAbsent(caller.email, () => []);
        if (history.isEmpty || history.first['watts'] != body['ftpW']) {
          history.insert(0, {
            'watts': body['ftpW'],
            'setAt': '2026-11-12T09:00:00Z',
            'source': source,
            'rideId': null,
          });
        }
        profile['ftpW'] = body['ftpW'];
        profile['ftpSetAt'] = history.isEmpty ? null : history.first['setAt'];
        profile['ftpSource'] = history.isEmpty ? null : history.first['source'];
      }
      return json(_profileWithEstimate(profile));
    }

    if (path.startsWith('/api/v1/accounts/me/heart-rate/')) {
      final profile = profiles.putIfAbsent(
        caller.email,
        () => {'displayName': caller.name, 'birthYear': null},
      );
      final kind = path.split('/').last;
      final key = switch (kind) {
        'max' => 'maxHeartRate',
        'threshold' => 'thresholdHeartRate',
        _ => 'heartRate',
      };
      if (request.method == 'DELETE') {
        profile.remove(key);
        profile.remove('${key}Source');
        profile.remove('${key}SetAt');
      } else {
        profile[key] = body['bpm'];
        profile['${key}Source'] = 'manual';
        profile['${key}SetAt'] = '2026-11-12T09:00:00Z';
      }
      return json(_profileWithEstimate(profile));
    }

    if (path.startsWith('/api/v1/accounts/me/zones') &&
        request.method != 'GET') {
      final set = path.split('/').last;
      if (!_zoneSetNames.contains(set)) {
        return http.Response('{"detail":"unknown set"}', 404);
      }
      final mine = zoneBounds.putIfAbsent(caller.email, () => {});
      if (request.method == 'DELETE') {
        mine.remove(set);
      } else {
        final bounds = (body['bounds'] as List)
            .map((v) => (v as num).toDouble())
            .toList();
        if (bounds.length != (set == 'power' ? 6 : 4)) {
          return http.Response('{"detail":"wrong count"}', 400);
        }
        mine[set] = bounds;
      }
    }
    if (path.startsWith('/api/v1/accounts/me/zones')) {
      final profile = profiles[caller.email] ?? const <String, Object?>{};
      return json(_zonesJson(profile, zoneBounds[caller.email] ?? const {}));
    }

    if (path == '/api/v1/accounts/me/ftp-history') {
      return json({'entries': ftpHistory[caller.email] ?? const []});
    }

    if (path == '/api/v1/analytics/power-curve') {
      final days =
          int.tryParse(request.url.queryParameters['days'] ?? '') ?? 90;
      final profile = profiles[caller.email] ?? const <String, Object?>{};
      return json({
        'dayCount': days,
        'from': '2026-08-11',
        'to': '2026-11-08',
        'rides': rides.length,
        'hasPower': true,
        'currentFtpW': profile['ftpW'],
        'weightKg': profile['weightKg'],
        'points': [
          {'seconds': 1, 'watts': 800},
          {'seconds': 5, 'watts': 600},
          {'seconds': 60, 'watts': 400},
          {'seconds': 300, 'watts': 320},
          {'seconds': 1200, 'watts': 280},
        ],
        'ftp': {
          'watts': 266,
          'method': '20min',
          'from': '2026-10-20',
          'wPerKg': profile['weightKg'] == null ? null : 3.5,
        },
        'vo2Max': profile['weightKg'] == null
            ? null
            : {'value': 50.0, 'method': '5min', 'from': '2026-10-20'},
        'criticalPower': {
          'cpW': 250,
          'wPrimeJ': 20000,
          'peakW': 800,
          'r2': 0.998,
          'durations': [120, 300, 600, 1200],
        },
      });
    }

    if (path == '/api/v1/analytics/readiness') {
      return json({
        'date': '2026-11-08',
        'score': 62,
        'band': 'normal',
        'hasWellbeing': wellbeingToday != null,
        'factors': [
          {'key': 'form', 'value': -8.2, 'effect': -10.0},
          {'key': 'ramp', 'value': 2.1, 'effect': -2.0},
          {'key': 'recentLoad', 'value': 120.0, 'effect': 0.0},
          if (wellbeingToday != null)
            {'key': 'wellbeing', 'value': 3.6, 'effect': 6.0},
        ],
      });
    }

    if (path == '/api/v1/analytics/totals') {
      final period = request.url.queryParameters['period']!;
      analyticsFilters.add(request.url.queryParameters['discipline']);
      return json({'period': period, 'totals': totals[period] ?? []});
    }

    if (path == '/api/v1/analytics/ftp-check') {
      return json({
        'reason': null,
        'ftpW': null,
        'ftpAgeDays': null,
        'estimateW': null,
        'estimateMethod': null,
        ...?ftpCheck[caller.email],
      });
    }

    if (path == '/api/v1/analytics/ftp-suggestion' && request.method == 'GET') {
      final suggestion = ftpSuggestions[caller.email];
      if (suggestion == null) return http.Response('', 204);
      return json(suggestion);
    }

    final suggestionCall = RegExp(
      r'^/api/v1/analytics/ftp-suggestion/([^/]+)/(accept|dismiss)$',
    ).firstMatch(path);
    if (suggestionCall != null) {
      final id = suggestionCall.group(1)!;
      final open = ftpSuggestions[caller.email];
      if (open == null || open['id'] != id) {
        return http.Response('', 404);
      }
      if (suggestionCall.group(2) == 'dismiss') {
        dismissedSuggestions.add(id);
        ftpSuggestions.remove(caller.email);
        return http.Response('', 204);
      }
      acceptedSuggestions.add(id);
      final watts = open['watts']! as int;
      final profile = {
        ...?profiles[caller.email],
        'ftpW': watts,
        'ftpSource': 'test',
        'ftpSetAt': '2026-11-10T09:00:00Z',
      };
      profiles[caller.email] = profile;
      ftpSuggestions.remove(caller.email);
      return json(_profileWithEstimate(profile));
    }

    if (path == '/api/v1/analytics/ftp-check/snooze') {
      // The server keeps it quiet for two weeks; here that is simply a null reason from now on.
      ftpCheck[caller.email] = {...?ftpCheck[caller.email], 'reason': null};
      snoozeRequests++;
      return http.Response('', 204);
    }

    if (path == '/api/v1/analytics/rider-card') {
      return json(riderCard ?? riderCardJson());
    }

    if (path == '/api/v1/analytics/training') {
      final days =
          int.tryParse(request.url.queryParameters['days'] ?? '') ?? 90;
      trainingRequests.add(days);
      analyticsFilters.add(request.url.queryParameters['discipline']);
      // The server sends a null intensity, and the client insists the key is there.
      return json({...training ?? trainingJson(days: days)});
    }

    Map<String, Object?> goalJson(Map<String, Object?> g) {
      final current = goalCurrent[g['metric']] ?? 0.0;
      final target = (g['target']! as num).toDouble();
      return {
        ...g,
        'periodStart': '2026-11-02',
        'periodEnd': '2026-11-08',
        'current': current,
        'percent': (current / target * 100).floor(),
        'reached': current >= target,
      };
    }

    if (path == '/api/v1/analytics/goals') {
      if (request.method == 'GET') {
        return json({
          'goals': [for (final g in goals) goalJson(g)],
        });
      }
      final g = {'id': 'goal-${goals.length + 1}', ...body};
      goals.add(g);
      return json(goalJson(g), 201);
    }
    final goal = RegExp(r'^/api/v1/analytics/goals/([^/]+)$').firstMatch(path);
    if (goal != null) {
      final index = goals.indexWhere((g) => g['id'] == goal.group(1));
      if (index < 0) return http.Response('', 404);
      if (request.method == 'DELETE') {
        goals.removeAt(index);
        return http.Response('', 204);
      }
      goals[index] = {...goals[index], 'target': body['target']};
      return json(goalJson(goals[index]));
    }

    if (path == '/api/v1/notifications') {
      return json({
        'notifications': notifications,
        'unreadCount': notifications.where((n) => n['isRead'] != true).length,
      });
    }
    if (path == '/api/v1/notifications/read') {
      for (final n in notifications) {
        n['isRead'] = true;
      }
      return http.Response('', 204);
    }
    final read = RegExp(r'^/api/v1/notifications/([^/]+)/read$')
        .firstMatch(path);
    if (read != null) {
      final found = notifications.where((n) => n['id'] == read.group(1));
      if (found.isEmpty) return http.Response('', 404);
      found.first['isRead'] = true;
      return http.Response('', 204);
    }
    return null;
  }

  Map<String, Object?> _adminClubJson() {
    final owner = accounts.values
        .where((a) => clubRoles[a.email] == 'owner')
        .firstOrNull;
    return {
      'id': 'club-1',
      'name': clubName,
      'joinCode': joinCode,
      'isActive': clubActive,
      'latitude': clubLatitude,
      'longitude': clubLongitude,
      'isDiscoverable': clubDiscoverable,
      'createdAt': '2026-11-02T08:00:00Z',
      'memberCount': clubRoles.length,
      'memberLimit': clubMemberLimit,
      'paidUntil': clubPaidUntil,
      'ownerId': owner?.id,
      'ownerName': owner?.name,
      'ownerEmail': owner?.email,
      'ownerRole': owner == null ? null : 'owner',
      'members': [
        for (final a in accounts.values.where(
          (a) => clubRoles.containsKey(a.email),
        ))
          {
            'userId': a.id,
            'displayName': a.name,
            'role': clubRoles[a.email],
            'joinedAt': '2026-11-02T08:00:00Z',
          },
      ],
    };
  }

  Map<String, Object?>? _myClubJson(FakeAccount me) {
    final role = clubRoles[me.email];
    if (role == null) return null;
    final members =
        accounts.values.where((a) => clubRoles.containsKey(a.email)).toList()
          ..sort((a, b) {
            int rank(String? r) => r == 'owner'
                ? 0
                : r == 'coach'
                ? 1
                : 2;
            final byRole = rank(clubRoles[a.email])
                .compareTo(rank(clubRoles[b.email]));
            return byRole != 0 ? byRole : a.name.compareTo(b.name);
          });
    return {
      'id': 'club-1',
      'name': clubName,
      'isActive': clubActive,
      'myRole': role,
      'joinCode': role == 'owner' ? joinCode : null,
      'latitude': clubLatitude,
      'longitude': clubLongitude,
      'isDiscoverable': clubDiscoverable,
      'homeBase': clubHomeBase,
      'primaryDiscipline': clubDiscipline,
      'joinPolicy': clubJoinPolicy,
      'members': [
        for (final a in members)
          {
            'userId': a.id,
            'displayName': a.name,
            'role': clubRoles[a.email],
            'joinedAt': '2026-11-02T08:00:00Z',
          },
      ],
      'plan':
          role == 'owner' && (clubMemberLimit != null || clubPaidUntil != null)
          ? {
              'memberCount': members.length,
              'memberLimit': clubMemberLimit,
              'paidUntil': clubPaidUntil,
              'blocked': clubBlocked,
            }
          : null,
    };
  }

  /// Why the fake club cannot take another member: "ended", "full" or null. The server decides this in real life.
  String? get clubBlocked {
    final until = clubPaidUntil;
    if (until != null && DateTime.parse(until).isBefore(DateTime.now())) {
      return 'ended';
    }
    final limit = clubMemberLimit;
    if (limit != null && clubRoles.length >= limit) return 'full';
    return null;
  }

  /// The answer to "my club": the club, and whether this rider may start one.
  Map<String, Object?> _myClubResponse(FakeAccount me) {
    final club = _myClubJson(me);
    return {
      'club': club,
      'canStartClub':
          club == null && adminSettings['clubCreationEnabled'] == true,
    };
  }

  http.Response _club(
    http.Request request,
    String path,
    FakeAccount caller,
    http.Response Function(Object?, [int]) json,
  ) {
    final body = request.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(request.body) as Map<String, Object?>;

    if (path == '/api/v1/club' && request.method == 'POST') {
      if (adminSettings['clubCreationEnabled'] != true) {
        return http.Response('{"detail":"Riders cannot start clubs."}', 403);
      }
      if (clubRoles.containsKey(caller.email)) {
        return http.Response('{"detail":"already in a club"}', 409);
      }
      clubName = body['name']! as String;
      clubRoles[caller.email] = 'owner';
      clubMemberLimit = 25;
      clubPaidUntil = '2099-01-01';
      clubLatitude = (body['latitude'] as num?)?.toDouble();
      clubLongitude = (body['longitude'] as num?)?.toDouble();
      clubDiscoverable = body['isDiscoverable'] == true;
      clubHomeBase = body['homeBase'] as String?;
      clubDiscipline = body['primaryDiscipline'] as String?;
      clubJoinPolicy = body['joinPolicy'] as String? ?? 'request';
      lastStartClubBody = body;
      return json(_myClubResponse(caller));
    }
    if (path == '/api/v1/club/details' && request.method == 'PUT') {
      if (!clubRoles.containsKey(caller.email)) return http.Response('', 404);
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      clubHomeBase = body['homeBase'] as String?;
      clubDiscipline = body['primaryDiscipline'] as String?;
      clubJoinPolicy = body['joinPolicy']! as String;
      lastClubDetailsBody = body;
      return json(_myClubResponse(caller));
    }
    if (path == '/api/v1/club') {
      return json(_myClubResponse(caller));
    }
    if (path == '/api/v1/club/join') {
      if (clubRoles.containsKey(caller.email)) {
        return http.Response('{"detail":"already in a club"}', 409);
      }
      if (!clubActive || body['code'] != joinCode) {
        return http.Response('', 404);
      }
      if (clubBlocked case final reason?) {
        return http.Response(
          '{"detail":"This club is ${reason == 'full' ? 'full' : 'closed'}.",'
          '"code":"${reason == 'full' ? 'club_full' : 'club_plan_ended'}"}',
          409,
        );
      }
      clubRoles[caller.email] = 'member';
      return json(_myClubResponse(caller));
    }
    if (path == '/api/v1/club/leave') {
      if (!clubRoles.containsKey(caller.email)) return http.Response('', 404);
      if (clubRoles[caller.email] == 'owner') {
        return http.Response('{"detail":"owner"}', 409);
      }
      clubRoles.remove(caller.email);
      return http.Response('', 204);
    }
    if (path == '/api/v1/club/join-code') {
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      joinCode = 'NEWCODE1';
      return json({'joinCode': joinCode});
    }
    final member = RegExp(r'^/api/v1/club/members/([^/]+)/role$')
        .firstMatch(path);
    if (member != null) {
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      final target = accounts.values
          .where((a) => a.id == member.group(1))
          .firstOrNull;
      if (target == null || !clubRoles.containsKey(target.email)) {
        return http.Response('', 404);
      }
      final role = body['role']! as String;
      if (role != 'coach' && role != 'member') {
        return http.Response('', 400);
      }
      clubRoles[target.email] = role;
      return json({
        'userId': target.id,
        'displayName': target.name,
        'role': role,
        'joinedAt': '2026-11-02T08:00:00Z',
      });
    }

    if (path == '/api/v1/club/location' && request.method == 'PUT') {
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      clubLatitude = (body['latitude'] as num?)?.toDouble();
      clubLongitude = (body['longitude'] as num?)?.toDouble();
      clubDiscoverable = body['isDiscoverable'] == true;
      return json(_myClubResponse(caller));
    }

    if (path == '/api/v1/club/nearby' && request.method == 'POST') {
      if (clubRoles.containsKey(caller.email)) {
        return http.Response('{"detail":"already in a club"}', 409);
      }
      if (!clubActive ||
          !clubDiscoverable ||
          clubLatitude == null ||
          clubLongitude == null) {
        return json({'clubs': []});
      }
      final latitude = (body['latitude']! as num).toDouble();
      final longitude = (body['longitude']! as num).toDouble();
      final radius = (body['radiusKm']! as num).toInt();
      final distance = _distanceKm(
        latitude,
        longitude,
        clubLatitude!,
        clubLongitude!,
      );
      if (distance > radius) return json({'clubs': []});
      lastNearbyBody = body;
      final search = (body['search'] as String?)?.toLowerCase();
      if (search != null && !clubName.toLowerCase().contains(search)) {
        return json({'clubs': []});
      }
      final discipline = body['discipline'] as String?;
      if (discipline != null && discipline != clubDiscipline) {
        return json({'clubs': []});
      }
      return json({
        'clubs': [
          {
            'id': 'club-1',
            'name': clubName,
            'memberCount': clubRoles.length,
            'distanceKm': double.parse(distance.toStringAsFixed(1)),
            'homeBase': clubHomeBase,
            'discipline': clubDiscipline,
            'ridesPerWeek': 0.0,
            'joinPolicy': clubJoinPolicy,
          },
        ],
      });
    }

    if (path == '/api/v1/club/join-open' && request.method == 'POST') {
      if (clubRoles.containsKey(caller.email)) {
        return http.Response(
          '{"detail":"You are already in a club. One account belongs to one club."}',
          409,
        );
      }
      if (!clubActive || !clubDiscoverable || clubJoinPolicy != 'open') {
        return http.Response('', 404);
      }
      clubRoles[caller.email] = 'member';
      return json(_myClubResponse(caller));
    }

    if (path == '/api/v1/club/join-request' && request.method == 'GET') {
      return json({'request': _myJoinRequest(caller)});
    }
    if (path == '/api/v1/club/join-request' && request.method == 'POST') {
      if (clubRoles.containsKey(caller.email)) {
        return http.Response('{"detail":"already in a club"}', 409);
      }
      if (!clubActive || !clubDiscoverable) return http.Response('', 404);
      joinRequests.removeWhere((r) => r['userId'] == caller.id);
      joinRequests.add({
        'id': 'join-${joinRequests.length + 1}',
        'clubId': 'club-1',
        'userId': caller.id,
        'displayName': caller.name,
        'note': body['note'],
        'createdAt': '2026-11-09T10:00:00Z',
      });
      return json({'request': _myJoinRequest(caller)});
    }
    if (path == '/api/v1/club/join-request' && request.method == 'DELETE') {
      joinRequests.removeWhere((r) => r['userId'] == caller.id);
      return http.Response('', 204);
    }

    if (path == '/api/v1/club/join-requests' && request.method == 'GET') {
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      return json({
        'requests': [
          for (final r in joinRequests)
            {
              'id': r['id'],
              'userId': r['userId'],
              'displayName': r['displayName'],
              'note': r['note'],
              'createdAt': r['createdAt'],
            },
        ],
        'admissionBlocked': clubBlocked,
      });
    }

    final decision = RegExp(
      r'^/api/v1/club/join-requests/([^/]+)/(approve|decline)$',
    ).firstMatch(path);
    if (decision != null) {
      if (clubRoles[caller.email] != 'owner') return http.Response('', 403);
      final index = joinRequests.indexWhere(
        (r) => r['id'] == decision.group(1),
      );
      if (index < 0) return http.Response('', 404);
      if (decision.group(2) == 'approve' && clubBlocked != null) {
        return http.Response('{"detail":"This club is full."}', 409);
      }
      final ask = joinRequests.removeAt(index);
      if (decision.group(2) == 'approve') {
        final user = accounts.values
            .where((a) => a.id == ask['userId'])
            .firstOrNull;
        if (user != null) clubRoles[user.email] = 'member';
      }
      return http.Response('', 204);
    }

    return http.Response('', 404);
  }

  /// The profile as the app sees it: the stored fields plus the max heart rate estimated from the birth year.
  static Map<String, Object?> _profileWithEstimate(
    Map<String, Object?> profile,
  ) {
    final birthYear = profile['birthYear'] as int?;
    final age = birthYear == null
        ? null
        : (DateTime.now().year - birthYear).clamp(10, 100);
    final maxTyped = profile['maxHeartRate'] as int?;
    final thresholdTyped = profile['thresholdHeartRate'] as int?;
    final max = maxTyped ?? (age == null ? null : (208 - 0.7 * age).round());
    return {
      ...profile,
      'maxHeartRate': max,
      'maxHeartRateSource':
          profile['maxHeartRateSource'] ??
          (maxTyped != null ? 'manual' : (max == null ? null : 'estimate')),
      'thresholdHeartRate': thresholdTyped ?? ((max ?? 0) * 0.89).round(),
      'thresholdHeartRateSource':
          profile['thresholdHeartRateSource'] ??
          (thresholdTyped != null
              ? 'manual'
              : (max == null ? null : 'estimate')),
      // Where the FTP came from; null when there is no FTP, as the server answers.
      'ftpSetAt': profile['ftpW'] == null ? null : profile['ftpSetAt'],
      'ftpSource': profile['ftpW'] == null ? null : profile['ftpSource'],
    };
  }

  static const _zoneSetNames = [
    'power',
    'heart-rate-max',
    'heart-rate-threshold',
  ];

  /// The standard bounds of each set, and the sets the zones are read against.
  static const _standardBounds = {
    'power': [0.55, 0.75, 0.90, 1.05, 1.20, 1.50],
    'heart-rate-max': [0.60, 0.70, 0.80, 0.90],
    'heart-rate-threshold': [0.81, 0.90, 0.94, 1.00],
  };

  /// The zones in use, the way the server answers them: bounds, whether they are the rider's own, the reference
  /// they are fractions of and the ranges they give today.
  static Map<String, Object?> _zonesJson(
    Map<String, Object?> profile,
    Map<String, List<double>> custom,
  ) {
    final withEstimate = _profileWithEstimate(profile);
    final thresholdSet =
        withEstimate['thresholdHeartRateSource'] == 'manual' ||
        withEstimate['thresholdHeartRateSource'] == 'measured';
    final reference = {
      'power': profile['ftpW'] as int?,
      'heart-rate-max': withEstimate['maxHeartRate'] as int?,
      'heart-rate-threshold': withEstimate['thresholdHeartRate'] as int?,
    };
    final source = {
      'power': null,
      'heart-rate-max': withEstimate['maxHeartRateSource'] as String?,
      'heart-rate-threshold':
          withEstimate['thresholdHeartRateSource'] as String?,
    };
    return {
      'sets': [
        for (final set in _zoneSetNames)
          () {
            final bounds = custom[set] ?? _standardBounds[set]!;
            final bpm = reference[set]!;
            // The top of a bound, as the server places it: rounded watts or bpm, minus one for the zone below.
            int top(int index) => (bpm * bounds[index]).round();
            return {
              'set': set,
              'bounds': bounds,
              'custom': custom.containsKey(set),
              'reference': reference[set],
              'referenceSource': source[set],
              'zones': [
                if (reference[set] != null)
                  for (var index = 0; index < bounds.length; index++)
                    {
                      'zone': index + 1,
                      'from': index == 0 ? 0 : top(index - 1),
                      'to': top(index) - 1,
                      'seconds': 0.0,
                    },
                if (reference[set] != null)
                  {
                    'zone': bounds.length + 1,
                    'from': top(bounds.length - 1),
                    'to': null,
                    'seconds': 0.0,
                  },
              ],
            };
          }(),
      ],
      'heartRateModel': thresholdSet
          ? 'threshold'
          : withEstimate['maxHeartRate'] == null
          ? null
          : 'max',
    };
  }

  Map<String, Object?>? _myJoinRequest(FakeAccount me) {
    final ask = joinRequests.where((r) => r['userId'] == me.id).firstOrNull;
    if (ask == null) return null;
    return {
      'id': ask['id'],
      'clubId': ask['clubId'],
      'clubName': clubName,
      'note': ask['note'],
      'createdAt': ask['createdAt'],
    };
  }

  static double _distanceKm(
    double latitude,
    double longitude,
    double otherLatitude,
    double otherLongitude,
  ) {
    const earthKm = 6371.0;
    final dLat = (otherLatitude - latitude) * math.pi / 180;
    final dLon = (otherLongitude - longitude) * math.pi / 180;
    final x = dLon * math.cos((latitude + otherLatitude) / 2 * math.pi / 180);
    return earthKm * math.sqrt(dLat * dLat + x * x);
  }

  http.Response _wellbeing(
    http.Request request,
    String path,
    http.Response Function(Object?, [int]) json,
  ) {
    Map<String, Object?>? today() => wellbeingToday;

    if (path == '/api/v1/wellbeing') {
      return json({
        'consentRequired': !wellbeingConsent,
        'consented': wellbeingConsent,
        'today': today(),
      });
    }

    if (path == '/api/v1/wellbeing/consent' && request.method == 'POST') {
      wellbeingConsent = true;
      return json({
        'consentRequired': false,
        'consented': true,
        'today': today(),
      });
    }

    if (path == '/api/v1/wellbeing/consent' && request.method == 'DELETE') {
      wellbeingConsent = false;
      sharingChoices['wellbeing'] = 'none';
      return json({
        'consentRequired': true,
        'consented': false,
        'today': today(),
      });
    }

    if (path == '/api/v1/wellbeing/check-ins/today' &&
        request.method == 'PUT') {
      if (!wellbeingConsent) {
        return http.Response(
          '{"detail":"Accept the wellbeing terms first."}',
          409,
        );
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final saved = {'date': '2026-11-08', ...body};
      wellbeingToday = saved;
      checkIns.removeWhere((c) => c['date'] == saved['date']);
      checkIns.add(saved);
      return json(saved);
    }

    if (path == '/api/v1/wellbeing/check-ins') {
      if (!wellbeingConsent) {
        return http.Response(
          '{"detail":"Accept the wellbeing terms first."}',
          409,
        );
      }
      return json({'checkIns': checkIns});
    }

    return http.Response('', 404);
  }

  /// The supporter licence status the server answers, with the club's when the
  /// caller is in a club whose owner activated one.
  http.Response _supporter(
    http.Request request,
    String path,
    FakeAccount caller,
    http.Response Function(Object?, [int]) json,
  ) {
    Map<String, Object?>? rider() {
      final licence = supporterLicences[caller.email];
      if (licence == null) return null;
      return {...licence, 'activatedAt': '2026-11-12T09:30:00Z'};
    }

    Map<String, Object?> status() => {
      'available': supporterAvailable,
      'rider': rider(),
      'club': null,
    };

    if (path == '/api/v1/supporter' && request.method == 'GET') {
      return json(status());
    }
    if (path == '/api/v1/supporter/activate' && request.method == 'POST') {
      if (!supporterAvailable) {
        return http.Response(
          '{"errors":{"generalErrors":["Supporter licences are not available on this server."]}}',
          503,
        );
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      if (!supporterKeys.contains(body['key'])) {
        return http.Response(
          '{"errors":{"generalErrors":["That licence key is not valid. Check that you copied all of it."]}}',
          400,
        );
      }
      if (rider() != null) {
        return http.Response(
          '{"errors":{"generalErrors":["You already have a supporter licence."]}}',
          409,
        );
      }
      supporterLicences[caller.email] = {
        'holder': caller.name,
        'serial': 42,
        'hidden': false,
      };
      return json(status());
    }
    if (path == '/api/v1/supporter/hidden' && request.method == 'PUT') {
      final licence = supporterLicences[caller.email];
      if (licence == null) {
        return http.Response(
          '{"errors":{"generalErrors":["You do not have a supporter licence."]}}',
          404,
        );
      }
      final body = jsonDecode(request.body) as Map<String, Object?>;
      licence['hidden'] = body['hidden'] as bool? ?? false;
      return json({...licence, 'activatedAt': '2026-11-12T09:30:00Z'});
    }
    return http.Response('', 404);
  }

  http.Response _sharing(
    http.Request request,
    String path,
    http.Response Function(Object?, [int]) json,
  ) {
    if (path == '/api/v1/sharing/views') {
      final rideId = request.url.queryParameters['rideId'];
      return json({
        'views': rideId == null
            ? shareViews
            : shareViews.where((v) => v['rideId'] == rideId).toList(),
      });
    }
    if (path == '/api/v1/sharing') {
      if (request.method == 'PUT') {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        sharingChoices.addAll(body.cast<String, String>());
      }
      return json(sharingChoices);
    }
    return http.Response('', 404);
  }

  http.Response _privacy(
    http.Request request,
    String path,
    http.Response Function(Object?, [int]) json,
  ) {
    Map<String, Object?> view() => {
      'streams': privacyStreams,
      'trimStartM': privacyTrimStartM,
      'trimEndM': privacyTrimEndM,
      'zones': privacyZones,
    };
    if (path == '/api/v1/privacy' && request.method == 'GET') {
      return json(view());
    }
    if (path == '/api/v1/privacy/settings' && request.method == 'PUT') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      for (final key in privacyStreams.keys) {
        privacyStreams[key] = body[key] as bool? ?? false;
      }
      privacyTrimStartM = body['trimStartM'] as int? ?? 0;
      privacyTrimEndM = body['trimEndM'] as int? ?? 0;
      return json(view());
    }
    if (path == '/api/v1/privacy/zones' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final zone = {
        'id':
            'zone-${privacyZones.length + 1}-${DateTime.now().microsecondsSinceEpoch}',
        'name': body['name'],
        'latitude': body['latitude'],
        'longitude': body['longitude'],
        'radiusM': body['radiusM'],
      };
      privacyZones.add(zone);
      return json(zone, 201);
    }
    if (path.startsWith('/api/v1/privacy/zones/') &&
        request.method == 'DELETE') {
      final id = path.split('/').last;
      final before = privacyZones.length;
      privacyZones.removeWhere((zone) => zone['id'] == id);
      return http.Response('', privacyZones.length == before ? 404 : 204);
    }
    return http.Response('', 404);
  }

  http.Response _coach(
    http.Request request,
    String path,
    FakeAccount caller,
    http.Response Function(Object?, [int]) json,
  ) {
    final role = clubRoles[caller.email];
    if (role != 'owner' && role != 'coach') return http.Response('', 404);

    Map<String, Object?> summary(FakeAccount a) => {
      'userId': a.id,
      'displayName': a.name,
      'sharesRides': sharingChoices['rides'] != 'none',
      'sharesAnalytics': sharingChoices['analytics'] != 'none',
      'sharesRoutes': sharingChoices['routes'] != 'none',
      'sharesWellbeing': sharingChoices['wellbeing'] != 'none',
      'lastRideAt': sharingChoices['rides'] != 'none' && rides.isNotEmpty
          ? rides.first['startTime']
          : null,
      'rides': sharingChoices['rides'] != 'none' ? rides.length : null,
      'distanceM': sharingChoices['rides'] != 'none'
          ? rides.fold<double>(
              0,
              (sum, r) => sum + ((r['distanceM'] as num?)?.toDouble() ?? 0),
            )
          : null,
      'tss7': sharingChoices['analytics'] != 'none' ? 60.0 : null,
      'tss42': sharingChoices['analytics'] != 'none' ? 240.0 : null,
    };

    final coachLaps = RegExp(
      r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/rides/([^/]+)/laps$',
    ).firstMatch(path);
    if (coachLaps != null) {
      if (sharingChoices['rides'] == 'none') return http.Response('', 404);
      return json({'laps': rideLaps[coachLaps.group(2)] ?? []});
    }
    final rideStreams = RegExp(
      r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/rides/([^/]+)/streams$',
    ).firstMatch(path);
    final ride = RegExp(r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/rides/([^/]+)$')
        .firstMatch(path);
    if (rideStreams != null || ride != null) {
      final match = rideStreams ?? ride!;
      if (sharingChoices['rides'] == 'none') return http.Response('', 404);
      final found = rides.where((r) => r['id'] == match.group(2));
      if (found.isEmpty) return http.Response('', 404);
      if (ride != null) return json(found.first);
      final stream = streams[match.group(2)];
      if (stream == null) return http.Response('', 409);
      final hidden = sharingChoices['routes'] == 'none';
      return json({
        ...stream,
        if (hidden) 'latitude': null,
        if (hidden) 'longitude': null,
      });
    }

    final ridesList = RegExp(r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/rides$')
        .firstMatch(path);
    if (ridesList != null) {
      if (sharingChoices['rides'] == 'none') return http.Response('', 404);
      return json({'rides': rides, 'next': null});
    }

    // No plan is no card: without the coaches grant, or with auto training off, the real server answers 404.
    final plan = RegExp(r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/plan$')
        .firstMatch(path);
    if (plan != null) {
      if (sharingChoices['rides'] == 'none' || coachPlan == null) {
        return http.Response('', 404);
      }
      return json(coachPlan);
    }

    final training = RegExp(r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/training$')
        .firstMatch(path);
    if (training != null) {
      if (sharingChoices['analytics'] == 'none') return http.Response('', 404);
      final days =
          int.tryParse(request.url.queryParameters['days'] ?? '') ?? 90;
      return json(trainingJson(days: days));
    }

    final coachCurve = RegExp(
      r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/power-curve$',
    ).firstMatch(path);
    if (coachCurve != null) {
      if (sharingChoices['analytics'] == 'none') return http.Response('', 404);
      return json({
        'dayCount':
            int.tryParse(request.url.queryParameters['days'] ?? '') ?? 90,
        'from': '2026-08-11',
        'to': '2026-11-08',
        'rides': rides.length,
        'hasPower': true,
        'currentFtpW': null,
        'weightKg': null,
        'points': [
          {'seconds': 1, 'watts': 800},
          {'seconds': 5, 'watts': 600},
          {'seconds': 60, 'watts': 400},
          {'seconds': 300, 'watts': 320},
          {'seconds': 1200, 'watts': 280},
        ],
        'ftp': {
          'watts': 266,
          'method': '20min',
          'from': '2026-10-20',
          'wPerKg': null,
        },
        'vo2Max': null,
        'criticalPower': {
          'cpW': 250,
          'wPrimeJ': 20000,
          'peakW': 800,
          'r2': 0.998,
          'durations': [120, 300, 600, 1200],
        },
      });
    }

    final coachWellbeing = RegExp(
      r'^/api/v1/clubs/[^/]+/athletes/([^/]+)/wellbeing$',
    ).firstMatch(path);
    if (coachWellbeing != null) {
      if (sharingChoices['wellbeing'] == 'none') {
        return http.Response('', 404);
      }
      return json({
        'checkIns': checkIns,
        'rides': [
          for (final entry in rideFeels.entries)
            {
              'rideId': entry.key,
              'date': '2026-11-08',
              'rpe': entry.value['rpe'],
            },
        ],
      });
    }

    final one = RegExp(r'^/api/v1/clubs/[^/]+/athletes/([^/]+)$')
        .firstMatch(path);
    if (one != null) {
      final found = accounts.values
          .where((a) => a.id == one.group(1))
          .firstOrNull;
      if (found == null) return http.Response('', 404);
      return json(summary(found));
    }

    if (RegExp(r'^/api/v1/clubs/[^/]+/athletes$').hasMatch(path)) {
      final athletes = accounts.values
          .where(
            (a) => a.email != caller.email && clubRoles.containsKey(a.email),
          )
          .map(summary)
          .toList();
      return json({'athletes': athletes});
    }
    return http.Response('', 404);
  }

  http.Response _admin(
    http.Request request,
    String path,
    FakeAccount caller,
    http.Response Function(Object?, [int]) json,
  ) {
    Map<String, Object?> userJson(FakeAccount a) => {
      'id': a.id,
      'email': a.email,
      'displayName': a.name,
      'isApproved': a.approved,
      'isLockedOut': a.locked,
      'roles': a.roles,
      'createdAt': '2026-11-02T08:00:00Z',
    };

    if (path == '/api/v1/admin/users') {
      return json({
        'users': [for (final a in accounts.values) userJson(a)],
      });
    }
    if (path == '/api/v1/admin/clubs') {
      if (request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final email = body['ownerEmail']! as String;
        final owner = accounts[email];
        if (owner == null) {
          return http.Response(
            '{"detail":"There is no account with that email address."}',
            400,
          );
        }
        if (clubRoles.containsKey(email)) return http.Response('', 409);
        clubName = body['name']! as String;
        clubRoles[email] = 'owner';
        return json(_adminClubJson());
      }
      return json({
        'clubs': [_adminClubJson()],
      });
    }
    final plan = RegExp(r'^/api/v1/admin/clubs/([^/]+)/plan$').firstMatch(path);
    if (plan != null) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      clubMemberLimit = (body['memberLimit'] as num?)?.toInt();
      clubPaidUntil = body['paidUntil'] as String?;
      lastPlanBody = body;
      return json(_adminClubJson());
    }
    final owner = RegExp(r'^/api/v1/admin/clubs/([^/]+)/owner$')
        .firstMatch(path);
    if (owner != null) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final target = accounts.values
          .where((a) => a.id == body['userId'])
          .firstOrNull;
      if (target == null || !clubRoles.containsKey(target.email)) {
        return http.Response('', 404);
      }
      for (final entry in clubRoles.entries.toList()) {
        if (entry.value == 'owner') clubRoles[entry.key] = 'member';
      }
      clubRoles[target.email] = 'owner';
      return json(_adminClubJson());
    }
    final club = RegExp(r'^/api/v1/admin/clubs/([^/]+)$').firstMatch(path);
    if (club != null) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      clubName = body['name']! as String;
      clubActive = body['isActive']! as bool;
      return json(_adminClubJson());
    }
    if (path == '/api/v1/admin/settings/test-email') {
      testEmails.add(caller.email);
      return testEmailStatus == 204
          ? http.Response('', 204)
          : http.Response('{"detail":"rejected"}', testEmailStatus);
    }
    if (path == '/api/v1/admin/overview') {
      return json({
        'accounts': accounts.length,
        'waitingForApproval': accounts.values.where((a) => !a.approved).length,
        'locked': accounts.values.where((a) => a.locked).length,
        'rides': rides.length,
        'rideFilesBytes': 1234567,
        'version': '0.1.0',
        'parserVersion': 3,
        'ridesToReread': 12,
        'ridesNotReread': 2,
      });
    }
    if (path == '/api/v1/admin/catalogue') {
      return json({
        'contributionEndpointConfigured': catalogueConfigured,
        'contributionKeyConfigured': catalogueConfigured,
        'syncedAt': '2026-11-09T08:00:00Z',
        'contributions': {'pending': 0, 'sent': 0, 'rejected': 0, 'failed': 0},
        'problems': [],
      });
    }
    if (path == '/api/v1/admin/settings') {
      if (request.method == 'PUT') {
        adminSettings.addAll(jsonDecode(request.body) as Map<String, Object?>);
      }
      return json({
        ...adminSettings,
        'smtp': {
          'configured': smtpConfigured,
          'host': smtpConfigured ? 'smtp.club.example' : null,
          'port': smtpConfigured ? 587 : null,
          'security': smtpConfigured ? 'starttls' : null,
          'from': smtpConfigured ? 'velomine@club.example' : null,
        },
        'sso': {
          'enabled': ssoConfigured,
          'displayName': ssoConfigured ? 'Club login' : null,
          'authority': ssoConfigured ? 'https://idp.club.example' : null,
        },
      });
    }
    final resetLink = RegExp(
      r'^/api/v1/admin/users/([^/]+)/password-reset-link$',
    ).firstMatch(path);
    if (resetLink != null) {
      final found = accounts.values.where((a) => a.id == resetLink.group(1));
      if (found.isEmpty) return http.Response('', 404);
      final target = found.first;
      if (target.password.isEmpty) return http.Response('', 409);
      passwordResetTokens.add('good');
      return json({
        'link': 'http://server/reset-password?token=good&email=${target.email}',
        'expiresAt': '2026-11-09T12:30:00Z',
      });
    }
    final one = RegExp(
      r'^/api/v1/admin/users/([^/]+)(?:/(roles|lock|unlock))?$',
    ).firstMatch(path);
    if (one != null) {
      final found = accounts.values.where((a) => a.id == one.group(1));
      if (found.isEmpty) return http.Response('', 404);
      final target = found.first;
      if (target.id == caller.id && one.group(2) != 'roles') {
        return http.Response('', 409);
      }
      switch (one.group(2)) {
        case 'roles':
          final wanted = (jsonDecode(request.body) as Map)['roles'] as List;
          target.roles = {'member', ...wanted.cast<String>()}.toList();
          return json(userJson(target));
        case 'lock':
          target.locked = true;
        case 'unlock':
          target.locked = false;
        default:
          accounts.remove(target.email);
      }
      return http.Response('', 204);
    }
    return http.Response('', 404);
  }

  http.Response? _bikes(
    http.Request request,
    String path,
    http.Response Function(Object?, [int]) json,
  ) {
    if (!path.startsWith('/api/v1/bikes')) return null;
    final body = request.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(request.body) as Map<String, Object?>;
    Map<String, Object?> bikeJson(Map<String, Object?> b) => {
      'isActive': true,
      'rideCount': 0,
      'distanceM': b['initialDistanceM'],
      'movingS': 0.0,
      'isDefault': false,
      'weightKg': null,
      'brand': null,
      'model': null,
      'modelYear': null,
      'buildSpec': null,
      'frameSize': null,
      'purchasedOn': null,
      'serviceDueCount': 0,
      'serviceSoonCount': 0,
      ...b,
    };
    Map<String, Object?> partJson(Map<String, Object?> p) => {
      'brand': null,
      'model': null,
      'mpn': null,
      'gtin': null,
      'partId': null,
      'isCustom': false,
      'removedOn': null,
      'expectedDistanceM': null,
      'expectedHours': null,
      'expectedMonths': null,
      'usedDistanceM': 0.0,
      'usedHours': 0.0,
      'usedMonths': 0.0,
      'wearPercent': null,
      'status': 'ok',
      ...p,
    };
    Map<String, Object?> reminderJson(Map<String, Object?> r) => {
      'intervalDistanceM': null,
      'intervalHours': null,
      'intervalMonths': null,
      'lastDoneOn': '2026-11-01',
      'isPaused': false,
      'usedDistanceM': 0.0,
      'usedHours': 0.0,
      'usedMonths': 0.0,
      'percent': 0,
      'status': 'ok',
      ...r,
    };
    Map<String, Object?> entryJson(Map<String, Object?> e) => {
      'notes': null,
      'place': null,
      'costAmount': null,
      'costCurrency': null,
      'componentId': null,
      'reminderId': null,
      'origin': 'manual',
      'bikeDistanceM': 0.0,
      ...e,
    };
    Map<String, Object?> detail(String id) => {
      'bike': bikeJson(bikes.firstWhere((b) => b['id'] == id)),
      'components': [
        for (final p in parts[id] ?? const <Map<String, Object?>>[])
          partJson(p),
      ],
      'reminders': [
        for (final r in reminders[id] ?? const <Map<String, Object?>>[])
          reminderJson(r),
      ],
    };

    String typeName(Object? type) => switch (type) {
      'chain' => 'Chain',
      'cassette' => 'Cassette',
      'tubeless_sealant' => 'Tubeless sealant',
      _ => 'Other part',
    };
    Map<String, Object?> templatePartJson(Map<String, Object?> p) => {
      'id': p['id'],
      'type': p['type'],
      'typeName': typeName(p['type']),
      'brand': p['brand'],
      'model': p['model'],
      'mpn': p['mpn'],
      'gtin': p['gtin'],
      'isCustom': p['isCustom'] ?? false,
      'expectedDistanceM': p['expectedDistanceM'],
      'expectedHours': p['expectedHours'],
      'expectedMonths': p['expectedMonths'],
    };
    Map<String, Object?> templateJson(Map<String, Object?> t) => {
      'id': t['id'],
      'name': t['name'],
      'createdAt': t['createdAt'] ?? '2026-11-09T08:00:00Z',
      'parts': [
        for (final p in (t['parts'] as List? ?? const []))
          templatePartJson((p as Map).cast<String, Object?>()),
      ],
    };
    Map<String, Object?> addTemplate(Object? name, List<Object?> parts) {
      final id = 'template-${templates.length + 1}';
      final template = <String, Object?>{
        'id': id,
        'name': name,
        'createdAt': '2026-11-09T08:00:00Z',
        'parts': [
          for (var i = 0; i < parts.length; i++)
            {
              ...(parts[i] as Map).cast<String, Object?>(),
              'id': 'tplpart-$id-$i',
            },
        ],
      };
      templates.add(template);
      return template;
    }

    if (path == '/api/v1/bikes/templates') {
      if (request.method == 'GET') {
        return json({
          'templates': [for (final t in templates) templateJson(t)],
        });
      }
      final created = addTemplate(
        body['name'],
        (body['parts'] as List? ?? const []).cast<Object?>(),
      );
      return json(templateJson(created), 201);
    }

    final snapshot = RegExp(r'^/api/v1/bikes/([^/]+)/templates$')
        .firstMatch(path);
    if (snapshot != null && request.method == 'POST') {
      final fitted = (parts[snapshot.group(1)!] ?? const [])
          .where((p) => p['removedOn'] == null)
          .toList();
      if (fitted.isEmpty) {
        return http.Response(
          '{"detail":"Add at least one part to the bike before saving it as a template."}',
          400,
        );
      }
      final created = addTemplate(body['name'], fitted);
      return json(templateJson(created), 201);
    }

    final apply = RegExp(r'^/api/v1/bikes/([^/]+)/templates/([^/]+)$')
        .firstMatch(path);
    if (apply != null && request.method == 'POST') {
      final bikeId = apply.group(1)!;
      final found = templates
          .where((t) => t['id'] == apply.group(2))
          .firstOrNull;
      if (found == null) return http.Response('', 404);
      final list = parts.putIfAbsent(bikeId, () => []);
      final fittedTypes = list
          .where((p) => p['removedOn'] == null)
          .map((p) => p['type'])
          .toSet();
      for (final one in (found['parts'] as List).cast<Map>()) {
        if (!fittedTypes.add(one['type'])) continue;
        list.add({
          'id': 'part-${list.length + 1}',
          'typeName': typeName(one['type']),
          'brand': null,
          'model': null,
          'mpn': null,
          'gtin': null,
          'partId': null,
          'isCustom': false,
          'removedOn': null,
          'expectedDistanceM': null,
          'expectedHours': null,
          'expectedMonths': null,
          'usedDistanceM': 0.0,
          'usedHours': 0.0,
          'usedMonths': 0.0,
          'wearPercent': null,
          'status': 'ok',
          ...one.cast<String, Object?>(),
          'installedOn': body['installedOn'],
        });
      }
      return json(detail(bikeId));
    }

    if (path == '/api/v1/bikes/parts') {
      final q = (request.url.queryParameters['q'] ?? '').toLowerCase();
      final type = request.url.queryParameters['type'];
      final matches = partCatalogue
          .where((p) {
            final name = '${p['brand']} ${p['model']}'.toLowerCase();
            final mpn = (p['mpn'] as String?)?.toLowerCase() ?? '';
            return (q.isEmpty || name.contains(q) || mpn.contains(q)) &&
                (type == null || p['type'] == type);
          })
          .take(8)
          .toList();
      return json({'parts': matches});
    }

    if (path == '/api/v1/bikes/component-types') {
      return json({
        'types': [
          {
            'id': 'chain',
            'name': 'Chain',
            'group': 'Drivetrain',
            'typicalDistanceM': 4000000.0,
            'typicalHours': null,
            'typicalMonths': null,
          },
          {
            'id': 'tubeless_sealant',
            'name': 'Tubeless sealant',
            'group': 'Wheels',
            'typicalDistanceM': null,
            'typicalHours': null,
            'typicalMonths': 3,
          },
        ],
      });
    }
    if (path == '/api/v1/bikes') {
      if (request.method == 'GET') {
        return json({
          'bikes': [for (final b in bikes) bikeJson(b)],
        });
      }
      final b = {
        'id': 'bike-${bikes.length + 1}',
        ...body,
        'isDefault': bikes.isEmpty,
      };
      bikes.add(b);
      return json(detail(b['id']! as String), 201);
    }
    final service = RegExp(
      r'^/api/v1/bikes/([^/]+)/(service/jobs|service|reminders)(?:/([^/]+))?(/done)?$',
    ).firstMatch(path);
    if (service != null) {
      final bikeId = service.group(1)!;
      if (!bikes.any((b) => b['id'] == bikeId)) {
        return http.Response('', 404);
      }
      final what = service.group(2)!;
      final itemId = service.group(3);
      if (what == 'service/jobs') return json({'jobs': serviceJobs});
      if (what == 'service') {
        final log = serviceLog.putIfAbsent(bikeId, () => []);
        if (itemId == null && request.method == 'GET') {
          final only = request.url.queryParameters['componentId'];
          return json({
            'entries': [
              for (final e in log)
                if (only == null || e['componentId'] == only) entryJson(e),
            ],
            'hasMore': false,
          });
        }
        if (itemId == null) {
          final entry = {'id': 'entry-${log.length + 1}', ...body};
          log.insert(0, entry);
          return json(entryJson(entry), 201);
        }
        final index = log.indexWhere((e) => e['id'] == itemId);
        if (index < 0) return http.Response('', 404);
        if (request.method == 'DELETE') {
          log.removeAt(index);
          return http.Response('', 204);
        }
        log[index] = {...log[index], ...body};
        return json(entryJson(log[index]));
      }
      final list = reminders.putIfAbsent(bikeId, () => []);
      if (itemId == null) {
        list.add({'id': 'reminder-${list.length + 1}', ...body});
        return json(detail(bikeId), 201);
      }
      final index = list.indexWhere((r) => r['id'] == itemId);
      if (index < 0) return http.Response('', 404);
      if (request.method == 'DELETE') {
        list.removeAt(index);
        return http.Response('', 204);
      }
      if (service.group(4) != null) {
        list[index] = {
          ...list[index],
          'lastDoneOn': body['doneOn'] ?? '2026-11-11',
          'usedDistanceM': 0.0,
          'percent': 0,
          'status': 'ok',
        };
        final log = serviceLog.putIfAbsent(bikeId, () => []);
        log.insert(0, {
          'id': 'entry-${log.length + 1}',
          'date': body['doneOn'] ?? '2026-11-11',
          'title': list[index]['name'],
          'reminderId': itemId,
          'origin': 'reminder',
          'bikeDistanceM': 1200000.0,
        });
      } else {
        list[index] = {
          ...list[index],
          ...body,
          if (body['isPaused'] == true) 'status': 'paused',
          if (body['isPaused'] == false) 'status': 'ok',
        };
      }
      return json(detail(bikeId));
    }
    final part = RegExp(r'^/api/v1/bikes/([^/]+)/components(?:/([^/]+))?$')
        .firstMatch(path);
    if (part != null) {
      final list = parts.putIfAbsent(part.group(1)!, () => []);
      if (request.method == 'POST') {
        final replaces = body['replacesId'];
        if (replaces != null) {
          final old = list.indexWhere((p) => p['id'] == replaces);
          list[old] = {
            ...list[old],
            'removedOn': body['installedOn'],
            'status': 'retired',
          };
          final log = serviceLog.putIfAbsent(part.group(1)!, () => []);
          log.insert(0, {
            'id': 'entry-${log.length + 1}',
            'date': body['installedOn'],
            'title': body['logTitle'] ?? 'Replaced',
            'componentId': 'part-${list.length + 1}',
            'origin': 'part',
            'bikeDistanceM': 1200000.0,
          });
        }
        list.add({
          'id': 'part-${list.length + 1}',
          'typeName': body['type'] == 'chain' ? 'Chain' : 'Tubeless sealant',
          'brand': null,
          'model': null,
          'mpn': null,
          'gtin': null,
          'partId': null,
          'isCustom': body['custom'] ?? false,
          'removedOn': null,
          'expectedDistanceM': null,
          'expectedHours': null,
          'expectedMonths': null,
          'usedDistanceM': 0.0,
          'usedHours': 0.0,
          'usedMonths': 0.0,
          'wearPercent': null,
          'status': 'ok',
          ...body,
        });
        return json(detail(part.group(1)!), 201);
      }
      final index = list.indexWhere((p) => p['id'] == part.group(2));
      if (index < 0) return http.Response('', 404);
      if (request.method == 'DELETE') {
        list.removeAt(index);
        return http.Response('', 204);
      }
      list[index] = {
        ...list[index],
        ...body,
        if (body['removedOn'] != null) 'status': 'retired',
      };
      return json(detail(part.group(1)!));
    }
    final one = RegExp(r'^/api/v1/bikes/([^/]+)(/default)?$').firstMatch(path);
    if (one == null) return null;
    final id = one.group(1)!;
    final index = bikes.indexWhere((b) => b['id'] == id);
    if (index < 0) return http.Response('', 404);
    if (one.group(2) != null) {
      for (final b in bikes) {
        b['isDefault'] = b['id'] == id;
      }
      return http.Response('', 204);
    }
    if (request.method == 'DELETE') {
      bikes.removeAt(index);
      return http.Response('', 204);
    }
    if (request.method == 'PUT') {
      bikes[index] = {
        ...bikes[index],
        ...body,
        if (body['isActive'] == false) 'isDefault': false,
      };
    }
    return json(detail(id));
  }
}

/// Every field the server sends for a ride (the generated client expects all of them to be present).
Map<String, Object?> rideJson(
  String id,
  String status, {
  String fileName = 'ride.fit',
  String? error,
  double? distanceM,
  double? movingS,
  double? elevationGainM,
  double? avgSpeedMs,
  int? avgPowerW,
  int? estimatedAvgPowerW,
  int? normalizedPowerW,
  int? avgHeartRate,
  int? avgCadence,
  String? bikeId,
  double? intensityFactor,
  double? tss,
  double? trimp,
  double? hrTss,
  double? effortScore,
  String? effortSource,
  List<Map<String, Object?>> heartRateZones = const [],
  List<Map<String, Object?>> powerZones = const [],
  List<Map<String, Object?>> powerRecords = const [],
  int? ftpSuggestionW,
  int? ftpSuggestionEffortW,
  String? ftpSuggestionMethod,
  String? ftpSuggestionId,
  int? minWPrimeBalanceJ,
  int? wPrimeJ,
  double? efficiencyFactor,
  double? decouplingPct,
  bool? steady,
  String? heartRateMaxNote,
  String? heartRateThresholdNote,
  String? heartRateZoneModel,
  int? heartRateZoneReferenceBpm,
  String? heartRateZoneReferenceSource,
  String? discipline,
  String? assist,
  String? environment,
  bool? commute,
  String? title,
  String? description,
  int version = 1,
  String startTime = '2026-11-01T07:30:00Z',
  int? utcOffsetMinutes,
  Map<String, Object?>? training,
}) => {
  'id': id,
  'status': status,
  'error': error,
  'duplicateOf': null,
  'fileName': fileName,
  'uploadedAt': '2026-11-02T08:00:00Z',
  'startTime': status == 'ready' ? startTime : null,
  'utcOffsetMinutes': utcOffsetMinutes,
  'device': null,
  'discipline': discipline,
  'assist': assist,
  'environment': environment,
  'commute': commute,
  'title': title,
  'description': description,
  'version': version,
  'distanceM': distanceM,
  'elapsedS': movingS,
  'movingS': movingS,
  'elevationGainM': elevationGainM,
  'elevationLossM': null,
  'avgSpeedMs': avgSpeedMs,
  'maxSpeedMs': null,
  'speedSource': null,
  'avgPowerW': avgPowerW,
  'estimatedAvgPowerW': estimatedAvgPowerW,
  'maxPowerW': null,
  'normalizedPowerW': normalizedPowerW,
  'intensityFactor': intensityFactor,
  'tss': tss,
  'trimp': trimp,
  'hrTss': hrTss,
  'effortScore': effortScore,
  'effortSource': effortSource,
  'avgHeartRate': avgHeartRate,
  'maxHeartRate': null,
  'avgCadence': avgCadence,
  'bikeId': bikeId,
  'heartRateZones': heartRateZones,
  'powerZones': powerZones,
  'powerRecords': powerRecords,
  'ftpSuggestionW': ftpSuggestionW,
  'ftpSuggestionEffortW': ftpSuggestionEffortW,
  'ftpSuggestionMethod': ftpSuggestionMethod,
  'ftpSuggestionId': ftpSuggestionId,
  'minWPrimeBalanceJ': minWPrimeBalanceJ,
  'efficiencyFactor': efficiencyFactor,
  'decouplingPct': decouplingPct,
  'steady': steady,
  'wPrimeJ': wPrimeJ,
  'heartRateMaxNote': heartRateMaxNote,
  'heartRateThresholdNote': heartRateThresholdNote,
  'heartRateZoneModel': heartRateZoneModel,
  'heartRateZoneReferenceBpm': heartRateZoneReferenceBpm,
  'heartRateZoneReferenceSource': heartRateZoneReferenceSource,
  'training': training,
};

/// The auto-training session a ride ticked, or the one it is asked about: the ride page's card.
Map<String, Object?> trainingRideMatchJson(
  String sessionId, {
  String localDate = '2026-11-03',
  String englishName = 'Strong and steady',
  String italianName = 'Forte e costante',
  String state = 'planned',
}) => {
  'sessionId': sessionId,
  'localDate': localDate,
  'recipe': 'R05',
  'englishName': englishName,
  'italianName': italianName,
  'state': state,
};

/// One session of a week as GET /training/week answers it.
Map<String, Object?> trainingWeekSessionJson(
  String id, {
  String localDate = '2026-11-02',
  int minutes = 60,
  String state = 'planned',
  String? rideId,
  Map<String, Object?>? result,
  String englishName = 'Strong and steady',
  String italianName = 'Forte e costante',
  String englishLine = 'Long efforts just below your limit.',
  String italianLine = 'Sforzi lunghi appena sotto il limite.',
  String? skipReason,
  List<Map<String, Object?>> move = const [],
  String? easyReason,
  String? easyMovedTo,
  bool canMakeEasy = false,
}) => {
  'id': id,
  'localDate': localDate,
  'minutes': minutes,
  'state': state,
  'skipReason': skipReason,
  'rideId': rideId,
  'recipe': 'R05',
  'technicalName': 'Sweet spot',
  'englishName': englishName,
  'italianName': italianName,
  'englishLine': englishLine,
  'italianLine': italianLine,
  'move': move,
  'easyReason': easyReason,
  'easyMovedTo': easyMovedTo,
  'canMakeEasy': canMakeEasy,
  'blocks': [
    {
      'role': 'warmup',
      'minutes': 15,
      'wattsLow': 140,
      'wattsHigh': 175,
      'heartRateLow': 115,
      'heartRateHigh': 140,
      'feelLow': 2,
      'feelHigh': 3,
    },
    {
      'role': 'main',
      'minutes': 31,
      'wattsLow': 220,
      'wattsHigh': 235,
      'heartRateLow': 152,
      'heartRateHigh': 160,
      'feelLow': 5,
      'feelHigh': 6,
    },
    {
      'role': 'cooldown',
      'minutes': 10,
      'wattsLow': 140,
      'wattsHigh': 175,
      'heartRateLow': 115,
      'heartRateHigh': 140,
      'feelLow': 2,
      'feelHigh': 2,
    },
  ],
  'notes': [
    {
      'code': 'set_ftp',
      'english': 'Set your FTP for watt targets',
      'italian': 'Imposta il tuo FTP per gli obiettivi in watt',
    },
  ],
  'heartRateEstimated': false,
  'result': result,
};

/// What a done session's ride did, as GET /training/week carries it.
/// One day a session can move to, as the move sheet reads it.
Map<String, Object?> moveDayJson(
  String localDate, {
  bool allowed = true,
  String? reason,
}) => {'localDate': localDate, 'allowed': allowed, 'reason': reason};

Map<String, Object?> sessionResultJson({
  int score = 92,
  int plannedMinutes = 60,
  double doneMinutes = 60,
  double plannedEffort = 57.8,
  double? doneEffort = 56.2,
  String signal = 'power',
  int target = 228,
  int? average = 224,
}) => {
  'score': score,
  'plannedMinutes': plannedMinutes,
  'doneMinutes': doneMinutes,
  'plannedEffort': plannedEffort,
  'doneEffort': doneEffort,
  'mainSetShare': 0.75,
  'mainSet': {'signal': signal, 'target': target, 'average': average},
};

/// One personal power record as the ride detail receives it.
Map<String, Object?> powerRecordJson(int durationS, int watts, String kind) => {
  'durationS': durationS,
  'watts': watts,
  'kind': kind,
};

/// One training zone as the ride detail receives it.
Map<String, Object?> zoneJson(int zone, int from, int? to, double seconds) => {
  'zone': zone,
  'from': from,
  'to': to,
  'seconds': seconds,
};

/// One lap as the ride detail receives it.
Map<String, Object?> lapJson(
  int index, {
  double startS = 0,
  double endS = 600,
  double? movingS = 600,
  double distanceM = 5000,
  double? avgSpeedMs = 8,
  int? avgPowerW = 200,
}) => {
  'index': index,
  'startS': startS,
  'endS': endS,
  'durationS': endS - startS,
  'movingS': movingS ?? endS - startS,
  'distanceM': distanceM,
  'avgSpeedMs': avgSpeedMs,
  'maxSpeedMs': avgSpeedMs,
  'avgPowerW': avgPowerW,
  'maxPowerW': avgPowerW,
  'avgHeartRate': 150,
  'maxHeartRate': 160,
  'avgCadence': 90,
  'elevationGainM': 10.0,
};

/// What GET /analytics/training answers by default: a little load on three days.
Map<String, Object?> trainingJson({
  int days = 90,
  double tss = 240,
  double trimp = 180,
  int rides = 3,
  double distanceM = 80000,
  int heartRateLoadRides = 0,
  double? monotony,
  double? strain,
  double? strainUsual,
  bool monotonous = false,
  bool heavyWeek = false,
}) => {
  'dayCount': days,
  'from': '2026-08-07',
  'to': '2026-11-04',
  'rides': rides,
  'distanceM': distanceM,
  'movingS': 10800.0,
  'elevationGainM': 600.0,
  'tss': tss,
  'trimp': trimp,
  'intensity': null,
  'intensityWeeks': const <Object?>[],
  'efficiency': const <Object?>[],
  'heartRateLoadRides': heartRateLoadRides,
  'monotony': monotony,
  'strain': strain,
  'strainUsual': strainUsual,
  'monotonous': monotonous,
  'heavyWeek': heavyWeek,
  'monotonyFrom': monotony == null ? null : '2026-10-29',
  'monotonyTo': monotony == null ? null : '2026-11-04',
  'days': [
    for (var i = 0; i < 3; i++)
      {
        'date': '2026-11-0${2 + i}',
        'rides': i == 2 ? 1 : 0,
        'distanceM': i == 2 ? distanceM : 0.0,
        'movingS': i == 2 ? 3600.0 : 0.0,
        'elevationGainM': i == 2 ? 200.0 : 0.0,
        'tss': i == 2 ? 60.0 : 0.0,
        'trimp': i == 2 ? 45.0 : 0.0,
        'load': i == 2 ? 60.0 : 0.0,
        'fitness': 40.0 + i,
        'fatigue': 30.0 + i,
        'form': 10.0,
      },
  ],
};

/// What GET /analytics/rider-card answers by default: a rider with power, two heart rates and no event.
Map<String, Object?> riderCardJson({
  int? ftpW = 250,
  double? weightKg = 70,
  double? wattsPerKg = 3.6,
  int? criticalPowerW = 250,
  int? wPrimeJ = 20000,
  int? peakPowerW = 900,
  int? maxHeartRate = 187,
  int? thresholdHeartRate = 165,
  double? fitness = 42,
  double? fatigue = 34,
  double? form = 8,
  List<Map<String, Object?>> bests = const [],
  Map<String, Object?>? nextEvent,
}) => {
  'ftpW': ftpW,
  'weightKg': weightKg,
  'wattsPerKg': wattsPerKg,
  'ftpSource': ftpW == null ? null : 'manual',
  'ftpSetAt': ftpW == null ? null : '2026-11-01T09:00:00Z',
  'ftpRideId': null,
  'ftpRideDate': null,
  'criticalPowerW': criticalPowerW,
  'wPrimeJ': wPrimeJ,
  'peakPowerW': peakPowerW,
  'bests': bests.isEmpty
      ? [
          for (final (seconds, watts) in [
            (5, 900),
            (60, 450),
            (300, 317),
            (1200, 267),
          ])
            {'seconds': seconds, 'watts': watts, 'rideId': null, 'date': null},
        ]
      : bests,
  'maxHeartRate': maxHeartRate,
  'maxHeartRateSource': maxHeartRate == null ? null : 'estimate',
  'maxHeartRateSetAt': null,
  'maxHeartRateRideId': null,
  'maxHeartRateRideDate': null,
  'thresholdHeartRate': thresholdHeartRate,
  'thresholdHeartRateSource': thresholdHeartRate == null ? null : 'manual',
  'thresholdHeartRateSetAt': thresholdHeartRate == null
      ? null
      : '2026-11-01T09:00:00Z',
  'thresholdHeartRateRideId': null,
  'thresholdHeartRateRideDate': null,
  'efficiency': const <Object?>[],
  'rides': 12,
  'distanceM': 850000.0,
  'movingS': 123600.0,
  'elevationGainM': 7200.0,
  'fitness': fitness,
  'fatigue': fatigue,
  'form': form,
  'nextEvent': nextEvent,
};

/// Starts the app the way main.dart does, with the session restored first.
Future<void> startApp(
  WidgetTester tester,
  Session session, {
  FilePicker? pickFile,
  SsoStarter? startSso,
  ThemeChoiceStore? themeChoiceStore,
  LinkOpener? openLink,
  Future<void> Function()? onChangeServer,
  LocationService? locationService,
  HomeLocationStore? homeLocationStore,
  SoloHintStore? soloHintStore,
  List<Override> overrides = const [],
  ValueChanged<GoRouter>? onRouter,
  bool settle = true,
}) async {
  await tester.runAsync(session.restore);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWith((ref) => session),
        locationServiceProvider.overrideWithValue(
          locationService ?? FakeLocationService(),
        ),
        homeLocationStoreProvider.overrideWithValue(
          homeLocationStore ?? MemoryHomeLocationStore(),
        ),
        soloHintStoreProvider.overrideWithValue(
          soloHintStore ?? MemorySoloHintStore(),
        ),
        filePickerProvider.overrideWithValue(pickFile ?? () async => null),
        importFilePickerProvider.overrideWithValue(
          pickFile ?? () async => null,
        ),
        ridePollIntervalProvider.overrideWithValue(
          const Duration(milliseconds: 10),
        ),
        importPollIntervalProvider.overrideWithValue(
          const Duration(milliseconds: 10),
        ),
        themeChoiceStoreProvider.overrideWithValue(
          themeChoiceStore ?? MemoryThemeStore(),
        ),
        ssoStarterProvider.overrideWithValue(startSso ?? () async {}),
        linkOpenerProvider.overrideWithValue(openLink ?? (_) async {}),
        changeServerProvider.overrideWithValue(onChangeServer),
        ...overrides,
      ],
      child: VelomineApp(onRouter: onRouter),
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// A skeleton pulses without end, which `pumpAndSettle` never outwaits: these tests ask for reduced motion.
void stillSkeletons(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// The container behind the app a test started, for reading providers.
ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(VelomineApp)),
  listen: false,
);

/// Goes to [path] in the running app, as a link or a pushed screen would: Bikes and Record are no
/// longer tabs, so a test reaches them by their address.
Future<void> goTo(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(HomeShell))).go(path);
  await tester.pumpAndSettle();
}

/// One day of a coach's read of an athlete's plan: the session, how it went and the minutes ridden.
Map<String, Object?> coachPlanSessionJson(
  DateTime date, {
  int minutes = 75,
  String state = 'planned',
  String? skipReason,
  int? riddenMinutes,
  String englishName = 'Strong and steady',
  String italianName = 'Forte e costante',
}) => {
  'localDate': fakeDay(date),
  'englishName': englishName,
  'italianName': italianName,
  'minutes': minutes,
  'state': state,
  'skipReason': skipReason,
  'riddenMinutes': riddenMinutes,
};

/// A week as GET /clubs/{clubId}/athletes/{userId}/plan answers it.
Map<String, Object?> coachPlanJson({
  required DateTime start,
  List<Map<String, Object?>> sessions = const [],
  String goal = 'fitter',
  int hoursPerWeek = 6,
}) => {
  'goal': goal,
  'hoursPerWeek': hoursPerWeek,
  'start': fakeDay(start),
  'end': fakeDay(start.add(const Duration(days: 6))),
  'sessions': sessions,
};

/// A day as the server sends a date-only value: "2026-11-27".
String fakeDay(DateTime date) => date.toIso8601String().substring(0, 10);

/// A week as GET /training/week answers it, with [sessions] on their own days.
Map<String, Object?> trainingWeekJson({
  required DateTime start,
  List<Map<String, Object?>> sessions = const [],
  String? noteCode,
  bool lighter = false,
  int skipsThisWeek = 0,
}) => {
  'start': fakeDay(start),
  'skipsThisWeek': skipsThisWeek,
  'end': fakeDay(start.add(const Duration(days: 6))),
  'plannedLoad': 0.0,
  'isLighterWeek': lighter,
  'note': noteCode == null
      ? null
      : {
          'code': noteCode,
          'english': noteCode == 'easy_week'
              ? 'Easy week: your body gets stronger while it rests.'
              : 'It gets more personal as your activities come in.',
          'italian': noteCode == 'easy_week'
              ? 'Settimana facile: il corpo si rafforza mentre riposa.'
              : 'Diventa più personale man mano che arrivano i tuoi giri.',
        },
  'sessions': sessions,
};

/// A session as GET /training/week answers it.
Map<String, Object?> trainingSessionJson({
  required DateTime date,
  String id = 'session-1',
  int minutes = 75,
  String state = 'planned',
  String recipe = 'R05',
  String technicalName = 'Sweet spot',
  String englishName = 'Strong and steady 3×10',
  String italianName = 'Forte e costante 3×10',
  String englishLine = 'Long efforts just below your limit.',
  String italianLine = 'Sforzi lunghi appena sotto il limite.',
  List<Map<String, Object?>> blocks = const [],
  List<Map<String, Object?>> notes = const [],
  bool heartRateEstimated = false,
  String? rideId,
  String? skipReason,
  List<Map<String, Object?>> move = const [],
  String? easyReason,
  DateTime? easyMovedTo,
  bool canMakeEasy = false,
  DateTime? movedFrom,
}) => {
  'id': id,
  'localDate': fakeDay(date),
  'minutes': minutes,
  'state': state,
  'skipReason': skipReason,
  'rideId': rideId,
  'recipe': recipe,
  'technicalName': technicalName,
  'englishName': englishName,
  'italianName': italianName,
  'englishLine': englishLine,
  'italianLine': italianLine,
  'blocks': blocks,
  'notes': notes,
  'heartRateEstimated': heartRateEstimated,
  'move': move,
  'easyReason': easyReason,
  'easyMovedTo': easyMovedTo == null ? null : fakeDay(easyMovedTo),
  'canMakeEasy': canMakeEasy,
  'movedFrom': movedFrom == null ? null : fakeDay(movedFrom),
};

/// One block of a session: its part, its minutes and the ranges of its three targets.
Map<String, Object?> trainingBlockJson({
  String role = 'main',
  int minutes = 40,
  int? wattsLow = 220,
  int? wattsHigh = 235,
  int? heartRateLow = 152,
  int? heartRateHigh = 160,
  int feelLow = 5,
  int feelHigh = 6,
}) => {
  'role': role,
  'minutes': minutes,
  'wattsLow': wattsLow,
  'wattsHigh': wattsHigh,
  'heartRateLow': heartRateLow,
  'heartRateHigh': heartRateHigh,
  'feelLow': feelLow,
  'feelHigh': feelHigh,
};

/// A line under a session's targets, as the server sends it in both languages.
Map<String, Object?> trainingNoteJson(String code) => {
  'code': code,
  'english': switch (code) {
    'add_power_meter' => 'Add a power meter for watt targets',
    'set_ftp' => 'Set your FTP for watt targets',
    _ => 'Heart rate lags here: go by watts and feel',
  },
  'italian': switch (code) {
    'add_power_meter' =>
      'Aggiungi un misuratore di potenza per gli obiettivi in watt',
    'set_ftp' => 'Imposta il tuo FTP per gli obiettivi in watt',
    _ => 'Qui la frequenza cardiaca arriva in ritardo: segui watt e sensazioni',
  },
};

/// The Monday of the week [today] falls in, for a plan whose week starts on Monday.
DateTime weekStart(DateTime today) =>
    DateTime(today.year, today.month, today.day - (today.weekday - 1));

/// Opens Profile: the account button in the header or rail, or the Profile row of the sidebar.
Future<void> openAccountMenu(WidgetTester tester) async {
  final button = find.byKey(const Key('account-menu'));
  await tester.tap(
    button.evaluate().isNotEmpty
        ? button
        : find.byKey(const Key('sidebar-profile')),
  );
  await tester.pumpAndSettle();
}

/// Opens Profile from the account button and, for `admin` or `sign-out`, picks that entry of Profile's `⋯`.
Future<void> openAccount(WidgetTester tester, String item) async {
  if (find.byType(ProfileScreen).evaluate().isEmpty) {
    await openAccountMenu(tester);
  }
  if (item == 'profile') return;
  await tester.tap(find.byKey(const Key('profile-actions')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('account-$item')));
  await tester.pumpAndSettle();
}

class FakeLocationService implements LocationService {
  FakeLocationService([this.position]);

  GeoPoint? position;

  @override
  Future<GeoPoint?> current() async => position;
}

class MemoryHomeLocationStore implements HomeLocationStore {
  GeoPoint? value;

  @override
  Future<GeoPoint?> read(String account) async => value;

  @override
  Future<void> write(String account, GeoPoint position) async =>
      value = position;

  @override
  Future<void> clear(String account) async => value = null;
}

class MemorySoloHintStore implements SoloHintStore {
  bool value = false;

  @override
  Future<bool> read() async => value;

  @override
  Future<void> write() async => value = true;
}

/// Keeps the refresh token in memory instead of the platform's secure storage.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> readRefreshToken() async => token;

  @override
  Future<void> writeRefreshToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Keeps the theme choice in memory instead of the device's preferences.
class MemoryThemeStore implements ThemeChoiceStore {
  MemoryThemeStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
}

/// Keeps the language choice in memory instead of the device's preferences.
Future<XFile?> fakeRideFile() async => XFile.fromData(
  Uint8List.fromList(utf8.encode('<gpx/>')),
  name: 'morning.gpx',
);

/// A ride's samples as the server sends them: one array per signal, null for a signal the ride does not have.
/// 60 samples a second apart, riding north at 10 m/s, climbing half a metre a second.
Map<String, Object?> streamsJson({
  bool position = true,
  bool cadence = false,
  bool speed = true,
  bool heartRate = true,
  bool power = true,
  bool estimatedPower = false,
  List<int>? wPrimeBalance,
}) {
  const n = 60;
  List<T> each<T>(T Function(int i) f) => [for (var i = 0; i < n; i++) f(i)];
  return {
    'time': each((i) => i * 1.0),
    'latitude': position ? each((i) => 46 + i * 10 / 111195) : null,
    'longitude': position ? each((_) => 11.0) : null,
    'altitude': each((i) => 300 + i * 0.5),
    'speed': speed ? each((_) => 10.0) : null,
    'distance': each((i) => i * 10.0),
    'heartRate': heartRate ? each((i) => 140 + i ~/ 6) : null,
    'power': power ? each((i) => i.isEven ? 180 : 220) : null,
    'estimatedPower': estimatedPower ? each((i) => 140 + i ~/ 10) : null,
    'cadence': cadence ? each((_) => 90) : null,
    'temperature': null,
    'wPrimeBalanceJ': wPrimeBalance,
  };
}

/// A stand-in for the native AppAuth plugin, so tests never touch a platform channel.
class FakeAppSso implements AppSso {
  FakeAppSso([this.result = const AppSsoResult.failed()]);

  AppSsoResult result;
  AppSsoConfig? lastConfig;
  int calls = 0;

  @override
  Future<AppSsoResult> signIn(AppSsoConfig config) async {
    calls++;
    lastConfig = config;
    return result;
  }
}

/// The club's route library, its ride calendar and the private calendar address.
extension LibraryApi on FakeServer {
  http.Response? _library(
    http.Request request,
    String path,
    FakeAccount? caller,
    http.Response Function(Object?, [int]) json,
  ) {
    final role = caller == null ? null : clubRoles[caller.email];
    final planned = RegExp(
      r'^/api/v1/club/rides/([^/]+)(?:/(cancel|participation))?$',
    ).firstMatch(path);
    final oneRoute = RegExp(
      r'^/api/v1/routes/([^/]+)(?:/(share|gpx-link|audience|report|hide))?$',
    ).firstMatch(path);
    final draft = RegExp(r'^/api/v1/rides/([^/]+)/route-draft$')
        .firstMatch(path);

    if (draft != null && request.method == 'GET') {
      return json(_draftJson());
    }
    if (path == '/api/v1/routes' && request.method == 'GET') {
      final surface = request.url.queryParameters['surface'];
      final sort = request.url.queryParameters['sort'];
      final found = routeLibrary
          .where((r) => r['shared'] == true)
          .where((r) => surface == null || r['surface'] == surface)
          .toList();
      if (sort == 'shortest') {
        found.sort(
          (a, b) =>
              (a['distanceM']! as double).compareTo(b['distanceM']! as double),
        );
      } else if (sort == 'longest') {
        found.sort(
          (a, b) =>
              (b['distanceM']! as double).compareTo(a['distanceM']! as double),
        );
      }
      return json({
        'routes': [for (final r in found) _routeSummary(r, caller!)],
      });
    }
    if (path == '/api/v1/routes/mine' && request.method == 'GET') {
      if (caller == null) return http.Response('', 401);
      return json({
        'routes': [
          for (final r in routeLibrary)
            if (r['ownerId'] == caller.id) _routeSummary(r, caller),
        ],
      });
    }
    if (path == '/api/v1/routes/intents' && request.method == 'POST') {
      final text =
          (jsonDecode(request.body) as Map<String, Object?>)['text']! as String;
      routeIntentTexts.add(text);
      // A few of the words the server's list knows, enough for the app's behaviour: the server's own tests do the reading.
      const words = {
        'steep': 'steep',
        'sweat': 'hard',
        'hard': 'hard',
        'easy': 'easy',
        'flat': 'flat',
        'loop': 'loop',
      };
      final intents = <String>{
        for (final entry in words.entries)
          if (text.contains(entry.key) && !text.contains('scenic ${entry.key}'))
            entry.value,
      }.toList();
      return json({
        'mode': 'words',
        'intents': intents,
        'conflicts': [
          if (intents.contains('easy') && intents.contains('hard'))
            {'a': 'easy', 'b': 'hard'},
        ],
        'unusable': [if (text.contains('scenic')) 'scenic'],
      });
    }
    if (path == '/api/v1/routes/search' && request.method == 'GET') {
      final q = request.url.queryParameters;
      routeSearches.add(Map.of(q));
      double num_(String k) => double.parse(q[k]!);
      final south = num_('minLatitude');
      final north = num_('maxLatitude');
      final west = num_('minLongitude');
      final east = num_('maxLongitude');
      final centreLat = (south + north) / 2;
      final centreLon = (west + east) / 2;
      final found = [
        for (final r in routeLibrary)
          if ((r['shared'] == true || r['ownerId'] == caller!.id) &&
              r['hiddenBy'] == null &&
              (r['latitude']! as List)[0] >= south &&
              (r['latitude']! as List)[0] <= north &&
              (r['longitude']! as List)[0] >= west &&
              (r['longitude']! as List)[0] <= east &&
              (q['surface'] == null || r['surface'] == q['surface']) &&
              (q['maxDistanceM'] == null ||
                  (r['distanceM']! as double) <= num_('maxDistanceM')) &&
              (q['easy'] != 'true' || r['isEasy'] == true) &&
              (q['maxTimeS'] == null ||
                  (r['estimatedTimeS'] != null &&
                      (r['estimatedTimeS']! as double) <= num_('maxTimeS'))))
            r,
      ];
      double away(Map<String, Object?> r) =>
          ((r['latitude']! as List)[0] - centreLat).abs() +
          ((r['longitude']! as List)[0] - centreLon).abs();
      found.sort((a, b) => away(a).compareTo(away(b)));
      return json({
        'routes': [
          for (final r in found.take(50))
            {
              'id': r['id'],
              'name': r['name'],
              'surface': r['surface'],
              'distanceM': r['distanceM'],
              'climbingM': r['climbingM'],
              'ownerName': r['ownerName'],
              'isMine': r['ownerId'] == caller!.id,
              'audience': r['audience'] ?? 'club',
              'startLatitude': (r['latitude']! as List)[0],
              'startLongitude': (r['longitude']! as List)[0],
              'latitude': r['latitude'],
              'longitude': r['longitude'],
              'estimatedTimeS': r['estimatedTimeS'],
              'effortWatts': 122,
              'isReferenceEstimate': r['reference'] ?? true,
              'isEasy': r['isEasy'],
            },
        ],
        'hasMore': found.length > 50,
      });
    }
    if (path == '/api/v1/routes/reports' && request.method == 'GET') {
      // A club's owner or the server's admin: the fake shows them every route that was reported or hidden.
      final moderator =
          role == 'owner' || (caller?.roles.contains('admin') ?? false);
      return json({
        'routes': [
          if (moderator)
            for (final r in routeLibrary)
              if ((routeReports[r['id']] ?? const []).isNotEmpty ||
                  r['hiddenBy'] != null)
                {
                  'routeId': r['id'],
                  'name': r['name'],
                  'ownerName': r['ownerName'],
                  'audience': r['audience'] ?? 'club',
                  'hiddenBy': r['hiddenBy'],
                  'reportCount': (routeReports[r['id']] ?? const []).length,
                  'reasons': routeReports[r['id']] ?? const <String>[],
                },
        ],
      });
    }
    if (path == '/api/v1/routes' && request.method == 'POST') {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final audience = (body['audience'] as String?) ?? 'only_me';
      // The club audience needs a club.
      if (audience == 'club' && role == null) return http.Response('', 400);
      final line = body['rideId'] != null
          ? _draftJson()
          : <String, Object?>{
              'latitude': body['latitude'],
              'longitude': body['longitude'],
              'elevation': body['elevation'],
            };
      final route = <String, Object?>{
        'id': 'route-${routeLibrary.length + 1}',
        'name': (body['name']! as String).trim(),
        'description': body['description'],
        'surface': body['surface'],
        'distanceM': 1100.0,
        'climbingM': line['elevation'] == null ? null : 40.0,
        'ownerId': caller!.id,
        'ownerName': caller.name,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'shared': audience != 'only_me',
        'audience': audience,
        'latitude': line['latitude'],
        'longitude': line['longitude'],
        'elevation': line['elevation'],
      };
      routeLibrary.insert(0, route);
      return json(_routeDetail(route, caller), 201);
    }
    if (oneRoute != null) {
      final route = routeLibrary
          .where((r) => r['id'] == oneRoute.group(1))
          .firstOrNull;
      if (route == null) return http.Response('', 404);
      if (oneRoute.group(2) == 'audience' && request.method == 'PUT') {
        if (route['ownerId'] != caller!.id) return http.Response('', 403);
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final audience = body['audience']! as String;
        if (audience == 'club' && role == null) return http.Response('', 400);
        route['audience'] = audience;
        route['shared'] = audience != 'only_me';
        return json(_routeSummary(route, caller));
      }
      if (oneRoute.group(2) == 'report' && request.method == 'POST') {
        final body = jsonDecode(request.body) as Map<String, Object?>;
        (routeReports[route['id']] ??= []).add(body['reason']! as String);
        return http.Response('', 204);
      }
      if (oneRoute.group(2) == 'hide') {
        route['hiddenBy'] = request.method == 'POST'
            ? (route['audience'] == 'everyone' ? 'server' : 'club')
            : null;
        return http.Response('', 204);
      }
      if (request.method == 'GET' && oneRoute.group(2) == null) {
        return json(_routeDetail(route, caller!));
      }
      if (request.method == 'PUT' && oneRoute.group(2) == null) {
        if (route['ownerId'] != caller!.id) return http.Response('', 403);
        final body = jsonDecode(request.body) as Map<String, Object?>;
        route['name'] = body['name'];
        route['description'] = body['description'];
        route['surface'] = body['surface'];
        return json(_routeSummary(route, caller));
      }
      if (request.method == 'DELETE' && oneRoute.group(2) == null) {
        if (route['ownerId'] != caller!.id) return http.Response('', 403);
        routeLibrary.remove(route);
        return http.Response('', 204);
      }
      if (oneRoute.group(2) == 'share') {
        // Only the owner puts it back; the club's owner may take anyone's out of the library.
        if (route['ownerId'] != caller!.id &&
            (request.method == 'POST' || role != 'owner')) {
          return http.Response('', 403);
        }
        route['shared'] = request.method == 'POST';
        route['audience'] = request.method == 'POST' ? 'club' : 'only_me';
        if (request.method == 'DELETE') return http.Response('', 204);
        return json(_routeSummary(route, caller));
      }
      if (oneRoute.group(2) == 'gpx-link' && request.method == 'POST') {
        return json({
          'path': '/api/v1/routes/downloads/fake',
          'expiresAt': DateTime.now()
              .add(const Duration(minutes: 2))
              .toUtc()
              .toIso8601String(),
        });
      }
    }
    if (path == '/api/v1/routes/gpx-draft' && request.method == 'POST') {
      return json(_draftJson(name: 'valley'));
    }

    if (path == '/api/v1/club/rides' && request.method == 'GET') {
      if (role == null) return http.Response('', 404);
      final now = DateTime.now();
      final upcoming = clubRides
          .where((r) => DateTime.parse(r['startsAt']! as String).isAfter(now))
          .toList();
      final past = clubRides
          .where((r) => !DateTime.parse(r['startsAt']! as String).isAfter(now))
          .toList();
      return json({
        'upcoming': [for (final r in upcoming) _rideSummary(r, caller!)],
        'past': [for (final r in past) _rideSummary(r, caller!)],
      });
    }
    if (path == '/api/v1/club/rides' && request.method == 'POST') {
      if (role != 'owner' && role != 'coach') return http.Response('', 403);
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final ride = <String, Object?>{
        'id': 'ride-plan-${clubRides.length + 1}',
        ...body,
        'createdByName': caller!.name,
        'cancelledAt': null,
      };
      clubRides.insert(0, ride);
      return json(_rideDetail(ride, caller), 201);
    }
    if (planned != null) {
      final ride = clubRides
          .where((r) => r['id'] == planned.group(1))
          .firstOrNull;
      if (ride == null || role == null) return http.Response('', 404);
      final action = planned.group(2);
      if (action == 'cancel' && request.method == 'POST') {
        if (role != 'owner' && role != 'coach') return http.Response('', 403);
        ride['cancelledAt'] = DateTime.now().toUtc().toIso8601String();
        return json(_rideDetail(ride, caller!));
      }
      if (action == 'participation') {
        final signUps = rideSignUps.putIfAbsent(
          ride['id']! as String,
          () => [],
        );
        if (request.method == 'POST') {
          if (ride['cancelledAt'] != null) {
            return http.Response(
              '{"errors":{"generalErrors":["This activity is cancelled."]}}',
              409,
            );
          }
          final max = ride['maxRiders'] as int?;
          if (max != null &&
              signUps.length >= max &&
              !signUps.contains(caller!.id)) {
            return http.Response(
              '{"errors":{"generalErrors":["This activity is full."]}}',
              409,
            );
          }
          if (!signUps.contains(caller!.id)) signUps.add(caller.id);
          return json(_rideDetail(ride, caller));
        }
        signUps.remove(caller!.id);
        return http.Response('', 204);
      }
      if (request.method == 'GET') return json(_rideDetail(ride, caller!));
      if (request.method == 'PUT') {
        if (role != 'owner' && role != 'coach') return http.Response('', 403);
        final body = jsonDecode(request.body) as Map<String, Object?>;
        ride.addAll(body);
        return json(_rideDetail(ride, caller!));
      }
    }

    if (path == '/api/v1/club/calendar-feed') {
      if (role == null) return http.Response('', 404);
      if (request.method == 'POST') {
        calendarAddress = 'http://server/api/v1/calendar/fake.ics';
        calendarAddressCreatedAt = DateTime.now().toUtc();
        return json({
          'url': calendarAddress,
          'createdAt': calendarAddressCreatedAt!.toIso8601String(),
        });
      }
      if (request.method == 'DELETE') {
        calendarAddress = null;
        calendarAddressCreatedAt = null;
        return http.Response('', 204);
      }
      return json({
        'active': calendarAddress != null,
        'createdAt': calendarAddressCreatedAt?.toIso8601String(),
      });
    }
    return null;
  }

  static const _draftLatitude = [46.0, 46.001, 46.002, 46.003, 46.004];
  static const _draftLongitude = [11.0, 11.0002, 11.0004, 11.0006, 11.0008];
  static const _draftElevation = [300.0, 320.0, 340.0, 320.0, 300.0];

  Map<String, Object?> _draftJson({String? name}) => {
    'name': name ?? 'morning',
    'latitude': _draftLatitude,
    'longitude': _draftLongitude,
    'elevation': _draftElevation,
    'distanceM': 1100.0,
    'climbingM': 40.0,
  };

  Map<String, Object?> _routeSummary(
    Map<String, Object?> r,
    FakeAccount caller,
  ) => {
    'id': r['id'],
    'name': r['name'],
    'description': r['description'],
    'surface': r['surface'],
    'distanceM': r['distanceM'],
    'climbingM': r['climbingM'],
    'ownerId': r['ownerId'],
    'ownerName': r['ownerName'],
    'createdAt': r['createdAt'],
    'isMine': r['ownerId'] == caller.id,
    'isShared': r['shared'] == true,
    // A route a test seeds as shared is shared with the club; one that says nothing is only its owner's.
    'audience': r['audience'] ?? (r['shared'] == true ? 'club' : 'only_me'),
    'hiddenBy': r['hiddenBy'],
    // The list carries the line thinned to a preview, which is what a card's map draws.
    'latitude': r['latitude'],
    'longitude': r['longitude'],
  };

  Map<String, Object?> _routeDetail(
    Map<String, Object?> r,
    FakeAccount caller,
  ) => {
    ..._routeSummary(r, caller),
    'latitude': r['latitude'],
    'longitude': r['longitude'],
    'elevation': r['elevation'],
    'clubRideCount': r['clubRideCount'] ?? 0,
    'estimatedTimeS': r['estimatedTimeS'],
    'estimateEffortPercent': 65,
    'estimateRiderKg': 75,
    'isLoop': r['isLoop'],
  };

  Map<String, Object?> _rideSummary(
    Map<String, Object?> r,
    FakeAccount caller,
  ) {
    final signUps = rideSignUps[r['id']] ?? const <String>[];
    final route = routeLibrary
        .where((x) => x['id'] == r['routeId'])
        .firstOrNull;
    final max = r['maxRiders'] as int?;
    final startsAt = DateTime.parse(r['startsAt']! as String);
    return {
      'id': r['id'],
      'title': r['title'],
      'startsAt': startsAt.toUtc().toIso8601String(),
      'endsAt': startsAt
          .toUtc()
          .add(const Duration(hours: 2))
          .toIso8601String(),
      'utcOffsetMinutes': r['utcOffsetMinutes'] ?? 60,
      'meetingName': r['meetingName'],
      'pace': r['pace'] ?? 'steady',
      'noDrop': r['noDrop'] == true,
      'routeId': route?['id'],
      'routeName': route == null ? null : route['name'],
      'routeDistanceM': route?['distanceM'],
      'signUpCount': signUps.length,
      'maxRiders': max,
      'isFull': max != null && signUps.length >= max,
      'isSignedUp': signUps.contains(caller.id),
      'isCancelled': r['cancelledAt'] != null,
      'createdByName': r['createdByName'],
    };
  }

  Map<String, Object?> _rideDetail(Map<String, Object?> r, FakeAccount caller) {
    final signUps = rideSignUps[r['id']] ?? const <String>[];
    final role = clubRoles[caller.email];
    return {
      'ride': _rideSummary(r, caller),
      'meetingLatitude': r['latitude'],
      'meetingLongitude': r['longitude'],
      'notes': r['notes'],
      'canPlan': role == 'owner' || role == 'coach',
      'participants': [
        for (final id in signUps)
          if (accounts.values.where((a) => a.id == id).firstOrNull
              case final member?)
            {'userId': member.id, 'displayName': member.name},
      ],
    };
  }
}
