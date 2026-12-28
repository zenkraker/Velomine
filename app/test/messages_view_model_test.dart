import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:velomine/core/command.dart';
import 'package:velomine/core/failure.dart';
import 'package:velomine/core/messages_view_model.dart';
import 'package:velomine/core/result.dart';
import 'package:velomine/core/saved_mark_view_model.dart';
import 'package:velomine/core/user_message.dart';

final _refProvider = Provider<Ref>((ref) => ref);

void main() {
  test('Run_ShouldSayTheFailureOnceAndHideTheBadge_WhenTheCallFails', () async {
    final container = ProviderContainer.test();
    container.read(savedMarkViewModelProvider.notifier).show();
    var command = const CommandState<void>.idle();

    final result = await container
        .read(_refProvider)
        .run(
          command,
          (next) => command = next,
          () async => const Failed<int>(Failure(FailureKind.failed)),
          saved: true,
        );

    expect(result, isNull);
    expect(command.failure, isNotNull);
    expect(
      container.read(messagesViewModelProvider).single,
      isA<FailureMessage>(),
    );
    expect(container.read(savedMarkViewModelProvider), isFalse);
  });

  test('Run_ShouldIgnoreASecondTap_WhenTheCommandIsRunning', () async {
    final container = ProviderContainer.test();
    final ref = container.read(_refProvider);
    final answer = Completer<Result<int>>();
    var command = const CommandState<int>.idle();
    var calls = 0;
    Future<Ok<int>?> tap() => ref.run(command, (next) => command = next, () {
      calls++;
      return answer.future;
    }, saved: true);

    final first = tap();
    expect(await tap(), isNull);
    answer.complete(const Ok(7));

    expect((await first)?.value, 7);
    expect(calls, 1);
    expect(container.read(messagesViewModelProvider), isEmpty);
    expect(container.read(savedMarkViewModelProvider), isTrue);
  });
}
