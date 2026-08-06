import 'package:app/core/errors/app_failure.dart';
import 'package:app/domain/entities/dashboard_stats.dart';

/// Efficient aggregate queries for the Home dashboard.
abstract class IDashboardRepository {
  AppTask<DashboardStats> loadStats();

  /// Re-emits when underlying song / job / integrity tables change.
  Stream<DashboardStats> watchStats();
}
