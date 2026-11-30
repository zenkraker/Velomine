import 'package:velomine_api/api.dart';

import '../../core/failure.dart';

/// What the Next page shows: the day's plan, whether this device can record, and whether a load failed.
class NextState {
  const NextState({
    this.canRecord = false,
    this.loading = false,
    this.next,
    this.failure,
  });

  /// True only on the Android phone, the one platform with a recorder. The web and iOS show the plan with no Start.
  final bool canRecord;

  final bool loading;

  /// Null until the first load succeeds.
  final NextResponse? next;

  final Failure? failure;

  NextState copyWith({
    bool? loading,
    NextResponse? next,
    Failure? failure,
    bool clearFailure = false,
  }) => NextState(
    canRecord: canRecord,
    loading: loading ?? this.loading,
    next: next ?? this.next,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}
