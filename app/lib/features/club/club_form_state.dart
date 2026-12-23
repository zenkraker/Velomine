import 'package:velomine_api/api.dart';

import '../../core/command.dart';

/// The "Create a club" and "Edit club" forms: the main discipline and join policy as chosen so far, and how the save
/// went. The text fields live in the sheets.
class ClubFormState {
  const ClubFormState({
    this.discipline,
    this.joinPolicy = 'request',
    this.save = const CommandState.idle(),
  });

  /// null says nothing about the club's discipline.
  final String? discipline;

  /// `open`, `request` or `code`.
  final String joinPolicy;
  final CommandState<MyClubResponse?> save;

  ClubFormState copyWith({
    String? discipline,
    bool clearDiscipline = false,
    String? joinPolicy,
    CommandState<MyClubResponse?>? save,
  }) => ClubFormState(
    discipline: clearDiscipline ? null : (discipline ?? this.discipline),
    joinPolicy: joinPolicy ?? this.joinPolicy,
    save: save ?? this.save,
  );
}
