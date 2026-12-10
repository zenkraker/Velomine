import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/features/rides/ride_title.dart';
import 'package:velomine/l10n/generated/app_localizations.dart';
import 'package:velomine_api/api.dart';

RideResponse ride({
  String? title,
  String startTime = '2026-11-01T07:30:00Z',
  int? utcOffsetMinutes,
  String? discipline,
  String? assist,
  String? environment,
  bool? commute,
}) => RideResponse.fromJson({
  // The response always carries every key, null when unknown.
  for (final key in _keys.split(' ')) key: null,
  'id': 'r1',
  'status': 'ready',
  'fileName': 'morning.fit',
  'uploadedAt': startTime,
  'version': 1,
  'title': title,
  'startTime': startTime,
  'utcOffsetMinutes': utcOffsetMinutes,
  'discipline': discipline,
  'assist': assist,
  'environment': environment,
  'commute': commute,
})!;

const _keys =
    'id status error duplicateOf fileName uploadedAt startTime utcOffsetMinutes device discipline assist environment commute distanceM elapsedS movingS elevationGainM elevationLossM avgSpeedMs maxSpeedMs speedSource avgPowerW maxPowerW normalizedPowerW intensityFactor tss trimp avgHeartRate maxHeartRate avgCadence bikeId title description version heartRateZones powerZones powerRecords ftpSuggestionW ftpSuggestionEffortW ftpSuggestionMethod ftpSuggestionId heartRateNote minWPrimeBalanceJ wPrimeJ efficiencyFactor decouplingPct steady heartRateMaxNote heartRateThresholdNote heartRateZoneModel heartRateZoneReferenceBpm heartRateZoneReferenceSource hrTss effortScore effortSource estimatedAvgPowerW training';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final it = lookupAppLocalizations(const Locale('it'));

  test('RideTitle_ShouldPreferTheMembersWords_WhenTheRideHasATitle', () {
    expect(
      rideTitle(en, ride(title: 'Dawn patrol', discipline: 'gravel')),
      'Dawn patrol',
    );
  });

  test('RideTitle_ShouldNameTheRideByItsHourAndType_WhenItHasNoTitle', () {
    // 07:30 UTC with no recorded offset is read on the device's clock; the offset here keeps it morning.
    expect(
      rideTitle(en, ride(discipline: 'gravel', utcOffsetMinutes: 0)),
      'Morning gravel activity',
    );
    expect(
      rideTitle(
        en,
        ride(
          discipline: 'road',
          startTime: '2026-11-01T18:00:00Z',
          utcOffsetMinutes: 0,
        ),
      ),
      'Evening road activity',
    );
    expect(
      rideTitle(
        en,
        ride(
          discipline: 'mountain',
          startTime: '2026-11-01T23:00:00Z',
          utcOffsetMinutes: 0,
        ),
      ),
      'Night mountain bike activity',
    );
  });

  test('RideTitle_ShouldSayWhatKindOfRideItWas_WhenSeveralKindsApply', () {
    // A commute says more than the surface; indoor or virtual says more than both.
    expect(
      rideTitle(
        en,
        ride(discipline: 'road', commute: true, utcOffsetMinutes: 0),
      ),
      'Morning commute',
    );
    expect(
      rideTitle(
        en,
        ride(discipline: 'road', environment: 'indoor', utcOffsetMinutes: 0),
      ),
      'Morning indoor activity',
    );
    expect(
      rideTitle(en, ride(assist: 'ebike', utcOffsetMinutes: 0)),
      'Morning e-bike activity',
    );
    expect(rideTitle(en, ride(utcOffsetMinutes: 0)), 'Morning activity');
  });

  test('RideTitle_ShouldFollowTheShownLanguage_WhenTheNameIsMadeUp', () {
    expect(
      rideTitle(it, ride(discipline: 'gravel', utcOffsetMinutes: 0)),
      'Attività gravel del mattino',
    );
  });
}
