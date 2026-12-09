import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'club_members_state.dart';
import 'club_view_model.dart';

part 'club_members_view_model.g.dart';

/// The roster page: it reads the club the club page already holds and hands role changes and the copied
/// invite back to it, so the two pages never disagree.
@riverpod
class ClubMembersViewModel extends _$ClubMembersViewModel {
  @override
  ClubMembersState build() {
    final club = ref.watch(clubViewModelProvider);
    return ClubMembersState(club: club.club, busy: club.action.running);
  }

  Future<bool> setRole(String userId, String role) =>
      ref.read(clubViewModelProvider.notifier).setRole(userId, role);

  /// The invite link went to the clipboard.
  void copied() => ref.read(clubViewModelProvider.notifier).copied();
}
