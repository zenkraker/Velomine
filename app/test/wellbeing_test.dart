import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/features/progress/progress_view_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

void main() {
  late FakeServer server;

  setUp(() {
    server = FakeServer();
    server.signInBrowser(server.add('rider@example.com'));
  });

  Future<void> openWellbeing(
    WidgetTester tester, {
    Size size = const Size(1000, 2400),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server.session(useCookies: true));
    await goTo(tester, '/progress/wellbeing');
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  const consented = {
    'date': '2026-11-08',
    'fatigue': 3,
    'soreness': 2,
    'mood': 4,
    'stress': 2,
    'motivation': 5,
  };

  testWidgets(
    'WellbeingScreen_ShouldGateOnConsentCheckInAndWithdraw_WhenConfirmed',
    (tester) async {
      await openWellbeing(tester);

      // Before the first check-in the consent card is the whole page: no check-in action.
      expect(find.byKey(const Key('wellbeing-consent-card')), findsOneWidget);
      expect(find.byKey(const Key('wellbeing-check-in')), findsNothing);
      await tester.tap(find.byKey(const Key('wellbeing-consent')));
      await tester.pumpAndSettle();
      expect(server.wellbeingConsent, isTrue);

      // Checking in opens a sheet, and the page's own action is the way in.
      await tester.tap(find.byKey(const Key('wellbeing-check-in')));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tap(find.byKey(const Key('wellbeing-save')));
      await tester.pumpAndSettle();

      expect(server.wellbeingToday?['fatigue'], 3);
      expect(server.wellbeingToday?['motivation'], 3);
      expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);

      // Withdrawing lives in the page menu, last, red, and asks first.
      await tester.tap(find.byKey(const Key('wellbeing-actions')));
      await tester.pumpAndSettle();
      final entry = tester.widget<MenuItemButton>(
        find.byKey(const Key('wellbeing-withdraw')),
      );
      final scheme = Theme.of(
        tester.element(find.byKey(const Key('wellbeing-withdraw'))),
      ).colorScheme;
      expect(entry.style?.foregroundColor?.resolve({}), scheme.error);

      await tester.tap(find.byKey(const Key('wellbeing-withdraw')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('wellbeing-withdraw-confirm')));
      await tester.pumpAndSettle();

      expect(server.wellbeingConsent, isFalse);
      expect(server.sharingChoices['wellbeing'], 'none');
      expect(find.byKey(const Key('wellbeing-consent-card')), findsOneWidget);
    },
  );

  testWidgets('WellbeingScreen_ShouldKeepConsent_WhenWithdrawIsCancelled', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    server.wellbeingToday = consented;
    await openWellbeing(tester);

    await tester.tap(find.byKey(const Key('wellbeing-actions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wellbeing-withdraw')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(server.wellbeingConsent, isTrue);
    expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);
  });

  testWidgets('WellbeingScreen_ShouldShowReadinessAndFactors_WhenConsented', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    server.wellbeingToday = consented;
    await openWellbeing(tester);

    await reveal(tester, find.byKey(const Key('readiness-card')));
    expect(find.byKey(const Key('readiness-card')), findsOneWidget);
    expect(find.byKey(const Key('readiness-score')), findsOneWidget);
    expect(find.byKey(const Key('readiness-band')), findsOneWidget);
    // Why the score is what it is sits on its own card, beside the score.
    expect(find.byKey(const Key('readiness-why')), findsOneWidget);
    expect(find.text('How you feel'), findsWidgets);
    expect(
      find.text('A guide for training, not a medical measure.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'WellbeingCard_ShouldDrawTheTrendAndNoRowPerDay_WhenHistoryIsLong',
    (tester) async {
      server.wellbeingConsent = true;
      server.wellbeingToday = consented;
      server.checkIns.addAll([
        for (var i = 0; i < 20; i++)
          {
            'date': '2026-10-${(1 + i).toString().padLeft(2, '0')}',
            'fatigue': 2,
            'soreness': 2,
            'mood': 4,
            'stress': 2,
            'motivation': 4,
          },
      ]);
      await openWellbeing(tester);

      await reveal(tester, find.byKey(const Key('wellbeing-card')));
      // One line over the last two weeks, and no list of the same fourteen days under it.
      expect(find.byKey(const Key('wellbeing-history-chart')), findsOneWidget);
      expect(find.textContaining('Fat 2'), findsNothing);
    },
  );

  testWidgets(
    'WellbeingCard_ShouldSayThereAreNoCheckIns_WhenNoneWasEverSaved',
    (tester) async {
      server.wellbeingConsent = true;
      await openWellbeing(tester);

      await reveal(tester, find.byKey(const Key('wellbeing-empty')));
      expect(
        find.descendant(
          of: find.byKey(const Key('wellbeing-empty')),
          matching: find.text(
            'No check-in today. Your readiness is measured from your activities alone.',
          ),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('wellbeing-history-chart')), findsNothing);
    },
  );

  testWidgets('WellbeingCard_ShouldSaveSleep_WhenTheRiderPicksAScore', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    await openWellbeing(tester);

    await tester.tap(find.byKey(const Key('wellbeing-check-in')));
    await tester.pumpAndSettle();
    // Sleep is the first question, and starts at 3 like the others.
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('wellbeing-sleep')),
        matching: find.text('2'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('wellbeing-save')));
    await tester.pumpAndSettle();

    expect(server.wellbeingToday?['sleep'], 2);
    expect(find.text('Sleep 2'), findsOneWidget);
  });

  testWidgets('WellbeingCard_ShouldShowNoSleep_WhenTheCheckInHasNone', (
    tester,
  ) async {
    server.wellbeingConsent = true;
    // A check-in saved before sleep was asked carries no sleep at all.
    server.wellbeingToday = consented;
    await openWellbeing(tester);

    await reveal(tester, find.byKey(const Key('wellbeing-card')));
    expect(find.text('Sleep 0'), findsNothing);
    expect(find.textContaining('Sleep'), findsNothing);
    expect(find.text('Motivation 5'), findsOneWidget);
  });

  for (final width in [390.0, 600.0, 820.0, 1300.0]) {
    testWidgets(
      'WellbeingScreen_ShouldNotOverflow_WhenWidthIs${width.toInt()}',
      (tester) async {
        server.wellbeingConsent = true;
        server.wellbeingToday = consented;
        await openWellbeing(tester, size: Size(width, 2400));

        expect(find.byKey(const Key('wellbeing-card')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('WellbeingScreen_ShouldNotOverflow_WhenTextIsTwiceItsSize', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    server.wellbeingConsent = true;
    server.wellbeingToday = consented;
    await openWellbeing(tester, size: const Size(390, 2800));

    expect(tester.takeException(), isNull);
  });

  /// The app's providers over the fake server, signed in, without a widget tree.
  Future<ProviderContainer> signedIn() async {
    final session = server.session(useCookies: true);
    await session.restore();
    final container = ProviderContainer(
      overrides: [sessionProvider.overrideWith((ref) => session)],
    );
    addTearDown(container.dispose);
    return container;
  }

  bool savedMark(ProviderContainer container) =>
      container.read(savedMarkViewModelProvider);

  testWidgets('WellbeingViewModel_ShouldNotShowTheMark_WhenConsentIsGiven', (
    tester,
  ) async {
    final container = await signedIn();
    final wellbeing = container.read(wellbeingViewModelProvider.notifier);

    expect(await wellbeing.consent(), isTrue);

    expect(savedMark(container), isFalse);
  });

  testWidgets('WellbeingViewModel_ShouldNotShowSavedMark_WhenACheckInIsSaved', (
    tester,
  ) async {
    final container = await signedIn();
    final wellbeing = container.read(wellbeingViewModelProvider.notifier);
    await wellbeing.consent();

    expect(await wellbeing.saveCheckIn(3, 2, 4, 2, 3, 4), isTrue);

    expect(savedMark(container), isFalse);
  });

  testWidgets('WellbeingViewModel_ShouldNotShowSavedMark_WhenACheckInFails', (
    tester,
  ) async {
    final container = await signedIn();
    final wellbeing = container.read(wellbeingViewModelProvider.notifier);
    await wellbeing.consent();
    await wellbeing.saveCheckIn(3, 2, 4, 2, 3, 4);
    server.failing.add('/api/v1/wellbeing/check-ins/today');

    expect(await wellbeing.saveCheckIn(4, 2, 4, 2, 3, 4), isFalse);

    expect(savedMark(container), isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(savedMark(container), isFalse);
  });

  testWidgets(
    'WellbeingViewModel_ShouldNotShowTheMark_WhenConsentIsWithdrawn',
    (tester) async {
      final container = await signedIn();
      final wellbeing = container.read(wellbeingViewModelProvider.notifier);
      await wellbeing.consent();

      expect(await wellbeing.withdrawConsent(), isTrue);

      expect(savedMark(container), isFalse);
    },
  );
}
