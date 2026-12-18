import 'package:app/src/rust/api/audio_cancel.dart';

/// Tracks native operations while their corresponding jobs are running.
class AudioOperationRegistry {
  static final _active = <String, ({BigInt id, bool cancelled})>{};

  static BigInt start(String jobId) {
    final id = registerAudioOperation();
    _active[jobId] = (id: id, cancelled: false);
    return id;
  }

  static void cancel(String jobId) {
    final operation = _active[jobId];
    if (operation == null) return;
    _active[jobId] = (id: operation.id, cancelled: true);
    cancelAudioOperation(id: operation.id);
  }

  static bool cancelled(String jobId) => _active[jobId]?.cancelled ?? false;

  static void finish(String jobId, BigInt id) {
    if (_active[jobId]?.id == id) _active.remove(jobId);
    releaseAudioOperation(id: id);
  }
}
