import 'dart:io';

import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/job_mapper.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IJobQueueRepository)
class DriftJobQueueRepository implements IJobQueueRepository {
  DriftJobQueueRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  final JobMapper _mapper = const JobMapper();

  @override
  AppTask<Job> enqueue(Job job) {
    return TaskEither.tryCatch(
      () async {
        await _db.into(_db.jobRecords).insert(_mapper.toInsertCompanion(job));
        _logger.debug('Job enqueued: ${job.id} (${job.type.name})');
        return job;
      },
      _mapError,
    );
  }

  @override
  AppTask<Job> getById(String jobId) {
    return TaskEither.tryCatch(
      () async {
        final row = await (_db.select(_db.jobRecords)
              ..where((t) => t.id.equals(jobId)))
            .getSingleOrNull();
        if (row == null) {
          throw NotFoundFailure('Job not found: $jobId');
        }
        return _mapper.toDomain(row);
      },
      _mapError,
    );
  }

  @override
  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  }) {
    return TaskEither.tryCatch(
      () async {
        final query = _db.select(_db.jobRecords)
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit, offset: offset);
        if (status != null) {
          query.where((t) => t.status.equals(status.name));
        }
        final rows = await query.get();
        return rows.map(_mapper.toDomain).toList(growable: false);
      },
      _mapError,
    );
  }

  @override
  Stream<List<Job>> watchJobs({JobStatus? status}) {
    final query = _db.select(_db.jobRecords)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (status != null) {
      query.where((t) => t.status.equals(status.name));
    }
    return query.watch().map(
          (rows) => rows.map(_mapper.toDomain).toList(growable: false),
        );
  }

  @override
  AppTask<Job> pause(String jobId) {
    return _transition(
      jobId: jobId,
      allowed: (job) => job.canPause,
      nextStatus: JobStatus.paused,
      failureMessage: 'Job cannot be paused',
    );
  }

  @override
  AppTask<Job> resume(String jobId) {
    return _transition(
      jobId: jobId,
      allowed: (job) => job.canResume,
      nextStatus: JobStatus.running,
      failureMessage: 'Job cannot be resumed',
      onApply: (job) => job.copyWith(
        status: JobStatus.running,
        updatedAt: DateTime.now().toUtc(),
        startedAt: job.startedAt ?? DateTime.now().toUtc(),
      ),
    );
  }

  @override
  AppTask<Job> cancel(String jobId) {
    return _transition(
      jobId: jobId,
      allowed: (job) => job.canCancel,
      nextStatus: JobStatus.cancelled,
      failureMessage: 'Job cannot be cancelled',
      onApply: (job) => job.copyWith(
        status: JobStatus.cancelled,
        updatedAt: DateTime.now().toUtc(),
        completedAt: DateTime.now().toUtc(),
      ),
    );
  }

  @override
  AppTask<Job> updateProgress(String jobId, double progress) {
    return TaskEither.tryCatch(
      () async {
        if (progress < 0.0 || progress > 1.0) {
          throw const ValidationFailure('Progress must be between 0.0 and 1.0');
        }
        final current = await _requireJob(jobId);
        if (current.isTerminal) {
          throw JobFailure(
            'Cannot update progress of terminal job',
            jobId: jobId,
          );
        }
        final updated = current.copyWith(
          progress: progress,
          status: current.status == JobStatus.pending
              ? JobStatus.running
              : current.status,
          startedAt: current.startedAt ?? DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
        );
        await _persist(updated);
        return updated;
      },
      _mapError,
    );
  }

  @override
  AppTask<Job> markCompleted(String jobId) {
    return TaskEither.tryCatch(
      () async {
        final current = await _requireJob(jobId);
        if (current.status == JobStatus.cancelled) {
          throw JobFailure('Cancelled job cannot complete', jobId: jobId);
        }
        final updated = current.copyWith(
          status: JobStatus.completed,
          progress: 1.0,
          updatedAt: DateTime.now().toUtc(),
          completedAt: DateTime.now().toUtc(),
          errorMessage: null,
        );
        await _persist(updated);
        _logger.debug('Job completed: $jobId');
        return updated;
      },
      _mapError,
    );
  }

  @override
  AppTask<Job> markFailed(String jobId, String errorMessage) {
    return TaskEither.tryCatch(
      () async {
        final current = await _requireJob(jobId);
        final updated = current.copyWith(
          status: JobStatus.failed,
          updatedAt: DateTime.now().toUtc(),
          completedAt: DateTime.now().toUtc(),
          errorMessage: errorMessage,
        );
        await _persist(updated);
        _logger.error('Job failed: $jobId', error: errorMessage);
        return updated;
      },
      _mapError,
    );
  }

  AppTask<Job> _transition({
    required String jobId,
    required bool Function(Job job) allowed,
    required JobStatus nextStatus,
    required String failureMessage,
    Job Function(Job job)? onApply,
  }) {
    return TaskEither.tryCatch(
      () async {
        final current = await _requireJob(jobId);
        if (!allowed(current)) {
          throw JobFailure(
            '$failureMessage (status=${current.status.name})',
            jobId: jobId,
          );
        }
        final updated = onApply?.call(current) ??
            current.copyWith(
              status: nextStatus,
              updatedAt: DateTime.now().toUtc(),
            );
        await _persist(updated);
        _logger.debug('Job $jobId -> ${updated.status.name}');
        return updated;
      },
      _mapError,
    );
  }

  Future<Job> _requireJob(String jobId) async {
    final row = await (_db.select(_db.jobRecords)
          ..where((t) => t.id.equals(jobId)))
        .getSingleOrNull();
    if (row == null) {
      throw NotFoundFailure('Job not found: $jobId');
    }
    return _mapper.toDomain(row);
  }

  Future<void> _persist(Job job) {
    return (_db.update(_db.jobRecords)..where((t) => t.id.equals(job.id)))
        .write(_mapper.toUpdateCompanion(job));
  }

  AppFailure _mapError(Object error, StackTrace stackTrace) {
    if (error is AppFailure) {
      return error;
    }
    if (error is PathAccessException || error is FileSystemException) {
      return InfrastructureFailure(
        'File system / permission error in job queue',
        cause: error,
      );
    }
    return InfrastructureFailure(
      'Job queue persistence failed',
      cause: error,
    );
  }
}
