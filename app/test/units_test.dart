import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/units.dart';

import 'app_harness.dart';
import 'real_server.dart';

void main() {
  late RealServer server;
  useRealServer((found) => server = found);

  testWidgets('Units_ShouldApplyTheAccountUnits_WhenSignedIn', (tester) async {
    final rider = await tester.given(
      () => server.add('rider@example.com', units: 'imperial'),
    );
    await startApp(tester, server, as: rider);

    expect(
      containerOf(tester).read(unitsChoiceViewModelProvider),
      Units.imperial,
    );
  });

  testWidgets('Units_ShouldBeMetric_WhenTheAccountNeverChose', (tester) async {
    final rider = await tester.given(() => server.add('rider@example.com'));
    await startApp(tester, server, as: rider);

    expect(
      containerOf(tester).read(unitsChoiceViewModelProvider),
      Units.metric,
    );
  });

  testWidgets('Units_ShouldForgetTheAccountUnits_WhenSignedOut', (
    tester,
  ) async {
    final rider = await tester.given(
      () => server.add('rider@example.com', units: 'imperial'),
    );
    await startApp(tester, server, as: rider);
    expect(
      containerOf(tester).read(unitsChoiceViewModelProvider),
      Units.imperial,
    );

    await openAccount(tester, 'sign-out');

    expect(
      containerOf(tester).read(unitsChoiceViewModelProvider),
      Units.metric,
    );
  });

  test('KnownUnits_ShouldFallBackToMetric_WhenTheValueIsUnknown', () {
    expect(knownUnits(null), Units.metric);
    expect(knownUnits('parsecs'), Units.metric);
    expect(knownUnits('imperial'), Units.imperial);
    expect(knownUnits('metric'), Units.metric);
  });
}
