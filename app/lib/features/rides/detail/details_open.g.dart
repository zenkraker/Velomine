// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'details_open.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the rider opened the technical sections of an activity: once opened they stay open on every activity, until
/// the rider folds them again.

@ProviderFor(DetailsOpenViewModel)
final detailsOpenViewModelProvider = DetailsOpenViewModelProvider._();

/// Whether the rider opened the technical sections of an activity: once opened they stay open on every activity, until
/// the rider folds them again.
final class DetailsOpenViewModelProvider
    extends $NotifierProvider<DetailsOpenViewModel, bool> {
  /// Whether the rider opened the technical sections of an activity: once opened they stay open on every activity, until
  /// the rider folds them again.
  DetailsOpenViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'detailsOpenViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$detailsOpenViewModelHash();

  @$internal
  @override
  DetailsOpenViewModel create() => DetailsOpenViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$detailsOpenViewModelHash() =>
    r'a71828f1aa31ddabe0bddeef1fc317f3f3dd6ccd';

/// Whether the rider opened the technical sections of an activity: once opened they stay open on every activity, until
/// the rider folds them again.

abstract class _$DetailsOpenViewModel extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
