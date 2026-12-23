import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/providers.dart';
import '../../core/result.dart';
import 'club_data.dart';
import 'club_form_state.dart';
import 'club_view_model.dart';

part 'club_form_view_model.g.dart';

/// The "Create a club" and "Edit club" sheets. It starts from the club as it is now, or empty for a rider without
/// one, and is thrown away with the sheet; the text fields live in the sheet and arrive with [start] or [save].
@riverpod
class ClubFormViewModel extends _$ClubFormViewModel {
  @override
  ClubFormState build() {
    // A different account starts from its own form.
    ref.watch(signedInUserIdProvider);
    final club = ref.read(clubViewModelProvider).club;
    return ClubFormState(
      discipline: club?.primaryDiscipline,
      joinPolicy: club?.joinPolicy ?? 'request',
    );
  }

  /// Tapping the chosen discipline again clears it.
  void setDiscipline(String discipline) => state = state.copyWith(
    discipline: discipline,
    clearDiscipline: state.discipline == discipline,
  );

  void setJoinPolicy(String policy) =>
      state = state.copyWith(joinPolicy: policy);

  /// Returns whether the club exists now.
  Future<bool> start(String name, String homeBase) => _send(
    () => ref
        .read(clubDataProvider)
        .start(
          name.trim(),
          homeBase: _orNull(homeBase),
          discipline: state.discipline,
          joinPolicy: state.joinPolicy,
        ),
  );

  /// Returns whether the club was saved.
  Future<bool> save(String homeBase) => _send(
    () => ref
        .read(clubDataProvider)
        .updateDetails(
          homeBase: _orNull(homeBase),
          discipline: state.discipline,
          joinPolicy: state.joinPolicy,
        ),
  );

  /// On success the club is handed to [ClubViewModel], so the club tab shows it without asking again. A failure
  /// stays in [ClubFormState.save] for the sheet to show.
  Future<bool> _send(Future<Result<MyClubResponse?>> Function() call) async {
    if (state.save.running) return false;
    state = state.copyWith(save: state.save.start());
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(save: state.save.finish(result));
    if (result case Ok(:final value?)) {
      ref.read(clubViewModelProvider.notifier).adopt(value);
      return true;
    }
    return false;
  }

  static String? _orNull(String homeBase) {
    final base = homeBase.trim();
    return base.isEmpty ? null : base;
  }
}
