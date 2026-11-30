// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Next page: today's plan from the server, and whether this device can start a recording from it.

@ProviderFor(NextViewModel)
final nextViewModelProvider = NextViewModelProvider._();

/// The Next page: today's plan from the server, and whether this device can start a recording from it.
final class NextViewModelProvider
    extends $NotifierProvider<NextViewModel, NextState> {
  /// The Next page: today's plan from the server, and whether this device can start a recording from it.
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

String _$nextViewModelHash() => r'094dd0f32ee2e0d08170714cef796250ced28880';

/// The Next page: today's plan from the server, and whether this device can start a recording from it.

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
