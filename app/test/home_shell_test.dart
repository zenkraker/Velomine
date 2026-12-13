import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/tokens.dart';
import 'package:velomine/core/theme_choice.dart';
import 'package:velomine/core/widgets/floating_nav_pill.dart';
import 'package:velomine/core/widgets/page_scaffold.dart';
import 'package:velomine/features/recording/recorder.dart';
import 'package:velomine/features/recording/recording_providers.dart';
import 'package:velomine/core/hooks.dart';
import 'package:velomine/features/plan/plan_pages.dart';
import 'package:velomine/home_shell.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine/l10n/generated/app_localizations_en.dart';

import 'app_harness.dart';
import 'real_server.dart';
import 'recording_test.dart' show FakeRecorder, MemoryRecorderSettings;

import 'package:velomine/features/recording/recording_screen.dart';

import 'package:velomine/core/l10n.dart';

/// Answers [state] and [events]; everything else is unused by the shell.
class _StateRecorder extends Fake implements Recorder {
  _StateRecorder(this.snapshot);

  RecorderSnapshot snapshot;
  final _events = StreamController<RecorderSnapshot>.broadcast(sync: true);

  void emit(RecorderSnapshot next) {
    snapshot = next;
    _events.add(next);
  }

  @override
  Future<RecorderSnapshot> state() async => snapshot;

  @override
  Stream<RecorderSnapshot> get events => _events.stream;
}

String _titleOf(String location) =>
    location.isEmpty ? '' : location.substring(1).split('/').first;

