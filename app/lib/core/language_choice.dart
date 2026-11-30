import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'providers.dart';
import 'saved_mark_view_model.dart';

part 'language_choice.g.dart';

/// The languages the app has translations for.
const supportedLanguages = ['en', 'it'];

String? knownLanguage(String? value) =>
    value != null && supportedLanguages.contains(value) ? value : null;

/// The language on screen. Before sign-in it follows the device; after sign-in
/// it follows the account, so a choice on the web is the same on the phone.
/// There is no per-device setting.
@Riverpod(keepAlive: true)
class LanguageChoiceViewModel extends _$LanguageChoiceViewModel {
  @override
  String? build() => null;

  /// A language code such as `en` or `it`; null means follow the device. An
  /// explicit choice also goes to the signed-in account. A save that failed puts
  /// the previous language back. Returns the save's answer (null when nobody is
  /// signed in).
  Future<bool?> choose(String? value) async {
    final previous = state;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = knownLanguage(value);
    final saved = await ref.read(sessionProvider).setLanguage(state);
    if (saved == true) mark.show();
    if (saved == false) {
      mark.hide();
      state = previous;
    }
    return saved;
  }

  /// Applies the account's choice without sending it back to the server.
  void adopt(String? value) {
    final next = knownLanguage(value);
    if (next == state) return;
    state = next;
  }

  /// The session is gone: follow the device again, so nothing from the account
  /// leaks onto the sign-in screen.
  void forget() {
    if (state == null) return;
    state = null;
  }
}
