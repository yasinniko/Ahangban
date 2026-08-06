import 'dart:convert';

import 'package:app/db/app_database.dart';
import 'package:app/domain/entities/job.dart';
import 'package:drift/drift.dart';

/// Maps between domain [Job] and Drift [JobRecord] rows.
class JobMapper {
  const JobMapper();

  Job toDomain(JobRecord row) {
    return Job(
      id: row.id,
      type: JobType.values.byName(row.type),
      status: JobStatus.values.byName(row.status),
      progress: row.progress,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      startedAt: row.startedAt,
      completedAt: row.completedAt,
      errorMessage: row.errorMessage,
      payload: _decodePayload(row.payloadJson),
    );
  }

  JobRecordsCompanion toInsertCompanion(Job job) {
    return JobRecordsCompanion.insert(
      id: job.id,
      type: job.type.name,
      status: job.status.name,
      progress: Value(job.progress),
      createdAt: job.createdAt,
      updatedAt: Value(job.updatedAt),
      startedAt: Value(job.startedAt),
      completedAt: Value(job.completedAt),
      errorMessage: Value(job.errorMessage),
      payloadJson: Value(_encodePayload(job.payload)),
    );
  }

  JobRecordsCompanion toUpdateCompanion(Job job) {
    return JobRecordsCompanion(
      id: Value(job.id),
      type: Value(job.type.name),
      status: Value(job.status.name),
      progress: Value(job.progress),
      createdAt: Value(job.createdAt),
      updatedAt: Value(job.updatedAt),
      startedAt: Value(job.startedAt),
      completedAt: Value(job.completedAt),
      errorMessage: Value(job.errorMessage),
      payloadJson: Value(_encodePayload(job.payload)),
    );
  }

  String _encodePayload(Map<String, String> payload) => jsonEncode(payload);

  Map<String, String> _decodePayload(String raw) {
    if (raw.isEmpty || raw == '{}') {
      return const <String, String>{};
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return const <String, String>{};
    }
    return decoded.map(
      (key, value) => MapEntry(key.toString(), value?.toString() ?? ''),
    );
  }
}
