import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/network/api_rate_limiter.dart';
import 'package:app/data/network/provider_response_cache_store.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

/// Dio wrapper with offline-first cache + per-provider rate limiting.
@lazySingleton
class ProviderHttpClient {
  ProviderHttpClient(
    this._cache,
    this._rateLimiter,
    this._logger,
  ) : _dio = Dio();

  ProviderHttpClient.forTesting(
    this._cache,
    this._rateLimiter,
    this._logger,
    this._dio,
  );

  final ProviderResponseCacheStore _cache;
  final ApiRateLimiter _rateLimiter;
  final AppLogger _logger;
  final Dio _dio;

  /// GET with cache-first semantics.
  ///
  /// On cache hit, returns immediately (no network, no rate-limit wait).
  /// On miss, waits for the rate limiter, then fetches and stores the response.
  AppTask<String> getJson({
    required String providerId,
    required String url,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    Duration? ttl,
    bool forceRefresh = false,
  }) {
    return TaskEither.tryCatch(
      () async {
        final cacheKey = ProviderResponseCacheStore.buildKey(
          providerId: providerId,
          method: 'GET',
          url: url,
          query: query,
        );

        if (!forceRefresh) {
          final cached = await _cache.get(cacheKey);
          if (cached != null &&
              cached.statusCode >= 200 &&
              cached.statusCode < 300) {
            _logger.debug('Cache hit [$providerId] $url');
            return cached.body;
          }
        }

        await _rateLimiter.waitTurn(providerId);
        _logger.debug('Network GET [$providerId] $url');

        try {
          final response = await _dio.get<dynamic>(
            url,
            queryParameters: query,
            options: Options(
              headers: headers,
              responseType: ResponseType.plain,
              validateStatus: (code) => code != null && code < 500,
            ),
          );

          final body = response.data?.toString() ?? '';
          final status = response.statusCode ?? 0;

          if (status >= 200 && status < 300) {
            await _cache.put(
              cacheKey: cacheKey,
              providerId: providerId,
              requestUrl: url,
              responseBody: body,
              statusCode: status,
              ttl: ttl ?? const Duration(days: 30),
            );
            return body;
          }

          throw PluginFailure(
            'HTTP $status from $providerId',
            pluginId: providerId,
            cause: body,
          );
        } on DioException catch (error) {
          throw PluginFailure(
            'Network error talking to $providerId: ${error.message}',
            pluginId: providerId,
            cause: error,
          );
        }
      },
      (error, _) {
        if (error is AppFailure) {
          return error;
        }
        return PluginFailure(
          'Provider HTTP failed',
          pluginId: providerId,
          cause: error,
        );
      },
    );
  }
}
