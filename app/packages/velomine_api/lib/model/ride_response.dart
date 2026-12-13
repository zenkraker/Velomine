//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of velomine_api;

class RideResponse {
  /// Returns a new [RideResponse] instance.
  RideResponse({
    required this.id,
    required this.status,
    required this.error,
    required this.duplicateOf,
    required this.fileName,
    required this.uploadedAt,
    required this.startTime,
    required this.utcOffsetMinutes,
    required this.device,
    required this.discipline,
    required this.assist,
    required this.environment,
    required this.commute,
    required this.distanceM,
    required this.elapsedS,
    required this.movingS,
    required this.elevationGainM,
    required this.elevationLossM,
    required this.avgSpeedMs,
    required this.maxSpeedMs,
    required this.speedSource,
    required this.avgPowerW,
    required this.maxPowerW,
    required this.normalizedPowerW,
    required this.intensityFactor,
    required this.tss,
    required this.trimp,
    required this.avgHeartRate,
    required this.maxHeartRate,
    required this.avgCadence,
    required this.bikeId,
    required this.title,
    required this.description,
    required this.version,
    this.heartRateZones = const Optional.present(const []),
    this.powerZones = const Optional.present(const []),
    this.powerRecords = const Optional.present(const []),
    this.ftpSuggestionW = const Optional.absent(),
    this.ftpSuggestionEffortW = const Optional.absent(),
    this.ftpSuggestionMethod = const Optional.absent(),
    this.ftpSuggestionId = const Optional.absent(),
    this.heartRateNote = const Optional.absent(),
    this.minWPrimeBalanceJ = const Optional.absent(),
    this.wPrimeJ = const Optional.absent(),
    this.wPrimeRanOut = const Optional.absent(),
    this.wPrimeSetByRider = const Optional.absent(),
    this.efficiencyFactor = const Optional.absent(),
    this.decouplingPct = const Optional.absent(),
    this.steady = const Optional.absent(),
    this.heartRateMaxNote = const Optional.absent(),
    this.heartRateThresholdNote = const Optional.absent(),
    this.heartRateZoneModel = const Optional.absent(),
    this.heartRateZoneReferenceBpm = const Optional.absent(),
    this.heartRateZoneReferenceSource = const Optional.absent(),
    this.hrTss = const Optional.absent(),
    this.effortScore = const Optional.absent(),
    this.effortSource = const Optional.absent(),
    this.estimatedAvgPowerW = const Optional.absent(),
    this.training = const Optional.absent(),
  });

  final String id;

  final String status;

  final String? error;

  final String? duplicateOf;

  final String fileName;

  final DateTime uploadedAt;

  final DateTime? startTime;

  final int? utcOffsetMinutes;

  final String? device;

  final String? discipline;

  final String? assist;

  final String? environment;

  final bool? commute;

  final double? distanceM;

  final double? elapsedS;

  final double? movingS;

  final double? elevationGainM;

  final double? elevationLossM;

  final double? avgSpeedMs;

  final double? maxSpeedMs;

  final String? speedSource;

  final int? avgPowerW;

  final int? maxPowerW;

  final int? normalizedPowerW;

  final double? intensityFactor;

  final double? tss;

  final double? trimp;

  final int? avgHeartRate;

  final int? maxHeartRate;

  final int? avgCadence;

  final String? bikeId;

  final String? title;

  final String? description;

  final int version;

  final Optional<List<ZoneTime>?> heartRateZones;

  final Optional<List<ZoneTime>?> powerZones;

