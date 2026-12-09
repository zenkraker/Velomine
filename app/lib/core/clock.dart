import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The wall clock the screens read for "today". Tests override it to fix the day, so they pass on any weekday.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
