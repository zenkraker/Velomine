import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';

part 'next_data.g.dart';

/// The Next endpoint as a value: the ViewModel never sees an exception.
class NextData {
  NextData(this._api);

  final NextApi _api;

  Future<Result<NextResponse?>> next() =>
      _api.getNext().guard(FailureAction.loadNext);
}

@Riverpod(keepAlive: true)
NextData nextData(Ref ref) => NextData(ref.watch(sessionProvider).next);
