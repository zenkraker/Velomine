import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/providers.dart';
import 'package:velomine/core/result.dart';
import 'package:velomine/features/rides/rides_data.dart';
import 'package:velomine/features/rides/rides_view_model.dart';

/// A rides source whose first page never arrives.
class _NeverArrives implements RidesData {
  final _never = Completer<Result<RidesPage>>();

  @override
  dynamic noSuchMethod(Invocation invocation) => _never.future;
}

void main() {
  test('RidesViewModel_ShouldBeLoadingOnItsFirstState_WhenCreatedForASignedInRider', () {
    final container = ProviderContainer(
      overrides: [
        signedInUserIdProvider.overrideWithValue('me'),
        ridesDataProvider.overrideWithValue(_NeverArrives()),
      ],
    );
    addTearDown(container.dispose);

    // Read at once, before the load the build schedules has begun: the empty state must not show first.
    expect(container.read(ridesViewModelProvider).load.running, isTrue);
  });
}
