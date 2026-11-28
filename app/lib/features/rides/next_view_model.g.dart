// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Next page: today only whether the phone's recorder is there. The web and iOS answer no recorder.

@ProviderFor(NextViewModel)
final nextViewModelProvider = NextViewModelProvider._();

/// The Next page: today only whether the phone's recorder is there. The web and iOS answer no recorder.
final class NextViewModelProvider
    extends $NotifierProvider<NextViewModel, NextState> {
  /// The Next page: today only whether the phone's recorder is there. The web and iOS answer no recorder.
  NextViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextViewModelHash();

  @$internal
  @override
  NextViewModel create() => NextViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NextState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NextState>(value),
    );
  }
}

String _$nextViewModelHash() => r'e3d6444769ab09a667c85d29e29aad28b15f240c';

/// The Next page: today only whether the phone's recorder is there. The web and iOS answer no recorder.

abstract class _$NextViewModel extends $Notifier<NextState> {
  NextState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NextState, NextState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NextState, NextState>,
              NextState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
