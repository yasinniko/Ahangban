import 'package:freezed_annotation/freezed_annotation.dart';

part 'corrupted_file_log.freezed.dart';

@freezed
abstract class CorruptedFileLog with _$CorruptedFileLog {
  const factory CorruptedFileLog({
    required String id,
    required String filePath,
    String? songId,
    required List<String> reasons,
    required DateTime detectedAt,
    String? inspectionJson,
    @Default(false) bool ignored,
  }) = _CorruptedFileLog;
}
