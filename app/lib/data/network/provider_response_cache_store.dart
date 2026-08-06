import 'dart:convert';

import 'package:app/db/app_database.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

class CachedHttpResponse {
  const CachedHttpResponse({
    required this.body,
    required this.statusCode,
  });

  final String body;
  final int statusCode;
}

/// Drift-backed HTTP response cache (offline-first provider lookups).
@lazySingleton
class ProviderResponseCacheStore {
  ProviderResponseCacheStore(this._db);

  final AppDatabase _db;

  static String buildKey({
    required String providerId,
    required String method,
    required String url,
    Map<String, dynamic>? query,
  }) {
    final material = jsonEncode({
      'providerId': providerId,
      'method': method,
      'url': url,
      'query': query ?? const <String, dynamic>{},
    });
    return sha256.convert(utf8.encode(material)).toString();
  }

  Future<CachedHttpResponse?> get(String cacheKey) async {
    final row = await (_db.select(_db.providerResponseCaches)
          ..where((t) => t.cacheKey.equals(cacheKey)))
        .getSingleOrNull();
    if (row == null) {
      return null;
    }
    final expiresAt = row.expiresAt;
    if (expiresAt != null && expiresAt.isBefore(DateTime.now().toUtc())) {
      await (_db.delete(_db.providerResponseCaches)
            ..where((t) => t.cacheKey.equals(cacheKey)))
          .go();
      return null;
    }
    return CachedHttpResponse(body: row.responseBody, statusCode: row.statusCode);
  }

  Future<void> put({
    required String cacheKey,
    required String providerId,
    required String requestUrl,
    required String responseBody,
    required int statusCode,
    Duration? ttl,
  }) async {
    final now = DateTime.now().toUtc();
    await _db.into(_db.providerResponseCaches).insertOnConflictUpdate(
          ProviderResponseCachesCompanion.insert(
            cacheKey: cacheKey,
            providerId: providerId,
            requestUrl: requestUrl,
            responseBody: responseBody,
            statusCode: statusCode,
            cachedAt: now,
            expiresAt: Value(ttl == null ? null : now.add(ttl)),
          ),
        );
  }
}
