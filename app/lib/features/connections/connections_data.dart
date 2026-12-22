import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/hooks.dart';
import '../../core/providers.dart';
import '../../core/result.dart';

part 'connections_data.g.dart';

class ConnectionsData {
  ConnectionsData(this._api);

  final ConnectionsApi _api;

  Future<Result<ConnectionsResponse?>> load() =>
      _api.listConnections().guard(FailureAction.loadConnections);

  /// The service's own page, where the rider signs in and approves.
  Future<Result<StartConnectionResponse?>> start(String service) =>
      _api.startConnection(service).guard(FailureAction.changeConnection);

  Future<Result<void>> disconnect(String service) =>
      _api.disconnect(service).guard(FailureAction.changeConnection);
}

@Riverpod(keepAlive: true)
ConnectionsData connectionsData(Ref ref) =>
    ConnectionsData(ref.watch(sessionProvider).connections);

/// Leaves this page for the service's own, in the same tab, so the browser that comes back is the one signed in here.
/// Null on a phone, whose browser is not signed in to Velomine: there the web app does the connecting. Tests override it.
@riverpod
LinkOpener? servicePageOpener(Ref ref) => kIsWeb
    ? (uri) async {
        await launchUrl(uri, webOnlyWindowName: '_self');
      }
    : null;
