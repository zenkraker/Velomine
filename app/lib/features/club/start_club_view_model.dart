import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/providers.dart';
import '../../core/result.dart';
import 'club_data.dart';
import 'club_view_model.dart';
import 'start_club_state.dart';

part 'start_club_view_model.g.dart';

/// A rider without a club starts one from the "Create a club" sheet. The name and the home base live in the
/// sheet's text fields and arrive with [start]; the discipline and the join policy are held here.
@riverpod
class StartClubViewModel extends _$StartClubViewModel {
  @override
  StartClubState build() {
    // A different account starts from an empty form.
    ref.watch(signedInUserIdProvider);
    return const StartClubState();
  }

  /// Tapping the chosen discipline again clears it.
  void setDiscipline(String? discipline) => state = state.copyWith(
    discipline: discipline,
    clearDiscipline: discipline == null,
  );

  void setJoinPolicy(String policy) =>
      state = state.copyWith(joinPolicy: policy);

  /// Returns whether the club exists now. On success the club is handed to [ClubViewModel], so the club tab
  /// shows it without asking again.
  Future<bool> start(String name, String homeBase) async {
    if (state.create.running) return false;
    state = state.copyWith(create: state.create.start());
    final base = homeBase.trim();
    final result = await ref
        .read(clubDataProvider)
        .start(
          name.trim(),
          homeBase: base.isEmpty ? null : base,
          discipline: state.discipline,
          joinPolicy: state.joinPolicy,
        );
    if (!ref.mounted) return false;
    state = state.copyWith(create: state.create.finish(result));
    if (result case Ok(:final value?)) {
      ref.read(clubViewModelProvider.notifier).adopt(value);
      return true;
    }
    return false;
  }
}
