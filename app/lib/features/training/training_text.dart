import 'package:velomine_api/api.dart';

import '../../core/format.dart';
import '../../core/units.dart';
import '../../l10n/generated/app_localizations.dart';
import 'value_units.dart';

/// The words of the training screens. The server sends every rider-facing session and goal text in English and
/// Italian together, so the app picks the pair by the language it is showing instead of
/// holding a second copy. Only the words around them are in `app_en.arb` and `app_it.arb`.
String trainingText(
  AppLocalizations l10n, {
  required String english,
  required String italian,
}) => l10n.localeName.startsWith('it') ? italian : english;

/// The session's plain name, never the recipe code or the technical term.
String sessionName(AppLocalizations l10n, TrainingWeekSession session) =>
    trainingText(
      l10n,
      english: session.englishName,
      italian: session.italianName,
    );

/// The one line under the session's name: what it is, in plain words.
String sessionLine(AppLocalizations l10n, TrainingWeekSession session) =>
    trainingText(
      l10n,
      english: session.englishLine,
      italian: session.italianLine,
    );

/// A line the server sends under the targets, when a number cannot be given or needs explaining.
String noteText(AppLocalizations l10n, SessionNote note) =>
    trainingText(l10n, english: note.english, italian: note.italian);

/// A week's own line: the easy week, or that the plan gets more personal as rides come in.
String weekNoteText(AppLocalizations l10n, TrainingNote note) =>
    trainingText(l10n, english: note.english, italian: note.italian);

/// The set the rider follows today: the first main block, else the first block of a session without one.
BlockTarget? mainBlock(TrainingWeekSession session) =>
    session.blocks.where((block) => block.role == 'main').firstOrNull ??
    session.blocks.firstOrNull;

/// One target range as a line reads it: "220–235 W", "220 W" when both ends agree.
String _range(int low, int high, String unit) =>
    low == high ? '$low $unit' : '$low–$high $unit';

/// "220–235 W", or "220 W" when both ends agree.
String wattRange(int low, int high) => _range(low, high, 'W');

/// "152–160 bpm", marked as estimated when the server says the heart rate is.
String heartRateRange(
  AppLocalizations l10n,
  int low,
  int high, {
  required bool estimated,
}) {
  final range = _range(low, high, 'bpm');
  return estimated ? '$range (${l10n.trainingEstimated})' : range;
}

/// "220–235 W", or "220 W" when both ends agree. Null without a watt target, which a rider without a power meter
/// has: `SessionNotes.AddPowerMeter` says why instead.
String? wattTarget(BlockTarget block) =>
    switch ((block.wattsLow, block.wattsHigh)) {
      (final low?, final high?) => wattRange(low, high),
      _ => null,
    };

/// "152–160 bpm", marked as estimated when the server says the heart rate is.
String? heartRateTarget(
  AppLocalizations l10n,
  BlockTarget block, {
  required bool estimated,
}) {
  if (block.heartRateLow case final low?) {
    return heartRateRange(
      l10n,
      low,
      block.heartRateHigh ?? low,
      estimated: estimated,
    );
  }
  // An effort of two minutes or less has no heart-rate target: the session says heart rate lags there.
  return null;
}

/// "feel 5–6", always with its words: the scale alone says nothing.
String feelTarget(AppLocalizations l10n, BlockTarget block) =>
    block.feelLow == block.feelHigh
    ? l10n.trainingFeel('${block.feelLow}')
    : l10n.trainingFeel('${block.feelLow}–${block.feelHigh}');

/// One block's three targets on one line, the ones it has and in the order the rider reads them.
String targetLine(
  AppLocalizations l10n,
  BlockTarget block, {
  required bool estimated,
}) => [
  ?wattTarget(block),
  ?heartRateTarget(l10n, block, estimated: estimated),
  feelTarget(l10n, block),
].join(' · ');

/// A session's length as the design writes it: "1 h 15", "1 h", "40 min", from the day's minutes.
String sessionLength(int minutes) {
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  if (hours == 0) return '$rest min';
  return rest == 0 ? '$hours h' : '$hours h ${rest.toString().padLeft(2, '0')}';
}

/// How a session is going, as the page header says it: "done", "skipped", "planned".
String sessionStateWord(AppLocalizations l10n, String state) => switch (state) {
  'done' => l10n.trainingStateDone,
  'easy' => l10n.trainingStateEasy,
  'moved' => l10n.trainingStateMoved,
  'skipped' => l10n.trainingStateSkipped,
  'missed' => l10n.trainingStateMissed,
  _ => l10n.trainingStatePlanned,
};

/// A word as it reads inside a sentence: "No time" becomes "no time", as the mock-ups write it.
String lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

