import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The "Create a club" form: the main discipline and join policy chosen, and how the request went. The name
/// and the home base live in the sheet's text fields and arrive with the start.
class StartClubState {
  const StartClubState({
    this.discipline,
    this.joinPolicy = 'request',
    this.create = const CommandState.idle(),
  });

  /// null says nothing about the club's discipline.
  final String? discipline;

  /// `open`, `request` or `code`.
  final String joinPolicy;
  final CommandState<MyClubResponse?> create;

  StartClubState copyWith({
    String? discipline,
    bool clearDiscipline = false,
    String? joinPolicy,
    CommandState<MyClubResponse?>? create,
  }) => StartClubState(
    discipline: clearDiscipline ? null : (discipline ?? this.discipline),
    joinPolicy: joinPolicy ?? this.joinPolicy,
    create: create ?? this.create,
  );
}
