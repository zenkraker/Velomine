import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../../core/failure.dart';
import '../../../core/providers.dart';
import '../../../core/saved_mark_view_model.dart';
import '../../../core/result.dart';
import '../../../core/units.dart';
import '../../../core/user_message.dart';
import '../rides_data.dart';
import 'ride_detail_data.dart';
import 'ride_detail_state.dart';

part 'ride_detail_view_model.g.dart';

/// One ride, read fresh on the detail route. A processing upload is polled
/// until the server has read it.
@riverpod
class RideDetailViewModel extends _$RideDetailViewModel {
  static const _watchAttempts = 120;

  int _messageId = 0;

  @override
  RideDetailState build(String id) {
    Future.microtask(load);
    return const RideDetailState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start(), notFound: false);
    final data = ref.read(rideDetailDataProvider);
    final interval = ref.read(ridePollIntervalProvider);

    RideResponse? ride;
    for (var attempt = 0; attempt < _watchAttempts; attempt++) {
      final result = await data.ride(id);
      if (!ref.mounted) return;
      if (result case Failed(:final failure)) {
        state = failure.kind == FailureKind.missing
            ? state.copyWith(
                load: state.load.finish(const Ok(null)),
                notFound: true,
              )
            : state.copyWith(load: state.load.finish(result));
        return;
      }
      ride = result.valueOrNull;
      if (ride == null) {
        state = state.copyWith(
          load: state.load.finish(const Ok(null)),
          notFound: true,
        );
        return;
      }
      if (ride.status != 'processing') break;

      state = state.copyWith(ride: ride, load: state.load.finish(result));
      await Future<void>.delayed(interval);
      if (!ref.mounted) return;
      state = state.copyWith(load: state.load.start());
    }
    if (ride == null) {
      state = state.copyWith(load: state.load.finish(const Ok(null)));
      return;
    }

    if (ride.status != 'ready') {
      state = state.copyWith(ride: ride, load: state.load.finish(Ok(ride)));
      return;
    }

