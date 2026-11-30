import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'providers.dart';
import 'saved_mark_view_model.dart';

part 'units.g.dart';

/// How the member reads distances, speeds, heights and weights. The database
/// is always metric: this changes only what is shown, and what is typed back.
enum Units { metric, imperial }

Units knownUnits(String? value) =>
    value == 'imperial' ? Units.imperial : Units.metric;

/// The units on screen. They follow the account, so a choice on the web is the
/// same on the phone. Signed out, the app shows metric.
@Riverpod(keepAlive: true)
class UnitsChoiceViewModel extends _$UnitsChoiceViewModel {
  @override
  Units build() => Units.metric;

  /// An explicit choice also goes to the signed-in account. A save that failed puts the previous units back, so
  /// the screen shows what the account holds. Returns the save's answer (null when nobody is signed in).
  Future<bool?> choose(Units value) async {
    final previous = state;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = value;
    final saved = await ref.read(sessionProvider).setUnits(value.name);
    if (saved == true) mark.show();
    if (saved == false) {
      mark.hide();
      state = previous;
    }
    return saved;
  }

  /// Applies the account's choice without sending it back to the server.
  void adopt(String? value) => state = knownUnits(value);

  /// The session is gone: nothing from the account stays on the sign-in screen.
  void forget() => state = Units.metric;
}
