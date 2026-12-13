// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'training_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The member's Training: the plan and the week for the whole session (the shell reads the plan to light Plan, the
/// profile for its switch, Home for its Today card), and what the Training page shows beside them: goals, events,
/// values, the plan's two questions and the changes it makes. A sign-out rebuilds it empty.

@ProviderFor(TrainingViewModel)
final trainingViewModelProvider = TrainingViewModelProvider._();

/// The member's Training: the plan and the week for the whole session (the shell reads the plan to light Plan, the
/// profile for its switch, Home for its Today card), and what the Training page shows beside them: goals, events,
/// values, the plan's two questions and the changes it makes. A sign-out rebuilds it empty.
final class TrainingViewModelProvider
    extends $NotifierProvider<TrainingViewModel, TrainingState> {
  /// The member's Training: the plan and the week for the whole session (the shell reads the plan to light Plan, the
  /// profile for its switch, Home for its Today card), and what the Training page shows beside them: goals, events,
  /// values, the plan's two questions and the changes it makes. A sign-out rebuilds it empty.
  TrainingViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trainingViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trainingViewModelHash();

  @$internal
  @override
  TrainingViewModel create() => TrainingViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrainingState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrainingState>(value),
    );
  }
}

String _$trainingViewModelHash() => r'5a5234ba05f256103391f7602c72a9d7649e7b5e';

/// The member's Training: the plan and the week for the whole session (the shell reads the plan to light Plan, the
/// profile for its switch, Home for its Today card), and what the Training page shows beside them: goals, events,
/// values, the plan's two questions and the changes it makes. A sign-out rebuilds it empty.

abstract class _$TrainingViewModel extends $Notifier<TrainingState> {
  TrainingState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TrainingState, TrainingState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TrainingState, TrainingState>,
              TrainingState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
