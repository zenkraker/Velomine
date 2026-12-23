import 'dart:ui' show Size;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/app.dart';
import 'package:velomine/core/app_sso.dart';
import 'package:velomine/core/home_location.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/core/location_service.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/session.dart';
import 'package:velomine/core/solo_hint.dart';
import 'package:velomine/core/theme_choice.dart';
import 'package:velomine/features/profile/profile_screen.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine/features/rides/detail/details_open.dart';
import 'package:velomine/home_shell.dart';

import 'real_server.dart';

/// Starts the app against [server]: signed in as [as], or with a [session] a test built itself, or signed out.
/// Only what a test machine does not have is replaced: the phone's [recorder] (none unless given), its location,
/// the file picker, the browser and the stores the phone keeps.
Future<void> startApp(
  WidgetTester tester,
  RealServer server, {
  TestAccount? as,
  Session? session,
  Recorder? recorder,
  FilePicker? pickFile,
  SsoStarter? startSso,
  ThemeChoiceStore? themeChoiceStore,
  ThemeChoiceStore? paletteChoiceStore,
  LinkOpener? openLink,
  Future<void> Function()? onChangeServer,
  LocationService? locationService,
  HomeLocationStore? homeLocationStore,
  SoloHintStore? soloHintStore,
  DetailsOpenStore? detailsOpenStore,
  List<Override> overrides = const [],
  ValueChanged<GoRouter>? onRouter,
  bool wait = true,
}) async {
  session ??= server.session(
    tokenStore: as == null
        ? null
        : (await tester.runAsync(() => server.signedIn(as)))!,
  );
  await tester.runAsync(session.restore);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionProvider.overrideWith((ref) => session!),
        recorderProvider.overrideWithValue(recorder),
        locationServiceProvider.overrideWithValue(
          locationService ?? FakeLocationService(),
        ),
        homeLocationStoreProvider.overrideWithValue(
          homeLocationStore ?? MemoryHomeLocationStore(),
        ),
        soloHintStoreProvider.overrideWithValue(
          soloHintStore ?? MemorySoloHintStore(),
        ),
        detailsOpenStoreProvider.overrideWithValue(
          detailsOpenStore ?? MemoryDetailsOpenStore(),
        ),
        filePickerProvider.overrideWithValue(pickFile ?? () async => null),
        importFilePickerProvider.overrideWithValue(
          pickFile ?? () async => null,
        ),
        themeChoiceStoreProvider.overrideWithValue(
          themeChoiceStore ?? MemoryThemeStore(),
        ),
        paletteChoiceStoreProvider.overrideWithValue(
          paletteChoiceStore ?? MemoryThemeStore(),
        ),
        ssoStarterProvider.overrideWithValue(startSso ?? () async {}),
        linkOpenerProvider.overrideWithValue(openLink ?? (_) async {}),
        changeServerProvider.overrideWithValue(onChangeServer),
        ...overrides,
      ],
      child: VelomineApp(onRouter: onRouter),
    ),
  );
  if (wait) await settle(tester);
}

extension Given on WidgetTester {
  /// Runs a test's setup against the server in real time, outside the test's fake clock.
  Future<T> given<T>(Future<T> Function() setup) async =>
      (await runAsync(setup)) as T;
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

/// Goes to [path] in the running app, as a link or a pushed screen would.
Future<void> goTo(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(HomeShell))).go(path);
  await settle(tester);
}

/// Taps [finder] and waits for what the tap asked of the server.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settle(tester);
}

/// Opens Profile: the account button in the header or rail, or the Profile row of the sidebar.
Future<void> openAccountMenu(WidgetTester tester) async {
  final button = find.byKey(const Key('account-menu'));
  await tapAndSettle(
    tester,
    button.evaluate().isNotEmpty
        ? button
        : find.byKey(const Key('sidebar-profile')),
  );
}

/// Opens Profile from the account button and, for `admin` or `sign-out`, picks that entry of Profile's `⋯`.
Future<void> openAccount(WidgetTester tester, String item) async {
  if (find.byType(ProfileScreen).evaluate().isEmpty) {
    await openAccountMenu(tester);
  }
  if (item == 'profile') return;
  await tapAndSettle(tester, find.byKey(const Key('profile-actions')));
  await tapAndSettle(tester, find.byKey(Key('account-$item')));
}

/// Lays the screen the test opened out at each of [widths] in turn and runs [check] there. Anything that overflowed fails
/// the test with the width it happened at, so one setup covers every window the screen has to fit.
Future<void> atWidths(
  WidgetTester tester,
  List<double> widths, [
  Future<void> Function(double width)? check,
  double height = 2400,
]) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  for (final width in widths) {
    tester.view.physicalSize = Size(width, height);
    await settle(tester);
    await check?.call(width);
    expect(tester.takeException(), isNull, reason: 'at width $width');
  }
}

/// Monday of [today]'s week.
DateTime weekStart(DateTime today) =>
    DateTime(today.year, today.month, today.day - (today.weekday - 1));

/// A day as the server sends a date-only value: "2026-11-27".
String day(DateTime date) => date.toIso8601String().substring(0, 10);

/// [gpxRide] as the file picker hands it over.
/// A picked file has a path, and on the test machine its name is read from that path.
XFile gpxFile({String name = 'morning.gpx', Uint8List? bytes}) =>
    XFile.fromData(bytes ?? gpxRide(), path: name);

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

class MemoryDetailsOpenStore implements DetailsOpenStore {
  bool open = false;

  @override
  Future<bool> read() async => open;

  @override
  Future<void> write(bool value) async => open = value;
}

class MemoryThemeStore implements ThemeChoiceStore {
  MemoryThemeStore([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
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

/// The map settings for a widget test that has no session to read them from.
final testMapTiles = mapTilesProvider.overrideWithValue((
  url: 'https://tiles.example/{z}/{x}/{y}.png',
  attribution: 'Maps',
));
