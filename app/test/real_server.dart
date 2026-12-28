import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:testcontainers_core/testcontainers_core.dart';
import 'package:velomine/core/session.dart';
import 'package:velomine/core/session_auth.dart';
import 'package:velomine/core/telemetry.dart';
import 'package:velomine/core/telemetry_http_client.dart';
import 'package:velomine/core/token_store.dart';
import 'package:velomine/core/app_sso.dart';
import 'package:velomine_api/api.dart';

import 'fake_telemetry.dart';

/// The server image the app tests run against. `just test-app` builds it from the working tree; CI builds it in the
/// job before the tests.
final serverImage =
    Platform.environment['VELOMINE_TEST_SERVER_IMAGE'] ??
    'velomine-server:test';

/// The admin the server creates on its first start, as in compose.yml.
const adminEmail = 'admin@velomine.local';
const adminPassword = 'Velomine-dev-1';

/// The password every test account gets unless a test says otherwise.
const testPassword = 'Rider-pass-123';

/// The real HTTP client the app uses in a test, with the only things a real server cannot do on command: fail, be
/// unreachable or answer late. Everything else is the server's own answer.
///
/// A widget test runs on a fake clock, and real sockets only make progress while the test yields to the real event
/// loop ([settle], `tester.runAsync`). The request is sent from the root zone so its sockets and timers are real, and
/// [idle] tells [settle] when every answer is in.
class ServerClient extends http.BaseClient {
  ServerClient(this._inner);

  final http.Client _inner;

  /// Every request, "METHOD /path", in order.
  final requests = <String>[];

  /// Every request's whole address, query included, in order.
  final sent = <Uri>[];

  /// Paths answered 500 with an empty body.
  final broken = <String>{};

  /// Path prefixes answered 500 with a problem body, so a test can fail one source of a page and leave the rest.
  final failing = <String>[];

  /// Paths answered 401, as an ended session.
  final unauthorized = <String>{};

  /// Every request throws, as with no network.
  bool unreachable = false;

  final _gates = <String, List<Completer<void>>>{};
  int _inFlight = 0;
  Completer<void>? _idle;

  /// Requests sent and not yet answered.
  int get inFlight => _inFlight;

  /// Completes, in real time, once every request sent so far is answered.
  Future<void> get idle =>
      _inFlight == 0 ? Future.value() : (_idle ??= Completer()).future;

  /// Holds the next request to [path] until the returned completer completes. A [path] ending in `/` holds the next
  /// request to any address under it, for an id the test cannot know beforehand.
  Completer<void> delayNext(String path) {
    final gate = Completer<void>();
    (_gates[path] ??= []).add(gate);
    return gate;
  }

  /// Forgets every request and failure; called between tests.
  void reset() {
    requests.clear();
    sent.clear();
    broken.clear();
    failing.clear();
    unauthorized.clear();
    unreachable = false;
    _gates.clear();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final path = request.url.path;
    requests.add('${request.method} $path');
    sent.add(request.url);
    if (unreachable) {
      throw http.ClientException('The server is unreachable.', request.url);
    }
    if (unauthorized.contains(path)) return _answer(request, 401, '');
    if (broken.contains(path)) return _answer(request, 500, '');
    if (failing.any(path.startsWith)) {
      return _answer(request, 500, '{"title":"Failed."}');
    }
    final gates = _gates.entries
        .where(
          (g) =>
              g.value.isNotEmpty &&
              (g.key == path || g.key.endsWith('/') && path.startsWith(g.key)),
        )
        .firstOrNull;
    if (gates != null) await gates.value.removeAt(0).future;
    // A streamed body (a picked file) is read where the app made it: the test's zone, which the pumps drive.
    // Finalizing also writes a multipart request's content type, so the headers are copied after it.
    final bytes = await request.finalize().toBytes();
    final buffered = http.Request(request.method, request.url)
      ..followRedirects = request.followRedirects
      ..maxRedirects = request.maxRedirects
      ..persistentConnection = request.persistentConnection
      ..bodyBytes = bytes
      ..headers.addAll(request.headers);
    // Counted in the root zone: the test's own zone only runs when it pumps, and [idle] is awaited between pumps.
    _inFlight++;
    final (response, body) = await Zone.root.run(() async {
      try {
        final response = await _inner.send(buffered);
        return (response, await response.stream.toBytes());
      } finally {
        if (--_inFlight == 0) {
          _idle?.complete();
          _idle = null;
        }
      }
    });
    return http.StreamedResponse(
      Stream.value(body),
      response.statusCode,
      contentLength: body.length,
      request: request,
      headers: response.headers,
      reasonPhrase: response.reasonPhrase,
    );
  }

