import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'details_open.g.dart';

/// Where "Show all details" is remembered on this device. Tests override it with an in-memory store.
final detailsOpenStoreProvider = Provider<DetailsOpenStore>(
  (ref) => PreferencesDetailsOpenStore(),
);

/// Whether the rider opened the technical sections of an activity: once opened they stay open on every activity, until
/// the rider folds them again.
@Riverpod(keepAlive: true)
class DetailsOpenViewModel extends _$DetailsOpenViewModel {
  @override
  bool build() {
    Future.microtask(_load);
    return false;
  }

  Future<void> _load() async {
    final open = await ref.read(detailsOpenStoreProvider).read();
    if (!ref.mounted) return;
    state = open;
  }

  Future<void> set(bool open) async {
    state = open;
    await ref.read(detailsOpenStoreProvider).write(open);
  }
}

abstract interface class DetailsOpenStore {
  Future<bool> read();
  Future<void> write(bool open);
}

class PreferencesDetailsOpenStore implements DetailsOpenStore {
  static const _key = 'activity_details_open';
  final _prefs = SharedPreferencesAsync();

  @override
  Future<bool> read() async {
    try {
      return await _prefs.getBool(_key) ?? false;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> write(bool open) async {
    try {
      await _prefs.setBool(_key, open);
    } on Object {
      // Not kept; the sections fold again next time.
    }
  }
}
