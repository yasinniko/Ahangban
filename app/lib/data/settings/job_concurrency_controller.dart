import 'package:injectable/injectable.dart';

/// Live concurrency limit for [JobExecutor.processPending].
///
/// Updated by [SettingsNotifier] whenever the user changes parallel workers —
/// no app restart required. The executor reads [parallelWorkers] at the start
/// of each processPending batch.
@lazySingleton
class JobConcurrencyController {
  int _parallelWorkers = 2;

  int get parallelWorkers => _parallelWorkers.clamp(1, 8);

  void setParallelWorkers(int value) {
    _parallelWorkers = value.clamp(1, 8);
  }
}
