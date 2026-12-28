import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/command.dart';
import 'package:velomine/core/failure.dart';
import 'package:velomine/core/result.dart';
import 'package:velomine_api/api.dart';

void main() {
  test('Result_ShouldCarryTheValue_WhenTheCallSucceeds', () async {
    final result = await Future.value(42).guard(FailureAction.general);

    expect(result, isA<Ok<int>>());
    expect(result.valueOrNull, 42);
    expect(result.failureOrNull, isNull);
  });

  test('Result_ShouldCarryTheKindOfFailure_WhenTheServerRejects', () async {
    for (final (status, body, kind) in [
      (409, 'conflict', FailureKind.conflict),
      (401, 'unauthorized', FailureKind.sessionEnded),
      // A 403 without the demo's code.
      (403, '{}', FailureKind.forbidden),
    ]) {
      final result = await Future<int>.error(ApiException(status, body))
          .guard(FailureAction.general);

      expect(result, isA<Failed<int>>(), reason: '$status');
      expect(result.failureOrNull?.kind, kind, reason: '$status');
      expect(result.valueOrNull, isNull, reason: '$status');
    }
  });

  test('Result_ShouldBeDemoLocked_WhenTheServerRefusesInDemoMode', () async {
    const body =
        '{"title":"Not available in the demo.","status":403,'
        '"detail":"This is switched off in the demo.","code":"demo_locked"}';
    final result = await Future<int>.error(ApiException(403, body))
        .guard(FailureAction.general);

    expect(result.failureOrNull?.kind, FailureKind.demoLocked);
  });

  test(
    'Result_ShouldNeedHealthConsent_WhenTheServerRefusesWithoutIt',
    () async {
      final result = await Future<int>.error(
        ApiException(403, '{"status":403,"code":"health_consent_required"}'),
      ).guard(FailureAction.uploadRide);

      expect(result.failureOrNull?.kind, FailureKind.healthConsentNeeded);
    },
  );

  test(
    'Result_ShouldReportUnreachable_WhenTheCallThrowsSomethingElse',
    () async {
      final result = await Future<int>.error(StateError('no network'))
          .guard(FailureAction.loadRides);

      expect(result.failureOrNull?.kind, FailureKind.unreachable);
      expect(result.failureOrNull?.action, FailureAction.loadRides);
    },
  );

  test('CommandState_ShouldReportTheOutcome_WhenTheCommandRuns', () {
    final running = const CommandState<int>.idle().start();
    expect(running.running, isTrue);
    expect(running.idle, isFalse);

    final failed = running.finish(
      const Failed(Failure(FailureKind.unreachable)),
    );
    expect(failed.running, isFalse);
    expect(failed.failed, isTrue);
    expect(failed.failure?.kind, FailureKind.unreachable);

    final completed = const CommandState<int>.idle().start().finish(
      const Ok(7),
    );
    expect(completed.completed, isTrue);
    expect(completed.value, 7);
  });
}
