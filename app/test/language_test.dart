import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/language_choice.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  useRealServer((found) => server = found);

  testWidgets('App_ShouldApplyTheAccountLanguage_WhenSignedIn', (tester) async {
    final rider = await tester.given(
      () => server.add('rider@example.com', language: 'it'),
    );
    await startApp(tester, server, as: rider);

    expect(containerOf(tester).read(languageChoiceViewModelProvider), 'it');
  });

  testWidgets('App_ShouldForgetTheAccountLanguage_WhenSignedOut', (
    tester,
  ) async {
    final rider = await tester.given(
      () => server.add('rider@example.com', language: 'it'),
    );
    await startApp(tester, server, as: rider);
    expect(containerOf(tester).read(languageChoiceViewModelProvider), 'it');

    await openAccount(tester, 'sign-out');

    expect(containerOf(tester).read(languageChoiceViewModelProvider), isNull);
  });
}
