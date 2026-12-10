import 'package:velomine_api/api.dart';

import '../../core/command.dart';
import '../../core/user_message.dart';
import 'admin_data.dart';

/// The accounts read so far, with what an admin can do to each one.
class AdminAccountsState {
  const AdminAccountsState({
    this.users = const [],
    this.query = '',
    this.next,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<AdminUserSummary> users;

  /// The search the list was read with; empty for every account.
  final String query;

  /// Where the next page starts, or null when every account is read.
  final String? next;
  final CommandState<ListAdminUsersResponse?> load;

  /// Approve, roles, lock, unlock, delete and reset links share one command, so
  /// every action is disabled while one runs.
  final VoidCommand action;

  final List<UserMessage> messages;

  AdminAccountsState copyWith({
    List<AdminUserSummary>? users,
    String? query,
    String? next,
    bool clearNext = false,
    CommandState<ListAdminUsersResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => AdminAccountsState(
    users: users ?? this.users,
    query: query ?? this.query,
    next: clearNext ? null : next ?? this.next,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// Counts for the whole server. Numbers only: an admin never sees whose rides
/// they are.
class AdminOverviewState {
  const AdminOverviewState({this.load = const CommandState.idle()});

  final CommandState<OverviewResponse?> load;
}

/// The clubs read so far, the newest first.
class AdminClubsState {
  const AdminClubsState({
    this.clubs = const [],
    this.next,
    this.load = const CommandState.idle(),
    this.action = const CommandState.idle(),
    this.messages = const [],
  });

  final List<AdminClubResponse> clubs;

  /// Where the next page starts, or null when every club is read.
  final String? next;
  final CommandState<AdminClubListResponse?> load;
  final VoidCommand action;
  final List<UserMessage> messages;

  AdminClubsState copyWith({
    List<AdminClubResponse>? clubs,
    String? next,
    bool clearNext = false,
    CommandState<AdminClubListResponse?>? load,
    VoidCommand? action,
    List<UserMessage>? messages,
  }) => AdminClubsState(
    clubs: clubs ?? this.clubs,
    next: clearNext ? null : next ?? this.next,
    load: load ?? this.load,
    action: action ?? this.action,
    messages: messages ?? this.messages,
  );
}

/// The settings an admin changes, and the read-only state of the shared
/// catalogue.
class AdminSettingsState {
  const AdminSettingsState({
    this.settings,
    this.catalogue,
    this.signUpEnabled = true,
    this.requireAdminApproval = true,
    this.clubCreationEnabled = false,
    this.filled = false,
    this.load = const CommandState.idle(),
    this.save = const CommandState.idle(),
    this.testEmail = const CommandState.idle(),
    this.messages = const [],
  });

  final SettingsResponse? settings;
  final CatalogueAdminResponse? catalogue;

  /// The form's values. Taken from the server once, then owned by the admin
  /// until they save.
  final bool signUpEnabled;
  final bool requireAdminApproval;
  final bool clubCreationEnabled;
  final bool filled;

  final CommandState<AdminSettingsBundle> load;
  final VoidCommand save;
  final VoidCommand testEmail;
  final List<UserMessage> messages;

  AdminSettingsState copyWith({
    SettingsResponse? settings,
    CatalogueAdminResponse? catalogue,
    bool? signUpEnabled,
    bool? requireAdminApproval,
    bool? clubCreationEnabled,
    bool? filled,
    CommandState<AdminSettingsBundle>? load,
    VoidCommand? save,
    VoidCommand? testEmail,
    List<UserMessage>? messages,
  }) => AdminSettingsState(
    settings: settings ?? this.settings,
    catalogue: catalogue ?? this.catalogue,
    signUpEnabled: signUpEnabled ?? this.signUpEnabled,
    requireAdminApproval: requireAdminApproval ?? this.requireAdminApproval,
    clubCreationEnabled: clubCreationEnabled ?? this.clubCreationEnabled,
    filled: filled ?? this.filled,
    load: load ?? this.load,
    save: save ?? this.save,
    testEmail: testEmail ?? this.testEmail,
    messages: messages ?? this.messages,
  );
}
