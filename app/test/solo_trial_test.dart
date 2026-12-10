import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:velomine/features/profile/solo_trial_badge.dart';

import 'app_harness.dart';
import 'real_server.dart';

import 'package:velomine/core/l10n.dart';

void main() {
  late RealServer server;
  late TestAccount rider;
  useRealServer((found) => server = found);

  // Signing up starts the 30-day solo trial.
  setUp(() async => rider = await server.add('rider@example.com', name: 'Ada'));

  Future<void> openProfile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await startApp(tester, server, as: rider);
    await openAccount(tester, 'profile');
  }

  testWidgets('ProfileScreen_ShouldShowTheSoloTrial_WhenTheAccountHasOne', (
    tester,
  ) async {
    await openProfile(tester);

    expect(find.byKey(const Key('solo-trial')), findsOneWidget);
    expect(find.textContaining('Solo trial'), findsOneWidget);
  });

  testWidgets('ProfileScreen_ShouldShowNoTrial_WhenTheAccountHasNone', (
    tester,
  ) async {
    // Accounts made before the trial existed have none; no endpoint takes it away.
    await tester.given(
      () => server.sql(
        "update accounts.users set solo_trial_ends_at = null where id = '${rider.id}'",
      ),
    );

    await openProfile(tester);

    expect(find.byKey(const Key('solo-trial')), findsNothing);
  });

  testWidgets('SoloTrialBadge_ShouldSayItHasEnded_WhenTheDateIsPast', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: const [Locale('en'), Locale('it')],
          home: Scaffold(
            body: SoloTrialBadge(
              endsAt: DateTime.utc(2026, 11, 1),
              today: DateTime.utc(2026, 11, 13),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Solo trial · ended'), findsOneWidget);
  });
}
