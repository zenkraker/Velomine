// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'club_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The "Create a club" and "Edit club" sheets. It starts from the club as it is now, or empty for a rider without
/// one, and is thrown away with the sheet; the text fields live in the sheet and arrive with [start] or [save].

@ProviderFor(ClubFormViewModel)
final clubFormViewModelProvider = ClubFormViewModelProvider._();

/// The "Create a club" and "Edit club" sheets. It starts from the club as it is now, or empty for a rider without
/// one, and is thrown away with the sheet; the text fields live in the sheet and arrive with [start] or [save].
final class ClubFormViewModelProvider
    extends $NotifierProvider<ClubFormViewModel, ClubFormState> {
  /// The "Create a club" and "Edit club" sheets. It starts from the club as it is now, or empty for a rider without
  /// one, and is thrown away with the sheet; the text fields live in the sheet and arrive with [start] or [save].
  ClubFormViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clubFormViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clubFormViewModelHash();

  @$internal
  @override
  ClubFormViewModel create() => ClubFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClubFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClubFormState>(value),
    );
  }
}

String _$clubFormViewModelHash() => r'7110c7ea260bda0cc0337decb9725bb35fcdc53f';

/// The "Create a club" and "Edit club" sheets. It starts from the club as it is now, or empty for a rider without
/// one, and is thrown away with the sheet; the text fields live in the sheet and arrive with [start] or [save].

abstract class _$ClubFormViewModel extends $Notifier<ClubFormState> {
  ClubFormState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ClubFormState, ClubFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClubFormState, ClubFormState>,
              ClubFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
