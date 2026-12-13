import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/format.dart' show poundsPerKg;
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/units.dart';
import '../../core/user_message.dart';
import '../accounts/heart_rate_source_text.dart';
import '../profile/profile_data.dart';
import '../profile/profile_view_model.dart';
import '../progress/progress_data.dart';
import '../progress/progress_view_models.dart';
import 'my_condition_state.dart';

part 'my_condition_view_model.g.dart';

/// Plan › My Condition: every number Velomine calculates with, each saved on its own as the rider leaves it. Kept
/// alive for the session so a save that is still on its way when the page is left still finishes; a sign-out
/// rebuilds it empty.
@Riverpod(keepAlive: true)
class MyConditionViewModel extends _$MyConditionViewModel {
  int _messageId = 0;
  int _loadGeneration = 0;

  @override
  MyConditionState build() {
    ref.watch(signedInUserIdProvider);
    return const MyConditionState();
  }

  ProfileData get _profileData => ref.read(profileDataProvider);
  ProgressData get _progressData => ref.read(progressDataProvider);

  /// Reads everything the page shows. The numbers on screen stay while it runs.
  Future<void> load() async {
    final generation = ++_loadGeneration;
    state = state.copyWith(load: state.load.start());
    final (profile, zones, ftpSuggestion, heartRateSuggestions, curve) = await (
      _profileData.profile(),
      _profileData.zones(),
      _progressData.ftpSuggestion(),
      _progressData.heartRateSuggestions(),
      // The Power page's own read, over the longest range it allows: does any ride have power.
      _progressData.powerCurve(730),
    ).wait;
    if (!ref.mounted || generation != _loadGeneration) return;
    state = state.copyWith(
      load: state.load.finish(profile),
      profile: profile.valueOrNull,
      zones: zones.valueOrNull,
      ftpSuggestion: ftpSuggestion.valueOrNull,
      keepFtpSuggestion: false,
      hasPowerRides: curve.valueOrNull?.hasPower,
      curve: curve.valueOrNull,
      heartRateSuggestions: heartRateSuggestions.valueOrNull ?? const [],
    );
    await _readRideDates(generation);
  }

  /// The dates of the rides behind the numbers, for the line under each field. A ride that cannot be read has no date.
  Future<void> _readRideDates(int generation) async {
    final profile = state.profile;
    if (profile == null) return;
    Future<DateTime?> measured(String? source, String? rideId) async =>
        source != 'measured' || rideId == null
        ? null
        : _profileData.rideLocalDate(rideId);
    final ftpRideId = profile.ftpRideId.orElse(null);
    final (ftpStart, maxHeartRate, thresholdHeartRate) = await (
      ftpRideId == null ? Future.value() : _profileData.rideStart(ftpRideId),
      measured(
        profile.maxHeartRateSource.orElse(null),
        profile.maxHeartRateRideId.orElse(null),
      ),
      measured(
        profile.thresholdHeartRateSource.orElse(null),
        profile.thresholdHeartRateRideId.orElse(null),
      ),
    ).wait;
    final suggestions = <String, DateTime>{};
    for (final rideId in [
      ?state.ftpSuggestion?.rideId,
      for (final s in state.heartRateSuggestions) s.rideId,
    ]) {
      if (await _profileData.rideLocalDate(rideId) case final date?) {
        suggestions[rideId] = date;
      }
    }
    if (!ref.mounted || generation != _loadGeneration) return;
    state = state.copyWith(
      rides: (
        ftpStart: ftpStart,
        maxHeartRate: maxHeartRate,
        thresholdHeartRate: thresholdHeartRate,
        suggestions: suggestions,
      ),
    );
  }

  /// An empty box means "not set"; anything else must be a number in range.
  static (bool ok, num? value) _read(
    String text,
    num min,
    num max, {
    bool whole = true,
  }) {
    final t = text.trim().replaceAll(',', '.');
    if (t.isEmpty) return (true, null);
    final n = whole ? int.tryParse(t) : double.tryParse(t);
    return n == null || n < min || n > max ? (false, null) : (true, n);
  }

