// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'android_test_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Becoming a tester of the Android app, from the beta notice. Completed once the address is sent.

@ProviderFor(AndroidTestViewModel)
final androidTestViewModelProvider = AndroidTestViewModelProvider._();

/// Becoming a tester of the Android app, from the beta notice. Completed once the address is sent.
final class AndroidTestViewModelProvider
    extends $NotifierProvider<AndroidTestViewModel, VoidCommand> {
  /// Becoming a tester of the Android app, from the beta notice. Completed once the address is sent.
  AndroidTestViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'androidTestViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$androidTestViewModelHash();

  @$internal
  @override
  AndroidTestViewModel create() => AndroidTestViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoidCommand value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoidCommand>(value),
    );
  }
}

String _$androidTestViewModelHash() =>
    r'd986e4a538888daaa7029b9a3491f5c80d3aa7d1';

/// Becoming a tester of the Android app, from the beta notice. Completed once the address is sent.

abstract class _$AndroidTestViewModel extends $Notifier<VoidCommand> {
  VoidCommand build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoidCommand, VoidCommand>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoidCommand, VoidCommand>,
              VoidCommand,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
