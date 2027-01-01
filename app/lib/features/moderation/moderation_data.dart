import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';

part 'moderation_data.g.dart';

/// Blocking and reporting another rider.
class ModerationData {
  ModerationData(this._api);

  final RidersApi _api;

  Future<Result<BlockedRidersResponse?>> blocked() =>
      _api.moderationListBlockedRiders().guard(FailureAction.loadBlockedRiders);

  Future<Result<void>> block(String id) =>
      _api.moderationBlockRider(id).guard(FailureAction.blockRider);

  Future<Result<void>> unblock(String id) =>
      _api.moderationUnblockRider(id).guard(FailureAction.unblockRider);

  Future<Result<void>> report(String id, String reason) => _api
      .moderationReportRider(id, ReportRiderRequest(reason: reason))
      .guard(FailureAction.reportRider);
}

@Riverpod(keepAlive: true)
ModerationData moderationData(Ref ref) =>
    ModerationData(ref.watch(sessionProvider).riders);