  /// Saves FTP, weight or year of birth when its field is left. Only that field is checked and sent; the others keep
  /// what the account holds, and a value the account already holds sends nothing. Weight is typed in [units].
  /// Whether the save went through.
  Future<bool> saveField(
    ConditionField field,
    String text, {
    required Units units,
  }) async {
    final profile = state.profile;
    if (profile == null) return false;
    final ftp = _read(text, 30, 1000);
    final birthYear = _read(text, 1900, DateTime.now().year - 10);
    // The range is the server's, in kilograms, whichever unit was typed. Rounded to the tenth the server keeps before
    // the check and the send, so 44 lb (19.958 kg) is the 20.0 kg it accepts rather than a value it refuses.
    final typed = double.tryParse(text.trim().replaceAll(',', '.'));
    final weightKg = typed == null
        ? null
        : ((units == Units.imperial ? typed / poundsPerKg : typed) * 10)
                  .round() /
              10;
    final weightOk = weightKg == null || (weightKg >= 20 && weightKg <= 300);
    // Weight is compared at the one decimal the field shows, so a value typed back in another unit is not resent.
    final (valid, changed) = switch (field) {
      ConditionField.ftp => (ftp.$1, ftp.$2?.toInt() != profile.ftpW),
      ConditionField.weight => (
        weightOk,
        weightKg?.toStringAsFixed(1) != profile.weightKg?.toStringAsFixed(1),
      ),
      ConditionField.birthYear => (
        birthYear.$1,
        birthYear.$2?.toInt() != profile.birthYear,
      ),
      _ => (false, false),
    };
    if (!valid) {
      state = state.copyWith(problem: field);
      return false;
    }
    if (state.problem == field) state = state.copyWith(clearProblem: true);
    if (!changed) return false;

    state = state.copyWith(save: state.save.start());
    final result = await _profileData.save(
      UpdateProfileRequest(
        displayName: profile.displayName,
        ftpW: field == ConditionField.ftp ? ftp.$2?.toInt() : profile.ftpW,
        weightKg: field == ConditionField.weight ? weightKg : profile.weightKg,
        birthYear: field == ConditionField.birthYear
            ? birthYear.$2?.toInt()
            : profile.birthYear,
        timeZone: profile.timeZone,
        firstDayOfWeek: profile.firstDayOfWeek,
      ),
    );
    return _saved(result, save: true);
  }

  /// The critical power and W′ fields, saved together once both hold a valid value. Both emptied goes back to the fit;
  /// one filled and the other empty waits for the other. W′ is typed in kJ. A value out of the server's range is
  /// refused here and never sent. Whether a save went through.
  Future<bool> saveCriticalPower(String cpText, String wPrimeText) async {
    final curve = state.curve;
    if (curve == null) return false;
    final cp = _read(cpText, 50, 600);
    final kj = _read(wPrimeText, 3, 50, whole: false);
    if (!cp.$1 || !kj.$1) {
      state = state.copyWith(
        problem: cp.$1 ? ConditionField.wPrime : ConditionField.criticalPower,
      );
      return false;
    }
    if (state.problem
        case ConditionField.criticalPower || ConditionField.wPrime) {
      state = state.copyWith(clearProblem: true);
    }
    final cpW = cp.$2?.toInt();
    final wPrimeJ = kj.$2 == null ? null : (kj.$2! * 1000).round();
    final ownW = curve.riderCriticalPowerW.orElse(null);
    final ownJ = curve.riderWPrimeJ.orElse(null);
    final set = ownW != null && ownJ != null;
    if (cpW == null && wPrimeJ == null) {
      if (!set) return false;
    } else if (cpW == null ||
        wPrimeJ == null ||
        (cpW == ownW && wPrimeJ == ownJ)) {
      return false;
    }

    state = state.copyWith(criticalPowerSave: state.criticalPowerSave.start());
    final result = await (cpW == null
        ? _profileData.clearCriticalPower()
        : _profileData.setCriticalPower(cpW, wPrimeJ!));
    if (!ref.mounted) return false;
    state = state.copyWith(
      criticalPowerSave: state.criticalPowerSave.finish(result),
    );
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    if (result case Failed(:final failure)) {
      mark.hide();
      _fail(failure);
      return false;
    }
    mark.show();
    ref.invalidate(powerCurveViewModelProvider);
    final fresh = await _progressData.powerCurve(730);
    if (!ref.mounted) return false;
    state = state.copyWith(curve: fresh.valueOrNull);
    return true;
  }

