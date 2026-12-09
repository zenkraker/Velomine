// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'club_members_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The roster page: it reads the club the club page already holds and hands role changes and the copied
/// invite back to it, so the two pages never disagree.

@ProviderFor(ClubMembersViewModel)
final clubMembersViewModelProvider = ClubMembersViewModelProvider._();

/// The roster page: it reads the club the club page already holds and hands role changes and the copied
/// invite back to it, so the two pages never disagree.
final class ClubMembersViewModelProvider
    extends $NotifierProvider<ClubMembersViewModel, ClubMembersState> {
  /// The roster page: it reads the club the club page already holds and hands role changes and the copied
  /// invite back to it, so the two pages never disagree.
  ClubMembersViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clubMembersViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clubMembersViewModelHash();

  @$internal
  @override
  ClubMembersViewModel create() => ClubMembersViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ClubMembersState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ClubMembersState>(value),
    );
  }
}

String _$clubMembersViewModelHash() =>
    r'e0a405c31708ebaf98a0e28d6ddeb68e7d31cb9f';

/// The roster page: it reads the club the club page already holds and hands role changes and the copied
/// invite back to it, so the two pages never disagree.

abstract class _$ClubMembersViewModel extends $Notifier<ClubMembersState> {
  ClubMembersState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ClubMembersState, ClubMembersState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ClubMembersState, ClubMembersState>,
              ClubMembersState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
