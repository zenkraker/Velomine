// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_club_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A rider without a club starts one from the "Create a club" sheet. The name and the home base live in the
/// sheet's text fields and arrive with [start]; the discipline and the join policy are held here.

@ProviderFor(StartClubViewModel)
final startClubViewModelProvider = StartClubViewModelProvider._();

/// A rider without a club starts one from the "Create a club" sheet. The name and the home base live in the
/// sheet's text fields and arrive with [start]; the discipline and the join policy are held here.
final class StartClubViewModelProvider
    extends $NotifierProvider<StartClubViewModel, StartClubState> {
  /// A rider without a club starts one from the "Create a club" sheet. The name and the home base live in the
  /// sheet's text fields and arrive with [start]; the discipline and the join policy are held here.
  StartClubViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'startClubViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$startClubViewModelHash();

  @$internal
  @override
  StartClubViewModel create() => StartClubViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StartClubState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StartClubState>(value),
    );
  }
}

String _$startClubViewModelHash() =>
    r'ac58fc5379b6ec9bedb6c2c7968d994ec7f62561';

/// A rider without a club starts one from the "Create a club" sheet. The name and the home base live in the
/// sheet's text fields and arrive with [start]; the discipline and the join policy are held here.

abstract class _$StartClubViewModel extends $Notifier<StartClubState> {
  StartClubState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StartClubState, StartClubState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StartClubState, StartClubState>,
              StartClubState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
