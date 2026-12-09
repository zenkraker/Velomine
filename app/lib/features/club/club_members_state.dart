import 'package:velomine_api/api.dart';

/// What the roster page shows: the club as the club page holds it, and whether a change to it is under way.
class ClubMembersState {
  const ClubMembersState({this.club, this.busy = false});

  final ClubResponse? club;

  /// A role change or another club write is running, so the row menus wait.
  final bool busy;
}
