import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/result.dart';
import 'club_data.dart';
import 'club_view_model.dart';
import 'edit_club_state.dart';

part 'edit_club_view_model.g.dart';

/// The owner changes what the club says about itself from the "Edit club" sheet. It starts from the club as it
/// is now and is thrown away with the sheet; the home base arrives with [save].
@riverpod
class EditClubViewModel extends _$EditClubViewModel {
  @override
  EditClubState build() {
    final club = ref.read(clubViewModelProvider).club;
    return EditClubState(
      discipline: club?.primaryDiscipline,
      joinPolicy: club?.joinPolicy ?? 'request',
    );
  }

  /// Tapping the chosen discipline again clears it.
  void setDiscipline(String? discipline) => state = state.copyWith(
    discipline: discipline,
    clearDiscipline: discipline == null,
  );

  void setJoinPolicy(String policy) =>
      state = state.copyWith(joinPolicy: policy);

  /// Returns whether the club was saved. On success the new club is handed to [ClubViewModel].
  Future<bool> save(String homeBase) async {
    if (state.save.running) return false;
    state = state.copyWith(save: state.save.start());
    final base = homeBase.trim();
    final result = await ref
        .read(clubDataProvider)
        .updateDetails(
          homeBase: base.isEmpty ? null : base,
          discipline: state.discipline,
          joinPolicy: state.joinPolicy,
        );
    if (!ref.mounted) return false;
    state = state.copyWith(save: state.save.finish(result));
    if (result case Ok(:final value?)) {
      ref.read(clubViewModelProvider.notifier).adopt(value);
      return true;
    }
    return false;
  }
}
