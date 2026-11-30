import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/telemetry.dart';
import '../../core/user_message.dart';
import '../accounts/heart_rate_source_text.dart';
import 'profile_data.dart';
import 'profile_state.dart';

part 'profile_view_model.g.dart';

/// The member's profile. Kept alive for the session; a sign-out rebuilds it
/// empty, so the next account never sees the last one's numbers.
@Riverpod(keepAlive: true)
class ProfileViewModel extends _$ProfileViewModel {
  int _messageId = 0;

  @override
  ProfileState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const ProfileState();
    Future.microtask(load);
    return const ProfileState();
  }

  /// When the ride a test FTP came from started, for the note under the FTP field.
  Future<DateTime?> rideStart(String id) =>
      ref.read(profileDataProvider).rideStart(id);

  /// The local date of the ride a measured heart rate came from, for the line under its field.
  Future<DateTime?> rideLocalDate(String id) =>
      ref.read(profileDataProvider).rideLocalDate(id);

  /// One heart-rate field left: a number that is not what is set is saved as the rider's own, an emptied field goes
  /// back to the estimate, and a field still holding the set value (or only showing the estimate as its hint) writes
  /// nothing.
  Future<bool> commitHeartRate(String kind, String text) async {
    final profile = state.profile;
    final isMax = kind == 'max';
    // The server fills both numbers with the value in use, estimate included: only a set source makes that value the
    // rider's or a ride's, so a typed estimate is a rider's own number and is saved.
    final source = isMax
        ? profile?.maxHeartRateSource.orElse(null)
        : profile?.thresholdHeartRateSource.orElse(null);
    final set = heartRateIsSet(source)
        ? (isMax
              ? profile?.maxHeartRate
              : profile?.thresholdHeartRate.orElse(null))
        : null;
    final typed = int.tryParse(text.trim());
    if (typed == null) {
      return heartRateIsSet(source) && await setHeartRate(kind, null);
    }
    return typed != set && await setHeartRate(kind, typed);
  }

  /// Sets one heart-rate number, or sends null to go back to the estimate. The answer is the whole profile.
  Future<bool> setHeartRate(String kind, int? bpm) async {
    if (state.heartRate.running) return false;
    state = state.copyWith(heartRate: state.heartRate.start());
    final data = ref.read(profileDataProvider);
    final result = await (bpm == null
        ? data.clearHeartRate(kind)
        : data.setHeartRate(kind, bpm));
    if (!ref.mounted) return false;
    state = state.copyWith(
      heartRate: state.heartRate.finish(result),
      profile: result.valueOrNull ?? state.profile,
    );
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  /// Saves the rider's own bounds for one set. Null on success, or the failure for the sheet to word.
  Future<Failure?> setZones(String set, List<double> bounds) =>
      _saveZones((data) => data.setZones(set, bounds));

  /// Back to the standard bounds for one set.
  Future<Failure?> resetZones(String set) =>
      _saveZones((data) => data.resetZones(set));

  Future<Failure?> _saveZones(
    Future<Result<ZonesResponse?>> Function(ProfileData data) call,
  ) async {
    if (state.zonesSave.running) return const Failure(FailureKind.failed);
    state = state.copyWith(zonesSave: state.zonesSave.start());
    final result = await call(ref.read(profileDataProvider));
    if (!ref.mounted) return const Failure(FailureKind.failed);
    state = state.copyWith(
      zonesSave: state.zonesSave.finish(result),
      zones: result.valueOrNull ?? state.zones,
    );
    return result.failureOrNull;
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final profileResult = await ref.read(profileDataProvider).profile();
    final telemetryResult = await ref.read(profileDataProvider).telemetry();
    final zonesResult = await ref.read(profileDataProvider).zones();
    if (!ref.mounted) return;
    state = switch (profileResult) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(profileResult),
        profile: value,
        telemetry: telemetryResult.valueOrNull ?? state.telemetry,
        zones: zonesResult.valueOrNull ?? state.zones,
      ),
      Failed() => state.copyWith(load: state.load.finish(profileResult)),
    };

    if (telemetryResult case Ok(value: final value?)) {
      final crash = value.consentRequired ? false : value.crash;
      final usage = value.consentRequired ? false : value.usage;
      final dsn = ref.read(sessionProvider).serverInfo?.sentryDsn;
      await ref
          .read(telemetryStoreProvider)
          .write(
            TelemetryChoice(
              crash: crash,
              usage: usage,
              dsn: dsn,
              termsVersion: value.version,
            ),
          );
      if (!crash && !usage) await ref.read(telemetryRuntimeProvider).close();
    }
  }

  Future<bool> setTelemetry({required bool crash, required bool usage}) async {
    if (state.telemetrySave.running) return false;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = state.copyWith(telemetrySave: state.telemetrySave.start());
    final result = await ref
        .read(profileDataProvider)
        .setTelemetry(crash: crash, usage: usage);
    if (result.failureOrNull == null) {
      mark.show();
    } else {
      mark.hide();
    }
    if (!ref.mounted) return false;
    state = state.copyWith(telemetrySave: state.telemetrySave.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }

    final value = result.valueOrNull;
    state = state.copyWith(telemetry: value);
    final dsn = ref.read(sessionProvider).serverInfo?.sentryDsn;
    await ref
        .read(telemetryStoreProvider)
        .write(
          TelemetryChoice(
            crash: crash,
            usage: usage,
            dsn: dsn,
            termsVersion: value?.version ?? 0,
          ),
        );
    if (!crash && !usage) await ref.read(telemetryRuntimeProvider).close();
    return true;
  }

  Future<bool> save(UpdateProfileRequest request) async {
    if (state.save.running) return false;
    state = state.copyWith(save: state.save.start());
    final result = await ref.read(profileDataProvider).save(request);
    if (!ref.mounted) return false;
    if (result case Failed(:final failure)) {
      state = state.copyWith(save: state.save.finish(result));
      _fail(failure);
      return false;
    }
    state = state.copyWith(
      save: state.save.finish(result),
      profile: result.valueOrNull,
    );
    // The title bar shows the member's name, so it is read again.
    await ref.read(sessionProvider).refreshMe();
    return true;
  }

  /// Asks for a download link for all of the member's data, or null when a
  /// message says why.
  Future<String?> exportLink() async {
    if (state.export.running) return null;
    state = state.copyWith(export: state.export.start());
    final result = await ref.read(profileDataProvider).exportLink();
    if (!ref.mounted) return null;
    state = state.copyWith(export: state.export.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull;
  }

  /// Deletes the account and every ride. A wrong password or email, or being
  /// the last admin, arrives as a message.
  Future<bool> deleteAccount({String? password, String? confirmEmail}) async {
    if (state.delete.running) return false;
    state = state.copyWith(delete: state.delete.start());
    final result = await ref
        .read(profileDataProvider)
        .deleteAccount(password: password, confirmEmail: confirmEmail);
    if (!ref.mounted) return false;
    state = state.copyWith(delete: state.delete.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  /// Returns null on success, or the failure for the dialog to word.
  Future<Failure?> changePassword(String current, String newPassword) async {
    if (state.password.running) {
      return const Failure(FailureKind.failed);
    }
    state = state.copyWith(password: state.password.start());
    final result = await ref
        .read(profileDataProvider)
        .changePassword(current, newPassword);
    if (!ref.mounted) return const Failure(FailureKind.failed);
    state = state.copyWith(password: state.password.finish(result));
    return result.failureOrNull;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}