/// The state as the week's badge reads it, with the score once a ride ticked the session: "Done · 92", "Skipped",
/// or null while it is still planned, because the name alone is the plan.
String? sessionState(AppLocalizations l10n, TrainingWeekSession session) {
  if (session.state == 'planned') return null;
  if (session.state == 'done') {
    final score = session.result.orElse(null)?.score;
    return score == null
        ? l10n.trainingStateDone
        : l10n.trainingStateDoneScore(score);
  }
  // A moved session says the day it left, when the server knows it.
  final from = session.movedFrom.orElse(null);
  if (session.state == 'moved' && from != null) {
    return l10n.trainingStateMovedFrom(
      weekdayAbbr(from, locale: l10n.localeName),
    );
  }
  return sessionStateWord(l10n, session.state);
}

/// Why today was made easy, in the four ways the owner approved. The check-in's own answers never reach the app: the
/// server sends this reason and nothing else.
String easyReasonText(AppLocalizations l10n, String reason) => switch (reason) {
  'slept_poorly' => l10n.trainingEasySleptPoorly,
  'tired' => l10n.trainingEasyTired,
  'sore' => l10n.trainingEasySore,
  'asked' => l10n.trainingEasyAsked,
  _ => l10n.trainingEasyFormLow,
};

/// "Easy today: you slept poorly. The hard day moves to Thursday.": the one line that says why today changed, on the
/// today card and in the notification.
String easyLine(AppLocalizations l10n, String reason, {DateTime? movedTo}) {
  final line = l10n.trainingEasyLine(easyReasonText(l10n, reason));
  if (movedTo == null) return line;
  return '$line ${l10n.trainingEasyMoved(weekdayLong(l10n, movedTo))}';
}

/// A day as a line names it: "Thursday", "giovedì".
///
String weekdayLong(AppLocalizations l10n, DateTime date) =>
    weekdayName(date, locale: l10n.localeName);

/// A day with its weekday, as the session page's sub-line and its move sheet name it:
/// "Thursday 27 Nov".
String dayWithWeekday(AppLocalizations l10n, DateTime date) =>
    '${weekdayLong(l10n, date)} ${dayNumber(date)} ${monthShort(date)}';

/// Why a day cannot take a session, as the move sheet says it under the day.
String moveRefusalText(AppLocalizations l10n, String reason) =>
    switch (reason) {
      'next_to_hard' => l10n.trainingMoveRefusedHard,
      'next_to_long_ride' => l10n.trainingMoveRefusedLongRide,
      'too_many_loaded_days' => l10n.trainingMoveRefusedLoaded,
      _ => l10n.trainingMoveRefusedSession,
    };

/// Why the rider skipped a session, in the words their own picker offers: "Tired", "Ill or injured", "No time",
/// "Other". A coach's plan card reads a skipped day through this same function, so the two screens spell it alike.
String trainingSkipReason(AppLocalizations l10n, String reason) =>
    switch (reason) {
      'tired' => l10n.trainingSkipReasonTired,
      'ill' => l10n.trainingSkipReasonIll,
      'no_time' => l10n.trainingSkipReasonNoTime,
      _ => l10n.trainingSkipReasonOther,
    };

// ---------------------------------------------------------------------------------------------------------------------
// The Training page and a session's page

/// A long-term goal's name: its kind, as the goal's tile and the week's sentence say it.
String goalKindName(AppLocalizations l10n, String kind) => switch (kind) {
  'faster' => l10n.homeGoalFaster,
  'endurance' => l10n.homeGoalEndurance,
  _ => l10n.homeGoalFitter,
};

/// What a long-term goal measures: fitness, the best 20 minutes, or the longest ride.
String goalMeasureName(AppLocalizations l10n, String measure) =>
    switch (measure) {
      'best_20min_power' => l10n.goalMeasureBest20,
      'longest_ride' => l10n.goalMeasureLongest,
      _ => l10n.goalMeasureFitness,
    };

/// A long-term goal's number as its measure writes it: watts, a distance, or fitness points.
({String value, String? unit}) longTermMeasure(
  Units units,
  String measure,
  double? value,
) => switch (measure) {
  'best_20min_power' => (
    value: value == null ? '–' : '${value.round()}',
    unit: 'W',
  ),
  'longest_ride' => distanceParts(units, value),
  _ => (value: value == null ? '–' : decimal(value, 0), unit: null),
};

String longTermMeasureText(Units units, String measure, double value) {
  final parts = longTermMeasure(units, measure, value);
  return [parts.value, ?parts.unit].join(' ');
}

/// "262 → 300 W": where the goal started and where it is aimed, the unit once. Without a start, the target alone.
String longTermRange(
  Units units,
  String measure,
  double? start,
  double target,
) {
  final to = longTermMeasure(units, measure, target);
  final text = [to.value, ?to.unit].join(' ');
  return start == null
      ? text
      : '${longTermMeasure(units, measure, start).value} → $text';
}

/// A distance as the long ride's line writes it: "85 km", never "85.0 km" for a round number.
String roundDistance(Units units, double metres) {
  final value = distanceIn(units, metres);
  return '${decimal(value, value == value.roundToDouble() ? 0 : 1)} ${distanceUnit(units)}';
}

