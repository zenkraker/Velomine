// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation_data.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(moderationData)
final moderationDataProvider = ModerationDataProvider._();

final class ModerationDataProvider
    extends $FunctionalProvider<ModerationData, ModerationData, ModerationData>
    with $Provider<ModerationData> {
  ModerationDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'moderationDataProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$moderationDataHash();

  @$internal
  @override
  $ProviderElement<ModerationData> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ModerationData create(Ref ref) {
    return moderationData(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ModerationData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ModerationData>(value),
    );
  }
}

String _$moderationDataHash() => r'27a6c4b8578052699444a7cc167b3490d04fffc9';