  /// One heart-rate field left: a number that is not what is set is saved as the rider's own, an emptied field goes
  /// back to the estimate, and a field still holding the set value (or only showing the estimate as its hint) writes
  /// nothing. The range is the server's, so a number outside it never leaves the phone.
  Future<bool> commitHeartRate(ConditionField field, String text) async {
    final profile = state.profile;
    if (profile == null) return false;
    final isMax = field == ConditionField.maxHeartRate;
    final (min, max) = isMax ? (120, 230) : (90, 220);
    final typed = int.tryParse(text.trim());
    if (typed != null && (typed < min || typed > max)) {
      state = state.copyWith(problem: field);
      return false;
    }
    state = state.copyWith(clearProblem: true);
    // The server fills both numbers with the value in use, estimate included: only a set source makes that value the
    // rider's or a ride's, so a typed estimate is a rider's own number and is saved.
    final source = isMax
        ? profile.maxHeartRateSource.orElse(null)
        : profile.thresholdHeartRateSource.orElse(null);
    final set = heartRateIsSet(source)
        ? (isMax
              ? profile.maxHeartRate
              : profile.thresholdHeartRate.orElse(null))
        : null;
    if (typed == null ? !heartRateIsSet(source) : typed == set) return false;
    final kind = isMax ? 'max' : 'threshold';
    state = state.copyWith(heartRate: state.heartRate.start());
    final result = await (typed == null
        ? _profileData.clearHeartRate(kind)
        : _profileData.setHeartRate(kind, typed));
    return _saved(result, save: false);
  }

  /// Takes the profile a save answered with, shows or hides the app's "Saved." mark, and reads what depends on the
  /// numbers again: the zones, and the profile the account page sends back when it saves the name.
  Future<bool> _saved(
    Result<ProfileResponse?> result, {
    required bool save,
  }) async {
    if (!ref.mounted) return false;
    state = save
        ? state.copyWith(save: state.save.finish(result))
        : state.copyWith(heartRate: state.heartRate.finish(result));
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    if (result case Failed(:final failure)) {
      mark.hide();
      _fail(failure);
      return false;
    }
    mark.show();
    state = state.copyWith(profile: result.valueOrNull);
    await _refreshAfterChange();
    return true;
  }

  Future<void> _refreshAfterChange() async {
    ref.invalidate(profileViewModelProvider);
    final zones = await _profileData.zones();
    if (!ref.mounted) return;
    state = state.copyWith(zones: zones.valueOrNull);
    await _readRideDates(_loadGeneration);
  }

  /// Every FTP the rider has had, newest first, for the history sheet; and the day of each ride it names.
  Future<Result<FtpHistoryResponse?>> ftpHistory() =>
      _progressData.ftpHistory();
  Future<Result<Map<String, DateTime>>> ftpRideDates(
    FtpHistoryResponse history,
  ) => _progressData.ftpRideDates(history);

  /// Adopts the FTP a ride suggests as the rider's own.
  Future<void> useFtpSuggestion(String id) =>
      _answer(() => _progressData.acceptFtpSuggestion(id), ftp: true);

  Future<void> dismissFtpSuggestion(String id) =>
      _answer(() => _progressData.dismissFtpSuggestion(id));

  /// Adopts a heart-rate number a ride suggests: it becomes measured, from that ride.
  Future<void> useHeartRateSuggestion(String id) =>
      _answer(() => _progressData.acceptHeartRateSuggestion(id));

  Future<void> dismissHeartRateSuggestion(String id) =>
      _answer(() => _progressData.dismissHeartRateSuggestion(id));

  Future<void> _answer(
    Future<Result<Object?>> Function() call, {
    bool ftp = false,
  }) async {
    if (state.answer.running) return;
    state = state.copyWith(answer: state.answer.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(answer: state.answer.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return;
    }
    // Past TSS stays as it was; zones and new load use the new value.
    if (ftp) {
      ref
        ..invalidate(powerCurveViewModelProvider)
        ..invalidate(trainingViewModelProvider);
    }
    await load();
    ref.invalidate(profileViewModelProvider);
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
    final result = await call(_profileData);
    if (!ref.mounted) return const Failure(FailureKind.failed);
    state = state.copyWith(
      zonesSave: state.zonesSave.finish(result),
      zones: result.valueOrNull ?? state.zones,
    );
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
