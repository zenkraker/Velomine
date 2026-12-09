import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The "Edit club" form: the main discipline and join policy as chosen so far, and how the save went. The home
/// base lives in the sheet's text field and arrives with the save.
class EditClubState {
  const EditClubState({
    this.discipline,
    this.joinPolicy = 'request',
    this.save = const CommandState.idle(),
  });

  /// null says nothing about the club's discipline.
  final String? discipline;

  /// `open`, `request` or `code`.
  final String joinPolicy;
  final CommandState<MyClubResponse?> save;

  EditClubState copyWith({
    String? discipline,
    bool clearDiscipline = false,
    String? joinPolicy,
    CommandState<MyClubResponse?>? save,
  }) => EditClubState(
    discipline: clearDiscipline ? null : (discipline ?? this.discipline),
    joinPolicy: joinPolicy ?? this.joinPolicy,
    save: save ?? this.save,
  );
}
