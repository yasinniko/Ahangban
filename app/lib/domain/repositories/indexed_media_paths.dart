import 'package:app/core/errors/app_failure.dart';

/// Optional capability for stable, bounded scans of unique indexed paths.
abstract interface class IndexedMediaPaths {
  AppTask<List<String>> indexedPathsAfter(String? path, {int limit = 200});
}