  static http.StreamedResponse _answer(
    http.BaseRequest request,
    int status,
    String body,
  ) => http.StreamedResponse(
    Stream.value(utf8.encode(body)),
    status,
    request: request,
    headers: {'content-type': 'application/problem+json'},
  );
}

/// An account on the real server.
class TestAccount {
  TestAccount(this.id, this.email, this.password, this.name);

  final String id;
  final String email;
  final String password;
  final String name;

  /// The authenticator key once the account has a second factor; signing in then asks for its code.
  String? authenticatorKey;
}

/// The Velomine server image and its PostgreSQL, shared by every test file of a run and kept for the next run while
/// the image is the same. Nothing is emptied between tests: like members on one real server, each test makes its own
/// accounts and clubs ([add] gives every address a unique part) and sees only those.
class RealServer {
  RealServer._(this._docker, this._db, this.url, this._dex, this._keyFile);

  final DockerClient _docker;
  final String _db;

  /// The server's address, as the app is given it.
  final String url;

  /// Dex as this machine reaches it; the server reaches it as [_issuer].
  final String _dex;

  /// The supporter licence issuer's private key for this stack; the server holds the public half.
  final String _keyFile;

  /// What the app's session sends through.
  late final client = ServerClient(_realHttp());

  /// For setting up a test as the admin, outside the app; its requests are not in [ServerClient.requests].
  late final _setup = ServerClient(_realHttp());

  static RealServer? _current;

  /// The server [useRealServer] found for this file.
  static RealServer get current =>
      _current ?? (throw StateError('Call useRealServer() in main() first.'));

  /// The stack every test file shares. `VELOMINE_TEST_STACK` names another, so two working trees can run their tests
  /// at the same time without restarting each other's server.
  static final sharedStack =
      Platform.environment['VELOMINE_TEST_STACK'] ?? 'velomine-apptest';

  /// The stack of the files that change server-wide settings, which one file at a time has to itself.
  static final settingsStack = '$sharedStack-settings';

  /// The stack of a server whose operator turned auto training off (an environment variable, not a setting a test can
  /// change), so the files that need that share one server that never changes.
  static final autoOffStack = '$sharedStack-autooff';

  /// The hosted service (an environment variable too), which asks for its terms after sign-in.
  static final hostedStack = '$sharedStack-hosted';
  static const _postgres = 'pgvector/pgvector:1.0.0-pg17-bookworm';
  // The provider of the server tests and the development stack, from the same deploy/dex/config.yaml.
  static const _dexImage = 'ghcr.io/dexidp/dex:v2.46.1';
  static const _issuer = 'http://dex:5556/dex';

  /// Raised whenever the stack below changes, so a stack left running from before is started again.
  static const _stackVersion = '6';

  /// Finds the run's server, or starts it when there is none or its image changed. Test files run in parallel
  /// processes, so a lock file lets one of them start it while the others wait.
  static Future<RealServer> shared([String? stack]) async {
    final name = stack ?? sharedStack;
    // The containers outlive the process that started them, so the library's reaper must not remove them.
    testcontainersConfig.ryukDisabled = true;
    final lock = await File('${Directory.systemTemp.path}/$name.lock')
        .open(mode: FileMode.append);
    await lock.lock(FileLock.blockingExclusive);
    try {
      return await _findOrStart(DockerClient(), name);
    } finally {
      await lock.unlock();
      await lock.close();
    }
  }