  final Optional<List<PowerRecord>?> powerRecords;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> ftpSuggestionW;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> ftpSuggestionEffortW;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> ftpSuggestionMethod;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> ftpSuggestionId;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> heartRateNote;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> minWPrimeBalanceJ;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> wPrimeJ;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<bool?> wPrimeRanOut;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<bool?> wPrimeSetByRider;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> efficiencyFactor;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> decouplingPct;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<bool?> steady;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> heartRateMaxNote;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> heartRateThresholdNote;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> heartRateZoneModel;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> heartRateZoneReferenceBpm;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> heartRateZoneReferenceSource;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> hrTss;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<double?> effortScore;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<String?> effortSource;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<int?> estimatedAvgPowerW;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  final Optional<TrainingRideMatch?> training;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RideResponse &&
    other.id == id &&
    other.status == status &&
    other.error == error &&
    other.duplicateOf == duplicateOf &&
    other.fileName == fileName &&
    other.uploadedAt == uploadedAt &&
    other.startTime == startTime &&
    other.utcOffsetMinutes == utcOffsetMinutes &&
    other.device == device &&
    other.discipline == discipline &&
    other.assist == assist &&
    other.environment == environment &&
    other.commute == commute &&
    other.distanceM == distanceM &&
    other.elapsedS == elapsedS &&
    other.movingS == movingS &&
    other.elevationGainM == elevationGainM &&
    other.elevationLossM == elevationLossM &&
    other.avgSpeedMs == avgSpeedMs &&
    other.maxSpeedMs == maxSpeedMs &&
    other.speedSource == speedSource &&
    other.avgPowerW == avgPowerW &&
    other.maxPowerW == maxPowerW &&
    other.normalizedPowerW == normalizedPowerW &&
    other.intensityFactor == intensityFactor &&
    other.tss == tss &&
    other.trimp == trimp &&
    other.avgHeartRate == avgHeartRate &&
    other.maxHeartRate == maxHeartRate &&
    other.avgCadence == avgCadence &&
    other.bikeId == bikeId &&
    other.title == title &&
    other.description == description &&
    other.version == version &&
    _deepEquality.equals(other.heartRateZones, heartRateZones) &&
    _deepEquality.equals(other.powerZones, powerZones) &&
    _deepEquality.equals(other.powerRecords, powerRecords) &&
    other.ftpSuggestionW == ftpSuggestionW &&
    other.ftpSuggestionEffortW == ftpSuggestionEffortW &&
    other.ftpSuggestionMethod == ftpSuggestionMethod &&
    other.ftpSuggestionId == ftpSuggestionId &&
    other.heartRateNote == heartRateNote &&
    other.minWPrimeBalanceJ == minWPrimeBalanceJ &&
    other.wPrimeJ == wPrimeJ &&
    other.wPrimeRanOut == wPrimeRanOut &&
    other.wPrimeSetByRider == wPrimeSetByRider &&
    other.efficiencyFactor == efficiencyFactor &&
    other.decouplingPct == decouplingPct &&
    other.steady == steady &&
    other.heartRateMaxNote == heartRateMaxNote &&
    other.heartRateThresholdNote == heartRateThresholdNote &&
    other.heartRateZoneModel == heartRateZoneModel &&
    other.heartRateZoneReferenceBpm == heartRateZoneReferenceBpm &&
    other.heartRateZoneReferenceSource == heartRateZoneReferenceSource &&
    other.hrTss == hrTss &&
    other.effortScore == effortScore &&
    other.effortSource == effortSource &&
    other.estimatedAvgPowerW == estimatedAvgPowerW &&
    other.training == training;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (status.hashCode) +
    (error == null ? 0 : error!.hashCode) +
    (duplicateOf == null ? 0 : duplicateOf!.hashCode) +
    (fileName.hashCode) +
    (uploadedAt.hashCode) +
    (startTime == null ? 0 : startTime!.hashCode) +
    (utcOffsetMinutes == null ? 0 : utcOffsetMinutes!.hashCode) +
    (device == null ? 0 : device!.hashCode) +
    (discipline == null ? 0 : discipline!.hashCode) +
    (assist == null ? 0 : assist!.hashCode) +
    (environment == null ? 0 : environment!.hashCode) +
    (commute == null ? 0 : commute!.hashCode) +
    (distanceM == null ? 0 : distanceM!.hashCode) +
    (elapsedS == null ? 0 : elapsedS!.hashCode) +
    (movingS == null ? 0 : movingS!.hashCode) +
    (elevationGainM == null ? 0 : elevationGainM!.hashCode) +
    (elevationLossM == null ? 0 : elevationLossM!.hashCode) +
    (avgSpeedMs == null ? 0 : avgSpeedMs!.hashCode) +
    (maxSpeedMs == null ? 0 : maxSpeedMs!.hashCode) +
    (speedSource == null ? 0 : speedSource!.hashCode) +
    (avgPowerW == null ? 0 : avgPowerW!.hashCode) +
    (maxPowerW == null ? 0 : maxPowerW!.hashCode) +
    (normalizedPowerW == null ? 0 : normalizedPowerW!.hashCode) +
    (intensityFactor == null ? 0 : intensityFactor!.hashCode) +
    (tss == null ? 0 : tss!.hashCode) +
    (trimp == null ? 0 : trimp!.hashCode) +
    (avgHeartRate == null ? 0 : avgHeartRate!.hashCode) +
    (maxHeartRate == null ? 0 : maxHeartRate!.hashCode) +
    (avgCadence == null ? 0 : avgCadence!.hashCode) +
    (bikeId == null ? 0 : bikeId!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (version.hashCode) +
    (heartRateZones.hashCode) +
    (powerZones.hashCode) +
    (powerRecords.hashCode) +
    (ftpSuggestionW == null ? 0 : ftpSuggestionW!.hashCode) +
    (ftpSuggestionEffortW == null ? 0 : ftpSuggestionEffortW!.hashCode) +
    (ftpSuggestionMethod == null ? 0 : ftpSuggestionMethod!.hashCode) +
    (ftpSuggestionId == null ? 0 : ftpSuggestionId!.hashCode) +
    (heartRateNote == null ? 0 : heartRateNote!.hashCode) +
    (minWPrimeBalanceJ == null ? 0 : minWPrimeBalanceJ!.hashCode) +
    (wPrimeJ == null ? 0 : wPrimeJ!.hashCode) +
    (wPrimeRanOut == null ? 0 : wPrimeRanOut!.hashCode) +
    (wPrimeSetByRider == null ? 0 : wPrimeSetByRider!.hashCode) +
    (efficiencyFactor == null ? 0 : efficiencyFactor!.hashCode) +
    (decouplingPct == null ? 0 : decouplingPct!.hashCode) +
    (steady == null ? 0 : steady!.hashCode) +
    (heartRateMaxNote == null ? 0 : heartRateMaxNote!.hashCode) +
    (heartRateThresholdNote == null ? 0 : heartRateThresholdNote!.hashCode) +
    (heartRateZoneModel == null ? 0 : heartRateZoneModel!.hashCode) +
    (heartRateZoneReferenceBpm == null ? 0 : heartRateZoneReferenceBpm!.hashCode) +
    (heartRateZoneReferenceSource == null ? 0 : heartRateZoneReferenceSource!.hashCode) +
    (hrTss == null ? 0 : hrTss!.hashCode) +
    (effortScore == null ? 0 : effortScore!.hashCode) +
    (effortSource == null ? 0 : effortSource!.hashCode) +
    (estimatedAvgPowerW == null ? 0 : estimatedAvgPowerW!.hashCode) +
    (training == null ? 0 : training!.hashCode);

  @override
  String toString() => 'RideResponse[id=$id, status=$status, error=$error, duplicateOf=$duplicateOf, fileName=$fileName, uploadedAt=$uploadedAt, startTime=$startTime, utcOffsetMinutes=$utcOffsetMinutes, device=$device, discipline=$discipline, assist=$assist, environment=$environment, commute=$commute, distanceM=$distanceM, elapsedS=$elapsedS, movingS=$movingS, elevationGainM=$elevationGainM, elevationLossM=$elevationLossM, avgSpeedMs=$avgSpeedMs, maxSpeedMs=$maxSpeedMs, speedSource=$speedSource, avgPowerW=$avgPowerW, maxPowerW=$maxPowerW, normalizedPowerW=$normalizedPowerW, intensityFactor=$intensityFactor, tss=$tss, trimp=$trimp, avgHeartRate=$avgHeartRate, maxHeartRate=$maxHeartRate, avgCadence=$avgCadence, bikeId=$bikeId, title=$title, description=$description, version=$version, heartRateZones=$heartRateZones, powerZones=$powerZones, powerRecords=$powerRecords, ftpSuggestionW=$ftpSuggestionW, ftpSuggestionEffortW=$ftpSuggestionEffortW, ftpSuggestionMethod=$ftpSuggestionMethod, ftpSuggestionId=$ftpSuggestionId, heartRateNote=$heartRateNote, minWPrimeBalanceJ=$minWPrimeBalanceJ, wPrimeJ=$wPrimeJ, wPrimeRanOut=$wPrimeRanOut, wPrimeSetByRider=$wPrimeSetByRider, efficiencyFactor=$efficiencyFactor, decouplingPct=$decouplingPct, steady=$steady, heartRateMaxNote=$heartRateMaxNote, heartRateThresholdNote=$heartRateThresholdNote, heartRateZoneModel=$heartRateZoneModel, heartRateZoneReferenceBpm=$heartRateZoneReferenceBpm, heartRateZoneReferenceSource=$heartRateZoneReferenceSource, hrTss=$hrTss, effortScore=$effortScore, effortSource=$effortSource, estimatedAvgPowerW=$estimatedAvgPowerW, training=$training]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'status'] = this.status;
    if (this.error != null) {
      json[r'error'] = this.error;
    } else {
      json[r'error'] = null;
    }
    if (this.duplicateOf != null) {
      json[r'duplicateOf'] = this.duplicateOf;
    } else {
      json[r'duplicateOf'] = null;
    }
      json[r'fileName'] = this.fileName;
      json[r'uploadedAt'] = this.uploadedAt.toUtc().toIso8601String();
    if (this.startTime != null) {
      json[r'startTime'] = this.startTime!.toUtc().toIso8601String();
    } else {
      json[r'startTime'] = null;
    }
    if (this.utcOffsetMinutes != null) {
      json[r'utcOffsetMinutes'] = this.utcOffsetMinutes;
    } else {
      json[r'utcOffsetMinutes'] = null;
    }
    if (this.device != null) {
      json[r'device'] = this.device;
    } else {
      json[r'device'] = null;
    }
    if (this.discipline != null) {
      json[r'discipline'] = this.discipline;
    } else {
      json[r'discipline'] = null;
    }
    if (this.assist != null) {
      json[r'assist'] = this.assist;
    } else {
      json[r'assist'] = null;
    }
    if (this.environment != null) {
      json[r'environment'] = this.environment;
    } else {
      json[r'environment'] = null;
    }
    if (this.commute != null) {
      json[r'commute'] = this.commute;
    } else {
      json[r'commute'] = null;
    }
    if (this.distanceM != null) {
      json[r'distanceM'] = this.distanceM;
    } else {
      json[r'distanceM'] = null;
    }
    if (this.elapsedS != null) {
      json[r'elapsedS'] = this.elapsedS;
    } else {
      json[r'elapsedS'] = null;
    }
    if (this.movingS != null) {
      json[r'movingS'] = this.movingS;
    } else {
      json[r'movingS'] = null;
    }
    if (this.elevationGainM != null) {
      json[r'elevationGainM'] = this.elevationGainM;
    } else {
      json[r'elevationGainM'] = null;
    }
    if (this.elevationLossM != null) {
      json[r'elevationLossM'] = this.elevationLossM;
    } else {
      json[r'elevationLossM'] = null;
    }
    if (this.avgSpeedMs != null) {
      json[r'avgSpeedMs'] = this.avgSpeedMs;
    } else {
      json[r'avgSpeedMs'] = null;
    }
    if (this.maxSpeedMs != null) {
      json[r'maxSpeedMs'] = this.maxSpeedMs;
    } else {
      json[r'maxSpeedMs'] = null;
    }
    if (this.speedSource != null) {
      json[r'speedSource'] = this.speedSource;
    } else {
      json[r'speedSource'] = null;
    }
    if (this.avgPowerW != null) {
      json[r'avgPowerW'] = this.avgPowerW;
    } else {
      json[r'avgPowerW'] = null;
    }
    if (this.maxPowerW != null) {
      json[r'maxPowerW'] = this.maxPowerW;
    } else {
      json[r'maxPowerW'] = null;
    }
    if (this.normalizedPowerW != null) {
      json[r'normalizedPowerW'] = this.normalizedPowerW;
    } else {
      json[r'normalizedPowerW'] = null;
    }
    if (this.intensityFactor != null) {
      json[r'intensityFactor'] = this.intensityFactor;
    } else {
      json[r'intensityFactor'] = null;
    }
    if (this.tss != null) {
      json[r'tss'] = this.tss;
    } else {
      json[r'tss'] = null;
    }
    if (this.trimp != null) {
      json[r'trimp'] = this.trimp;
    } else {
      json[r'trimp'] = null;
    }
    if (this.avgHeartRate != null) {
      json[r'avgHeartRate'] = this.avgHeartRate;
    } else {
      json[r'avgHeartRate'] = null;
    }
    if (this.maxHeartRate != null) {
      json[r'maxHeartRate'] = this.maxHeartRate;
    } else {
      json[r'maxHeartRate'] = null;
    }
    if (this.avgCadence != null) {
      json[r'avgCadence'] = this.avgCadence;
    } else {
      json[r'avgCadence'] = null;
    }
    if (this.bikeId != null) {
      json[r'bikeId'] = this.bikeId;
    } else {
      json[r'bikeId'] = null;
    }
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
      json[r'version'] = this.version;
    if (this.heartRateZones.isPresent) {
      final value = this.heartRateZones.value;
      json[r'heartRateZones'] = value;
    }
    if (this.powerZones.isPresent) {
      final value = this.powerZones.value;
      json[r'powerZones'] = value;
    }
    if (this.powerRecords.isPresent) {
      final value = this.powerRecords.value;
      json[r'powerRecords'] = value;
    }
    if (this.ftpSuggestionW.isPresent) {
      final value = this.ftpSuggestionW.value;
      json[r'ftpSuggestionW'] = value;
    }
    if (this.ftpSuggestionEffortW.isPresent) {
      final value = this.ftpSuggestionEffortW.value;
      json[r'ftpSuggestionEffortW'] = value;
    }
    if (this.ftpSuggestionMethod.isPresent) {
      final value = this.ftpSuggestionMethod.value;
      json[r'ftpSuggestionMethod'] = value;
    }
    if (this.ftpSuggestionId.isPresent) {
      final value = this.ftpSuggestionId.value;
      json[r'ftpSuggestionId'] = value;
    }
    if (this.heartRateNote.isPresent) {
      final value = this.heartRateNote.value;
      json[r'heartRateNote'] = value;
    }
    if (this.minWPrimeBalanceJ.isPresent) {
      final value = this.minWPrimeBalanceJ.value;
      json[r'minWPrimeBalanceJ'] = value;
    }
    if (this.wPrimeJ.isPresent) {
      final value = this.wPrimeJ.value;
      json[r'wPrimeJ'] = value;
    }
    if (this.wPrimeRanOut.isPresent) {
      final value = this.wPrimeRanOut.value;
      json[r'wPrimeRanOut'] = value;
    }
    if (this.wPrimeSetByRider.isPresent) {
      final value = this.wPrimeSetByRider.value;
      json[r'wPrimeSetByRider'] = value;
    }
    if (this.efficiencyFactor.isPresent) {
      final value = this.efficiencyFactor.value;
      json[r'efficiencyFactor'] = value;
    }
    if (this.decouplingPct.isPresent) {
      final value = this.decouplingPct.value;
      json[r'decouplingPct'] = value;
    }
    if (this.steady.isPresent) {
      final value = this.steady.value;
      json[r'steady'] = value;
    }
    if (this.heartRateMaxNote.isPresent) {
      final value = this.heartRateMaxNote.value;
      json[r'heartRateMaxNote'] = value;
    }
    if (this.heartRateThresholdNote.isPresent) {
      final value = this.heartRateThresholdNote.value;
      json[r'heartRateThresholdNote'] = value;
    }
    if (this.heartRateZoneModel.isPresent) {
      final value = this.heartRateZoneModel.value;
      json[r'heartRateZoneModel'] = value;
    }
    if (this.heartRateZoneReferenceBpm.isPresent) {
      final value = this.heartRateZoneReferenceBpm.value;
      json[r'heartRateZoneReferenceBpm'] = value;
    }
    if (this.heartRateZoneReferenceSource.isPresent) {
      final value = this.heartRateZoneReferenceSource.value;
      json[r'heartRateZoneReferenceSource'] = value;
    }
    if (this.hrTss.isPresent) {
      final value = this.hrTss.value;
      json[r'hrTss'] = value;
    }
    if (this.effortScore.isPresent) {
      final value = this.effortScore.value;
      json[r'effortScore'] = value;
    }
    if (this.effortSource.isPresent) {
      final value = this.effortSource.value;
      json[r'effortSource'] = value;
    }
    if (this.estimatedAvgPowerW.isPresent) {
      final value = this.estimatedAvgPowerW.value;
      json[r'estimatedAvgPowerW'] = value;
    }
    if (this.training.isPresent) {
      final value = this.training.value;
      json[r'training'] = value;
    }
    return json;
  }