/// "About 85 km · 1400 m climbing", for the sessions that carry them; null for any other.
String? aboutLine(
  AppLocalizations l10n,
  Units units,
  TrainingWeekSession session,
) {
  final distance = session.aboutDistanceM.orElse(null);
  final climbing = session.aboutClimbingM.orElse(null);
  final parts = [
    if (distance != null) l10n.trainingAbout(roundDistance(units, distance)),
    if (climbing != null) l10n.trainingClimbing(elevation(units, climbing)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// The words of an effort code, in the rider's language.
String effortWords(AppLocalizations l10n, String words) => switch (words) {
  'very_easy' => l10n.trainingEffortVeryEasy,
  'easy' => l10n.trainingEffortEasy,
  'steady' => l10n.trainingEffortSteady,
  'hard' => l10n.trainingEffortHard,
  _ => l10n.trainingEffortVeryHard,
};

/// An effort as the rider can follow it, the first the data allows: watts, else a heart-rate range (marked when it
/// is estimated), else words. Never a speed.
String? effortText(
  AppLocalizations l10n, {
  int? wattsLow,
  int? wattsHigh,
  int? heartRateLow,
  int? heartRateHigh,
  String? words,
  bool estimated = false,
}) {
  if (wattsLow != null) return wattRange(wattsLow, wattsHigh ?? wattsLow);
  if (heartRateLow != null) {
    return heartRateRange(
      l10n,
      heartRateLow,
      heartRateHigh ?? heartRateLow,
      estimated: estimated,
    );
  }
  return words == null ? null : effortWords(l10n, words);
}

/// The session's own effort, the only target it has.
String? sessionEffort(AppLocalizations l10n, TrainingWeekSession session) {
  final effort = session.effort.orElse(null);
  if (effort == null) return null;
  return effortText(
    l10n,
    wattsLow: effort.wattsLow,
    wattsHigh: effort.wattsHigh,
    heartRateLow: effort.heartRateLow,
    heartRateHigh: effort.heartRateHigh,
    words: effort.words,
    estimated: session.heartRateEstimated,
  );
}

/// "3 h 40 of 6 h 30", "1,210 of 2,000 m", "1 of 2 rides": a value's progress as the Your values card writes it.
String valueProgressText(
  AppLocalizations l10n,
  Units units,
  String metric,
  double current,
  double target,
) {
  switch (metric) {
    case 'time':
      return l10n.trainingValueOf(
        sessionLength((current / 60).round()),
        sessionLength((target / 60).round()),
      );
    case 'distance':
      return l10n.trainingValueOf(
        distanceParts(units, current).value,
        goalValue(l10n, units, metric, target),
      );
    case 'elevation':
      return l10n.trainingValueOf(
        '${elevationIn(units, current).round()}',
        goalValue(l10n, units, metric, target),
      );
    default:
      return l10n.homeRidesOf(current.round(), target.round());
  }
}

/// "Built from FTP 255 W, weight 71.0 kg, threshold heart rate 168.", or null when the plan used none of them.
String? usedLine(AppLocalizations l10n, Units units, TrainingPlanUsed used) {
  bool known(PlanInput input) => input.source_ != 'missing';
  final items = [
    if (used.ftp.value case final ftp? when known(used.ftp))
      l10n.trainingUsedFtp(ftp.round()),
    if (used.weightKg.value case final kg? when known(used.weightKg))
      l10n.trainingUsedWeight(weight(units, kg)),
    if (used.thresholdHeartRate.value case final bpm?
        when known(used.thresholdHeartRate))
      l10n.trainingUsedThreshold(bpm.round()),
  ];
  return items.isEmpty ? null : l10n.trainingUsedLine(items.join(', '));
}

/// What the week (or, with [session], one session) is built for: the event that steers the plan with its week, else the
/// rider's long-term goals by name. Null when the plan follows neither.
String? builtForLine(
  AppLocalizations l10n,
  TrainingBuiltFor? built, {
  bool session = false,
}) {
  if (built == null) return null;
  if (built.eventName case final name? when built.eventWeek != null) {
    final week = built.eventWeek!;
    final weeks = built.eventWeeks ?? week;
    return session
        ? l10n.trainingBuiltForSessionEvent(name, week, weeks)
        : l10n.trainingBuiltForEvent(name, week, weeks);
  }
  if (built.goalKinds.isEmpty) return null;
  final goals = built.goalKinds
      .map((kind) => goalKindName(l10n, kind))
      .join(', ');
  return session
      ? l10n.trainingBuiltForSessionGoals(goals)
      : l10n.trainingBuiltForGoals(goals);
}

/// What a long-term goal of this kind measures.
String goalKindMeasure(String kind) => switch (kind) {
  'faster' => 'best_20min_power',
  'endurance' => 'longest_ride',
  _ => 'fitness',
};

/// The server's number for one unit of what the rider types: 1 for watts and fitness points, 1000 or a mile's metres for
/// a longest ride.
double longTermFactor(Units units, String measure) =>
    measure == 'longest_ride' ? distanceFactor(units) : 1;

/// The unit a goal's target is typed in, or null for fitness points, which have none.
String? longTermUnit(Units units, String measure) => switch (measure) {
  'best_20min_power' => 'W',
  'longest_ride' => distanceUnit(units),
  _ => null,
};
