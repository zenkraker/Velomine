// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_club_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The owner changes what the club says about itself from the "Edit club" sheet. It starts from the club as it
/// is now and is thrown away with the sheet; the home base arrives with [save].

@ProviderFor(EditClubViewModel)
final editClubViewModelProvider = EditClubViewModelProvider._();

/// The owner changes what the club says about itself from the "Edit club" sheet. It starts from the club as it
/// is now and is thrown away with the sheet; the home base arrives with [save].
final class EditClubViewModelProvider
    extends $NotifierProvider<EditClubViewModel, EditClubState> {
  /// The owner changes what the club says about itself from the "Edit club" sheet. It starts from the club as it
  /// is now and is thrown away with the sheet; the home base arrives with [save].
  EditClubViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editClubViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editClubViewModelHash();

  @$internal
  @override
  EditClubViewModel create() => EditClubViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditClubState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditClubState>(value),
    );
  }
}

String _$editClubViewModelHash() => r'e83d857fbf9922654e93a38f4216c89a74754b7c';

/// The owner changes what the club says about itself from the "Edit club" sheet. It starts from the club as it
/// is now and is thrown away with the sheet; the home base arrives with [save].

abstract class _$EditClubViewModel extends $Notifier<EditClubState> {
  EditClubState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EditClubState, EditClubState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditClubState, EditClubState>,
              EditClubState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
