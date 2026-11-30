// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_data.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(nextData)
final nextDataProvider = NextDataProvider._();

final class NextDataProvider
    extends $FunctionalProvider<NextData, NextData, NextData>
    with $Provider<NextData> {
  NextDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextDataHash();

  @$internal
  @override
  $ProviderElement<NextData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NextData create(Ref ref) {
    return nextData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NextData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NextData>(value),
    );
  }
}

String _$nextDataHash() => r'8266531878c4a7bb64c5951738d8587b1a4bcc01';