/// A page that names itself like every routed screen, tall enough to scroll.
class _Page extends StatelessWidget {
  const _Page({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => PageScaffold(
    title: title,
    children: [
      for (var i = 0; i < 40; i++) SizedBox(height: 80, child: Text('row $i')),
    ],
  );
}

void main() {
  late RealServer server;
  late _StateRecorder recorder;
  String? clubName;
  useRealServer((found) => server = found);

  setUp(() {
    recorder = _StateRecorder(
      const RecorderSnapshot(
        state: 'idle',
        elapsedS: 0,
        movingS: 0,
        distanceM: 0,
      ),
    );
  });

  /// Signs in a new rider (a member of a new club unless [inClub] is false) and shows [location] inside the shell.
  Future<void> pumpShell(
    WidgetTester tester, {
    String location = '/home',
    Size size = const Size(400, 900),
    double textScale = 1,
    Widget? page,
    bool reduceMotion = false,
    bool withRecorder = true,
    bool inClub = true,
    LinkOpener? openLink,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    if (reduceMotion) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }

    final session = (await tester.runAsync(() async {
      final rider = await server.add('rider@example.com');
      if (inClub) {
        clubName = (await server.club(
          await server.add('owner@example.com'),
          members: [rider],
        )).name;
      }
      final session = server.session(tokenStore: await server.signedIn(rider));
      await session.restore();
      return session;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith((ref) => session),
          recorderProvider.overrideWithValue(withRecorder ? recorder : null),
          themeChoiceStoreProvider.overrideWithValue(MemoryThemeStore()),
          linkOpenerProvider.overrideWithValue(openLink ?? (_) async {}),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: HomeShell(
            location: location,
            child: page ?? _Page(title: _titleOf(location)),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('HomeShell_ShouldHighlightTheSelectedTab_WhenOnATab', (
    tester,
  ) async {
    await pumpShell(tester, location: '/progress/totals');

    // Progress is `trending_up` lit or not; Home and Club are filled only when chosen.
    expect(find.byIcon(Icons.trending_up), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(find.byIcon(Icons.group_outlined), findsOneWidget);
    // Only the chosen destination shows its label in the pill.
    final pill = find.byType(FloatingNavPill);
    expect(
      find.descendant(of: pill, matching: find.text('Progress')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pill, matching: find.text('Home')),
      findsNothing,
    );
    expect(
      find.descendant(of: pill, matching: find.text('Club')),
      findsNothing,
    );
  });

  testWidgets('HomeShell_ShouldHighlightNoTab_WhenTheRouteIsPushed', (
    tester,
  ) async {
    await pumpShell(tester, location: '/profile');

    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.trending_up), findsOneWidget);
    expect(find.byIcon(Icons.group_outlined), findsOneWidget);
    expect(find.byIcon(Icons.group), findsNothing);
    for (final label in ['Home', 'Routes', 'Plan', 'Progress', 'Club']) {
      expect(
        find.descendant(
          of: find.byType(FloatingNavPill),
          matching: find.text(label),
        ),
        findsNothing,
      );
    }
  });

  testWidgets('HomeShell_ShouldNotOverflow_WhenWidthIs390And1300', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(390, 900));

    await atWidths(tester, [390, 1300], null, 900);
  });

  testWidgets(
    'HomeShell_ShouldNameTheClub_WhenTheWindowIsExpandedAndTheRiderHasOne',
    (tester) async {
      await pumpShell(tester, size: const Size(1300, 1000));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byKey(const Key('rail-club')),
          matching: find.text(clubName!),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'HomeShell_ShouldNotNameAClub_WhenTheWindowIsExpandedAndTheRiderHasNone',
    (tester) async {
      await pumpShell(tester, size: const Size(1300, 1000), inClub: false);
      expect(
        find.descendant(
          of: find.byKey(const Key('rail-club')),
          matching: find.text('Club'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'HomeShell_ShouldHideThePillAndBringItBack_WhenThePageScrollsDownThenUp',
    (tester) async {
      await pumpShell(tester);
      final pill = find.byKey(const Key('tab-home'));
      final top = tester.getTopLeft(pill).dy;

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(pill).dy, greaterThan(top + 40));
      expect(
        tester
            .widget<IgnorePointer>(
              find
                  .descendant(
                    of: find.byType(FloatingNavPill),
                    matching: find.byType(IgnorePointer),
                  )
                  .first,
            )
            .ignoring,
        isTrue,
      );

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 150));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(pill).dy, top);
    },
  );

  testWidgets('HomeShell_ShouldKeepThePillInView_WhenMotionIsReduced', (
    tester,
  ) async {
    await pumpShell(tester, reduceMotion: true);
    final pill = find.byKey(const Key('tab-home'));
    final top = tester.getTopLeft(pill).dy;

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(pill).dy, top);
  });

  testWidgets('HomeShell_ShouldLeaveRoomUnderThePage_WhenThePillFloatsOverIt', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -10000));
    await tester.pumpAndSettle();

    final last = tester.getBottomLeft(find.text('row 39')).dy;
    final bottom = tester.getBottomLeft(find.byType(PageScaffold)).dy;
    expect(bottom - last, greaterThanOrEqualTo(AppNav.pillClearance));
  });

  testWidgets('HomeShell_ShouldOfferTheWayBack_WhenTheRouteIsPushed', (
    tester,
  ) async {
    await pumpShell(tester, location: '/profile');

    expect(
      find.descendant(
        of: find.byType(PageScaffold),
        matching: find.byType(BackButton),
      ),
      findsOneWidget,
    );
  });

  testWidgets('HomeShell_ShouldOfferNoBackArrow_WhenTheRouteIsATab', (
    tester,
  ) async {
    await pumpShell(tester, location: '/club');

    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('HomeShell_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(320, 640), textScale: 2);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'HomeShell_ShouldAskAgainBeforeExiting_WhenBackHasNoPreviousPage',
    (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await pumpShell(tester);

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Press back again to exit'), findsOneWidget);
      expect(
        calls.where((call) => call.method == 'SystemNavigator.pop'),
        isEmpty,
      );

      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(
        calls.where((call) => call.method == 'SystemNavigator.pop'),
        isNotEmpty,
      );
    },
  );

  const live = RecorderSnapshot(
    state: 'recording',
    elapsedS: 125,
    movingS: 120,
    distanceM: 5200,
  );

  testWidgets('HomeShell_ShouldShowLiveRideBanner_WhenARideIsRecording', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(find.byKey(const Key('live-ride-banner')), findsNothing);

    recorder.emit(live);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsOneWidget);
    expect(find.text('2:05'), findsOneWidget);
    expect(find.text('5.2 km'), findsOneWidget);
    expect(find.byIcon(Icons.pause_circle_outline), findsNothing);
    expect(find.bySemanticsLabel('Recording, 2:05, 5.2 km'), findsOneWidget);
    // It sits just above the pill and is a comfortable tap target.
    final banner = tester.getRect(find.byKey(const Key('live-ride-banner')));
    final pill = tester.getRect(find.byType(FloatingNavPill));
    expect(banner.bottom, lessThanOrEqualTo(pill.top));
    expect(banner.height, greaterThanOrEqualTo(48));
  });

  testWidgets('HomeShell_ShouldShowPauseIndicator_WhenTheRideIsPaused', (
    tester,
  ) async {
    await pumpShell(tester);

    recorder.emit(
      const RecorderSnapshot(
        state: 'paused',
        elapsedS: 125,
        movingS: 120,
        distanceM: 5200,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsOneWidget);
    expect(find.byIcon(Icons.pause_circle_outline), findsOneWidget);
    expect(find.text('Paused'), findsOneWidget);
  });

  testWidgets('HomeShell_ShouldHideLiveRideBanner_WhenTheRideStops', (
    tester,
  ) async {
    await pumpShell(tester);
    recorder.emit(live);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('live-ride-banner')), findsOneWidget);

    recorder.emit(
      const RecorderSnapshot(
        state: 'idle',
        elapsedS: 0,
        movingS: 0,
        distanceM: 0,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsNothing);
  });

  testWidgets('HomeShell_ShouldNotShowLiveRideBanner_WhenOnTheRecorder', (
    tester,
  ) async {
    await pumpShell(tester, location: '/record');

    recorder.emit(live);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsNothing);
  });