  /// Clones this instance of [RideResponse] and returns a new one where some of the
  /// properties have changed.
  RideResponse copyWith({
    String? id,
    String? status,
    String? error,
    bool errorSetToNull = false,
    String? duplicateOf,
    bool duplicateOfSetToNull = false,
    String? fileName,
    DateTime? uploadedAt,
    DateTime? startTime,
    bool startTimeSetToNull = false,
    int? utcOffsetMinutes,
    bool utcOffsetMinutesSetToNull = false,
    String? device,
    bool deviceSetToNull = false,
    String? discipline,
    bool disciplineSetToNull = false,
    String? assist,
    bool assistSetToNull = false,
    String? environment,
    bool environmentSetToNull = false,
    bool? commute,
    bool commuteSetToNull = false,
    double? distanceM,
    bool distanceMSetToNull = false,
    double? elapsedS,
    bool elapsedSSetToNull = false,
    double? movingS,
    bool movingSSetToNull = false,
    double? elevationGainM,
    bool elevationGainMSetToNull = false,
    double? elevationLossM,
    bool elevationLossMSetToNull = false,
    double? avgSpeedMs,
    bool avgSpeedMsSetToNull = false,
    double? maxSpeedMs,
    bool maxSpeedMsSetToNull = false,
    String? speedSource,
    bool speedSourceSetToNull = false,
    int? avgPowerW,
    bool avgPowerWSetToNull = false,
    int? maxPowerW,
    bool maxPowerWSetToNull = false,
    int? normalizedPowerW,
    bool normalizedPowerWSetToNull = false,
    double? intensityFactor,
    bool intensityFactorSetToNull = false,
    double? tss,
    bool tssSetToNull = false,
    double? trimp,
    bool trimpSetToNull = false,
    int? avgHeartRate,
    bool avgHeartRateSetToNull = false,
    int? maxHeartRate,
    bool maxHeartRateSetToNull = false,
    int? avgCadence,
    bool avgCadenceSetToNull = false,
    String? bikeId,
    bool bikeIdSetToNull = false,
    String? title,
    bool titleSetToNull = false,
    String? description,
    bool descriptionSetToNull = false,
    int? version,
    Optional<List<ZoneTime>?>? heartRateZones,
    Optional<List<ZoneTime>?>? powerZones,
    Optional<List<PowerRecord>?>? powerRecords,
    Optional<int?>? ftpSuggestionW,
    Optional<int?>? ftpSuggestionEffortW,
    Optional<String?>? ftpSuggestionMethod,
    Optional<String?>? ftpSuggestionId,
    Optional<String?>? heartRateNote,
    Optional<int?>? minWPrimeBalanceJ,
    Optional<int?>? wPrimeJ,
    Optional<bool?>? wPrimeRanOut,
    Optional<bool?>? wPrimeSetByRider,
    Optional<double?>? efficiencyFactor,
    Optional<double?>? decouplingPct,
    Optional<bool?>? steady,
    Optional<String?>? heartRateMaxNote,
    Optional<String?>? heartRateThresholdNote,
    Optional<String?>? heartRateZoneModel,
    Optional<int?>? heartRateZoneReferenceBpm,
    Optional<String?>? heartRateZoneReferenceSource,
    Optional<double?>? hrTss,
    Optional<double?>? effortScore,
    Optional<String?>? effortSource,
    Optional<int?>? estimatedAvgPowerW,
    Optional<TrainingRideMatch?>? training,
  }) => RideResponse(
    id: id ?? this.id,
    status: status ?? this.status,
    error: errorSetToNull ? null : error ?? this.error,
    duplicateOf: duplicateOfSetToNull ? null : duplicateOf ?? this.duplicateOf,
    fileName: fileName ?? this.fileName,
    uploadedAt: uploadedAt ?? this.uploadedAt,
    startTime: startTimeSetToNull ? null : startTime ?? this.startTime,
    utcOffsetMinutes: utcOffsetMinutesSetToNull ? null : utcOffsetMinutes ?? this.utcOffsetMinutes,
    device: deviceSetToNull ? null : device ?? this.device,
    discipline: disciplineSetToNull ? null : discipline ?? this.discipline,
    assist: assistSetToNull ? null : assist ?? this.assist,
    environment: environmentSetToNull ? null : environment ?? this.environment,
    commute: commuteSetToNull ? null : commute ?? this.commute,
    distanceM: distanceMSetToNull ? null : distanceM ?? this.distanceM,
    elapsedS: elapsedSSetToNull ? null : elapsedS ?? this.elapsedS,
    movingS: movingSSetToNull ? null : movingS ?? this.movingS,
    elevationGainM: elevationGainMSetToNull ? null : elevationGainM ?? this.elevationGainM,
    elevationLossM: elevationLossMSetToNull ? null : elevationLossM ?? this.elevationLossM,
    avgSpeedMs: avgSpeedMsSetToNull ? null : avgSpeedMs ?? this.avgSpeedMs,
    maxSpeedMs: maxSpeedMsSetToNull ? null : maxSpeedMs ?? this.maxSpeedMs,
    speedSource: speedSourceSetToNull ? null : speedSource ?? this.speedSource,
    avgPowerW: avgPowerWSetToNull ? null : avgPowerW ?? this.avgPowerW,
    maxPowerW: maxPowerWSetToNull ? null : maxPowerW ?? this.maxPowerW,
    normalizedPowerW: normalizedPowerWSetToNull ? null : normalizedPowerW ?? this.normalizedPowerW,
    intensityFactor: intensityFactorSetToNull ? null : intensityFactor ?? this.intensityFactor,
    tss: tssSetToNull ? null : tss ?? this.tss,
    trimp: trimpSetToNull ? null : trimp ?? this.trimp,
    avgHeartRate: avgHeartRateSetToNull ? null : avgHeartRate ?? this.avgHeartRate,
    maxHeartRate: maxHeartRateSetToNull ? null : maxHeartRate ?? this.maxHeartRate,
    avgCadence: avgCadenceSetToNull ? null : avgCadence ?? this.avgCadence,
    bikeId: bikeIdSetToNull ? null : bikeId ?? this.bikeId,
    title: titleSetToNull ? null : title ?? this.title,
    description: descriptionSetToNull ? null : description ?? this.description,
    version: version ?? this.version,
    heartRateZones: heartRateZones ?? this.heartRateZones,
    powerZones: powerZones ?? this.powerZones,
    powerRecords: powerRecords ?? this.powerRecords,
    ftpSuggestionW: ftpSuggestionW ?? this.ftpSuggestionW,
    ftpSuggestionEffortW: ftpSuggestionEffortW ?? this.ftpSuggestionEffortW,
    ftpSuggestionMethod: ftpSuggestionMethod ?? this.ftpSuggestionMethod,
    ftpSuggestionId: ftpSuggestionId ?? this.ftpSuggestionId,
    heartRateNote: heartRateNote ?? this.heartRateNote,
    minWPrimeBalanceJ: minWPrimeBalanceJ ?? this.minWPrimeBalanceJ,
    wPrimeJ: wPrimeJ ?? this.wPrimeJ,
    wPrimeRanOut: wPrimeRanOut ?? this.wPrimeRanOut,
    wPrimeSetByRider: wPrimeSetByRider ?? this.wPrimeSetByRider,
    efficiencyFactor: efficiencyFactor ?? this.efficiencyFactor,
    decouplingPct: decouplingPct ?? this.decouplingPct,
    steady: steady ?? this.steady,
    heartRateMaxNote: heartRateMaxNote ?? this.heartRateMaxNote,
    heartRateThresholdNote: heartRateThresholdNote ?? this.heartRateThresholdNote,
    heartRateZoneModel: heartRateZoneModel ?? this.heartRateZoneModel,
    heartRateZoneReferenceBpm: heartRateZoneReferenceBpm ?? this.heartRateZoneReferenceBpm,
    heartRateZoneReferenceSource: heartRateZoneReferenceSource ?? this.heartRateZoneReferenceSource,
    hrTss: hrTss ?? this.hrTss,
    effortScore: effortScore ?? this.effortScore,
    effortSource: effortSource ?? this.effortSource,
    estimatedAvgPowerW: estimatedAvgPowerW ?? this.estimatedAvgPowerW,
    training: training ?? this.training,
  );

