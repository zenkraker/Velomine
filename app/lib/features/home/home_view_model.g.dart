// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Home: what to ride today and how the rider is doing. Every card reads its own endpoint, all at once, and a card
/// whose answer did not arrive is left out; the page keeps one failure to say so and to retry.

@ProviderFor(HomeViewModel)
final homeViewModelProvider = HomeViewModelProvider._();

/// Home: what to ride today and how the rider is doing. Every card reads its own endpoint, all at once, and a card
/// whose answer did not arrive is left out; the page keeps one failure to say so and to retry.
final class HomeViewModelProvider
    extends $NotifierProvider<HomeViewModel, HomeState> {
  /// Home: what to ride today and how the rider is doing. Every card reads its own endpoint, all at once, and a card
  /// whose answer did not arrive is left out; the page keeps one failure to say so and to retry.
  HomeViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeViewModelHash();

  @$internal
  @override
  HomeViewModel create() => HomeViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeState>(value),
    );
  }
}

String _$homeViewModelHash() => r'1a591a581901393f37aa95e77fe8aa762341f107';

/// Home: what to ride today and how the rider is doing. Every card reads its own endpoint, all at once, and a card
/// whose answer did not arrive is left out; the page keeps one failure to say so and to retry.

abstract class _$HomeViewModel extends $Notifier<HomeState> {
  HomeState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeState, HomeState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeState, HomeState>,
              HomeState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
