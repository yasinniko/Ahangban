import 'dart:async';

import 'package:injectable/injectable.dart';

/// Serializes outbound API calls so providers are not hammered.
///
/// MusicBrainz policy is ~1 request/second. AcoustID is more generous but we
/// still gate it to be a good citizen and avoid bursts from the job queue.
@lazySingleton
class ApiRateLimiter {
  final Map<String, DateTime> _lastRequestAt = {};
  final Map<String, Future<void>> _queues = {};

  /// Minimum spacing between requests per [providerId].
  Duration intervalFor(String providerId) {
    return switch (providerId) {
      'musicbrainz' => const Duration(milliseconds: 1100),
      'acoustid' => const Duration(milliseconds: 250),
      _ => const Duration(milliseconds: 500),
    };
  }

  /// Waits until the provider's rate window allows another request.
  Future<void> waitTurn(String providerId) {
    final previous = _queues[providerId] ?? Future<void>.value();
    final next = previous.then((_) => _delayIfNeeded(providerId));
    _queues[providerId] = next.catchError((_) {});
    return next;
  }

  Future<void> _delayIfNeeded(String providerId) async {
    final interval = intervalFor(providerId);
    final last = _lastRequestAt[providerId];
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      final remaining = interval - elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining);
      }
    }
    _lastRequestAt[providerId] = DateTime.now();
  }
}