  /// Returns a new [RideResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static RideResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "RideResponse[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "RideResponse[id]" has a null value in JSON.');
        assert(json.containsKey(r'status'), 'Required key "RideResponse[status]" is missing from JSON.');
        assert(json[r'status'] != null, 'Required key "RideResponse[status]" has a null value in JSON.');
        assert(json.containsKey(r'error'), 'Required key "RideResponse[error]" is missing from JSON.');
        assert(json.containsKey(r'duplicateOf'), 'Required key "RideResponse[duplicateOf]" is missing from JSON.');
        assert(json.containsKey(r'fileName'), 'Required key "RideResponse[fileName]" is missing from JSON.');
        assert(json[r'fileName'] != null, 'Required key "RideResponse[fileName]" has a null value in JSON.');
        assert(json.containsKey(r'uploadedAt'), 'Required key "RideResponse[uploadedAt]" is missing from JSON.');
        assert(json[r'uploadedAt'] != null, 'Required key "RideResponse[uploadedAt]" has a null value in JSON.');
        assert(json.containsKey(r'startTime'), 'Required key "RideResponse[startTime]" is missing from JSON.');
        assert(json.containsKey(r'utcOffsetMinutes'), 'Required key "RideResponse[utcOffsetMinutes]" is missing from JSON.');
        assert(json.containsKey(r'device'), 'Required key "RideResponse[device]" is missing from JSON.');
        assert(json.containsKey(r'discipline'), 'Required key "RideResponse[discipline]" is missing from JSON.');
        assert(json.containsKey(r'assist'), 'Required key "RideResponse[assist]" is missing from JSON.');
        assert(json.containsKey(r'environment'), 'Required key "RideResponse[environment]" is missing from JSON.');
        assert(json.containsKey(r'commute'), 'Required key "RideResponse[commute]" is missing from JSON.');
        assert(json.containsKey(r'distanceM'), 'Required key "RideResponse[distanceM]" is missing from JSON.');
        assert(json.containsKey(r'elapsedS'), 'Required key "RideResponse[elapsedS]" is missing from JSON.');
        assert(json.containsKey(r'movingS'), 'Required key "RideResponse[movingS]" is missing from JSON.');
        assert(json.containsKey(r'elevationGainM'), 'Required key "RideResponse[elevationGainM]" is missing from JSON.');
        assert(json.containsKey(r'elevationLossM'), 'Required key "RideResponse[elevationLossM]" is missing from JSON.');
        assert(json.containsKey(r'avgSpeedMs'), 'Required key "RideResponse[avgSpeedMs]" is missing from JSON.');
        assert(json.containsKey(r'maxSpeedMs'), 'Required key "RideResponse[maxSpeedMs]" is missing from JSON.');
        assert(json.containsKey(r'speedSource'), 'Required key "RideResponse[speedSource]" is missing from JSON.');
        assert(json.containsKey(r'avgPowerW'), 'Required key "RideResponse[avgPowerW]" is missing from JSON.');
        assert(json.containsKey(r'maxPowerW'), 'Required key "RideResponse[maxPowerW]" is missing from JSON.');
        assert(json.containsKey(r'normalizedPowerW'), 'Required key "RideResponse[normalizedPowerW]" is missing from JSON.');
        assert(json.containsKey(r'intensityFactor'), 'Required key "RideResponse[intensityFactor]" is missing from JSON.');
        assert(json.containsKey(r'tss'), 'Required key "RideResponse[tss]" is missing from JSON.');
        assert(json.containsKey(r'trimp'), 'Required key "RideResponse[trimp]" is missing from JSON.');
        assert(json.containsKey(r'avgHeartRate'), 'Required key "RideResponse[avgHeartRate]" is missing from JSON.');
        assert(json.containsKey(r'maxHeartRate'), 'Required key "RideResponse[maxHeartRate]" is missing from JSON.');
        assert(json.containsKey(r'avgCadence'), 'Required key "RideResponse[avgCadence]" is missing from JSON.');
        assert(json.containsKey(r'bikeId'), 'Required key "RideResponse[bikeId]" is missing from JSON.');
        assert(json.containsKey(r'title'), 'Required key "RideResponse[title]" is missing from JSON.');
        assert(json.containsKey(r'description'), 'Required key "RideResponse[description]" is missing from JSON.');
        assert(json.containsKey(r'version'), 'Required key "RideResponse[version]" is missing from JSON.');
        assert(json[r'version'] != null, 'Required key "RideResponse[version]" has a null value in JSON.');
        return true;
      }());

      return RideResponse(
        id: mapValueOfType<String>(json, r'id')!,
        status: mapValueOfType<String>(json, r'status')!,
        error: mapValueOfType<String>(json, r'error'),
        duplicateOf: mapValueOfType<String>(json, r'duplicateOf'),
        fileName: mapValueOfType<String>(json, r'fileName')!,
        uploadedAt: mapDateTime(json, r'uploadedAt', r'')!,
        startTime: mapDateTime(json, r'startTime', r''),
        utcOffsetMinutes: mapValueOfType<int>(json, r'utcOffsetMinutes'),
        device: mapValueOfType<String>(json, r'device'),
        discipline: mapValueOfType<String>(json, r'discipline'),
        assist: mapValueOfType<String>(json, r'assist'),
        environment: mapValueOfType<String>(json, r'environment'),
        commute: mapValueOfType<bool>(json, r'commute'),
        distanceM: mapValueOfType<double>(json, r'distanceM'),
        elapsedS: mapValueOfType<double>(json, r'elapsedS'),
        movingS: mapValueOfType<double>(json, r'movingS'),
        elevationGainM: mapValueOfType<double>(json, r'elevationGainM'),
        elevationLossM: mapValueOfType<double>(json, r'elevationLossM'),
        avgSpeedMs: mapValueOfType<double>(json, r'avgSpeedMs'),
        maxSpeedMs: mapValueOfType<double>(json, r'maxSpeedMs'),
        speedSource: mapValueOfType<String>(json, r'speedSource'),
        avgPowerW: mapValueOfType<int>(json, r'avgPowerW'),
        maxPowerW: mapValueOfType<int>(json, r'maxPowerW'),
        normalizedPowerW: mapValueOfType<int>(json, r'normalizedPowerW'),
        intensityFactor: mapValueOfType<double>(json, r'intensityFactor'),
        tss: mapValueOfType<double>(json, r'tss'),
        trimp: mapValueOfType<double>(json, r'trimp'),
        avgHeartRate: mapValueOfType<int>(json, r'avgHeartRate'),
        maxHeartRate: mapValueOfType<int>(json, r'maxHeartRate'),
        avgCadence: mapValueOfType<int>(json, r'avgCadence'),
        bikeId: mapValueOfType<String>(json, r'bikeId'),
        title: mapValueOfType<String>(json, r'title'),
        description: mapValueOfType<String>(json, r'description'),
        version: mapValueOfType<int>(json, r'version')!,
        heartRateZones: json.containsKey(r'heartRateZones') ? Optional.present(ZoneTime.listFromJson(json[r'heartRateZones'])) : const Optional.absent(),
        powerZones: json.containsKey(r'powerZones') ? Optional.present(ZoneTime.listFromJson(json[r'powerZones'])) : const Optional.absent(),
        powerRecords: json.containsKey(r'powerRecords') ? Optional.present(PowerRecord.listFromJson(json[r'powerRecords'])) : const Optional.absent(),
        ftpSuggestionW: json.containsKey(r'ftpSuggestionW') ? Optional.present(json[r'ftpSuggestionW'] == null ? null : int.parse('${json[r'ftpSuggestionW']}')) : const Optional.absent(),
        ftpSuggestionEffortW: json.containsKey(r'ftpSuggestionEffortW') ? Optional.present(json[r'ftpSuggestionEffortW'] == null ? null : int.parse('${json[r'ftpSuggestionEffortW']}')) : const Optional.absent(),
        ftpSuggestionMethod: json.containsKey(r'ftpSuggestionMethod') ? Optional.present(mapValueOfType<String>(json, r'ftpSuggestionMethod')) : const Optional.absent(),
        ftpSuggestionId: json.containsKey(r'ftpSuggestionId') ? Optional.present(mapValueOfType<String>(json, r'ftpSuggestionId')) : const Optional.absent(),
        heartRateNote: json.containsKey(r'heartRateNote') ? Optional.present(mapValueOfType<String>(json, r'heartRateNote')) : const Optional.absent(),
        minWPrimeBalanceJ: json.containsKey(r'minWPrimeBalanceJ') ? Optional.present(json[r'minWPrimeBalanceJ'] == null ? null : int.parse('${json[r'minWPrimeBalanceJ']}')) : const Optional.absent(),
        wPrimeJ: json.containsKey(r'wPrimeJ') ? Optional.present(json[r'wPrimeJ'] == null ? null : int.parse('${json[r'wPrimeJ']}')) : const Optional.absent(),
        wPrimeRanOut: json.containsKey(r'wPrimeRanOut') ? Optional.present(mapValueOfType<bool>(json, r'wPrimeRanOut')) : const Optional.absent(),
        wPrimeSetByRider: json.containsKey(r'wPrimeSetByRider') ? Optional.present(mapValueOfType<bool>(json, r'wPrimeSetByRider')) : const Optional.absent(),
        efficiencyFactor: json.containsKey(r'efficiencyFactor') ? Optional.present(mapValueOfType<double>(json, r'efficiencyFactor')) : const Optional.absent(),
        decouplingPct: json.containsKey(r'decouplingPct') ? Optional.present(mapValueOfType<double>(json, r'decouplingPct')) : const Optional.absent(),
        steady: json.containsKey(r'steady') ? Optional.present(mapValueOfType<bool>(json, r'steady')) : const Optional.absent(),
        heartRateMaxNote: json.containsKey(r'heartRateMaxNote') ? Optional.present(mapValueOfType<String>(json, r'heartRateMaxNote')) : const Optional.absent(),
        heartRateThresholdNote: json.containsKey(r'heartRateThresholdNote') ? Optional.present(mapValueOfType<String>(json, r'heartRateThresholdNote')) : const Optional.absent(),
        heartRateZoneModel: json.containsKey(r'heartRateZoneModel') ? Optional.present(mapValueOfType<String>(json, r'heartRateZoneModel')) : const Optional.absent(),
        heartRateZoneReferenceBpm: json.containsKey(r'heartRateZoneReferenceBpm') ? Optional.present(json[r'heartRateZoneReferenceBpm'] == null ? null : int.parse('${json[r'heartRateZoneReferenceBpm']}')) : const Optional.absent(),
        heartRateZoneReferenceSource: json.containsKey(r'heartRateZoneReferenceSource') ? Optional.present(mapValueOfType<String>(json, r'heartRateZoneReferenceSource')) : const Optional.absent(),
        hrTss: json.containsKey(r'hrTss') ? Optional.present(mapValueOfType<double>(json, r'hrTss')) : const Optional.absent(),
        effortScore: json.containsKey(r'effortScore') ? Optional.present(mapValueOfType<double>(json, r'effortScore')) : const Optional.absent(),
        effortSource: json.containsKey(r'effortSource') ? Optional.present(mapValueOfType<String>(json, r'effortSource')) : const Optional.absent(),
        estimatedAvgPowerW: json.containsKey(r'estimatedAvgPowerW') ? Optional.present(json[r'estimatedAvgPowerW'] == null ? null : int.parse('${json[r'estimatedAvgPowerW']}')) : const Optional.absent(),
        training: json.containsKey(r'training') ? Optional.present(TrainingRideMatch.fromJson(json[r'training'])) : const Optional.absent(),
      );
    }
    return null;
  }

  static List<RideResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RideResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RideResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RideResponse> mapFromJson(dynamic json) {
    final map = <String, RideResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = RideResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RideResponse-objects as value to a dart map
  static Map<String, List<RideResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RideResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RideResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'status',
    'error',
    'duplicateOf',
    'fileName',
    'uploadedAt',
    'startTime',
    'utcOffsetMinutes',
    'device',
    'discipline',
    'assist',
    'environment',
    'commute',
    'distanceM',
    'elapsedS',
    'movingS',
    'elevationGainM',
    'elevationLossM',
    'avgSpeedMs',
    'maxSpeedMs',
    'speedSource',
    'avgPowerW',
    'maxPowerW',
    'normalizedPowerW',
    'intensityFactor',
    'tss',
    'trimp',
    'avgHeartRate',
    'maxHeartRate',
    'avgCadence',
    'bikeId',
    'title',
    'description',
    'version',
  };
}

