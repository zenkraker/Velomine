import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'command.dart';
import 'failure.dart';
import 'result.dart';
import 'saved_mark_view_model.dart';
import 'user_message.dart';

part 'messages_view_model.g.dart';

/// The messages waiting to be shown, whichever ViewModel queued them. `UserMessageHost` shows and clears them.
@Riverpod(keepAlive: true)
class MessagesViewModel extends _$MessagesViewModel {
  @override
  List<UserMessage> build() => const [];

  void add(UserMessage message) => state = [...state, message];

  void clear() => state = const [];
}

/// What every ViewModel does with a mutation: say something, and run a command.
extension ViewModelActions on Ref {
  void say(UserMessage message) =>
      read(messagesViewModelProvider.notifier).add(message);

  void fail(Failure failure) => say(FailureMessage(failure));

  /// Runs [call] as the command now in [command], whose every step goes to [update]. A failure is said once.
  ///
  /// The answer when it went through; null when it failed, when the ViewModel was disposed while it ran, and when the
  /// command was already running, so a second tap is ignored. A [saved] one shows the "Saved." badge, or hides it when
  /// it failed: for a choice that saves itself, never for a form with its own Save button.
  Future<Ok<T>?> run<C, T extends C>(
    CommandState<C> command,
    void Function(CommandState<C> command) update,
    Future<Result<T>> Function() call, {
    bool saved = false,
  }) async {
    if (command.running) return null;
    final mark = read(savedMarkViewModelProvider.notifier);
    update(command.start());
    final result = await call();
    if (saved) result.isOk ? mark.show() : mark.hide();
    if (!mounted) return null;
    update(command.finish(result));
    switch (result) {
      case Ok():
        return result;
      case Failed(:final failure):
        fail(failure);
        return null;
    }
  }
}
