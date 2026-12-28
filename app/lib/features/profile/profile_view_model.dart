import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/messages_view_model.dart';
import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/telemetry.dart';
import '../bikes/bikes_view_models.dart';
import '../home/home_view_model.dart';
import '../notifications/notifications_view_model.dart';
import '../progress/progress_view_models.dart' as progress;
import '../progress/progress_view_models.dart'
    show
        powerCurveViewModelProvider,
        readinessViewModelProvider,
        totalsViewModelProvider;
import '../rides/rides_view_model.dart';
import '../training/goals_view_model.dart';
import '../training/training_view_model.dart' as plan;
import 'profile_data.dart';
import 'profile_state.dart';

part 'profile_view_model.g.dart';

/// The member's profile. Kept alive for the session; a sign-out rebuilds it
/// empty, so the next account never sees the last one's numbers.
@Riverpod(keepAlive: true)
class ProfileViewModel extends _$ProfileViewModel {
  @override
  ProfileState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const ProfileState();
    Future.microtask(load);
    return const ProfileState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final profileResult = await ref.read(profileDataProvider).profile();
    final telemetryResult = await ref.read(profileDataProvider).telemetry();
    if (!ref.mounted) return;
    state = switch (profileResult) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(profileResult),
        profile: value,
        telemetry: telemetryResult.valueOrNull ?? state.telemetry,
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

  /// Withdrawing deletes every activity on the server, so whatever showed them is read again.
  Future<void> setHealthConsent(bool allowed) async {
    final result = await ref.run(
      state.healthConsentSave,
      (save) => state = state.copyWith(healthConsentSave: save),
      () => ref.read(profileDataProvider).setHealthConsent(allowed),
    );
    if (result == null) return;
    if (result.value case final me?) ref.read(sessionProvider).adoptMe(me);
    if (!allowed) {
      ref
        ..invalidate(ridesViewModelProvider)
        ..invalidate(bikesViewModelProvider)
        ..invalidate(totalsViewModelProvider)
        ..invalidate(progress.trainingViewModelProvider)
        ..invalidate(powerCurveViewModelProvider)
        ..invalidate(readinessViewModelProvider)
        ..invalidate(plan.trainingViewModelProvider)
        ..invalidate(goalsViewModelProvider)
        ..invalidate(notificationsViewModelProvider)
        ..invalidate(homeViewModelProvider);
    }
    await load();
  }

  Future<bool> setTelemetry({required bool crash, required bool usage}) async {
    final result = await ref.run(
      state.telemetrySave,
      (telemetrySave) => state = state.copyWith(telemetrySave: telemetrySave),
      () => ref
          .read(profileDataProvider)
          .setTelemetry(crash: crash, usage: usage),
      saved: true,
    );
    if (result == null) return false;

    final value = result.value;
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
    final result = await ref.run(
      state.save,
      (save) => state = state.copyWith(save: save),
      () => ref.read(profileDataProvider).save(request),
    );
    if (result == null) return false;
    state = state.copyWith(profile: result.value);
    // The title bar shows the member's name, so it is read again.
    await ref.read(sessionProvider).refreshMe();
    return true;
  }

  /// Asks for a download link for all of the member's data, or null when a
  /// message says why.
  Future<String?> exportLink() async {
    final result = await ref.run(
      state.export,
      (export) => state = state.copyWith(export: export),
      () => ref.read(profileDataProvider).exportLink(),
    );
    if (result == null) return null;
    return result.valueOrNull;
  }

  /// Deletes the account and every ride. A wrong password or email, or being
  /// the last admin, arrives as a message.
  Future<bool> deleteAccount({String? password, String? confirmEmail}) async {
    final result = await ref.run(
      state.delete,
      (delete) => state = state.copyWith(delete: delete),
      () => ref
          .read(profileDataProvider)
          .deleteAccount(password: password, confirmEmail: confirmEmail),
    );
    if (result == null) return false;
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
}
