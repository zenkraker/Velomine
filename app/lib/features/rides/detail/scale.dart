/// Round time marks for an axis of [totalSeconds]: every 30 s, 1 min, 5 min, 15 min, 1 h and so on, at most [maxTicks].
List<double> timeTicks(double totalSeconds, {int maxTicks = 6}) {
  const steps = [30.0, 60, 120, 300, 600, 900, 1800, 3600, 7200, 14400];
  final step = steps.firstWhere(
    (s) => totalSeconds / s <= maxTicks,
    orElse: () => steps.last,
  );
  return [for (var t = 0.0; t <= totalSeconds; t += step) t];
}

/// Round marks for an axis of [total] kilometres or miles, at most [maxTicks] steps apart from the 0.
List<double> distanceTicks(double total, {int maxTicks = 6}) {
  const steps = [0.1, 0.2, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0, 200.0];
  final step = steps.firstWhere(
    (s) => total / s <= maxTicks,
    orElse: () => steps.last,
  );
  return [for (var i = 0; i * step <= total; i++) i * step];
}

/// A label for a time mark on an axis. A ride under an hour is marked in minutes and seconds (5:30); a longer one is
/// marked in hours and minutes (1:15) on every mark, so "1:00" never means an hour next to marks in minutes.
String timeLabel(double seconds, {bool hours = false}) {
  final total = seconds.round();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  return hours
      ? '$h:${m.toString().padLeft(2, '0')}'
      : '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
}

/// A full clock reading for one moment: 5:30, or 1:15:30 once past the hour.
String clock(double seconds) {
  final total = seconds.round();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  return h > 0
      ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
      : '$m:${s.toString().padLeft(2, '0')}';
}

/// The index of the sample nearest to [t] in [time], which is in ascending order.
int nearestIndex(List<double> time, double t) {
  var lo = 0, hi = time.length - 1;
  while (lo < hi) {
    final mid = (lo + hi) ~/ 2;
    if (time[mid] < t) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  if (lo > 0 && (t - time[lo - 1]).abs() <= (time[lo] - t).abs()) return lo - 1;
  return lo;
}
