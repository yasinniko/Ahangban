import 'package:app/core/errors/app_failure.dart';
import 'package:app/core/logging/app_logger.dart';
import 'package:app/data/job_queue/job_mapper.dart';
import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:app/domain/repositories/i_job_queue_repository.dart';
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

@LazySingleton(as: IJobQueueRepository)
class DriftJobQueueRepository implements IJobQueueRepository {
  DriftJobQueueRepository(this._db, this._logger);

  final AppDatabase _db;
  final AppLogger _logger;
  final JobMapper _mapper = const JobMapper();
  static const _uuid = Uuid();

  AppTask<T> _task<T>(Future<T> Function() action) => TaskEither.tryCatch(
    action,
    (error, _) => error is AppFailure
        ? error
        : InfrastructureFailure('Job queue persistence failed', cause: error),
  );

  @override
  AppTask<Job> enqueue(Job job) => _task(() async {
    await _db.into(_db.jobRecords).insert(_mapper.toInsertCompanion(job));
    return job;
  });

  Future<JobRecord> _row(String id) async {
    final row = await (_db.select(
      _db.jobRecords,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) throw NotFoundFailure('Job not found: $id');
    return row;
  }

  @override
  AppTask<Job> getById(String jobId) =>
      _task(() async => _mapper.toDomain(await _row(jobId)));

  @override
  AppTask<List<Job>> listJobs({
    JobStatus? status,
    int limit = 100,
    int offset = 0,
  }) => _task(() async {
    final query = _db.select(_db.jobRecords)
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
      ..limit(limit, offset: offset);
    if (status != null) query.where((t) => t.status.equals(status.name));
    return (await query.get()).map(_mapper.toDomain).toList(growable: false);
  });

  @override
  AppTask<List<Job>> listRunnableJobs({String? sessionId, int limit = 32}) =>
      _task(() async {
        final activeSessions = _db.selectOnly(_db.importSessionRecords)
          ..addColumns([_db.importSessionRecords.id])
          ..where(
            _db.importSessionRecords.state.equals('processing') |
                _db.importSessionRecords.state.equals('scanning'),
          );
        final query = _db.select(_db.jobRecords)
          ..where(
            (t) =>
                t.status.equals('pending') &
                t.leaseToken.isNull() &
                t.recoveryReview.equals(false) &
                (sessionId == null
                    ? (t.importSessionId.isNull() |
                          t.importSessionId.isInQuery(activeSessions))
                    : t.importSessionId.equals(sessionId) &
                          t.importSessionId.isInQuery(activeSessions)),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ])
          ..limit(limit);
        return (await query.get())
            .map(_mapper.toDomain)
            .toList(growable: false);
      });

  @override
  Stream<List<Job>> watchJobs({JobStatus? status}) {
    final query = _db.select(_db.jobRecords)
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    if (status != null) query.where((t) => t.status.equals(status.name));
    return query.watch().map(
      (rows) => rows.map(_mapper.toDomain).toList(growable: false),
    );
  }

  Future<void> _write(JobRecord row, JobRecordsCompanion changes) async {
    final count =
        await (_db.update(_db.jobRecords)..where(
              (t) =>
                  t.id.equals(row.id) &
                  t.status.equals(row.status) &
                  (row.leaseToken == null
                      ? t.leaseToken.isNull()
                      : t.leaseToken.equals(row.leaseToken!)),
            ))
            .write(changes);
    if (count != 1) throw JobFailure('Job changed concurrently', jobId: row.id);
  }

