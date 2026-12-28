// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'terms_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TermsViewModel)
final termsViewModelProvider = TermsViewModelProvider._();

final class TermsViewModelProvider
    extends $NotifierProvider<TermsViewModel, TermsState> {
  TermsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'termsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$termsViewModelHash();

  @$internal
  @override
  TermsViewModel create() => TermsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TermsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TermsState>(value),
    );
  }
}

String _$termsViewModelHash() => r'9a04cc7a92dc4692c5782023e7e7dc27ecacd8b0';

abstract class _$TermsViewModel extends $Notifier<TermsState> {
  TermsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TermsState, TermsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TermsState, TermsState>,
              TermsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
