// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connections_data.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(connectionsData)
final connectionsDataProvider = ConnectionsDataProvider._();

final class ConnectionsDataProvider
    extends
        $FunctionalProvider<ConnectionsData, ConnectionsData, ConnectionsData>
    with $Provider<ConnectionsData> {
  ConnectionsDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionsDataProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionsDataHash();

  @$internal
  @override
  $ProviderElement<ConnectionsData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionsData create(Ref ref) {
    return connectionsData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionsData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionsData>(value),
    );
  }
}

String _$connectionsDataHash() => r'd323e3cab7e12d2fe607560200dcf52a29797b38';

/// Leaves this page for the service's own, in the same tab, so the browser that comes back is the one signed in here.
/// Null on a phone, whose browser is not signed in to Velomine: there the web app does the connecting. Tests override it.

@ProviderFor(servicePageOpener)
final servicePageOpenerProvider = ServicePageOpenerProvider._();

/// Leaves this page for the service's own, in the same tab, so the browser that comes back is the one signed in here.
/// Null on a phone, whose browser is not signed in to Velomine: there the web app does the connecting. Tests override it.

final class ServicePageOpenerProvider
    extends $FunctionalProvider<LinkOpener?, LinkOpener?, LinkOpener?>
    with $Provider<LinkOpener?> {
  /// Leaves this page for the service's own, in the same tab, so the browser that comes back is the one signed in here.
  /// Null on a phone, whose browser is not signed in to Velomine: there the web app does the connecting. Tests override it.
  ServicePageOpenerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'servicePageOpenerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$servicePageOpenerHash();

  @$internal
  @override
  $ProviderElement<LinkOpener?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LinkOpener? create(Ref ref) {
    return servicePageOpener(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LinkOpener? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LinkOpener?>(value),
    );
  }
}

String _$servicePageOpenerHash() => r'09e2906956de5528292807d929f405e612ac4f35';
