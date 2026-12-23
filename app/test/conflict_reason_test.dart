import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/failure.dart';
import 'package:velomine/core/result.dart';
import 'package:velomine/l10n/generated/app_localizations_en.dart';
import 'package:velomine_api/api.dart';

String _conflict(String code) =>
    '{"title":"One or more errors occurred!","status":409,'
    '"errors":{"generalErrors":["The server sentence."]},"code":"$code"}';

void main() {
  final l10n = AppLocalizationsEn();

  test('ServerReason_ShouldReadTheCode_WhenTheBodyCarriesOne', () {
    expect(serverReason(_conflict('club_full')), 'club_full');
  });

  test('ServerReason_ShouldBeNull_WhenTheBodyHasNoCodeOrIsNotJson', () {
    expect(serverReason(null), isNull);
    expect(serverReason('{"status":409}'), isNull);
    expect(serverReason('not json "code"'), isNull);
    expect(serverReason('{"code":""}'), isNull);
    expect(serverReason('{"code":7}'), isNull);
  });

  for (final (code, text) in [
    ('club_full', l10n.joinClubFull),
    ('club_plan_ended', l10n.joinClubPlanEnded),
    ('already_in_club', l10n.joinAlready),
    ('sole_club_owner', l10n.failureSoleClubOwner),
  ]) {
    test('FailureText_ShouldUseTheLocalizedSentence_When409Is_$code', () async {
      final result = await Future<int>.error(ApiException(409, _conflict(code)))
          .guard(FailureAction.joinClub);

      expect(result.failureOrNull?.reason, code);
      expect(failureText(l10n, result.failureOrNull!), text);
    });
  }

  test(
    'FailureText_ShouldNameTheSupportedFormats_WhenTheFileIsRefused',
    () async {
      final result = await Future<int>.error(
        ApiException(400, '{"status":400,"code":"unsupported_format"}'),
      ).guard(FailureAction.uploadRide);

      expect(
        failureText(l10n, result.failureOrNull!),
        l10n.rideErrorUnsupported,
      );
    },
  );

  test(
    'FailureText_ShouldFallBackToTheServerText_WhenTheCodeIsUnknown',
    () async {
      final result = await Future<int>.error(
        ApiException(409, _conflict('something_new')),
      ).guard(FailureAction.joinClub);

      expect(conflictReasonText(l10n, 'something_new'), isNull);
      expect(failureText(l10n, result.failureOrNull!), 'The server sentence.');
    },
  );

  test('FailureText_ShouldSayConflict_WhenThereIsNeitherCodeNorText', () async {
    final result = await Future<int>.error(ApiException(409, '{"status":409}'))
        .guard(FailureAction.joinClub);

    expect(failureText(l10n, result.failureOrNull!), l10n.failureConflict);
  });
}
