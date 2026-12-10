import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:velomine/features/supporter/supporter_badge.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine/features/supporter/supporter_celebration_screen.dart';
import 'package:velomine_api/api.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  // The app's router, so a test can open an address as a returning member would.
  GoRouter? router;
  useRealServer((found) => server = found);

  setUp(() async {
    router = null;
    rider = await server.add('rider@example.com', name: 'Ada');
  });

  /// Activates a licence for Ada through the API, as another device did, and returns its serial.
  Future<int> licence(WidgetTester tester) => tester.given(() async {
    final key = await server.supporterKey('Ada');
    await SupporterApi(await server.as(rider))
        .activateSupporter(ActivateSupporterRequest(key: key.key));
    return key.serial;
  });

  Future<void> openProfile(
    WidgetTester tester, {
    Size size = const Size(1000, 2000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // No motion, so the celebration settles on its last frame instead of playing for 5 s.
    stillSkeletons(tester);
    await startApp(
      tester,
      server,
      as: rider,
      onRouter: (created) => router = created,
    );
    await openAccount(tester, 'profile');
  }

  Future<void> openActivation(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(const Key('supporter-become')));
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('supporter-become')));
  }

  Future<void> activate(WidgetTester tester, String key) async {
    await tester.enterText(find.byKey(const Key('supporter-key')), key);
    await tester.pump();
    await tapAndSettle(tester, find.byKey(const Key('supporter-activate')));
  }

  Future<void> tapBadge(WidgetTester tester, int times) async {
    final badge = find.byKey(const Key('supporter-badge'));
    await tester.ensureVisible(badge);
    await settle(tester);
    for (var i = 0; i < times; i++) {
      await tester.tap(badge);
      await tester.pump(const Duration(milliseconds: 80));
    }
    await settle(tester);
  }

  testWidgets('ProfileScreen_ShouldOfferSupporterEntry_WhenThereIsNoLicence', (
    tester,
  ) async {
    await openProfile(tester);
    expect(find.byKey(const Key('supporter-become')), findsOneWidget);
    expect(find.byKey(const Key('supporter-badge')), findsNothing);
  });

  testWidgets(
    'ProfileScreen_ShouldShowTheBadgeWithItsNumber_WhenTheLicenceIsShown',
    (tester) async {
      final serial = await licence(tester);
      await openProfile(tester);

      expect(find.byKey(const Key('supporter-become')), findsNothing);
      final badge = tester.widget<SupporterBadge>(
        find.byKey(const Key('supporter-badge')),
      );
      expect(badge.label, contains('$serial'));
      expect(badge.label, contains('Supporter'));
    },
  );

  testWidgets('ProfileScreen_ShouldReplayFromTheLink_WhenItIsTapped', (
    tester,
  ) async {
    await licence(tester);
    await openProfile(tester);

    final link = find.byKey(const Key('supporter-replay'));
    await tester.ensureVisible(link);
    await settle(tester);
    await tapAndSettle(tester, link);

    expect(find.byType(SupporterCelebrationScreen), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldHideTheBadge_WhenTheSwitchIsOff', (
    tester,
  ) async {
    await licence(tester);
    await openProfile(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('supporter-hidden')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('supporter-hidden')));

    expect(find.byKey(const Key('supporter-badge')), findsNothing);
  });

  testWidgets('SupporterBadge_ShouldOpenTheCelebration_WhenTappedThreeTimes', (
    tester,
  ) async {
    final serial = await licence(tester);
    await openProfile(tester);

    await tapBadge(tester, 3);

    expect(find.byType(SupporterCelebrationScreen), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byKey(const Key('supporter-headline'))),
    );
    // The whole name, once: "Thank you, Ada.", not the placeholder's own full stop twice.
    expect(find.text(l10n.supporterThanksName('Ada')), findsOneWidget);
    // The licence's own badge is on the celebration too.
    expect(
      find.descendant(
        of: find.byType(SupporterCelebrationScreen),
        matching: find.byType(SupporterBadge),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('$serial'), findsOneWidget);
  });

  testWidgets('SupporterBadge_ShouldNotOpenTheCelebration_WhenTappedTwice', (
    tester,
  ) async {
    await licence(tester);
    await openProfile(tester);

    await tapBadge(tester, 2);

    expect(find.byType(SupporterCelebrationScreen), findsNothing);
  });

  testWidgets(
    'SupporterActivationScreen_ShouldShowTheCelebration_WhenTheKeyIsAccepted',
    (tester) async {
      final key = await tester.given(() => server.supporterKey('Ada'));
      await openProfile(tester);
      await openActivation(tester);

      await activate(tester, key.key);

      expect(find.byType(SupporterCelebrationScreen), findsOneWidget);
      expect(find.byKey(const Key('supporter-activate-error')), findsNothing);
    },
  );

  testWidgets(
    'SupporterActivationScreen_ShouldWordTheRefusal_WhenTheKeyIsWrong',
    (tester) async {
      await openProfile(tester);
      await openActivation(tester);

      await activate(tester, 'nope');

      // The refusal reads as the app words it, not the server's English sentence, under the key it is about.
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('supporter-key'))),
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('supporter-key')),
          matching: find.text(l10n.supporterKeyInvalid),
        ),
        findsOneWidget,
      );
      expect(find.byType(SupporterCelebrationScreen), findsNothing);
    },
  );

  testWidgets(
    'SupporterActivationScreen_ShouldNameTheExistingLicence_WhenAlreadyActivated',
    (tester) async {
      await licence(tester);
      final another = await tester.given(() => server.supporterKey('Ada'));
      await openProfile(tester);
      // The activation is opened by its address, as a returning member would.
      router!.push('/profile/supporter');
      await settle(tester);

      await activate(tester, another.key);

      final l10n = AppLocalizations.of(
        tester.element(find.byKey(const Key('supporter-activate-error'))),
      );
      expect(
        find.textContaining(l10n.supporterAlreadyActivated),
        findsOneWidget,
      );
      expect(find.byType(SupporterCelebrationScreen), findsNothing);
    },
  );

  testWidgets(
    'SupporterActivationScreen_ShouldNotOverflow_WhenWidthIs390And1300',
    (tester) async {
      await openProfile(tester, size: const Size(390, 2000));
      await openActivation(tester);

      await atWidths(tester, [390, 1300], (_) async {
        expect(find.byKey(const Key('supporter-key')), findsOneWidget);
      }, 2000);
    },
  );

  testWidgets(
    'SupporterCelebrationScreen_ShouldNotOverflow_WhenWidthIs390_600_820And1300',
    (tester) async {
      await licence(tester);
      await openProfile(tester, size: const Size(390, 2000));
      // The celebration opens from its own address, as the replay and a returning visitor do.
      router!.go('/profile/supporter/activated');
      await settle(tester);

      await atWidths(tester, [390, 600, 820, 1300], (_) async {
        expect(find.byKey(const Key('supporter-continue')), findsOneWidget);
      }, 2000);
    },
  );

  testWidgets(
    'SupporterCelebrationScreen_ShouldGoToTheProfile_WhenThereIsNoLicence',
    (tester) async {
      await openProfile(tester);
      // The celebration's address opened with nothing to celebrate: a stale link, from before the licence.
      router!.go('/profile/supporter/activated');
      await settle(tester);

      expect(find.byType(SupporterCelebrationScreen), findsNothing);
      expect(find.byKey(const Key('supporter-become')), findsOneWidget);
    },
  );
}
