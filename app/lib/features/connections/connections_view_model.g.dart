// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connections_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ConnectionsViewModel)
final connectionsViewModelProvider = ConnectionsViewModelProvider._();

final class ConnectionsViewModelProvider
    extends $NotifierProvider<ConnectionsViewModel, ConnectionsState> {
  ConnectionsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionsViewModelHash();

  @$internal
  @override
  ConnectionsViewModel create() => ConnectionsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionsState>(value),
    );
  }
}

String _$connectionsViewModelHash() =>
    r'862661d41f8c9e9a5e86ea8ffc5bf56ba09ba4d5';

abstract class _$ConnectionsViewModel extends $Notifier<ConnectionsState> {
  ConnectionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ConnectionsState, ConnectionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ConnectionsState, ConnectionsState>,
              ConnectionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
