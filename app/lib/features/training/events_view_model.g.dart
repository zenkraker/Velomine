// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The events the rider is training for. A change reloads the list, so the Events page, Home, a ride's page and
/// Training agree, and it asks Training to read the plan again: a prepared event steers it.

@ProviderFor(EventsViewModel)
final eventsViewModelProvider = EventsViewModelProvider._();

/// The events the rider is training for. A change reloads the list, so the Events page, Home, a ride's page and
/// Training agree, and it asks Training to read the plan again: a prepared event steers it.
final class EventsViewModelProvider
    extends $NotifierProvider<EventsViewModel, EventsState> {
  /// The events the rider is training for. A change reloads the list, so the Events page, Home, a ride's page and
  /// Training agree, and it asks Training to read the plan again: a prepared event steers it.
  EventsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventsViewModelProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsViewModelHash();

  @$internal
  @override
  EventsViewModel create() => EventsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EventsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EventsState>(value),
    );
  }
}

String _$eventsViewModelHash() => r'4d996fe12a89a4e7a23c6fc198aea9806644d2f7';

/// The events the rider is training for. A change reloads the list, so the Events page, Home, a ride's page and
/// Training agree, and it asks Training to read the plan again: a prepared event steers it.

abstract class _$EventsViewModel extends $Notifier<EventsState> {
  EventsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EventsState, EventsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EventsState, EventsState>,
              EventsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
