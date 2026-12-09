import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/saved_mark_view_model.dart';
import '../../core/user_message.dart';
import 'bikes_data.dart';
import 'bikes_state.dart';
import '../../core/timing.dart';

part 'bikes_view_models.g.dart';

/// The member's bikes and adding one.
@Riverpod(keepAlive: true)
class BikesViewModel extends _$BikesViewModel {
  int _messageId = 0;

  @override
  BikesState build() {
    if (ref.watch(signedInUserIdProvider) == null) return const BikesState();
    Future.microtask(refresh);
    return const BikesState();
  }

  Future<void> refresh() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final result = await ref.read(bikesDataProvider).list();
    if (!ref.mounted) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        load: state.load.finish(result),
        bikes: value,
      ),
      Failed() => state.copyWith(load: state.load.finish(result)),
    };
  }

  /// Returns the new bike's id, or null when a message says why.
  Future<String?> add(CreateBikeRequest bike) async {
    if (state.action.running) return null;
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(bikesDataProvider).create(bike);
    if (!ref.mounted) return null;
    if (result case Failed(:final failure)) {
      state = state.copyWith(action: state.action.finish(result));
      _fail(failure);
      return null;
    }
    state = state.copyWith(action: state.action.finish(result));
    await refresh();
    return result.valueOrNull;
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}

/// One bike: editing it and its parts, and applying a template. Route-scoped,
/// so it lives exactly as long as the detail screen.
@riverpod
class BikeDetailViewModel extends _$BikeDetailViewModel {
  int _messageId = 0;

  @override
  BikeDetailState build(String id) {
    Future.microtask(load);
    return const BikeDetailState();
  }

  Future<void> load() async {
    if (state.load.running) return;
    state = state.copyWith(load: state.load.start());
    final data = ref.read(bikesDataProvider);

    final bikeResult = await data.bike(id);
    if (!ref.mounted) return;
    if (bikeResult case Failed(:final failure)) {
      if (failure.kind == FailureKind.missing) {
        state = state.copyWith(
          load: state.load.finish(const Ok(null)),
          notFound: true,
        );
        return;
      }
      state = state.copyWith(load: state.load.finish(bikeResult));
      return;
    }

    final types = await data.types();
    final templates = (await data.templates()).valueOrNull ?? const [];
    final jobs = (await data.serviceJobs(id)).valueOrNull ?? const [];
    if (!ref.mounted) return;
    state = BikeDetailState(
      detail: bikeResult.valueOrNull,
      types: types.valueOrNull ?? const [],
      templates: templates,
      jobs: jobs,
      log: state.log,
      logHasMore: state.logHasMore,
      logComponentId: state.logComponentId,
      logLoad: state.logLoad,
      load: types.isOk
          ? state.load.finish(bikeResult)
          : state.load.finish(Failed(types.failureOrNull!)),
      messages: state.messages,
    );
    await loadLog();
  }

  /// Reads the service log from the top, for the current part filter.
  Future<void> loadLog() => _readLog(more: false);

  /// Adds the next page below the entries already shown.
  Future<void> loadMoreLog() => _readLog(more: true);

  Future<void> _readLog({required bool more}) async {
    if (state.logLoad.running) return;
    state = state.copyWith(logLoad: state.logLoad.start());
    final result = await ref
        .read(bikesDataProvider)
        .serviceEntries(
          id,
          componentId: state.logComponentId,
          after: more && state.log.isNotEmpty ? state.log.last : null,
        );
    if (!ref.mounted) return;
    final page = result.valueOrNull;
    state = switch (result) {
      Ok() when page != null => state.copyWith(
        log: more ? [...state.log, ...page.entries] : page.entries,
        logHasMore: page.hasMore,
        logLoad: state.logLoad.finish(const Ok(null)),
      ),
      Ok() => state.copyWith(logLoad: state.logLoad.finish(const Ok(null))),
      Failed(:final failure) => state.copyWith(
        logLoad: state.logLoad.finish(Failed(failure)),
      ),
    };
  }

  /// Shows only the entries about one part, or all of them for null.
  Future<void> filterLog(String? componentId) {
    state = componentId == null
        ? state.copyWith(clearLogFilter: true, log: const [], logHasMore: false)
        : state.copyWith(
            logComponentId: componentId,
            log: const [],
            logHasMore: false,
          );
    return loadLog();
  }

  /// Adds a reminder; a job picked from the common list starts from its interval.
  Future<bool> addReminder(CreateReminderRequest reminder) =>
      _change(() => ref.read(bikesDataProvider).addReminder(id, reminder));

