// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goals_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The rider's long-term goals: read when the page opens, the sentence read into chips, and the changes the page makes. A
/// change asks Training to read the plan again, because the goals steer it.

@ProviderFor(GoalsViewModel)
final goalsViewModelProvider = GoalsViewModelProvider._();

/// The rider's long-term goals: read when the page opens, the sentence read into chips, and the changes the page makes. A
/// change asks Training to read the plan again, because the goals steer it.
final class GoalsViewModelProvider
    extends $NotifierProvider<GoalsViewModel, GoalsState> {
  /// The rider's long-term goals: read when the page opens, the sentence read into chips, and the changes the page makes. A
  /// change asks Training to read the plan again, because the goals steer it.
  GoalsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalsViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalsViewModelHash();

  @$internal
  @override
  GoalsViewModel create() => GoalsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoalsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoalsState>(value),
    );
  }
}

String _$goalsViewModelHash() => r'62ea3ecd94681566359bfebb2791811b71269d6b';

/// The rider's long-term goals: read when the page opens, the sentence read into chips, and the changes the page makes. A
/// change asks Training to read the plan again, because the goals steer it.

abstract class _$GoalsViewModel extends $Notifier<GoalsState> {
  GoalsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GoalsState, GoalsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GoalsState, GoalsState>,
              GoalsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