  Future<void> _terminalCount(JobRecord row, JobStatus status) async {
    final id = row.importSessionId;
    if (id == null) return;
    final session = await (_db.select(
      _db.importSessionRecords,
    )..where((t) => t.id.equals(id))).getSingle();
    final processed =
        session.processed + (status == JobStatus.completed ? 1 : 0);
    final failed = session.failed + (status == JobStatus.failed ? 1 : 0);
    final cancelled =
        session.cancelled + (status == JobStatus.cancelled ? 1 : 0);
    final finished =
        session.state == 'processing' &&
        session.scanComplete &&
        processed + failed + cancelled == session.queued;
    await (_db.update(
      _db.importSessionRecords,
    )..where((t) => t.id.equals(id))).write(
      ImportSessionRecordsCompanion(
        processed: Value(processed),
        failed: Value(failed),
        cancelled: Value(cancelled),
        state: finished ? const Value('completed') : const Value.absent(),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  AppTask<Job> _transition(
    String id,
    JobStatus status,
    bool Function(Job) allowed,
  ) => _task(
    () => _db.transaction(() async {
      final row = await _row(id);
      final current = _mapper.toDomain(row);
      if (!allowed(current)) {
        throw JobFailure(
          'Cannot change ${row.status} to ${status.name}',
          jobId: id,
        );
      }
      final now = DateTime.now().toUtc();
      await _write(
        row,
        JobRecordsCompanion(
          status: Value(status.name),
          updatedAt: Value(now),
          completedAt: status == JobStatus.cancelled
              ? Value(now)
              : const Value.absent(),
          // Preserve the old token until that worker releases it, even if an
          // operator resumes immediately after pause.
        ),
      );
      if (status == JobStatus.cancelled) await _terminalCount(row, status);
      return _mapper.toDomain(await _row(id));
    }),
  );

  @override
  AppTask<Job> pause(String jobId) =>
      _transition(jobId, JobStatus.paused, (job) => job.canPause);
  @override
  AppTask<Job> resume(String jobId) =>
      _transition(jobId, JobStatus.pending, (job) => job.canResume);
  @override
  AppTask<Job> cancel(String jobId) =>
      _transition(jobId, JobStatus.cancelled, (job) => job.canCancel);

  Future<bool> _sessionActive(JobRecord row) async {
    final id = row.importSessionId;
    if (id == null) return true;
    final session = await (_db.select(
      _db.importSessionRecords,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return session != null &&
        const {'scanning', 'processing'}.contains(session.state);
  }

  @override
  AppTask<JobRun?> claim(String jobId) => _task(
    () => _db.transaction(() async {
      final row = await _row(jobId);
      if (row.status != 'pending' ||
          row.leaseToken != null ||
          row.recoveryReview ||
          !await _sessionActive(row)) {
        return null;
      }
      final token = _uuid.v4();
      final now = DateTime.now().toUtc();
      await _write(
        row,
        JobRecordsCompanion(
          status: const Value('running'),
          leaseToken: Value(token),
          progress: const Value(0.01),
          startedAt: Value(now),
          updatedAt: Value(now),
          completedAt: const Value(null),
          errorMessage: const Value(null),
        ),
      );
      return JobRun(_mapper.toDomain(await _row(jobId)), token);
    }),
  );

  Future<bool> _valid(JobRecord row, JobRun run) async =>
      row.status == 'running' &&
      row.leaseToken == run.token &&
      await _sessionActive(row);

  @override
  AppTask<bool> checkpoint(JobRun run) =>
      _task(() async => _valid(await _row(run.job.id), run));

  AppTask<Job> _finish(
    JobRun run,
    JobStatus status, {
    String? errorMessage,
    Future<void> Function()? commit,
  }) => _task(
    () => _db.transaction(() async {
      final row = await _row(run.job.id);
      if (!await _valid(row, run)) {
        throw JobFailure('Job attempt is no longer active', jobId: row.id);
      }
      // This callback only performs DB work on the same Drift connection.
      // Cancellation that won before this transaction cannot publish data.
      await commit?.call();
      final now = DateTime.now().toUtc();
      await _write(
        row,
        JobRecordsCompanion(
          status: Value(status.name),
          leaseToken: const Value(null),
          progress: status == JobStatus.completed
              ? const Value(1.0)
              : const Value.absent(),
          updatedAt: Value(now),
          completedAt: Value(now),
          errorMessage: Value(errorMessage),
        ),
      );
      await _terminalCount(row, status);
      return _mapper.toDomain(await _row(row.id));
    }),
  );

  @override
  AppTask<Job> complete(JobRun run, {Future<void> Function()? commit}) =>
      _finish(run, JobStatus.completed, commit: commit);

  @override
  AppTask<Job> fail(JobRun run, String errorMessage) =>
      _finish(run, JobStatus.failed, errorMessage: errorMessage);

  @override
  AppTask<void> release(JobRun run) => _task(
    () => _db.transaction(() async {
      final row = await _row(run.job.id);
      if (row.leaseToken != run.token) return;
      await _write(
        row,
        JobRecordsCompanion(
          leaseToken: const Value(null),
          status: row.status == 'running'
              ? const Value('pending')
              : const Value.absent(),
          // Do not auto-repeat a physical operation with uncertain outcome.
          recoveryReview:
              run.job.hasPhysicalSideEffects && row.status == 'running'
              ? const Value(true)
              : const Value.absent(),
          errorMessage:
              run.job.hasPhysicalSideEffects && row.status == 'running'
              ? const Value(
                  'Interrupted physical operation requires manual review',
                )
              : const Value.absent(),
          updatedAt: Value(DateTime.now().toUtc()),
        ),
      );
    }),
  );

  @override
  AppTask<int> recoverInterruptedJobs() => _task(
    () => _db.transaction(() async {
      final interrupted =
          await (_db.select(_db.jobRecords)..where(
                (t) => t.status.equals('running') | t.leaseToken.isNotNull(),
              ))
              .get();
      for (final row in interrupted) {
        final job = _mapper.toDomain(row);
        final review = row.status == 'running' && job.hasPhysicalSideEffects;
        await _write(
          row,
          JobRecordsCompanion(
            leaseToken: const Value(null),
            status: row.status == 'running'
                ? const Value('pending')
                : const Value.absent(),
            recoveryReview: review ? const Value(true) : const Value.absent(),
            errorMessage: review
                ? const Value(
                    'Interrupted physical operation requires manual review',
                  )
                : const Value.absent(),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
      }
      await (_db.update(_db.importSessionRecords)
            ..where((t) => t.scanLease.isNotNull()))
          .write(const ImportSessionRecordsCompanion(scanLease: Value(null)));
      _logger.debug('Recovered ${interrupted.length} interrupted job claims');
      return interrupted.length;
    }),
  );
}
