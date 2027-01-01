import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';

part 'admin_data.g.dart';

/// The two parallel loads the settings page needs.
typedef AdminSettingsBundle = ({
  SettingsResponse? settings,
  CatalogueAdminResponse? catalogue,
});

/// The admin endpoints as values: the ViewModels never see an exception.
/// How many accounts or clubs one page of the admin lists holds. Tests make it small, so a second page needs no
/// fifty clubs.
final adminPageSizeProvider = Provider<int>((ref) => 50);

class AdminData {
  AdminData(this._api, this._accounts, this._pageSize);

  final AdminApi _api;
  final AccountsApi _accounts;
  final int _pageSize;

  /// One page of accounts: those waiting for approval first, then the newest. [query] narrows the approved ones to a
  /// name or email; waiting accounts always come.
  Future<Result<ListAdminUsersResponse?>> users({
    String? query,
    String? cursor,
  }) => _api
      .listAdminUsers(cursor: cursor, limit: _pageSize, q: query)
      .guard(FailureAction.loadAdmin);

  Future<Result<OverviewResponse?>> overview() =>
      _api.getOverview().guard(FailureAction.loadAdmin);

  /// One page of clubs, the newest first.
  Future<Result<AdminClubListResponse?>> clubs({String? cursor}) => _api
      .clubsListAdminClubs(cursor: cursor, limit: _pageSize)
      .guard(FailureAction.loadAdminClubs);

  Future<Result<AdminSettingsBundle>> settings() async {
    final settings = await _api.getSettings().guard(FailureAction.loadAdmin);
    if (settings case Failed(:final failure)) return Failed(failure);
    final catalogue = await _api.bikesGetCatalogue().guard(
      FailureAction.loadAdmin,
    );
    if (catalogue case Failed(:final failure)) return Failed(failure);
    return Ok((
      settings: settings.valueOrNull,
      catalogue: catalogue.valueOrNull,
    ));
  }

  /// The riders someone reported, with the reporters' words.
  Future<Result<ReportedRidersResponse?>> riderReports() =>
      _api.moderationListRiderReports().guard(FailureAction.loadRiderReports);

  Future<Result<void>> closeRiderReports(String id) => _api
      .moderationCloseRiderReports(id)
      .guard(FailureAction.closeRiderReports);

  Future<Result<void>> approve(String id) =>
      _accounts.approveUser(id).guard(FailureAction.approveAccount);

  Future<Result<AdminUserSummary?>> setRoles(String id, List<String> roles) =>
      _api
          .setUserRoles(id, SetUserRolesRequest(roles: roles))
          .guard(FailureAction.changeRoles);

  Future<Result<void>> lock(String id) =>
      _api.lockUser(id).guard(FailureAction.lockAccount);

  Future<Result<void>> unlock(String id) =>
      _api.unlockUser(id).guard(FailureAction.unlockAccount);

  Future<Result<void>> delete(String id) =>
      _api.deleteUser(id).guard(FailureAction.deleteAccount);

  Future<Result<void>> resetTwoFactor(String id) =>
      _api.resetUserTwoFactor(id).guard(FailureAction.changeSecurity);

  Future<Result<PasswordResetLinkResponse?>> resetLink(String id) =>
      _api.createPasswordResetLink(id).guard(FailureAction.resetPassword);

  Future<Result<void>> sendTestEmail() =>
      _api.sendTestEmail().guard(FailureAction.sendTestEmail);

  Future<Result<SettingsResponse?>> saveSettings(
    UpdateSettingsRequest request,
  ) => _api.updateSettings(request).guard(FailureAction.saveSettings);

  Future<Result<AdminClubResponse?>> createClub(
    String name,
    String ownerEmail,
  ) => _api
      .clubsCreateClub(CreateClubRequest(name: name, ownerEmail: ownerEmail))
      .guard(FailureAction.createClub);

  Future<Result<AdminClubResponse?>> setClubActive(
    AdminClubResponse club,
    bool active,
  ) => _api
      .clubsUpdateClub(
        club.id,
        UpdateClubRequest(name: club.name, isActive: active),
      )
      .guard(FailureAction.updateClub);

  /// Records the club's size band and paid-until day (a bank transfer today). Null limit means no limit.
  Future<Result<AdminClubResponse?>> setClubPlan(
    AdminClubResponse club,
    int? memberLimit,
    DateTime? paidUntil,
  ) => _api
      .clubsSetClubPlan(
        club.id,
        SetClubPlanRequest(
          memberLimit: Optional.present(memberLimit),
          paidUntil: Optional.present(paidUntil),
        ),
      )
      .guard(FailureAction.setClubPlan);

  Future<Result<AdminClubResponse?>> setClubOwner(
    AdminClubResponse club,
    String userId,
  ) => _api
      .clubsSetClubOwner(club.id, SetClubOwnerRequest(userId: userId))
      .guard(FailureAction.setClubOwner);
}

@Riverpod(keepAlive: true)
AdminData adminData(Ref ref) {
  final session = ref.watch(sessionProvider);
  return AdminData(
    session.admin,
    session.accounts,
    ref.watch(adminPageSizeProvider),
  );
}