  testWidgets('HomeShell_ShouldNotShowLiveRideBanner_WhenThereIsNoRecorder', (
    tester,
  ) async {
    await pumpShell(tester, withRecorder: false);

    recorder.emit(live);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsNothing);
  });

  testWidgets('HomeShell_ShouldKeepLiveRideBanner_WhenThePageScrollsDown', (
    tester,
  ) async {
    await pumpShell(tester);
    recorder.emit(live);
    await tester.pumpAndSettle();

    await tester.drag(find.text('row 1'), const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsOneWidget);
    final banner = tester.getRect(find.byKey(const Key('live-ride-banner')));
    expect(banner.bottom, lessThanOrEqualTo(900));
    expect(banner.top, greaterThan(0));
  });

  testWidgets('HomeShell_ShouldShowLiveRideBanner_WhenTheWindowIsWide', (
    tester,
  ) async {
    await pumpShell(tester, size: const Size(900, 900));

    recorder.emit(live);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('live-ride-banner')), findsOneWidget);
  });

  testWidgets('HomeShell_ShouldOpenTheRecorder_WhenTheLiveRideBannerIsTapped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final recording = FakeRecorder();
    await startApp(
      tester,
      server,
      as: await tester.given(() => server.add('rider@example.com')),
      recorder: recording,
      overrides: [
        recorderSettingsStoreProvider.overrideWithValue(
          MemoryRecorderSettings(),
        ),
        uploadQueueProvider.overrideWithValue(null),
      ],
    );
    await recording.start();
    await settle(tester);

    await tapAndSettle(tester, find.byKey(const Key('live-ride-banner')));

    expect(find.byType(RecordingScreen), findsOneWidget);
    expect(find.byKey(const Key('live-ride-banner')), findsNothing);
  });

  /// The sidebar alone, at 1200 dp, with a mutable location so a test can move between pages.
  Future<void> pumpSidebar(
    WidgetTester tester,
    ValueNotifier<String> location, {
    String? clubName = 'Test Club',
  }) async {
    tester.view.physicalSize = const Size(1300, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeChoiceStoreProvider.overrideWithValue(MemoryThemeStore()),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Row(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: location,
                  builder: (context, value, _) => NavSidebar(
                    location: value,
                    destinations: navDestinations(
                      context.l10n,
                      planPageList: planPages(context.l10n),
                      clubName: clubName,
                    ),
                    unread: 0,
                    name: 'Rider',
                    isAdmin: false,
                    signedOut: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('NavSidebar_ShouldKeepOpenedSections_WhenTheLocationChanges', (
    tester,
  ) async {
    final location = ValueNotifier('/home/activities');
    addTearDown(location.dispose);
    await pumpSidebar(tester, location);

    // The page's own section opened by itself; the one it is not in stays folded away.
    expect(find.byKey(const Key('nav-activities')), findsOneWidget);
    expect(find.byKey(const Key('nav-totals')), findsNothing);

    await tester.tap(find.byKey(const Key('rail-progress')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('nav-totals')), findsOneWidget);

    // Moving to another page opens that page's section and leaves the opened ones open.
    location.value = '/home';
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nav-activities')), findsOneWidget);
    expect(find.byKey(const Key('nav-totals')), findsOneWidget);
    expect(find.byKey(const Key('nav-home')), findsOneWidget);
    // The club section is still folded away: no page of it is on screen.
    expect(find.byKey(const Key('nav-club-members')), findsNothing);
  });

  /// The ids of the destinations on screen, in order, read from the keys the pill and the sidebar give them.
  List<String> destinationIds(WidgetTester tester, String prefix) => [
    for (final widget in tester.widgetList(
      find.byWidgetPredicate(
        (widget) =>
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(prefix),
      ),
    ))
      (widget.key! as ValueKey<String>).value.substring(prefix.length),
  ];

  for (final inClub in [true, false]) {
    testWidgets(
      'HomeShell_ShouldShowThePillAndTheSidebarDestinations_When${inClub ? 'TheRiderHasAClub' : 'TheRiderHasNoClub'}',
      (tester) async {
        await pumpShell(tester, inClub: inClub);
        final pill = destinationIds(tester, 'tab-');

        await pumpShell(tester, size: const Size(1300, 1000), inClub: inClub);
        final sidebar = destinationIds(tester, 'rail-');

        // The same five destinations, in the same order, on the pill and in the sidebar; no Workshop.
        expect(pill, ['home', 'routes', 'plan', 'progress', 'club']);
        expect(sidebar, ['home', 'routes', 'plan', 'progress', 'club']);
      },
    );
  }

  test('NavDestinations_ShouldListTheirPages_WhenTheRiderCoaches', () {
    final l10n = AppLocalizationsEn();
    final destinations = navDestinations(
      l10n,
      planPageList: planPages(l10n),
      clubName: 'Test Club',
      coach: true,
    );
    List<String> pagesOf(String id) => destinations
        .firstWhere((d) => d.id == id)
        .pages
        .map((p) => p.path)
        .toList();

    expect(
      [for (final d in destinations) d.id],
      ['home', 'routes', 'plan', 'progress', 'club'],
    );
    expect(pagesOf('home'), ['/home', '/home/activities']);
    expect(pagesOf('plan'), ['/training', '/condition']);
    expect(pagesOf('progress'), [
      '/progress/totals',
      '/progress/fitness',
      '/progress/power',
      '/progress/wellbeing',
    ]);
    expect(pagesOf('club'), [
      '/club',
      '/club/rides',
      '/privacy',
      '/club/athletes',
    ]);
  });

  testWidgets('HomeShell_ShouldLightPlan_WhenOnTheEventsPage', (tester) async {
    await pumpShell(tester, location: '/training/events');

    // The events page belongs to Training, so to Plan: the pill says so, and it is the only lit destination.
    expect(find.byIcon(Icons.calendar_today), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
    expect(find.byIcon(Icons.home), findsNothing);
    expect(find.byIcon(Icons.insights), findsNothing);
    expect(find.byIcon(Icons.groups), findsNothing);
  });
}