  static Future<RealServer> _findOrStart(
    DockerClient docker,
    String name,
  ) async {
    final keyFile = '${Directory.systemTemp.path}/$name-supporter.pem';
    final image = await _imageId(serverImage);
    final running = await docker.containers(
      filters: {
        'name': ['^/$name-server\$'],
      },
    );
    final dexRunning = await docker.containers(
      filters: {
        'name': ['^/$name-dex\$'],
      },
    );
    if (running.isNotEmpty &&
        dexRunning.isNotEmpty &&
        File(keyFile).existsSync() &&
        (running.single['Labels'] as Map?)?['velomine.apptest'] ==
            _stackVersion &&
        running.single['ImageID'] == image) {
      final server = RealServer._(
        docker,
        '$name-db',
        await _url(docker, running.single['Id'] as String),
        await _dexUrl(docker, dexRunning.single['Id'] as String),
        keyFile,
      );
      if (await server._healthy()) return server;
    }

    // None, stopped, or from an older image: start them all again on an empty database.
    for (final container in ['$name-server', '$name-db', '$name-dex']) {
      try {
        await docker.removeContainer(container, force: true);
      } on Object {
        // It was not there.
      }
    }
    try {
      await docker.removeNetwork(name);
    } on Object {
      // It was not there.
    }
    // The library never pulls an image itself; the server image is built locally, never pulled.
    await docker.pullImage(_postgres);
    await docker.pullImage(_dexImage);
    await docker.createNetwork(name);
    // Only the issuer changes: the server reaches Dex by its name on the network.
    final dexConfig = (await File('../deploy/dex/config.yaml').readAsString())
        .replaceFirst(
          RegExp(r'^issuer: .*$', multiLine: true),
          'issuer: $_issuer',
        );
    final dex = await docker.createContainer(
      _dexImage,
      name: '$name-dex',
      network: name,
      networkAliases: ['dex'],
      ports: {5556: null},
      // The config holds bcrypt hashes with $ characters, so Dex must not expand variables in it.
      env: {'DEX_EXPAND_ENV': 'false', 'DEX_CONFIG': dexConfig},
      command: [
        'sh',
        '-c',
        'printf %s "\$DEX_CONFIG" > /tmp/config.yaml && exec dex serve /tmp/config.yaml',
      ],
    );
    await docker.startContainer(dex);
    await _tool('openssl', [
      'ecparam',
      '-name',
      'prime256v1',
      '-genkey',
      '-noout',
      '-out',
      keyFile,
    ]);
    final supporterPublicKey = base64.encode(
      await _tool('openssl', [
        'pkey',
        '-in',
        keyFile,
        '-pubout',
        '-outform',
        'DER',
      ]),
    );
    final db = await docker.createContainer(
      _postgres,
      name: '$name-db',
      network: name,
      networkAliases: ['postgres'],
      env: {
        'POSTGRES_DB': 'velomine',
        'POSTGRES_USER': 'velomine',
        'POSTGRES_PASSWORD': 'velomine-dev',
      },
      tmpfs: {'/var/lib/postgresql/data': ''},
      command: ['-c', 'fsync=off', '-c', 'full_page_writes=off'],
    );
    await docker.startContainer(db);
    // The server migrates on start and gives up if the database is not there yet.
    while ((await docker.execInContainer(db, [
          'pg_isready',
          '-U',
          'velomine',
          '-h',
          '127.0.0.1',
        ])).$1 !=
        0) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    final serverId = await docker.createContainer(
      serverImage,
      name: '$name-server',
      network: name,
      ports: {8080: null},
      env: {
        'CONNECTIONSTRINGS__VELOMINE': 'Host=postgres;Database=velomine;Username=velomine;Password=velomine-dev',
        'VELOMINE__ADMIN__EMAIL': adminEmail,
        'VELOMINE__ADMIN__PASSWORD': adminPassword,
        'VELOMINE__PUBLICURL': 'http://localhost:8080',
        'VELOMINE__BACKGROUND__ENABLED': 'true',
        // No embedder container: the route search reads wishes with its word list.
        'VELOMINE__ROUTES__INTENTS__MODEL__ENABLED': 'false',
        // Every test signs in from the same address and as many members as it likes.
        'VELOMINE__RATELIMITS__ANONYMOUSPERMINUTE': '1000000',
        'VELOMINE__RATELIMITS__ROUTESEARCHESPERMINUTE': '1000000',
        'VELOMINE__RATELIMITS__CLUBCREATIONSPERDAY': '1000000',
        'VELOMINE__RATELIMITS__IMPORTSPERDAY': '1000000',
        // The phone's single sign-on, against Dex.
        'VELOMINE__SSO__AUTHORITY': _issuer,
        'VELOMINE__SSO__APPCLIENTID': 'velomine-app',
        'VELOMINE__SSO__DISPLAYNAME': 'Dex (test)',
        'VELOMINE__SSO__ALLOWINSECUREHTTP': 'true',
        'VELOMINE__SUPPORTER__PUBLICKEY': supporterPublicKey,
        // Enough to offer the service: no test reaches Wahoo itself.
        'VELOMINE__CONNECTIONS__WAHOO__CLIENTID': 'velomine-test',
        'VELOMINE__CONNECTIONS__WAHOO__CLIENTSECRET': 'not-a-secret',
        if (name == autoOffStack) 'VELOMINE__TRAINING__AUTOENABLED': 'false',
        if (name == hostedStack) 'VELOMINE__ACCOUNTS__CLOUD': 'true',
      },
      labels: {'velomine.apptest': _stackVersion},
    );
    await docker.startContainer(serverId);
    final server = RealServer._(
      docker,
      '$name-db',
      await _url(docker, serverId),
      await _dexUrl(docker, dex),
      keyFile,
    );
    // It migrates, creates the admin and then answers /health.
    final watch = Stopwatch()..start();
    while (!await server._healthy()) {
      if (watch.elapsed > const Duration(minutes: 2)) {
        final (out, err) = await docker.logs(serverId);
        throw StateError(
          'The server did not start:\n${utf8.decode(out, allowMalformed: true)}'
          '${utf8.decode(err, allowMalformed: true)}',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    while (!await server._dexReady()) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    return server;
  }

  Future<bool> _dexReady() async {
    try {
      final response = await _realHttp()
          .get(Uri.parse('$_dex/.well-known/openid-configuration'))
          .timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } on Object {
      return false;
    }
  }

  static Future<List<int>> _tool(
    String tool,
    List<String> args, [
    List<int>? input,
  ]) async {
    final process = await Process.start(tool, args);
    if (input != null) process.stdin.add(input);
    await process.stdin.close();
    final out = process.stdout.expand((b) => b).toList();
    final err = process.stderr.transform(utf8.decoder).join();
    if (await process.exitCode != 0) {
      throw StateError('$tool failed: ${await err}');
    }
    return out;
  }

  static final _serials = Random();

  /// A supporter licence key signed as tools/supporter-key.cs signs one, with a serial no other test has used.
  Future<({String key, int serial})> supporterKey(
    String holder, {
    String type = 'rider',
  }) async {
    final serial = _serials.nextInt(1 << 30);
    final payload = utf8.encode(
      jsonEncode({'t': type, 'n': holder, 's': serial}),
    );
    final der = await _tool('openssl', [
      'dgst',
      '-sha256',
      '-sign',
      _keyFile,
    ], payload);
    // DER SEQUENCE { INTEGER r, INTEGER s } to the 64 bytes r ‖ s the server verifies.
    List<int> field(int at) {
      final value = der
          .sublist(at + 2, at + 2 + der[at + 1])
          .skipWhile((b) => b == 0)
          .toList();
      return [...List.filled(32 - value.length, 0), ...value];
    }

    final r = field(2);
    final sAt = 2 + 2 + der[3];
    String encode(List<int> bytes) =>
        base64Url.encode(bytes).replaceAll('=', '');
    return (
      key: '${encode(payload)}.${encode([...r, ...field(sAt)])}',
      serial: serial,
    );
  }

  /// The image's id, to tell whether the running server was built from it.
  static Future<String> _imageId(String image) async {
    final result = await Process.run('docker', [
      'image',
      'inspect',
      '--format',
      '{{.Id}}',
      image,
    ]);
    if (result.exitCode != 0) {
      throw StateError(
        'No image $image: build it with `just test-app` (${result.stderr})',
      );
    }
    return (result.stdout as String).trim();
  }

  static Future<String> _dexUrl(DockerClient docker, String id) async =>
      'http://${testcontainersConfig.tcHostOverride ?? '127.0.0.1'}:'
      '${await docker.port(id, 5556)}/dex';

  /// The server's port as published on this machine, which is where the test process is too.
  static Future<String> _url(DockerClient docker, String id) async =>
      'http://${testcontainersConfig.tcHostOverride ?? '127.0.0.1'}:'
      '${await docker.port(id, 8080)}';

  Future<bool> _healthy() async {
    final http = _realHttp();
    try {
      final response = await http
          .get(Uri.parse('$url/health'))
          .timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } on Object {
      return false;
    } finally {
      http.close();
    }
  }

  static http.Client _realHttp() =>
      IOClient(HttpOverrides.runWithHttpOverrides(HttpClient.new, _RealHttp()));

  /// Runs SQL in the database as the server's user and returns what psql printed. Only for what no endpoint can
  /// set up, such as a day in the past.
  Future<String> sql(String statement) async {
    final (code, out) = await _docker.execInContainer(_db, [
      'psql',
      '-U',
      'velomine',
      '-d',
      'velomine',
      '-v',
      'ON_ERROR_STOP=1',
      '-At',
      '-c',
      statement,
    ]);
    final text = utf8.decode(out, allowMalformed: true);
    if (code != 0) throw StateError('SQL failed ($code): $text');
    return text.trim();
  }

  static final _run = Random().nextInt(1 << 32).toRadixString(36);
  static var _accounts = 0;

  /// [email] with a part no other test of any run has, so the tests sharing this server never meet.
  static String unique(String email) {
    final at = email.indexOf('@');
    return '${email.substring(0, at)}+$_run-${_accounts++}${email.substring(at)}';
  }

  ApiClient _api([String? accessToken]) {
    final auth = HttpBearerAuth();
    if (accessToken != null) auth.accessToken = accessToken;
    return ApiClient(basePath: url, authentication: auth)..client = _setup;
  }

  String? _adminToken;
  DateTime? _adminSince;

  /// The admin's API; the token is kept for a few minutes, well inside its lifetime.
  Future<ApiClient> admin() async {
    if (_adminSince == null ||
        DateTime.now().difference(_adminSince!) > const Duration(minutes: 5)) {
      _adminToken = (await AccountsApi(_api()).login(
        LoginRequest(email: adminEmail, password: adminPassword),
      ))!.accessToken;
      _adminSince = DateTime.now();
    }
    return _api(_adminToken);
  }

  /// Signs [account] in and returns its tokens.
  Future<TokenResponse> login(TestAccount account) async =>
      (await AccountsApi(_api()).login(
        LoginRequest(
          email: account.email,
          password: account.password,
          twoFactorCode: Optional.present(switch (account.authenticatorKey) {
            final key? => await authenticatorCode(key),
            null => null,
          }),
        ),
      ))!;

  /// [account]'s own API, for setting up what it would have done in the app.
  Future<ApiClient> as(TestAccount account) async =>
      _api((await login(account)).accessToken);

  /// Registers an account the way the app does, with [email] made [unique], then has the admin approve it and give
  /// it [roles].
  Future<TestAccount> add(
    String email, {
    String password = testPassword,
    String name = 'Test Rider',
    bool approved = true,
    List<String> roles = const ['member'],
    String? language,
    String? units,
  }) async {
    email = unique(email);
    final registered = (await AccountsApi(_api()).register(
      RegisterRequest(email: email, password: password, displayName: name),
    ))!;
    final account = TestAccount(registered.id, email, password, name);
    final admin = await this.admin();
    if (approved && !registered.isApproved) {
      await AccountsApi(admin).approveUser(account.id);
    }
    if (!(roles.length == 1 && roles.single == 'member')) {
      await AdminApi(admin)
          .setUserRoles(account.id, SetUserRolesRequest(roles: roles));
    }
    if (language != null || units != null) {
      final own = AccountsApi(await as(account));
      if (language != null) {
        await own.setMyLanguage(
          SetMyLanguageRequest(language: Optional.present(language)),
        );
      }
      if (units != null) await own.setMyUnits(SetMyUnitsRequest(units: units));
    }
    return account;
  }

  /// Uploads [file] (by default a [gpxRide]) as [account] and waits until the server has read it.
  Future<RideResponse> upload(
    TestAccount account, {
    Uint8List? file,
    String name = 'morning.gpx',
  }) async {
    final rides = RidesApi(await as(account));
    final sent = (await rides.uploadRide(
      http.MultipartFile.fromBytes('file', file ?? gpxRide(), filename: name),
    ))!;
    while (true) {
      final ride = (await rides.getRide(sent.rideId))!;
      if (ride.status != 'processing') return ride;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Signs [email] in on Dex, as the phone's browser tab would, and returns the provider's ID and access tokens.
  /// Dex knows rider@sso.test and unverified@sso.test (deploy/dex/config.yaml), with the password "password".
  Future<({String idToken, String accessToken})> ssoTokens(String email) async {
    final browser = _realHttp();
    final cookies = <String, String>{};
    const redirect = 'com.velomine.app:/sso-callback';
    Future<http.Response> send(
      String method,
      Uri to, [
      Map<String, String>? form,
    ]) async {
      final request = http.Request(method, to)
        ..followRedirects = false
        ..headers['cookie'] = [
          for (final c in cookies.entries) '${c.key}=${c.value}',
        ].join('; ');
      if (form != null) request.bodyFields = form;
      final response = await http.Response.fromStream(
        await browser.send(request),
      );
      for (final cookie
          in response.headersSplitValues['set-cookie'] ?? const <String>[]) {
        final pair = cookie.split(';').first;
        final at = pair.indexOf('=');
        cookies[pair.substring(0, at)] = pair.substring(at + 1);
      }
      return response;
    }

    // Dex writes its own addresses with the issuer, which only the server's network knows by that name.
    Uri here(Uri from, String location) => Uri.parse(
      from.resolve(location).toString().replaceFirst(_issuer, _dex),
    );
    var current = Uri.parse(
      '$_dex/auth?response_type=code&scope=openid%20email%20profile&state=test'
      '&client_id=velomine-app&redirect_uri=${Uri.encodeComponent(redirect)}',
    );
    for (var hop = 0; hop < 12; hop++) {
      var response = await send('GET', current);
      if (response.statusCode == 200) {
        final action = RegExp(r'<form[^>]*action="([^"]+)"')
            .firstMatch(response.body)!
            .group(1)!;
        response = await send(
          'POST',
          here(current, action.replaceAll('&amp;', '&')),
          {'login': email, 'password': 'password'},
        );
      }
      final location = response.headers['location'];
      if (location == null) {
        throw StateError('Dex answered ${response.statusCode} at $current');
      }
      if (location.startsWith(redirect)) {
        final code = Uri.parse(location).queryParameters['code']!;
        final token = await browser.post(
          Uri.parse('$_dex/token'),
          body: {
            'grant_type': 'authorization_code',
            'code': code,
            'redirect_uri': redirect,
            'client_id': 'velomine-app',
          },
        );
        final json = jsonDecode(token.body) as Map<String, dynamic>;
        return (
          idToken: json['id_token'] as String,
          accessToken: json['access_token'] as String,
        );
      }
      current = here(current, location);
    }
    throw StateError('Dex never sent the phone back.');
  }

  /// Starts [account]'s own training plan, as the setup in the app does; saving it plans the week.
  /// Every day is a riding day unless [days] says otherwise; the member's clock is UTC.
  Future<TrainingWeeksResponse> startTraining(
    TestAccount account, {
    String goal = 'fitter',
    List<String> days = const [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ],
    int hoursPerWeek = 6,
    int? ftp,
  }) async {
    final api = await as(account);
    if (ftp != null) await AccountsApi(api).setFtp(SetFtpRequest(ftpW: ftp));
    await TrainingApi(api).saveTrainingPlan(
      SaveTrainingPlanRequest(
        goal: goal,
        days: days,
        hoursPerWeek: hoursPerWeek,
        longRideDay: null,
        maxHeartRateKnown: false,
        maxHeartRate: null,
        birthYear: 1990,
        timeZone: 'UTC',
      ),
    );
    return (await TrainingApi(api).getTrainingWeek())!;
  }

  /// The server-wide settings as a new server has them: sign-up open, no approval, no club creation by members.
  Future<void> defaultSettings() async =>
      AdminApi(await admin()).updateSettings(
        UpdateSettingsRequest(
          signUpEnabled: true,
          requireAdminApproval: false,
          clubCreationEnabled: const Optional.present(false),
        ),
      );

  /// A club the server admin starts with [owner] as its owner, which each of [members] then joins with its code.
  /// Club names are unique on a server, so [name] gets this run's part; the club's own name is in the answer.
  Future<AdminClubResponse> club(
    TestAccount owner, {
    String name = 'Lake riders',
    List<TestAccount> members = const [],
  }) async {
    final club = (await AdminApi(await admin()).clubsCreateClub(
      CreateClubRequest(
        name: '$name $_run-${_accounts++}',
        ownerEmail: owner.email,
      ),
    ))!;
    for (final member in members) {
      await ClubApi(await as(member))
          .joinClub(JoinClubRequest(code: club.joinCode));
    }
    return club;
  }

  /// A refresh token for [account], as a phone that signed in earlier keeps it.
  Future<TokenStore> signedIn(TestAccount account) async =>
      MemoryTokenStore((await login(account)).refreshToken);

  /// A refresh token for the Dex account [email], which signs in with single sign-on and has no password.
  Future<TokenStore> signedInWithSso(String email) async {
    final tokens = await ssoTokens(email);
    return MemoryTokenStore(
      (await AccountsApi(_api()).exchangeSsoToken(
        ExchangeSsoTokenRequest(
          idToken: tokens.idToken,
          accessToken: tokens.accessToken,
        ),
      ))!.refreshToken,
    );
  }

  /// An authenticator's code for the base32 [key] now (RFC 6238: HMAC-SHA1 over the 30-second step, six digits).
  static Future<String> authenticatorCode(String key) async {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    var bits = '';
    for (final c
        in key.toUpperCase().replaceAll(RegExp('[ =]'), '').split('')) {
      bits += alphabet.indexOf(c).toRadixString(2).padLeft(5, '0');
    }
    final hexKey = StringBuffer();
    for (var i = 0; i + 8 <= bits.length; i += 8) {
      hexKey.write(
        int.parse(
          bits.substring(i, i + 8),
          radix: 2,
        ).toRadixString(16).padLeft(2, '0'),
      );
    }
    final step = DateTime.now().millisecondsSinceEpoch ~/ 30000;
    final mac = await _tool(
      'openssl',
      ['dgst', '-sha1', '-mac', 'HMAC', '-macopt', 'hexkey:$hexKey', '-binary'],
      [for (var i = 7; i >= 0; i--) (step >> (8 * i)) & 0xff],
    );
    final at = mac.last & 0xf;
    final code =
        (mac[at] & 0x7f) << 24 |
        mac[at + 1] << 16 |
        mac[at + 2] << 8 |
        mac[at + 3];
    return (code % 1000000).toString().padLeft(6, '0');
  }

  /// The app's session against this server; with a [tokenStore] from [signedIn] it opens signed in.
  Session session({
    TokenStore? tokenStore,
    DateTime Function()? now,
    AppSso? appSso,
    TelemetryRuntime? telemetry,
    String? ssoError,
  }) {
    final auth = SessionAuth(
      baseUrl: url,
      store: tokenStore ?? MemoryTokenStore(),
      // A phone: tokens, not the browser's cookies.
      useCookies: false,
      refreshClient: client,
      now: now,
    );
    final telemetryRuntime = telemetry ?? FakeTelemetryRuntime();
    final httpClient = TelemetryHttpClient(
      inner: client,
      telemetry: telemetryRuntime,
    );
    final api = ApiClient(basePath: url, authentication: auth)
      ..client = httpClient;
    final session = Session(
      client: api,
      auth: auth,
      appSso: appSso ?? const _NoAppSso(),
      useCookies: false,
      serverUrl: url,
      ssoError: ssoError,
      telemetry: telemetryRuntime,
    );
    httpClient.onUnauthorized = session.sessionExpired;
    return session;
  }
}

/// HttpOverrides with nothing overridden: the real `HttpClient`, past the test binding's stand-in that answers 400.
class _RealHttp extends HttpOverrides {}

/// A refresh token held in memory, as the keystore would hold it.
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

/// Hands the run's [RealServer] to [ready] before the file's first test, and forgets the last test's requests and
/// failures before each one.
///
/// A file whose tests change a server-wide setting (sign-up, approval, club creation) passes [changesSettings]: it gets
/// a stack of its own that no other file uses meanwhile, and every test starts from the default settings. On the
/// shared stack such a change would reach every other file running at that moment.
///
/// A file about the hosted service passes [hosted]: it gets a stack that asks for the terms and the health consent.
///
/// A file about a server whose operator turned auto training off passes [autoTrainingOff]: it gets a stack started that
/// way, which no test changes.
void useRealServer([
  void Function(RealServer server)? ready,
  bool changesSettings = false,
  bool autoTrainingOff = false,
  bool hosted = false,
]) {
  RandomAccessFile? owner;
  setUpAll(() async {
    final stack = changesSettings
        ? RealServer.settingsStack
        : autoTrainingOff
        ? RealServer.autoOffStack
        : hosted
        ? RealServer.hostedStack
        : RealServer.sharedStack;
    if (changesSettings) {
      owner = await File('${Directory.systemTemp.path}/$stack.owner.lock')
          .open(mode: FileMode.append);
      await owner!.lock(FileLock.blockingExclusive);
    }
    // The checks run outside the app, past the test binding's HttpClient that answers 400.
    final found = await HttpOverrides.runWithHttpOverrides(
      () => RealServer.shared(stack),
      _RealHttp(),
    );
    RealServer._current = found;
    ready?.call(found);
  });
  setUp(() async {
    RealServer.current.client.reset();
    if (changesSettings) await RealServer.current.defaultSettings();
  });
  tearDownAll(() async {
    await owner?.unlock();
    await owner?.close();
  });
}

/// The phone's own single sign-on, never started unless a test brings one.
class _NoAppSso implements AppSso {
  const _NoAppSso();

  @override
  Future<AppSsoResult> signIn(AppSsoConfig config) async =>
      const AppSsoResult.failed();
}

/// Settles until [finder] finds something, for what the server finishes later on its own (a ride being read, an
/// import running) while the app polls.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final watch = Stopwatch()..start();
  while (true) {
    await settle(tester);
    if (finder.evaluate().isNotEmpty) return;
    if (watch.elapsed > timeout) {
      throw TimeoutException('Never found $finder.');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Waits for the server's answers to what the app asked, then draws them: Angular's `whenStable` for a real server.
/// The answers come in real time, which the test's fake clock never waits for, and an answer can start another
/// request (a list read again after a save), so it repeats until nothing is pending and nothing is left to draw.
Future<void> settle(WidgetTester tester) async {
  final client = RealServer.current.client;
  final watch = Stopwatch()..start();
  while (true) {
    if (client.inFlight > 0) {
      await tester.runAsync(
        () => client.idle.timeout(
          const Duration(seconds: 30),
          onTimeout: () => throw TimeoutException(
            'The app was still waiting for the server.',
          ),
        ),
      );
    }
    await tester.pump(const Duration(milliseconds: 100));
    if (client.inFlight == 0 && !tester.binding.hasScheduledFrame) return;
    if (watch.elapsed > const Duration(seconds: 30)) {
      throw TimeoutException('The screen never stopped drawing.');
    }
  }
}

/// A real GPX ride, as a bike computer writes it: one point a second from [start], riding north at [speed] m/s and
/// climbing [climb] m a second, with the heart rate and power of each second when given. The server parses it like any upload.
Uint8List gpxRide({
  DateTime? start,
  int seconds = 600,
  double speed = 8,
  double climb = 0,
  int Function(int second)? heartRate,
  int Function(int second)? power,
  String name = 'Morning ride',
}) {
  final from = (start ?? DateTime.utc(2026, 11, 2, 7)).toUtc();
  final points = StringBuffer();
  for (var i = 0; i < seconds; i++) {
    final lat = 46 + i * speed / 111195;
    final extensions = [
      if (heartRate != null)
        '<gpxtpx:TrackPointExtension><gpxtpx:hr>${heartRate(i)}</gpxtpx:hr></gpxtpx:TrackPointExtension>',
      if (power != null) '<power>${power(i)}</power>',
    ];
    points.write(
      '<trkpt lat="${lat.toStringAsFixed(7)}" lon="11.0000000">'
      '<ele>${(300 + i * climb).toStringAsFixed(1)}</ele>'
      '<time>${from.add(Duration(seconds: i)).toIso8601String()}</time>'
      '${extensions.isEmpty ? '' : '<extensions>${extensions.join()}</extensions>'}'
      '</trkpt>',
    );
  }
  return Uint8List.fromList(
    utf8.encode(
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<gpx version="1.1" creator="Velomine tests" xmlns="http://www.topografix.com/GPX/1/1" '
      'xmlns:gpxtpx="http://www.garmin.com/xmlschemas/TrackPointExtension/v1">'
      '<trk><name>$name</name><type>cycling</type><trkseg>$points</trkseg></trk></gpx>',
    ),
  );
}

/// A Strava bulk export as Strava hands it out: activities.csv and one file per activity under activities/.
Uint8List stravaArchive(Map<String, Uint8List> activities) => _zip({
  'activities.csv': utf8.encode(
    'Activity ID,Activity Date,Activity Name,Activity Type,Filename\n'
    '${[for (final id in activities.keys) '$id,"Nov 2, 2026",Ride $id,Ride,activities/$id.gpx\n'].join()}',
  ),
  for (final entry in activities.entries)
    'activities/${entry.key}.gpx': entry.value,
});

/// A ZIP with every file stored as it is, which every reader accepts.
Uint8List _zip(Map<String, List<int>> files) {
  final out = BytesBuilder();
  final central = BytesBuilder();
  void u16(BytesBuilder b, int v) => b.add([v & 0xff, v >> 8 & 0xff]);
  void u32(BytesBuilder b, int v) =>
      b.add([v & 0xff, v >> 8 & 0xff, v >> 16 & 0xff, v >> 24 & 0xff]);
  for (final MapEntry(key: name, value: data) in files.entries) {
    final offset = out.length;
    final path = utf8.encode(name);
    final crc = _crc32(data);
    // Version 2.0, no flags, stored, 1980-01-01 00:00.
    final fields = [20, 0, 0, 0, 0x21];
    u32(out, 0x04034b50);
    for (final v in fields) {
      u16(out, v);
    }
    u32(out, crc);
    u32(out, data.length);
    u32(out, data.length);
    u16(out, path.length);
    u16(out, 0);
    out
      ..add(path)
      ..add(data);
    u32(central, 0x02014b50);
    u16(central, 20);
    for (final v in fields) {
      u16(central, v);
    }
    u32(central, crc);
    u32(central, data.length);
    u32(central, data.length);
    u16(central, path.length);
    for (final v in [0, 0, 0, 0]) {
      u16(central, v);
    }
    u32(central, 0);
    u32(central, offset);
    central.add(path);
  }
  final start = out.length;
  final directory = central.takeBytes();
  out.add(directory);
  u32(out, 0x06054b50);
  for (final v in [0, 0, files.length, files.length]) {
    u16(out, v);
  }
  u32(out, directory.length);
  u32(out, start);
  u16(out, 0);
  return out.takeBytes();
}

int _crc32(List<int> data) {
  var crc = 0xffffffff;
  for (final byte in data) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc & 1 == 1 ? (crc >> 1) ^ 0xedb88320 : crc >> 1;
    }
  }
  return crc ^ 0xffffffff;
}

/// A ride on [day] as long as [session], at the one steady power whose effort score is the session's planned one
/// (L7): Σ hours × IF² × 100 over the blocks equals hours × (P / FTP)² × 100. The server asks about it, or ticks the
/// session with it, as it would a ride that followed the plan.
Uint8List sessionRide(TrainingWeekSession session, DateTime day, int ftp) {
  final minutes = session.blocks.fold(0, (sum, b) => sum + b.minutes);
  final planned = session.blocks.fold(0.0, (sum, b) {
    final intensity = b.wattsLow != null && b.wattsHigh != null
        ? (b.wattsLow! + b.wattsHigh!) / 2 / ftp
        : (b.feelLow + b.feelHigh) / 2 / 7;
    return sum + b.minutes / 60 * intensity * intensity * 100;
  });
  final watts = (ftp * sqrt(planned / (minutes / 60 * 100))).round();
  return gpxRide(
    start: DateTime.utc(day.year, day.month, day.day, 6),
    seconds: minutes * 60,
    power: (_) => watts,
  );
}