  Future<bool> editReminder(
    String reminderId,
    UpdateReminderRequest reminder, {
    bool showSaved = false,
  }) => _change(
    () => ref.read(bikesDataProvider).editReminder(id, reminderId, reminder),
    showSaved: showSaved,
  );

  /// Pausing keeps the reminder but silences it. It has no Save button, so it
  /// shows the badge.
  Future<bool> setReminderPaused(MaintenanceReminderResponse r, bool paused) =>
      editReminder(
        r.id,
        UpdateReminderRequest(
          name: r.name,
          intervalDistanceM: Optional.present(r.intervalDistanceM),
          intervalHours: Optional.present(r.intervalHours),
          intervalMonths: Optional.present(r.intervalMonths),
          isPaused: Optional.present(paused),
        ),
        showSaved: true,
      );

  Future<bool> removeReminder(String reminderId) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref
        .read(bikesDataProvider)
        .removeReminder(id, reminderId);
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    await load();
    return true;
  }

  /// Marks a reminder done on [doneOn]: the count restarts and the log gets an entry.
  Future<bool> completeReminder(String reminderId, DateTime doneOn) async {
    final done = await _change(
      () =>
          ref.read(bikesDataProvider).completeReminder(id, reminderId, doneOn),
      showSaved: false,
    );
    if (done) {
      state = state.copyWith(
        messages: [...state.messages, SavedMessage(_messageId++)],
      );
      await loadLog();
    }
    return done;
  }

  Future<bool> addServiceEntry(CreateServiceEntryRequest entry) async {
    final saved = await _saveEntry(
      () => ref.read(bikesDataProvider).addServiceEntry(id, entry),
    );
    if (saved) await loadLog();
    return saved;
  }

  Future<bool> editServiceEntry(
    String entryId,
    UpdateServiceEntryRequest entry,
  ) async {
    final saved = await _saveEntry(
      () => ref.read(bikesDataProvider).editServiceEntry(id, entryId, entry),
    );
    if (saved) await loadLog();
    return saved;
  }

  Future<bool> _saveEntry(
    Future<Result<ServiceEntryResponse?>> Function() call,
  ) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  Future<bool> removeServiceEntry(String entryId) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref
        .read(bikesDataProvider)
        .removeServiceEntry(id, entryId);
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    await loadLog();
    return true;
  }

  /// Saves the bike from its edit form, which has a Save button and so no badge.
  Future<bool> save(UpdateBikeRequest bike) =>
      _change(() => ref.read(bikesDataProvider).update(id, bike));

  /// Archiving keeps the rides and the history; the bike just stops being
  /// offered for new rides. It has no Save button, so it shows the badge.
  Future<bool> setActive(bool active) {
    final bike = state.detail!.bike;
    return _change(
      () => ref
          .read(bikesDataProvider)
          .update(
            id,
            UpdateBikeRequest(
              name: bike.name,
              brand: Optional.present(bike.brand),
              model: Optional.present(bike.model),
              modelYear: Optional.present(bike.modelYear),
              buildSpec: Optional.present(bike.buildSpec),
              frameSize: Optional.present(bike.frameSize),
              kind: bike.kind,
              wheelCircumferenceMm: bike.wheelCircumferenceMm,
              initialDistanceM: bike.initialDistanceM,
              purchasedOn: Optional.present(bike.purchasedOn),
              isActive: Optional.present(active),
            ),
          ),
      showSaved: true,
    );
  }

  /// Makes this bike the default for new rides. It is a menu choice, so it
  /// shows the badge.
  Future<bool> makeDefault() async {
    if (state.action.running) return false;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(bikesDataProvider).makeDefault(id);
    result is Ok ? mark.show() : mark.hide();
    if (!ref.mounted) return false;
    if (result case Failed(:final failure)) {
      state = state.copyWith(action: state.action.finish(result));
      _fail(failure);
      return false;
    }
    state = state.copyWith(action: state.action.finish(result));
    await load();
    return true;
  }

  Future<bool> delete() async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(bikesDataProvider).delete(id);
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    return true;
  }

  Future<bool> addPart(CreateComponentRequest part) =>
      _change(() => ref.read(bikesDataProvider).addPart(id, part));

  Future<bool> editPart(String partId, UpdateComponentRequest part) =>
      _change(() => ref.read(bikesDataProvider).editPart(id, partId, part));

  Future<bool> removePart(String partId) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(bikesDataProvider).removePart(id, partId);
    if (!ref.mounted) return false;
    if (result case Failed(:final failure)) {
      state = state.copyWith(action: state.action.finish(result));
      _fail(failure);
      return false;
    }
    state = state.copyWith(action: state.action.finish(result));
    await load();
    return true;
  }

  /// Copies the parts currently fitted to this bike into a reusable template.
  Future<bool> saveTemplateFromBike(String name) async {
    if (state.action.running) return false;
    state = state.copyWith(action: state.action.start());
    final result = await ref.read(bikesDataProvider).saveTemplate(id, name);
    if (!ref.mounted) return false;
    if (result case Failed(:final failure)) {
      state = state.copyWith(action: state.action.finish(result));
      _fail(failure);
      return false;
    }
    final saved = result.valueOrNull;
    state = state.copyWith(
      action: state.action.finish(result),
      templates: saved == null
          ? state.templates
          : ([...state.templates, saved]..sort(
              (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
            )),
      messages: [...state.messages, SavedMessage(_messageId++)],
    );
    return true;
  }

  /// Fills the bike with the template's parts, leaving alone any kind of part
  /// it already has.
  Future<bool> applyTemplate(String templateId) async {
    final done = await _change(
      () => ref.read(bikesDataProvider).applyTemplate(id, templateId, _today()),
      showSaved: false,
    );
    if (done) {
      state = state.copyWith(
        messages: [...state.messages, TemplateAppliedMessage(_messageId++)],
      );
    }
    return done;
  }

  /// Takes the old part off the day [replacement] is fitted and fits it, in one step on the server, which also writes
  /// the service log entry ([logTitle] is its wording in the member's language).
  Future<bool> replacePart(
    ComponentResponse old,
    CreateComponentRequest replacement, {
    required String logTitle,
  }) async {
    final replaced = await addPart(
      CreateComponentRequest(
        type: replacement.type,
        brand: replacement.brand,
        model: replacement.model,
        mpn: replacement.mpn,
        gtin: replacement.gtin,
        custom: replacement.custom,
        installedOn: replacement.installedOn,
        removedOn: replacement.removedOn,
        expectedDistanceM: replacement.expectedDistanceM,
        expectedHours: replacement.expectedHours,
        expectedMonths: replacement.expectedMonths,
        replacesId: Optional.present(old.id),
        logTitle: Optional.present(logTitle),
      ),
    );
    if (replaced) await loadLog();
    return replaced;
  }

  /// Waits for a pause in typing before asking the server, and ignores answers
  /// that arrive after a newer keystroke.
  int _searchSeq = 0;

  /// The parts this club has used before, for the "find a known part" field.
  Future<List<PartResponse>> searchParts(String query, String? type) async {
    final seq = ++_searchSeq;
    await Future<void>.delayed(AppTiming.partSearchDebounce);
    if (seq != _searchSeq || !ref.mounted) return const [];
    final result = await ref.read(bikesDataProvider).searchParts(query, type);
    if (seq != _searchSeq || !ref.mounted) return const [];
    return result.valueOrNull ?? const [];
  }

  void messageShown(int id) => state = state.copyWith(
    messages: [
      for (final message in state.messages)
        if (message.id != id) message,
    ],
  );

  /// [showSaved] is true only for the actions saved by themselves (a menu choice, a switch), which have no Save
  /// button. Every other caller shows no "Saved." mark: a form with its own button confirms its save there.
  Future<bool> _change(
    Future<Result<BikeDetailResponse?>> Function() call, {
    bool showSaved = false,
  }) async {
    if (state.action.running) return false;
    final mark = ref.read(savedMarkViewModelProvider.notifier);
    state = state.copyWith(action: state.action.start());
    final result = await call();
    if (showSaved) result is Ok ? mark.show() : mark.hide();
    if (!ref.mounted) return false;
    state = state.copyWith(action: state.action.finish(result));
    if (result case Failed(:final failure)) {
      _fail(failure);
      return false;
    }
    final detail = result.valueOrNull;
    if (detail != null) state = state.copyWith(detail: detail);
    return true;
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void _fail(Failure failure) => state = state.copyWith(
    messages: [...state.messages, FailureMessage(_messageId++, failure)],
  );
}

/// What the profile shows about the member's bikes.
class BikesSummary {
  const BikesSummary({this.count = 0, this.due = 0, this.soon = 0});

  final int count;

  /// Bikes with a job due, and bikes with one nearly due.
  final int due;
  final int soon;
}

@Riverpod(keepAlive: true)
BikesSummary bikesSummary(Ref ref) {
  final bikes = ref.watch(bikesViewModelProvider).bikes;
  return BikesSummary(
    count: bikes.length,
    due: bikes.where((b) => b.serviceDueCount > 0).length,
    soon: bikes
        .where((b) => b.serviceDueCount == 0 && b.serviceSoonCount > 0)
        .length,
  );
}
