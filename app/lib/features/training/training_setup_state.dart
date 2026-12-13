/// What is wrong with the plan's two questions as they stand, so the card can say it in the language on screen.
enum TrainingSetupProblem { days, hours, birthYear }

/// The two things the plan asks for, as the rider fills them in: the hours a week, the riding days and the long-ride
/// day among them. A typed number stays text until Build my plan reads it.
class TrainingSetupForm {
  const TrainingSetupForm({
    this.days = const {},
    this.hours = '',
    this.longRideDay,
    this.birthYear = '',
    this.problem,
  });

  final Set<String> days;
  final String hours;

  /// The chosen long-ride day, or null for "Velomine picks".
  final String? longRideDay;

  /// Only asked when the account has none: the plan works from the age.
  final String birthYear;

  /// The first thing that stopped Build my plan, until the rider changes the answer.
  final TrainingSetupProblem? problem;

  TrainingSetupForm copyWith({
    Set<String>? days,
    String? hours,
    String? longRideDay,
    bool clearLongRideDay = false,
    String? birthYear,
    TrainingSetupProblem? problem,
    bool clearProblem = false,
  }) => TrainingSetupForm(
    days: days ?? this.days,
    hours: hours ?? this.hours,
    longRideDay: clearLongRideDay ? null : (longRideDay ?? this.longRideDay),
    birthYear: birthYear ?? this.birthYear,
    problem: clearProblem ? null : (problem ?? this.problem),
  );
}
