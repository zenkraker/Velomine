// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messages_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The messages waiting to be shown, whichever ViewModel queued them. `UserMessageHost` shows and clears them.

@ProviderFor(MessagesViewModel)
final messagesViewModelProvider = MessagesViewModelProvider._();

/// The messages waiting to be shown, whichever ViewModel queued them. `UserMessageHost` shows and clears them.
final class MessagesViewModelProvider
    extends $NotifierProvider<MessagesViewModel, List<UserMessage>> {
  /// The messages waiting to be shown, whichever ViewModel queued them. `UserMessageHost` shows and clears them.
  MessagesViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messagesViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messagesViewModelHash();

  @$internal
  @override
  MessagesViewModel create() => MessagesViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<UserMessage> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<UserMessage>>(value),
    );
  }
}

String _$messagesViewModelHash() => r'ad9eb99bd88207143a69d02ebab297e93f5a95be';

/// The messages waiting to be shown, whichever ViewModel queued them. `UserMessageHost` shows and clears them.

abstract class _$MessagesViewModel extends $Notifier<List<UserMessage>> {
  List<UserMessage> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<UserMessage>, List<UserMessage>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<UserMessage>, List<UserMessage>>,
              List<UserMessage>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