    // A missing piece leaves the ride usable: laps, bikes and the feel are the
    // extras, not the job.
    final series = (await data.series(
      id,
      ref.read(unitsChoiceViewModelProvider),
    )).valueOrNull;
    final laps = (await data.laps(id)).valueOrNull ?? const [];
    final bikes = (await data.bikes()).valueOrNull ?? const [];
    final feel = (await data.feel(id)).valueOrNull;
    final views = (await data.views(id)).valueOrNull;
    final profile = (await data.profile()).valueOrNull;
    final heartRateSuggestions =
        (await data.heartRateSuggestions()).valueOrNull ?? const [];
    if (!ref.mounted) return;
    state = RideDetailState(
      ride: ride,
      series: series,
      laps: laps,
      bikes: bikes,
      feel: feel,
      views: views,
      profile: profile,
      heartRateSuggestions: heartRateSuggestions,
      load: state.load.finish(Ok(ride)),
      messages: state.messages,
    );
  }

  /// Says which bike was ridden (null for none).
  Future<void> setBike(String? bikeId) async {
    await _action(
      () => ref.read(rideDetailDataProvider).setBike(id, bikeId),
      saves: true,
    );
  }

  /// Sets the four independent ride dimensions.
  Future<bool> setType({
    String? discipline,
    String? assist,
    String? environment,
    bool? commute,
  }) => _action(
    () => ref
        .read(rideDetailDataProvider)
        .setType(
          id,
          discipline: discipline,
          assist: assist,
          environment: environment,
          commute: commute,
        ),
  );

  /// Saves the member's title and description. When the ride changed since it was read the server refuses,
  /// the ride is read again so the next try carries the current version, and the member sees why.
  Future<bool> saveDetails(String? title, String? description) async {
    final ride = state.ride;
    if (ride == null || state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref
        .read(rideDetailDataProvider)
        .setDetails(
          id,
          title: title,
          description: description,
          version: ride.version,
        );
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      if (failure.kind == FailureKind.conflict) {
        final fresh = (await ref.read(rideDetailDataProvider).ride(id))
            .valueOrNull;
        if (ref.mounted && fresh != null) state = state.copyWith(ride: fresh);
      }
      return false;
    }
    // The save answers with the ride without its zones; read it whole again so the screen keeps them.
    final saved = result.valueOrNull;
    if (saved != null) state = state.copyWith(ride: saved);
    final whole = (await ref.read(rideDetailDataProvider).ride(id)).valueOrNull;
    if (ref.mounted && whole != null) state = state.copyWith(ride: whole);
    return true;
  }

  Future<bool> saveFeel(int rpe, String? notes) =>
      _feel(() => ref.read(rideDetailDataProvider).saveFeel(id, rpe, notes));

  Future<bool> deleteFeel() => _feel(() async {
    final result = await ref.read(rideDetailDataProvider).deleteFeel(id);
    return result.map(
      (_) => RideFeelResponse(
        consentRequired: state.feel?.consentRequired ?? false,
        rpe: null,
        notes: null,
      ),
    );
  });

  /// Adopts the ride's FTP suggestion. The ride is read again, so the card goes once the server agrees.
  Future<void> acceptSuggestion(String suggestionId) => _suggestion(
    () => ref.read(rideDetailDataProvider).acceptFtpSuggestion(suggestionId),
  );

  Future<void> dismissSuggestion(String suggestionId) => _suggestion(
    () => ref.read(rideDetailDataProvider).dismissFtpSuggestion(suggestionId),
  );

  /// Adopts the ride's heart-rate suggestion: the number becomes measured, from this ride.
  Future<void> acceptHeartRateSuggestion(String suggestionId) =>
      _heartRateSuggestion(
        () => ref
            .read(rideDetailDataProvider)
            .acceptHeartRateSuggestion(suggestionId),
      );

  Future<void> dismissHeartRateSuggestion(String suggestionId) =>
      _heartRateSuggestion(
        () => ref
            .read(rideDetailDataProvider)
            .dismissHeartRateSuggestion(suggestionId),
      );

  /// Both answers clear the open suggestion and change the profile; a failure keeps the card and says why.
  Future<void> _heartRateSuggestion(
    Future<Result<Object?>> Function() call,
  ) async {
    if (state.action.running) return;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return;
    }
    final data = ref.read(rideDetailDataProvider);
    final profile = (await data.profile()).valueOrNull;
    final suggestions =
        (await data.heartRateSuggestions()).valueOrNull ?? const [];
    if (ref.mounted) {
      state = state.copyWith(
        profile: profile,
        heartRateSuggestions: suggestions,
      );
    }
  }

  /// Both answers leave no suggestion on the ride; a failure keeps the card and says why.
  Future<void> _suggestion(Future<Result<Object?>> Function() call) async {
    if (state.action.running) return;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return;
    }
    final fresh = (await ref.read(rideDetailDataProvider).ride(id)).valueOrNull;
    if (ref.mounted && fresh != null) state = state.copyWith(ride: fresh);
  }

  /// The address of the ride's file for the browser to open: `original` as received, or `fit` written
  /// from the ride. Null when it could not be made, with the reason said on the page.
  Future<String?> rideFileLink(String format) async {
    if (state.fileLink.running) return null;
    state = state.copyWith(fileLink: state.fileLink.start());
    final result = await ref.read(ridesDataProvider).rideFileLink(id, format);
    if (!ref.mounted) return null;
    state = state.copyWith(fileLink: state.fileLink.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return null;
    }
    return result.valueOrNull;
  }

  /// Answers the auto-training session's question about this ride, then reads the ride again so the card says what
  /// became of it: the session it is, or nothing at all.
  Future<bool> answerSession(
    String sessionId,
    String rideId, {
    required bool yes,
  }) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref
        .read(rideDetailDataProvider)
        .answerSession(sessionId, rideId, yes: yes);
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    final fresh = (await ref.read(rideDetailDataProvider).ride(id)).valueOrNull;
    if (ref.mounted && fresh != null) state = state.copyWith(ride: fresh);
    return true;
  }

  /// Returns whether the ride was deleted.
  Future<bool> deleteRide() async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(rideDetailDataProvider).deleteRide(id);
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  /// Runs one action. A [saves] action is a save the member made: its "Saved." badge shows when it went through
  /// and hides when it failed. Deletes, suggestions and answers never badge.
  Future<bool> _action(
    Future<Result<RideResponse?>> Function() call, {
    bool saves = false,
  }) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    final result = await call();
    if (saves) {
      if (result.isOk) {
        mark.show();
      } else {
        mark.hide();
      }
    }
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    final ride = result.valueOrNull;
    if (ride != null) state = state.copyWith(ride: ride);
    return true;
  }

  Future<bool> _feel(Future<Result<RideFeelResponse?>> Function() call) async {
    if (state.feelCommand.running) return false;
    state = state.copyWith(feelCommand: state.feelCommand.start());
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(feelCommand: state.feelCommand.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    final feel = result.valueOrNull;
    if (feel != null) state = state.copyWith(feel: feel);
    return true;
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}
