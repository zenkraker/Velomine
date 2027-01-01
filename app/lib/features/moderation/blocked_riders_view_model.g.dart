// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'blocked_riders_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Blocks, unblocks and reports riders. Kept alive, because a block starts on a page that closes once it is done.

@ProviderFor(BlockedRidersViewModel)
final blockedRidersViewModelProvider = BlockedRidersViewModelProvider._();

/// Blocks, unblocks and reports riders. Kept alive, because a block starts on a page that closes once it is done.
final class BlockedRidersViewModelProvider
    extends $NotifierProvider<BlockedRidersViewModel, BlockedRidersState> {
  /// Blocks, unblocks and reports riders. Kept alive, because a block starts on a page that closes once it is done.
  BlockedRidersViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'blockedRidersViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$blockedRidersViewModelHash();

  @$internal
  @override
  BlockedRidersViewModel create() => BlockedRidersViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BlockedRidersState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BlockedRidersState>(value),
    );
  }
}

String _$blockedRidersViewModelHash() =>
    r'80f623b90acde66e435da0dea3e92e9b74386e56';

/// Blocks, unblocks and reports riders. Kept alive, because a block starts on a page that closes once it is done.

abstract class _$BlockedRidersViewModel extends $Notifier<BlockedRidersState> {
  BlockedRidersState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BlockedRidersState, BlockedRidersState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BlockedRidersState, BlockedRidersState>,
              BlockedRidersState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
