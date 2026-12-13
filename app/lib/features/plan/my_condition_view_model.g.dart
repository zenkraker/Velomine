// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_condition_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Plan › My Condition: every number Velomine calculates with, each saved on its own as the rider leaves it. Kept
/// alive for the session so a save that is still on its way when the page is left still finishes; a sign-out
/// rebuilds it empty.

@ProviderFor(MyConditionViewModel)
final myConditionViewModelProvider = MyConditionViewModelProvider._();

/// Plan › My Condition: every number Velomine calculates with, each saved on its own as the rider leaves it. Kept
/// alive for the session so a save that is still on its way when the page is left still finishes; a sign-out
/// rebuilds it empty.
final class MyConditionViewModelProvider
    extends $NotifierProvider<MyConditionViewModel, MyConditionState> {
  /// Plan › My Condition: every number Velomine calculates with, each saved on its own as the rider leaves it. Kept
  /// alive for the session so a save that is still on its way when the page is left still finishes; a sign-out
  /// rebuilds it empty.
  MyConditionViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myConditionViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myConditionViewModelHash();

  @$internal
  @override
  MyConditionViewModel create() => MyConditionViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MyConditionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MyConditionState>(value),
    );
  }
}

String _$myConditionViewModelHash() =>
    r'aeec2b3b0c0445a094929b7c4701d309cce6a269';

/// Plan › My Condition: every number Velomine calculates with, each saved on its own as the rider leaves it. Kept
/// alive for the session so a save that is still on its way when the page is left still finishes; a sign-out
/// rebuilds it empty.

abstract class _$MyConditionViewModel extends $Notifier<MyConditionState> {
  MyConditionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MyConditionState, MyConditionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MyConditionState, MyConditionState>,
              MyConditionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
