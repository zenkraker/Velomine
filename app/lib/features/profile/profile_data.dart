import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';

part 'profile_data.g.dart';

/// The profile endpoints as values: the ViewModel never sees an exception.
class ProfileData {
  ProfileData(this._api, this._rides);

  final AccountsApi _api;
  final RidesApi _rides;

  Future<Result<ProfileResponse?>> profile() =>
      _api.getProfile().guard(FailureAction.loadProfile);

  /// When the ride a test FTP came from started; null when it cannot be read, and the note then uses the day
  /// the FTP was set.
  Future<DateTime?> rideStart(String id) async {
    final ride = await _rides.getRide(id).guard(FailureAction.loadProfile);
    return ride.valueOrNull?.startTime;
  }

  /// A ride's own local date: its start plus the offset it recorded, not the phone's zone. Null when it cannot be
  /// read.
  Future<DateTime?> rideLocalDate(String id) async {
    final ride = (await _rides.getRide(id).guard(FailureAction.loadProfile))
        .valueOrNull;
    if (ride?.startTime case final start?) {
      return start.add(Duration(minutes: ride!.utcOffsetMinutes ?? 0));
    }
    return null;
  }

  Future<Result<TelemetryResponse?>> telemetry() =>
      _api.getTelemetry().guard(FailureAction.loadProfile);

  Future<Result<TelemetryResponse?>> setTelemetry({
    required bool crash,
    required bool usage,
  }) => _api
      .setTelemetry(SetTelemetryRequest(crash: crash, usage: usage))
      .guard(FailureAction.saveProfile);

  Future<Result<ProfileResponse?>> save(UpdateProfileRequest request) =>
      _api.updateProfile(request).guard(FailureAction.saveProfile);

  /// Sets the maximum (`max`) or the threshold heart rate the rider typed.
  Future<Result<ProfileResponse?>> setHeartRate(String kind, int bpm) => _api
      .setHeartRate(kind, SetHeartRateRequest(bpm: bpm))
      .guard(FailureAction.saveProfile);

  /// Back to the estimate: no set value.
  Future<Result<ProfileResponse?>> clearHeartRate(String kind) =>
      _api.clearHeartRate(kind).guard(FailureAction.saveProfile);

  /// The rider's own critical power (watts) and W′ (joules), used instead of the fit; both are always sent together.
  Future<Result<void>> setCriticalPower(int criticalPowerW, int wPrimeJ) => _api
      .setCriticalPower(
        SetCriticalPowerRequest(
          criticalPowerW: criticalPowerW,
          wPrimeJ: wPrimeJ,
        ),
      )
      .guard(FailureAction.saveProfile);

  /// Back to the fit.
  Future<Result<void>> clearCriticalPower() =>
      _api.clearCriticalPower().guard(FailureAction.saveProfile);

  /// The zones in use: the bounds of each set, whether they are the rider's own, and the watts or bpm they give.
  Future<Result<ZonesResponse?>> zones() =>
      _api.getZones().guard(FailureAction.loadProfile);

  /// The rider's own bounds for one set, as fractions of the reference; the answer is every set again.
  Future<Result<ZonesResponse?>> setZones(String set, List<double> bounds) =>
      _api
          .setZones(set, SetZonesRequest(bounds: bounds))
          .guard(FailureAction.saveProfile);

  /// Back to the standard bounds for one set.
  Future<Result<ZonesResponse?>> resetZones(String set) =>
      _api.resetZones(set).guard(FailureAction.saveProfile);

  /// Allows health data, or withdraws it, which deletes every activity and training number on the server.
  Future<Result<MeResponse?>> setHealthConsent(bool allowed) => _api
      .setHealthConsent(SetHealthConsentRequest(allowed: allowed))
      .guard(FailureAction.saveHealthConsent);

  Future<Result<String?>> exportLink() async =>
      (await _api.createExportLink().guard(FailureAction.prepareData))
          .map((link) => link?.path);

  Future<Result<Failure?>> changePassword(
    String current,
    String newPassword,
  ) async {
    final result = await _api
        .changePassword(
          ChangePasswordRequest(
            currentPassword: current.trim(),
            newPassword: newPassword.trim(),
          ),
        )
        .guard(FailureAction.changePassword);
    return result.map((_) => null);
  }

  /// Deleting answers with meanings of its own: the password or email did not
  /// match, and neither the last admin nor the owner of a club with other
  /// members may go.
  Future<Result<void>> deleteAccount({
    String? password,
    String? confirmEmail,
  }) async {
    try {
      await _api.deleteMyAccount(
        DeleteMyAccountRequest(
          password: password?.trim(),
          confirmEmail: confirmEmail?.trim(),
        ),
      );
      return const Ok(null);
    } on ApiException catch (e) {
      return Failed(
        Failure(
          switch (e.code) {
            401 => FailureKind.sessionEnded,
            403 when isDemoLocked(e.message) => FailureKind.demoLocked,
            403 => FailureKind.wrongConfirmation,
            409 when serverReason(e.message) == null => FailureKind.lastAdmin,
            _ => failureKindFor(e.code, e.message),
          },
          code: e.code,
          action: FailureAction.deleteAccount,
          detail: serverDetail(e.message),
          reason: serverReason(e.message),
        ),
      );
    } on Object {
      return const Failed(
        Failure(FailureKind.unreachable, action: FailureAction.deleteAccount),
      );
    }
  }
}

@Riverpod(keepAlive: true)
ProfileData profileData(Ref ref) {
  final session = ref.watch(sessionProvider);
  return ProfileData(session.accounts, session.rides);
}
