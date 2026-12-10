import 'dart:async';

import 'package:flutter/services.dart';

import '../../../core/native/native_api.g.dart';
import 'incoming_batch.dart';
import 'incoming_source.dart';

/// The Android side copies received files into the rides folder and keeps the outcome until the app asks.
IncomingSource createPlatformIncomingSource() => _NativeIncomingSource();

class _NativeIncomingSource implements IncomingSource, IncomingEventsApi {
  final _api = IncomingApi();

  final _batches = StreamController<IncomingBatch>.broadcast();

  _NativeIncomingSource() {
    IncomingEventsApi.setUp(this);
    // Files received while the app was closed are waiting.
    unawaited(_take());
  }

  @override
  void arrived() => unawaited(_take());

  @override
  Stream<IncomingBatch> get batches => _batches.stream;

  Future<void> _take() async {
    try {
      final taken = await _api.take();
      if (taken == null || _batches.isClosed) return;
      final batch = IncomingBatch(
        added: taken.added,
        alreadyHere: taken.alreadyHere,
        rejected: [
          for (final name in taken.rejected)
            if (name.isNotEmpty) name,
        ],
      );
      if (!batch.isEmpty) _batches.add(batch);
    } on PlatformException {
      // iOS has no native side for this yet (channel-error). Otherwise the files stay on disk, and the upload queue
      // picks them up when the member signs in.
    }
  }

  @override
  void dispose() {
    IncomingEventsApi.setUp(null);
    unawaited(_batches.close());
  }
}
