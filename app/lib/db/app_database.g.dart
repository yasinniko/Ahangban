// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppMetasTable extends AppMetas with TableInfo<$AppMetasTable, AppMeta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_metas';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMeta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppMeta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMeta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetasTable createAlias(String alias) {
    return $AppMetasTable(attachedDatabase, alias);
  }
}

class AppMeta extends DataClass implements Insertable<AppMeta> {
  final int id;
  final String key;
  final String value;
  const AppMeta({required this.id, required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetasCompanion toCompanion(bool nullToAbsent) {
    return AppMetasCompanion(
      id: Value(id),
      key: Value(key),
      value: Value(value),
    );
  }

  factory AppMeta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMeta(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMeta copyWith({int? id, String? key, String? value}) => AppMeta(
    id: id ?? this.id,
    key: key ?? this.key,
    value: value ?? this.value,
  );
  AppMeta copyWithCompanion(AppMetasCompanion data) {
    return AppMeta(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMeta(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMeta &&
          other.id == this.id &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetasCompanion extends UpdateCompanion<AppMeta> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> value;
  const AppMetasCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
  });
  AppMetasCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String value,
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMeta> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
    });
  }

  AppMetasCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? value,
  }) {
    return AppMetasCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetasCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

class $JobRecordsTable extends JobRecords
    with TableInfo<$JobRecordsTable, JobRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _leaseTokenMeta = const VerificationMeta(
    'leaseToken',
  );
  @override
  late final GeneratedColumn<String> leaseToken = GeneratedColumn<String>(
    'lease_token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveryReviewMeta = const VerificationMeta(
    'recoveryReview',
  );
  @override
  late final GeneratedColumn<bool> recoveryReview = GeneratedColumn<bool>(
    'recovery_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recovery_review" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _importSessionIdMeta = const VerificationMeta(
    'importSessionId',
  );
  @override
  late final GeneratedColumn<String> importSessionId = GeneratedColumn<String>(
    'import_session_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importPathKeyMeta = const VerificationMeta(
    'importPathKey',
  );
  @override
  late final GeneratedColumn<String> importPathKey = GeneratedColumn<String>(
    'import_path_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    status,
    progress,
    createdAt,
    updatedAt,
    startedAt,
    completedAt,
    errorMessage,
    payloadJson,
    leaseToken,
    recoveryReview,
    importSessionId,
    importPathKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'job_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('lease_token')) {
      context.handle(
        _leaseTokenMeta,
        leaseToken.isAcceptableOrUnknown(data['lease_token']!, _leaseTokenMeta),
      );
    }
    if (data.containsKey('recovery_review')) {
      context.handle(
        _recoveryReviewMeta,
        recoveryReview.isAcceptableOrUnknown(
          data['recovery_review']!,
          _recoveryReviewMeta,
        ),
      );
    }
    if (data.containsKey('import_session_id')) {
      context.handle(
        _importSessionIdMeta,
        importSessionId.isAcceptableOrUnknown(
          data['import_session_id']!,
          _importSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('import_path_key')) {
      context.handle(
        _importPathKeyMeta,
        importPathKey.isAcceptableOrUnknown(
          data['import_path_key']!,
          _importPathKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      leaseToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_token'],
      ),
      recoveryReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recovery_review'],
      )!,
      importSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_session_id'],
      ),
      importPathKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}import_path_key'],
      ),
    );
  }

  @override
  $JobRecordsTable createAlias(String alias) {
    return $JobRecordsTable(attachedDatabase, alias);
  }
}

class JobRecord extends DataClass implements Insertable<JobRecord> {
  final String id;
  final String type;
  final String status;
  final double progress;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? errorMessage;

  /// JSON object encoded as text (string map for Phase 3).
  final String payloadJson;
  final String? leaseToken;
  final bool recoveryReview;
  final String? importSessionId;
  final String? importPathKey;
  const JobRecord({
    required this.id,
    required this.type,
    required this.status,
    required this.progress,
    required this.createdAt,
    this.updatedAt,
    this.startedAt,
    this.completedAt,
    this.errorMessage,
    required this.payloadJson,
    this.leaseToken,
    required this.recoveryReview,
    this.importSessionId,
    this.importPathKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['status'] = Variable<String>(status);
    map['progress'] = Variable<double>(progress);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || leaseToken != null) {
      map['lease_token'] = Variable<String>(leaseToken);
    }
    map['recovery_review'] = Variable<bool>(recoveryReview);
    if (!nullToAbsent || importSessionId != null) {
      map['import_session_id'] = Variable<String>(importSessionId);
    }
    if (!nullToAbsent || importPathKey != null) {
      map['import_path_key'] = Variable<String>(importPathKey);
    }
    return map;
  }

  JobRecordsCompanion toCompanion(bool nullToAbsent) {
    return JobRecordsCompanion(
      id: Value(id),
      type: Value(type),
      status: Value(status),
      progress: Value(progress),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      payloadJson: Value(payloadJson),
      leaseToken: leaseToken == null && nullToAbsent
          ? const Value.absent()
          : Value(leaseToken),
      recoveryReview: Value(recoveryReview),
      importSessionId: importSessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(importSessionId),
      importPathKey: importPathKey == null && nullToAbsent
          ? const Value.absent()
          : Value(importPathKey),
    );
  }

  factory JobRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRecord(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      status: serializer.fromJson<String>(json['status']),
      progress: serializer.fromJson<double>(json['progress']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      leaseToken: serializer.fromJson<String?>(json['leaseToken']),
      recoveryReview: serializer.fromJson<bool>(json['recoveryReview']),
      importSessionId: serializer.fromJson<String?>(json['importSessionId']),
      importPathKey: serializer.fromJson<String?>(json['importPathKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'status': serializer.toJson<String>(status),
      'progress': serializer.toJson<double>(progress),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'leaseToken': serializer.toJson<String?>(leaseToken),
      'recoveryReview': serializer.toJson<bool>(recoveryReview),
      'importSessionId': serializer.toJson<String?>(importSessionId),
      'importPathKey': serializer.toJson<String?>(importPathKey),
    };
  }

  JobRecord copyWith({
    String? id,
    String? type,
    String? status,
    double? progress,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> errorMessage = const Value.absent(),
    String? payloadJson,
    Value<String?> leaseToken = const Value.absent(),
    bool? recoveryReview,
    Value<String?> importSessionId = const Value.absent(),
    Value<String?> importPathKey = const Value.absent(),
  }) => JobRecord(
    id: id ?? this.id,
    type: type ?? this.type,
    status: status ?? this.status,
    progress: progress ?? this.progress,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    payloadJson: payloadJson ?? this.payloadJson,
    leaseToken: leaseToken.present ? leaseToken.value : this.leaseToken,
    recoveryReview: recoveryReview ?? this.recoveryReview,
    importSessionId: importSessionId.present
        ? importSessionId.value
        : this.importSessionId,
    importPathKey: importPathKey.present
        ? importPathKey.value
        : this.importPathKey,
  );
  JobRecord copyWithCompanion(JobRecordsCompanion data) {
    return JobRecord(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      progress: data.progress.present ? data.progress.value : this.progress,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      leaseToken: data.leaseToken.present
          ? data.leaseToken.value
          : this.leaseToken,
      recoveryReview: data.recoveryReview.present
          ? data.recoveryReview.value
          : this.recoveryReview,
      importSessionId: data.importSessionId.present
          ? data.importSessionId.value
          : this.importSessionId,
      importPathKey: data.importPathKey.present
          ? data.importPathKey.value
          : this.importPathKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRecord(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('leaseToken: $leaseToken, ')
          ..write('recoveryReview: $recoveryReview, ')
          ..write('importSessionId: $importSessionId, ')
          ..write('importPathKey: $importPathKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    status,
    progress,
    createdAt,
    updatedAt,
    startedAt,
    completedAt,
    errorMessage,
    payloadJson,
    leaseToken,
    recoveryReview,
    importSessionId,
    importPathKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRecord &&
          other.id == this.id &&
          other.type == this.type &&
          other.status == this.status &&
          other.progress == this.progress &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.errorMessage == this.errorMessage &&
          other.payloadJson == this.payloadJson &&
          other.leaseToken == this.leaseToken &&
          other.recoveryReview == this.recoveryReview &&
          other.importSessionId == this.importSessionId &&
          other.importPathKey == this.importPathKey);
}

class JobRecordsCompanion extends UpdateCompanion<JobRecord> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> status;
  final Value<double> progress;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String?> errorMessage;
  final Value<String> payloadJson;
  final Value<String?> leaseToken;
  final Value<bool> recoveryReview;
  final Value<String?> importSessionId;
  final Value<String?> importPathKey;
  final Value<int> rowid;
  const JobRecordsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.progress = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.leaseToken = const Value.absent(),
    this.recoveryReview = const Value.absent(),
    this.importSessionId = const Value.absent(),
    this.importPathKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobRecordsCompanion.insert({
    required String id,
    required String type,
    required String status,
    this.progress = const Value.absent(),
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.leaseToken = const Value.absent(),
    this.recoveryReview = const Value.absent(),
    this.importSessionId = const Value.absent(),
    this.importPathKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<JobRecord> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? status,
    Expression<double>? progress,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? errorMessage,
    Expression<String>? payloadJson,
    Expression<String>? leaseToken,
    Expression<bool>? recoveryReview,
    Expression<String>? importSessionId,
    Expression<String>? importPathKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (progress != null) 'progress': progress,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (errorMessage != null) 'error_message': errorMessage,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (leaseToken != null) 'lease_token': leaseToken,
      if (recoveryReview != null) 'recovery_review': recoveryReview,
      if (importSessionId != null) 'import_session_id': importSessionId,
      if (importPathKey != null) 'import_path_key': importPathKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? status,
    Value<double>? progress,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String?>? errorMessage,
    Value<String>? payloadJson,
    Value<String?>? leaseToken,
    Value<bool>? recoveryReview,
    Value<String?>? importSessionId,
    Value<String?>? importPathKey,
    Value<int>? rowid,
  }) {
    return JobRecordsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      errorMessage: errorMessage ?? this.errorMessage,
      payloadJson: payloadJson ?? this.payloadJson,
      leaseToken: leaseToken ?? this.leaseToken,
      recoveryReview: recoveryReview ?? this.recoveryReview,
      importSessionId: importSessionId ?? this.importSessionId,
      importPathKey: importPathKey ?? this.importPathKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (leaseToken.present) {
      map['lease_token'] = Variable<String>(leaseToken.value);
    }
    if (recoveryReview.present) {
      map['recovery_review'] = Variable<bool>(recoveryReview.value);
    }
    if (importSessionId.present) {
      map['import_session_id'] = Variable<String>(importSessionId.value);
    }
    if (importPathKey.present) {
      map['import_path_key'] = Variable<String>(importPathKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobRecordsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('progress: $progress, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('leaseToken: $leaseToken, ')
          ..write('recoveryReview: $recoveryReview, ')
          ..write('importSessionId: $importSessionId, ')
          ..write('importPathKey: $importPathKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportSessionRecordsTable extends ImportSessionRecords
    with TableInfo<$ImportSessionRecordsTable, ImportSessionRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportSessionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rootPathMeta = const VerificationMeta(
    'rootPath',
  );
  @override
  late final GeneratedColumn<String> rootPath = GeneratedColumn<String>(
    'root_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scanCompleteMeta = const VerificationMeta(
    'scanComplete',
  );
  @override
  late final GeneratedColumn<bool> scanComplete = GeneratedColumn<bool>(
    'scan_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("scan_complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _scanLeaseMeta = const VerificationMeta(
    'scanLease',
  );
  @override
  late final GeneratedColumn<String> scanLease = GeneratedColumn<String>(
    'scan_lease',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discoveredMeta = const VerificationMeta(
    'discovered',
  );
  @override
  late final GeneratedColumn<int> discovered = GeneratedColumn<int>(
    'discovered',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _queuedMeta = const VerificationMeta('queued');
  @override
  late final GeneratedColumn<int> queued = GeneratedColumn<int>(
    'queued',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _processedMeta = const VerificationMeta(
    'processed',
  );
  @override
  late final GeneratedColumn<int> processed = GeneratedColumn<int>(
    'processed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<int> skipped = GeneratedColumn<int>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _failedMeta = const VerificationMeta('failed');
  @override
  late final GeneratedColumn<int> failed = GeneratedColumn<int>(
    'failed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cancelledMeta = const VerificationMeta(
    'cancelled',
  );
  @override
  late final GeneratedColumn<int> cancelled = GeneratedColumn<int>(
    'cancelled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scanErrorsMeta = const VerificationMeta(
    'scanErrors',
  );
  @override
  late final GeneratedColumn<int> scanErrors = GeneratedColumn<int>(
    'scan_errors',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rootPath,
    state,
    scanComplete,
    scanLease,
    total,
    discovered,
    queued,
    processed,
    skipped,
    failed,
    cancelled,
    scanErrors,
    errorMessage,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_session_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportSessionRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('root_path')) {
      context.handle(
        _rootPathMeta,
        rootPath.isAcceptableOrUnknown(data['root_path']!, _rootPathMeta),
      );
    } else if (isInserting) {
      context.missing(_rootPathMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('scan_complete')) {
      context.handle(
        _scanCompleteMeta,
        scanComplete.isAcceptableOrUnknown(
          data['scan_complete']!,
          _scanCompleteMeta,
        ),
      );
    }
    if (data.containsKey('scan_lease')) {
      context.handle(
        _scanLeaseMeta,
        scanLease.isAcceptableOrUnknown(data['scan_lease']!, _scanLeaseMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('discovered')) {
      context.handle(
        _discoveredMeta,
        discovered.isAcceptableOrUnknown(data['discovered']!, _discoveredMeta),
      );
    }
    if (data.containsKey('queued')) {
      context.handle(
        _queuedMeta,
        queued.isAcceptableOrUnknown(data['queued']!, _queuedMeta),
      );
    }
    if (data.containsKey('processed')) {
      context.handle(
        _processedMeta,
        processed.isAcceptableOrUnknown(data['processed']!, _processedMeta),
      );
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    if (data.containsKey('failed')) {
      context.handle(
        _failedMeta,
        failed.isAcceptableOrUnknown(data['failed']!, _failedMeta),
      );
    }
    if (data.containsKey('cancelled')) {
      context.handle(
        _cancelledMeta,
        cancelled.isAcceptableOrUnknown(data['cancelled']!, _cancelledMeta),
      );
    }
    if (data.containsKey('scan_errors')) {
      context.handle(
        _scanErrorsMeta,
        scanErrors.isAcceptableOrUnknown(data['scan_errors']!, _scanErrorsMeta),
      );
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportSessionRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportSessionRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      rootPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_path'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      scanComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}scan_complete'],
      )!,
      scanLease: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scan_lease'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      discovered: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discovered'],
      )!,
      queued: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}queued'],
      )!,
      processed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}processed'],
      )!,
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}skipped'],
      )!,
      failed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed'],
      )!,
      cancelled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cancelled'],
      )!,
      scanErrors: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scan_errors'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ImportSessionRecordsTable createAlias(String alias) {
    return $ImportSessionRecordsTable(attachedDatabase, alias);
  }
}

class ImportSessionRecord extends DataClass
    implements Insertable<ImportSessionRecord> {
  final String id;
  final String rootPath;
  final String state;
  final bool scanComplete;
  final String? scanLease;
  final int total;
  final int discovered;
  final int queued;
  final int processed;
  final int skipped;
  final int failed;
  final int cancelled;
  final int scanErrors;
  final String? errorMessage;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ImportSessionRecord({
    required this.id,
    required this.rootPath,
    required this.state,
    required this.scanComplete,
    this.scanLease,
    required this.total,
    required this.discovered,
    required this.queued,
    required this.processed,
    required this.skipped,
    required this.failed,
    required this.cancelled,
    required this.scanErrors,
    this.errorMessage,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['root_path'] = Variable<String>(rootPath);
    map['state'] = Variable<String>(state);
    map['scan_complete'] = Variable<bool>(scanComplete);
    if (!nullToAbsent || scanLease != null) {
      map['scan_lease'] = Variable<String>(scanLease);
    }
    map['total'] = Variable<int>(total);
    map['discovered'] = Variable<int>(discovered);
    map['queued'] = Variable<int>(queued);
    map['processed'] = Variable<int>(processed);
    map['skipped'] = Variable<int>(skipped);
    map['failed'] = Variable<int>(failed);
    map['cancelled'] = Variable<int>(cancelled);
    map['scan_errors'] = Variable<int>(scanErrors);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ImportSessionRecordsCompanion toCompanion(bool nullToAbsent) {
    return ImportSessionRecordsCompanion(
      id: Value(id),
      rootPath: Value(rootPath),
      state: Value(state),
      scanComplete: Value(scanComplete),
      scanLease: scanLease == null && nullToAbsent
          ? const Value.absent()
          : Value(scanLease),
      total: Value(total),
      discovered: Value(discovered),
      queued: Value(queued),
      processed: Value(processed),
      skipped: Value(skipped),
      failed: Value(failed),
      cancelled: Value(cancelled),
      scanErrors: Value(scanErrors),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ImportSessionRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportSessionRecord(
      id: serializer.fromJson<String>(json['id']),
      rootPath: serializer.fromJson<String>(json['rootPath']),
      state: serializer.fromJson<String>(json['state']),
      scanComplete: serializer.fromJson<bool>(json['scanComplete']),
      scanLease: serializer.fromJson<String?>(json['scanLease']),
      total: serializer.fromJson<int>(json['total']),
      discovered: serializer.fromJson<int>(json['discovered']),
      queued: serializer.fromJson<int>(json['queued']),
      processed: serializer.fromJson<int>(json['processed']),
      skipped: serializer.fromJson<int>(json['skipped']),
      failed: serializer.fromJson<int>(json['failed']),
      cancelled: serializer.fromJson<int>(json['cancelled']),
      scanErrors: serializer.fromJson<int>(json['scanErrors']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'rootPath': serializer.toJson<String>(rootPath),
      'state': serializer.toJson<String>(state),
      'scanComplete': serializer.toJson<bool>(scanComplete),
      'scanLease': serializer.toJson<String?>(scanLease),
      'total': serializer.toJson<int>(total),
      'discovered': serializer.toJson<int>(discovered),
      'queued': serializer.toJson<int>(queued),
      'processed': serializer.toJson<int>(processed),
      'skipped': serializer.toJson<int>(skipped),
      'failed': serializer.toJson<int>(failed),
      'cancelled': serializer.toJson<int>(cancelled),
      'scanErrors': serializer.toJson<int>(scanErrors),
      'errorMessage': serializer.toJson<String?>(errorMessage),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ImportSessionRecord copyWith({
    String? id,
    String? rootPath,
    String? state,
    bool? scanComplete,
    Value<String?> scanLease = const Value.absent(),
    int? total,
    int? discovered,
    int? queued,
    int? processed,
    int? skipped,
    int? failed,
    int? cancelled,
    int? scanErrors,
    Value<String?> errorMessage = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ImportSessionRecord(
    id: id ?? this.id,
    rootPath: rootPath ?? this.rootPath,
    state: state ?? this.state,
    scanComplete: scanComplete ?? this.scanComplete,
    scanLease: scanLease.present ? scanLease.value : this.scanLease,
    total: total ?? this.total,
    discovered: discovered ?? this.discovered,
    queued: queued ?? this.queued,
    processed: processed ?? this.processed,
    skipped: skipped ?? this.skipped,
    failed: failed ?? this.failed,
    cancelled: cancelled ?? this.cancelled,
    scanErrors: scanErrors ?? this.scanErrors,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ImportSessionRecord copyWithCompanion(ImportSessionRecordsCompanion data) {
    return ImportSessionRecord(
      id: data.id.present ? data.id.value : this.id,
      rootPath: data.rootPath.present ? data.rootPath.value : this.rootPath,
      state: data.state.present ? data.state.value : this.state,
      scanComplete: data.scanComplete.present
          ? data.scanComplete.value
          : this.scanComplete,
      scanLease: data.scanLease.present ? data.scanLease.value : this.scanLease,
      total: data.total.present ? data.total.value : this.total,
      discovered: data.discovered.present
          ? data.discovered.value
          : this.discovered,
      queued: data.queued.present ? data.queued.value : this.queued,
      processed: data.processed.present ? data.processed.value : this.processed,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      failed: data.failed.present ? data.failed.value : this.failed,
      cancelled: data.cancelled.present ? data.cancelled.value : this.cancelled,
      scanErrors: data.scanErrors.present
          ? data.scanErrors.value
          : this.scanErrors,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportSessionRecord(')
          ..write('id: $id, ')
          ..write('rootPath: $rootPath, ')
          ..write('state: $state, ')
          ..write('scanComplete: $scanComplete, ')
          ..write('scanLease: $scanLease, ')
          ..write('total: $total, ')
          ..write('discovered: $discovered, ')
          ..write('queued: $queued, ')
          ..write('processed: $processed, ')
          ..write('skipped: $skipped, ')
          ..write('failed: $failed, ')
          ..write('cancelled: $cancelled, ')
          ..write('scanErrors: $scanErrors, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    rootPath,
    state,
    scanComplete,
    scanLease,
    total,
    discovered,
    queued,
    processed,
    skipped,
    failed,
    cancelled,
    scanErrors,
    errorMessage,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportSessionRecord &&
          other.id == this.id &&
          other.rootPath == this.rootPath &&
          other.state == this.state &&
          other.scanComplete == this.scanComplete &&
          other.scanLease == this.scanLease &&
          other.total == this.total &&
          other.discovered == this.discovered &&
          other.queued == this.queued &&
          other.processed == this.processed &&
          other.skipped == this.skipped &&
          other.failed == this.failed &&
          other.cancelled == this.cancelled &&
          other.scanErrors == this.scanErrors &&
          other.errorMessage == this.errorMessage &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ImportSessionRecordsCompanion
    extends UpdateCompanion<ImportSessionRecord> {
  final Value<String> id;
  final Value<String> rootPath;
  final Value<String> state;
  final Value<bool> scanComplete;
  final Value<String?> scanLease;
  final Value<int> total;
  final Value<int> discovered;
  final Value<int> queued;
  final Value<int> processed;
  final Value<int> skipped;
  final Value<int> failed;
  final Value<int> cancelled;
  final Value<int> scanErrors;
  final Value<String?> errorMessage;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ImportSessionRecordsCompanion({
    this.id = const Value.absent(),
    this.rootPath = const Value.absent(),
    this.state = const Value.absent(),
    this.scanComplete = const Value.absent(),
    this.scanLease = const Value.absent(),
    this.total = const Value.absent(),
    this.discovered = const Value.absent(),
    this.queued = const Value.absent(),
    this.processed = const Value.absent(),
    this.skipped = const Value.absent(),
    this.failed = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.scanErrors = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportSessionRecordsCompanion.insert({
    required String id,
    required String rootPath,
    required String state,
    this.scanComplete = const Value.absent(),
    this.scanLease = const Value.absent(),
    this.total = const Value.absent(),
    this.discovered = const Value.absent(),
    this.queued = const Value.absent(),
    this.processed = const Value.absent(),
    this.skipped = const Value.absent(),
    this.failed = const Value.absent(),
    this.cancelled = const Value.absent(),
    this.scanErrors = const Value.absent(),
    this.errorMessage = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       rootPath = Value(rootPath),
       state = Value(state),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ImportSessionRecord> custom({
    Expression<String>? id,
    Expression<String>? rootPath,
    Expression<String>? state,
    Expression<bool>? scanComplete,
    Expression<String>? scanLease,
    Expression<int>? total,
    Expression<int>? discovered,
    Expression<int>? queued,
    Expression<int>? processed,
    Expression<int>? skipped,
    Expression<int>? failed,
    Expression<int>? cancelled,
    Expression<int>? scanErrors,
    Expression<String>? errorMessage,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rootPath != null) 'root_path': rootPath,
      if (state != null) 'state': state,
      if (scanComplete != null) 'scan_complete': scanComplete,
      if (scanLease != null) 'scan_lease': scanLease,
      if (total != null) 'total': total,
      if (discovered != null) 'discovered': discovered,
      if (queued != null) 'queued': queued,
      if (processed != null) 'processed': processed,
      if (skipped != null) 'skipped': skipped,
      if (failed != null) 'failed': failed,
      if (cancelled != null) 'cancelled': cancelled,
      if (scanErrors != null) 'scan_errors': scanErrors,
      if (errorMessage != null) 'error_message': errorMessage,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportSessionRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? rootPath,
    Value<String>? state,
    Value<bool>? scanComplete,
    Value<String?>? scanLease,
    Value<int>? total,
    Value<int>? discovered,
    Value<int>? queued,
    Value<int>? processed,
    Value<int>? skipped,
    Value<int>? failed,
    Value<int>? cancelled,
    Value<int>? scanErrors,
    Value<String?>? errorMessage,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ImportSessionRecordsCompanion(
      id: id ?? this.id,
      rootPath: rootPath ?? this.rootPath,
      state: state ?? this.state,
      scanComplete: scanComplete ?? this.scanComplete,
      scanLease: scanLease ?? this.scanLease,
      total: total ?? this.total,
      discovered: discovered ?? this.discovered,
      queued: queued ?? this.queued,
      processed: processed ?? this.processed,
      skipped: skipped ?? this.skipped,
      failed: failed ?? this.failed,
      cancelled: cancelled ?? this.cancelled,
      scanErrors: scanErrors ?? this.scanErrors,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (rootPath.present) {
      map['root_path'] = Variable<String>(rootPath.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (scanComplete.present) {
      map['scan_complete'] = Variable<bool>(scanComplete.value);
    }
    if (scanLease.present) {
      map['scan_lease'] = Variable<String>(scanLease.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (discovered.present) {
      map['discovered'] = Variable<int>(discovered.value);
    }
    if (queued.present) {
      map['queued'] = Variable<int>(queued.value);
    }
    if (processed.present) {
      map['processed'] = Variable<int>(processed.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<int>(skipped.value);
    }
    if (failed.present) {
      map['failed'] = Variable<int>(failed.value);
    }
    if (cancelled.present) {
      map['cancelled'] = Variable<int>(cancelled.value);
    }
    if (scanErrors.present) {
      map['scan_errors'] = Variable<int>(scanErrors.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportSessionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('rootPath: $rootPath, ')
          ..write('state: $state, ')
          ..write('scanComplete: $scanComplete, ')
          ..write('scanLease: $scanLease, ')
          ..write('total: $total, ')
          ..write('discovered: $discovered, ')
          ..write('queued: $queued, ')
          ..write('processed: $processed, ')
          ..write('skipped: $skipped, ')
          ..write('failed: $failed, ')
          ..write('cancelled: $cancelled, ')
          ..write('scanErrors: $scanErrors, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportEntryRecordsTable extends ImportEntryRecords
    with TableInfo<$ImportEntryRecordsTable, ImportEntryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportEntryRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES import_session_records (id)',
    ),
  );
  static const VerificationMeta _pathKeyMeta = const VerificationMeta(
    'pathKey',
  );
  @override
  late final GeneratedColumn<String> pathKey = GeneratedColumn<String>(
    'path_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dispositionMeta = const VerificationMeta(
    'disposition',
  );
  @override
  late final GeneratedColumn<String> disposition = GeneratedColumn<String>(
    'disposition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMessageMeta = const VerificationMeta(
    'errorMessage',
  );
  @override
  late final GeneratedColumn<String> errorMessage = GeneratedColumn<String>(
    'error_message',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    pathKey,
    filePath,
    disposition,
    errorMessage,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_entry_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportEntryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('path_key')) {
      context.handle(
        _pathKeyMeta,
        pathKey.isAcceptableOrUnknown(data['path_key']!, _pathKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_pathKeyMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('disposition')) {
      context.handle(
        _dispositionMeta,
        disposition.isAcceptableOrUnknown(
          data['disposition']!,
          _dispositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositionMeta);
    }
    if (data.containsKey('error_message')) {
      context.handle(
        _errorMessageMeta,
        errorMessage.isAcceptableOrUnknown(
          data['error_message']!,
          _errorMessageMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sessionId, pathKey};
  @override
  ImportEntryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportEntryRecord(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      pathKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path_key'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      disposition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disposition'],
      )!,
      errorMessage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_message'],
      ),
    );
  }

  @override
  $ImportEntryRecordsTable createAlias(String alias) {
    return $ImportEntryRecordsTable(attachedDatabase, alias);
  }
}

class ImportEntryRecord extends DataClass
    implements Insertable<ImportEntryRecord> {
  final String sessionId;
  final String pathKey;
  final String filePath;
  final String disposition;
  final String? errorMessage;
  const ImportEntryRecord({
    required this.sessionId,
    required this.pathKey,
    required this.filePath,
    required this.disposition,
    this.errorMessage,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['path_key'] = Variable<String>(pathKey);
    map['file_path'] = Variable<String>(filePath);
    map['disposition'] = Variable<String>(disposition);
    if (!nullToAbsent || errorMessage != null) {
      map['error_message'] = Variable<String>(errorMessage);
    }
    return map;
  }

  ImportEntryRecordsCompanion toCompanion(bool nullToAbsent) {
    return ImportEntryRecordsCompanion(
      sessionId: Value(sessionId),
      pathKey: Value(pathKey),
      filePath: Value(filePath),
      disposition: Value(disposition),
      errorMessage: errorMessage == null && nullToAbsent
          ? const Value.absent()
          : Value(errorMessage),
    );
  }

  factory ImportEntryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportEntryRecord(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      pathKey: serializer.fromJson<String>(json['pathKey']),
      filePath: serializer.fromJson<String>(json['filePath']),
      disposition: serializer.fromJson<String>(json['disposition']),
      errorMessage: serializer.fromJson<String?>(json['errorMessage']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'pathKey': serializer.toJson<String>(pathKey),
      'filePath': serializer.toJson<String>(filePath),
      'disposition': serializer.toJson<String>(disposition),
      'errorMessage': serializer.toJson<String?>(errorMessage),
    };
  }

  ImportEntryRecord copyWith({
    String? sessionId,
    String? pathKey,
    String? filePath,
    String? disposition,
    Value<String?> errorMessage = const Value.absent(),
  }) => ImportEntryRecord(
    sessionId: sessionId ?? this.sessionId,
    pathKey: pathKey ?? this.pathKey,
    filePath: filePath ?? this.filePath,
    disposition: disposition ?? this.disposition,
    errorMessage: errorMessage.present ? errorMessage.value : this.errorMessage,
  );
  ImportEntryRecord copyWithCompanion(ImportEntryRecordsCompanion data) {
    return ImportEntryRecord(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      pathKey: data.pathKey.present ? data.pathKey.value : this.pathKey,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      disposition: data.disposition.present
          ? data.disposition.value
          : this.disposition,
      errorMessage: data.errorMessage.present
          ? data.errorMessage.value
          : this.errorMessage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportEntryRecord(')
          ..write('sessionId: $sessionId, ')
          ..write('pathKey: $pathKey, ')
          ..write('filePath: $filePath, ')
          ..write('disposition: $disposition, ')
          ..write('errorMessage: $errorMessage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(sessionId, pathKey, filePath, disposition, errorMessage);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportEntryRecord &&
          other.sessionId == this.sessionId &&
          other.pathKey == this.pathKey &&
          other.filePath == this.filePath &&
          other.disposition == this.disposition &&
          other.errorMessage == this.errorMessage);
}

class ImportEntryRecordsCompanion extends UpdateCompanion<ImportEntryRecord> {
  final Value<String> sessionId;
  final Value<String> pathKey;
  final Value<String> filePath;
  final Value<String> disposition;
  final Value<String?> errorMessage;
  final Value<int> rowid;
  const ImportEntryRecordsCompanion({
    this.sessionId = const Value.absent(),
    this.pathKey = const Value.absent(),
    this.filePath = const Value.absent(),
    this.disposition = const Value.absent(),
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportEntryRecordsCompanion.insert({
    required String sessionId,
    required String pathKey,
    required String filePath,
    required String disposition,
    this.errorMessage = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       pathKey = Value(pathKey),
       filePath = Value(filePath),
       disposition = Value(disposition);
  static Insertable<ImportEntryRecord> custom({
    Expression<String>? sessionId,
    Expression<String>? pathKey,
    Expression<String>? filePath,
    Expression<String>? disposition,
    Expression<String>? errorMessage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (pathKey != null) 'path_key': pathKey,
      if (filePath != null) 'file_path': filePath,
      if (disposition != null) 'disposition': disposition,
      if (errorMessage != null) 'error_message': errorMessage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportEntryRecordsCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? pathKey,
    Value<String>? filePath,
    Value<String>? disposition,
    Value<String?>? errorMessage,
    Value<int>? rowid,
  }) {
    return ImportEntryRecordsCompanion(
      sessionId: sessionId ?? this.sessionId,
      pathKey: pathKey ?? this.pathKey,
      filePath: filePath ?? this.filePath,
      disposition: disposition ?? this.disposition,
      errorMessage: errorMessage ?? this.errorMessage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (pathKey.present) {
      map['path_key'] = Variable<String>(pathKey.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (disposition.present) {
      map['disposition'] = Variable<String>(disposition.value);
    }
    if (errorMessage.present) {
      map['error_message'] = Variable<String>(errorMessage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportEntryRecordsCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('pathKey: $pathKey, ')
          ..write('filePath: $filePath, ')
          ..write('disposition: $disposition, ')
          ..write('errorMessage: $errorMessage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SongRecordsTable extends SongRecords
    with TableInfo<$SongRecordsTable, SongRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SongRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta(
    'albumId',
  );
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>(
    'album_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artistIdMeta = const VerificationMeta(
    'artistId',
  );
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
    'artist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trackNumberMeta = const VerificationMeta(
    'trackNumber',
  );
  @override
  late final GeneratedColumn<int> trackNumber = GeneratedColumn<int>(
    'track_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discNumberMeta = const VerificationMeta(
    'discNumber',
  );
  @override
  late final GeneratedColumn<int> discNumber = GeneratedColumn<int>(
    'disc_number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acousticFingerprintIdMeta =
      const VerificationMeta('acousticFingerprintId');
  @override
  late final GeneratedColumn<String> acousticFingerprintId =
      GeneratedColumn<String>(
        'acoustic_fingerprint_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastScannedAtMeta = const VerificationMeta(
    'lastScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScannedAt =
      GeneratedColumn<DateTime>(
        'last_scanned_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    filePath,
    title,
    albumId,
    artistId,
    trackNumber,
    discNumber,
    durationMs,
    year,
    genre,
    acousticFingerprintId,
    lastScannedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'song_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SongRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('album_id')) {
      context.handle(
        _albumIdMeta,
        albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta),
      );
    }
    if (data.containsKey('artist_id')) {
      context.handle(
        _artistIdMeta,
        artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta),
      );
    }
    if (data.containsKey('track_number')) {
      context.handle(
        _trackNumberMeta,
        trackNumber.isAcceptableOrUnknown(
          data['track_number']!,
          _trackNumberMeta,
        ),
      );
    }
    if (data.containsKey('disc_number')) {
      context.handle(
        _discNumberMeta,
        discNumber.isAcceptableOrUnknown(data['disc_number']!, _discNumberMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    }
    if (data.containsKey('acoustic_fingerprint_id')) {
      context.handle(
        _acousticFingerprintIdMeta,
        acousticFingerprintId.isAcceptableOrUnknown(
          data['acoustic_fingerprint_id']!,
          _acousticFingerprintIdMeta,
        ),
      );
    }
    if (data.containsKey('last_scanned_at')) {
      context.handle(
        _lastScannedAtMeta,
        lastScannedAt.isAcceptableOrUnknown(
          data['last_scanned_at']!,
          _lastScannedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SongRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SongRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      albumId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}album_id'],
      ),
      artistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist_id'],
      ),
      trackNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}track_number'],
      ),
      discNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}disc_number'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      ),
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      ),
      acousticFingerprintId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acoustic_fingerprint_id'],
      ),
      lastScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scanned_at'],
      ),
    );
  }

  @override
  $SongRecordsTable createAlias(String alias) {
    return $SongRecordsTable(attachedDatabase, alias);
  }
}

class SongRecord extends DataClass implements Insertable<SongRecord> {
  final String id;
  final String filePath;
  final String title;
  final String? albumId;
  final String? artistId;
  final int? trackNumber;
  final int? discNumber;
  final int? durationMs;
  final int? year;
  final String? genre;
  final String? acousticFingerprintId;
  final DateTime? lastScannedAt;
  const SongRecord({
    required this.id,
    required this.filePath,
    required this.title,
    this.albumId,
    this.artistId,
    this.trackNumber,
    this.discNumber,
    this.durationMs,
    this.year,
    this.genre,
    this.acousticFingerprintId,
    this.lastScannedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_path'] = Variable<String>(filePath);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || albumId != null) {
      map['album_id'] = Variable<String>(albumId);
    }
    if (!nullToAbsent || artistId != null) {
      map['artist_id'] = Variable<String>(artistId);
    }
    if (!nullToAbsent || trackNumber != null) {
      map['track_number'] = Variable<int>(trackNumber);
    }
    if (!nullToAbsent || discNumber != null) {
      map['disc_number'] = Variable<int>(discNumber);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || genre != null) {
      map['genre'] = Variable<String>(genre);
    }
    if (!nullToAbsent || acousticFingerprintId != null) {
      map['acoustic_fingerprint_id'] = Variable<String>(acousticFingerprintId);
    }
    if (!nullToAbsent || lastScannedAt != null) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt);
    }
    return map;
  }

  SongRecordsCompanion toCompanion(bool nullToAbsent) {
    return SongRecordsCompanion(
      id: Value(id),
      filePath: Value(filePath),
      title: Value(title),
      albumId: albumId == null && nullToAbsent
          ? const Value.absent()
          : Value(albumId),
      artistId: artistId == null && nullToAbsent
          ? const Value.absent()
          : Value(artistId),
      trackNumber: trackNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(trackNumber),
      discNumber: discNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(discNumber),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      genre: genre == null && nullToAbsent
          ? const Value.absent()
          : Value(genre),
      acousticFingerprintId: acousticFingerprintId == null && nullToAbsent
          ? const Value.absent()
          : Value(acousticFingerprintId),
      lastScannedAt: lastScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScannedAt),
    );
  }

  factory SongRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SongRecord(
      id: serializer.fromJson<String>(json['id']),
      filePath: serializer.fromJson<String>(json['filePath']),
      title: serializer.fromJson<String>(json['title']),
      albumId: serializer.fromJson<String?>(json['albumId']),
      artistId: serializer.fromJson<String?>(json['artistId']),
      trackNumber: serializer.fromJson<int?>(json['trackNumber']),
      discNumber: serializer.fromJson<int?>(json['discNumber']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      year: serializer.fromJson<int?>(json['year']),
      genre: serializer.fromJson<String?>(json['genre']),
      acousticFingerprintId: serializer.fromJson<String?>(
        json['acousticFingerprintId'],
      ),
      lastScannedAt: serializer.fromJson<DateTime?>(json['lastScannedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'filePath': serializer.toJson<String>(filePath),
      'title': serializer.toJson<String>(title),
      'albumId': serializer.toJson<String?>(albumId),
      'artistId': serializer.toJson<String?>(artistId),
      'trackNumber': serializer.toJson<int?>(trackNumber),
      'discNumber': serializer.toJson<int?>(discNumber),
      'durationMs': serializer.toJson<int?>(durationMs),
      'year': serializer.toJson<int?>(year),
      'genre': serializer.toJson<String?>(genre),
      'acousticFingerprintId': serializer.toJson<String?>(
        acousticFingerprintId,
      ),
      'lastScannedAt': serializer.toJson<DateTime?>(lastScannedAt),
    };
  }

  SongRecord copyWith({
    String? id,
    String? filePath,
    String? title,
    Value<String?> albumId = const Value.absent(),
    Value<String?> artistId = const Value.absent(),
    Value<int?> trackNumber = const Value.absent(),
    Value<int?> discNumber = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> year = const Value.absent(),
    Value<String?> genre = const Value.absent(),
    Value<String?> acousticFingerprintId = const Value.absent(),
    Value<DateTime?> lastScannedAt = const Value.absent(),
  }) => SongRecord(
    id: id ?? this.id,
    filePath: filePath ?? this.filePath,
    title: title ?? this.title,
    albumId: albumId.present ? albumId.value : this.albumId,
    artistId: artistId.present ? artistId.value : this.artistId,
    trackNumber: trackNumber.present ? trackNumber.value : this.trackNumber,
    discNumber: discNumber.present ? discNumber.value : this.discNumber,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    year: year.present ? year.value : this.year,
    genre: genre.present ? genre.value : this.genre,
    acousticFingerprintId: acousticFingerprintId.present
        ? acousticFingerprintId.value
        : this.acousticFingerprintId,
    lastScannedAt: lastScannedAt.present
        ? lastScannedAt.value
        : this.lastScannedAt,
  );
  SongRecord copyWithCompanion(SongRecordsCompanion data) {
    return SongRecord(
      id: data.id.present ? data.id.value : this.id,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      title: data.title.present ? data.title.value : this.title,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      trackNumber: data.trackNumber.present
          ? data.trackNumber.value
          : this.trackNumber,
      discNumber: data.discNumber.present
          ? data.discNumber.value
          : this.discNumber,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      year: data.year.present ? data.year.value : this.year,
      genre: data.genre.present ? data.genre.value : this.genre,
      acousticFingerprintId: data.acousticFingerprintId.present
          ? data.acousticFingerprintId.value
          : this.acousticFingerprintId,
      lastScannedAt: data.lastScannedAt.present
          ? data.lastScannedAt.value
          : this.lastScannedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SongRecord(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('title: $title, ')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('durationMs: $durationMs, ')
          ..write('year: $year, ')
          ..write('genre: $genre, ')
          ..write('acousticFingerprintId: $acousticFingerprintId, ')
          ..write('lastScannedAt: $lastScannedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    filePath,
    title,
    albumId,
    artistId,
    trackNumber,
    discNumber,
    durationMs,
    year,
    genre,
    acousticFingerprintId,
    lastScannedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SongRecord &&
          other.id == this.id &&
          other.filePath == this.filePath &&
          other.title == this.title &&
          other.albumId == this.albumId &&
          other.artistId == this.artistId &&
          other.trackNumber == this.trackNumber &&
          other.discNumber == this.discNumber &&
          other.durationMs == this.durationMs &&
          other.year == this.year &&
          other.genre == this.genre &&
          other.acousticFingerprintId == this.acousticFingerprintId &&
          other.lastScannedAt == this.lastScannedAt);
}

class SongRecordsCompanion extends UpdateCompanion<SongRecord> {
  final Value<String> id;
  final Value<String> filePath;
  final Value<String> title;
  final Value<String?> albumId;
  final Value<String?> artistId;
  final Value<int?> trackNumber;
  final Value<int?> discNumber;
  final Value<int?> durationMs;
  final Value<int?> year;
  final Value<String?> genre;
  final Value<String?> acousticFingerprintId;
  final Value<DateTime?> lastScannedAt;
  final Value<int> rowid;
  const SongRecordsCompanion({
    this.id = const Value.absent(),
    this.filePath = const Value.absent(),
    this.title = const Value.absent(),
    this.albumId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.year = const Value.absent(),
    this.genre = const Value.absent(),
    this.acousticFingerprintId = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongRecordsCompanion.insert({
    required String id,
    required String filePath,
    required String title,
    this.albumId = const Value.absent(),
    this.artistId = const Value.absent(),
    this.trackNumber = const Value.absent(),
    this.discNumber = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.year = const Value.absent(),
    this.genre = const Value.absent(),
    this.acousticFingerprintId = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       filePath = Value(filePath),
       title = Value(title);
  static Insertable<SongRecord> custom({
    Expression<String>? id,
    Expression<String>? filePath,
    Expression<String>? title,
    Expression<String>? albumId,
    Expression<String>? artistId,
    Expression<int>? trackNumber,
    Expression<int>? discNumber,
    Expression<int>? durationMs,
    Expression<int>? year,
    Expression<String>? genre,
    Expression<String>? acousticFingerprintId,
    Expression<DateTime>? lastScannedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (filePath != null) 'file_path': filePath,
      if (title != null) 'title': title,
      if (albumId != null) 'album_id': albumId,
      if (artistId != null) 'artist_id': artistId,
      if (trackNumber != null) 'track_number': trackNumber,
      if (discNumber != null) 'disc_number': discNumber,
      if (durationMs != null) 'duration_ms': durationMs,
      if (year != null) 'year': year,
      if (genre != null) 'genre': genre,
      if (acousticFingerprintId != null)
        'acoustic_fingerprint_id': acousticFingerprintId,
      if (lastScannedAt != null) 'last_scanned_at': lastScannedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? filePath,
    Value<String>? title,
    Value<String?>? albumId,
    Value<String?>? artistId,
    Value<int?>? trackNumber,
    Value<int?>? discNumber,
    Value<int?>? durationMs,
    Value<int?>? year,
    Value<String?>? genre,
    Value<String?>? acousticFingerprintId,
    Value<DateTime?>? lastScannedAt,
    Value<int>? rowid,
  }) {
    return SongRecordsCompanion(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      title: title ?? this.title,
      albumId: albumId ?? this.albumId,
      artistId: artistId ?? this.artistId,
      trackNumber: trackNumber ?? this.trackNumber,
      discNumber: discNumber ?? this.discNumber,
      durationMs: durationMs ?? this.durationMs,
      year: year ?? this.year,
      genre: genre ?? this.genre,
      acousticFingerprintId:
          acousticFingerprintId ?? this.acousticFingerprintId,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (trackNumber.present) {
      map['track_number'] = Variable<int>(trackNumber.value);
    }
    if (discNumber.present) {
      map['disc_number'] = Variable<int>(discNumber.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (acousticFingerprintId.present) {
      map['acoustic_fingerprint_id'] = Variable<String>(
        acousticFingerprintId.value,
      );
    }
    if (lastScannedAt.present) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongRecordsCompanion(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('title: $title, ')
          ..write('albumId: $albumId, ')
          ..write('artistId: $artistId, ')
          ..write('trackNumber: $trackNumber, ')
          ..write('discNumber: $discNumber, ')
          ..write('durationMs: $durationMs, ')
          ..write('year: $year, ')
          ..write('genre: $genre, ')
          ..write('acousticFingerprintId: $acousticFingerprintId, ')
          ..write('lastScannedAt: $lastScannedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProviderResponseCachesTable extends ProviderResponseCaches
    with TableInfo<$ProviderResponseCachesTable, ProviderResponseCache> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProviderResponseCachesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _requestUrlMeta = const VerificationMeta(
    'requestUrl',
  );
  @override
  late final GeneratedColumn<String> requestUrl = GeneratedColumn<String>(
    'request_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseBodyMeta = const VerificationMeta(
    'responseBody',
  );
  @override
  late final GeneratedColumn<String> responseBody = GeneratedColumn<String>(
    'response_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusCodeMeta = const VerificationMeta(
    'statusCode',
  );
  @override
  late final GeneratedColumn<int> statusCode = GeneratedColumn<int>(
    'status_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    providerId,
    requestUrl,
    responseBody,
    statusCode,
    cachedAt,
    expiresAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'provider_response_caches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProviderResponseCache> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('request_url')) {
      context.handle(
        _requestUrlMeta,
        requestUrl.isAcceptableOrUnknown(data['request_url']!, _requestUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_requestUrlMeta);
    }
    if (data.containsKey('response_body')) {
      context.handle(
        _responseBodyMeta,
        responseBody.isAcceptableOrUnknown(
          data['response_body']!,
          _responseBodyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responseBodyMeta);
    }
    if (data.containsKey('status_code')) {
      context.handle(
        _statusCodeMeta,
        statusCode.isAcceptableOrUnknown(data['status_code']!, _statusCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_statusCodeMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  ProviderResponseCache map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProviderResponseCache(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      requestUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request_url'],
      )!,
      responseBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response_body'],
      )!,
      statusCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_code'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
    );
  }

  @override
  $ProviderResponseCachesTable createAlias(String alias) {
    return $ProviderResponseCachesTable(attachedDatabase, alias);
  }
}

class ProviderResponseCache extends DataClass
    implements Insertable<ProviderResponseCache> {
  final String cacheKey;
  final String providerId;
  final String requestUrl;
  final String responseBody;
  final int statusCode;
  final DateTime cachedAt;
  final DateTime? expiresAt;
  const ProviderResponseCache({
    required this.cacheKey,
    required this.providerId,
    required this.requestUrl,
    required this.responseBody,
    required this.statusCode,
    required this.cachedAt,
    this.expiresAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['provider_id'] = Variable<String>(providerId);
    map['request_url'] = Variable<String>(requestUrl);
    map['response_body'] = Variable<String>(responseBody);
    map['status_code'] = Variable<int>(statusCode);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    return map;
  }

  ProviderResponseCachesCompanion toCompanion(bool nullToAbsent) {
    return ProviderResponseCachesCompanion(
      cacheKey: Value(cacheKey),
      providerId: Value(providerId),
      requestUrl: Value(requestUrl),
      responseBody: Value(responseBody),
      statusCode: Value(statusCode),
      cachedAt: Value(cachedAt),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
    );
  }

  factory ProviderResponseCache.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProviderResponseCache(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      providerId: serializer.fromJson<String>(json['providerId']),
      requestUrl: serializer.fromJson<String>(json['requestUrl']),
      responseBody: serializer.fromJson<String>(json['responseBody']),
      statusCode: serializer.fromJson<int>(json['statusCode']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'providerId': serializer.toJson<String>(providerId),
      'requestUrl': serializer.toJson<String>(requestUrl),
      'responseBody': serializer.toJson<String>(responseBody),
      'statusCode': serializer.toJson<int>(statusCode),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
    };
  }

  ProviderResponseCache copyWith({
    String? cacheKey,
    String? providerId,
    String? requestUrl,
    String? responseBody,
    int? statusCode,
    DateTime? cachedAt,
    Value<DateTime?> expiresAt = const Value.absent(),
  }) => ProviderResponseCache(
    cacheKey: cacheKey ?? this.cacheKey,
    providerId: providerId ?? this.providerId,
    requestUrl: requestUrl ?? this.requestUrl,
    responseBody: responseBody ?? this.responseBody,
    statusCode: statusCode ?? this.statusCode,
    cachedAt: cachedAt ?? this.cachedAt,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
  );
  ProviderResponseCache copyWithCompanion(
    ProviderResponseCachesCompanion data,
  ) {
    return ProviderResponseCache(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      requestUrl: data.requestUrl.present
          ? data.requestUrl.value
          : this.requestUrl,
      responseBody: data.responseBody.present
          ? data.responseBody.value
          : this.responseBody,
      statusCode: data.statusCode.present
          ? data.statusCode.value
          : this.statusCode,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProviderResponseCache(')
          ..write('cacheKey: $cacheKey, ')
          ..write('providerId: $providerId, ')
          ..write('requestUrl: $requestUrl, ')
          ..write('responseBody: $responseBody, ')
          ..write('statusCode: $statusCode, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    providerId,
    requestUrl,
    responseBody,
    statusCode,
    cachedAt,
    expiresAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProviderResponseCache &&
          other.cacheKey == this.cacheKey &&
          other.providerId == this.providerId &&
          other.requestUrl == this.requestUrl &&
          other.responseBody == this.responseBody &&
          other.statusCode == this.statusCode &&
          other.cachedAt == this.cachedAt &&
          other.expiresAt == this.expiresAt);
}

class ProviderResponseCachesCompanion
    extends UpdateCompanion<ProviderResponseCache> {
  final Value<String> cacheKey;
  final Value<String> providerId;
  final Value<String> requestUrl;
  final Value<String> responseBody;
  final Value<int> statusCode;
  final Value<DateTime> cachedAt;
  final Value<DateTime?> expiresAt;
  final Value<int> rowid;
  const ProviderResponseCachesCompanion({
    this.cacheKey = const Value.absent(),
    this.providerId = const Value.absent(),
    this.requestUrl = const Value.absent(),
    this.responseBody = const Value.absent(),
    this.statusCode = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProviderResponseCachesCompanion.insert({
    required String cacheKey,
    required String providerId,
    required String requestUrl,
    required String responseBody,
    required int statusCode,
    required DateTime cachedAt,
    this.expiresAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       providerId = Value(providerId),
       requestUrl = Value(requestUrl),
       responseBody = Value(responseBody),
       statusCode = Value(statusCode),
       cachedAt = Value(cachedAt);
  static Insertable<ProviderResponseCache> custom({
    Expression<String>? cacheKey,
    Expression<String>? providerId,
    Expression<String>? requestUrl,
    Expression<String>? responseBody,
    Expression<int>? statusCode,
    Expression<DateTime>? cachedAt,
    Expression<DateTime>? expiresAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (providerId != null) 'provider_id': providerId,
      if (requestUrl != null) 'request_url': requestUrl,
      if (responseBody != null) 'response_body': responseBody,
      if (statusCode != null) 'status_code': statusCode,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProviderResponseCachesCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? providerId,
    Value<String>? requestUrl,
    Value<String>? responseBody,
    Value<int>? statusCode,
    Value<DateTime>? cachedAt,
    Value<DateTime?>? expiresAt,
    Value<int>? rowid,
  }) {
    return ProviderResponseCachesCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      providerId: providerId ?? this.providerId,
      requestUrl: requestUrl ?? this.requestUrl,
      responseBody: responseBody ?? this.responseBody,
      statusCode: statusCode ?? this.statusCode,
      cachedAt: cachedAt ?? this.cachedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (requestUrl.present) {
      map['request_url'] = Variable<String>(requestUrl.value);
    }
    if (responseBody.present) {
      map['response_body'] = Variable<String>(responseBody.value);
    }
    if (statusCode.present) {
      map['status_code'] = Variable<int>(statusCode.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProviderResponseCachesCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('providerId: $providerId, ')
          ..write('requestUrl: $requestUrl, ')
          ..write('responseBody: $responseBody, ')
          ..write('statusCode: $statusCode, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AudioAnalysisRecordsTable extends AudioAnalysisRecords
    with TableInfo<$AudioAnalysisRecordsTable, AudioAnalysisRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AudioAnalysisRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _audioPayloadSha256Meta =
      const VerificationMeta('audioPayloadSha256');
  @override
  late final GeneratedColumn<String> audioPayloadSha256 =
      GeneratedColumn<String>(
        'audio_payload_sha256',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _acousticFingerprintMeta =
      const VerificationMeta('acousticFingerprint');
  @override
  late final GeneratedColumn<String> acousticFingerprint =
      GeneratedColumn<String>(
        'acoustic_fingerprint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitrateKbpsMeta = const VerificationMeta(
    'bitrateKbps',
  );
  @override
  late final GeneratedColumn<int> bitrateKbps = GeneratedColumn<int>(
    'bitrate_kbps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isLosslessMeta = const VerificationMeta(
    'isLossless',
  );
  @override
  late final GeneratedColumn<bool> isLossless = GeneratedColumn<bool>(
    'is_lossless',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_lossless" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isCorruptedMeta = const VerificationMeta(
    'isCorrupted',
  );
  @override
  late final GeneratedColumn<bool> isCorrupted = GeneratedColumn<bool>(
    'is_corrupted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_corrupted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _corruptionReasonsMeta = const VerificationMeta(
    'corruptionReasons',
  );
  @override
  late final GeneratedColumn<String> corruptionReasons =
      GeneratedColumn<String>(
        'corruption_reasons',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _analyzedAtMeta = const VerificationMeta(
    'analyzedAt',
  );
  @override
  late final GeneratedColumn<DateTime> analyzedAt = GeneratedColumn<DateTime>(
    'analyzed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    songId,
    audioPayloadSha256,
    acousticFingerprint,
    durationMs,
    bitrateKbps,
    format,
    isLossless,
    isCorrupted,
    corruptionReasons,
    analyzedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audio_analysis_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AudioAnalysisRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('audio_payload_sha256')) {
      context.handle(
        _audioPayloadSha256Meta,
        audioPayloadSha256.isAcceptableOrUnknown(
          data['audio_payload_sha256']!,
          _audioPayloadSha256Meta,
        ),
      );
    }
    if (data.containsKey('acoustic_fingerprint')) {
      context.handle(
        _acousticFingerprintMeta,
        acousticFingerprint.isAcceptableOrUnknown(
          data['acoustic_fingerprint']!,
          _acousticFingerprintMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('bitrate_kbps')) {
      context.handle(
        _bitrateKbpsMeta,
        bitrateKbps.isAcceptableOrUnknown(
          data['bitrate_kbps']!,
          _bitrateKbpsMeta,
        ),
      );
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    }
    if (data.containsKey('is_lossless')) {
      context.handle(
        _isLosslessMeta,
        isLossless.isAcceptableOrUnknown(data['is_lossless']!, _isLosslessMeta),
      );
    }
    if (data.containsKey('is_corrupted')) {
      context.handle(
        _isCorruptedMeta,
        isCorrupted.isAcceptableOrUnknown(
          data['is_corrupted']!,
          _isCorruptedMeta,
        ),
      );
    }
    if (data.containsKey('corruption_reasons')) {
      context.handle(
        _corruptionReasonsMeta,
        corruptionReasons.isAcceptableOrUnknown(
          data['corruption_reasons']!,
          _corruptionReasonsMeta,
        ),
      );
    }
    if (data.containsKey('analyzed_at')) {
      context.handle(
        _analyzedAtMeta,
        analyzedAt.isAcceptableOrUnknown(data['analyzed_at']!, _analyzedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_analyzedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {songId};
  @override
  AudioAnalysisRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AudioAnalysisRecord(
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      audioPayloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_payload_sha256'],
      ),
      acousticFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}acoustic_fingerprint'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      bitrateKbps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bitrate_kbps'],
      ),
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      ),
      isLossless: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_lossless'],
      )!,
      isCorrupted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_corrupted'],
      )!,
      corruptionReasons: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corruption_reasons'],
      )!,
      analyzedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}analyzed_at'],
      )!,
    );
  }

  @override
  $AudioAnalysisRecordsTable createAlias(String alias) {
    return $AudioAnalysisRecordsTable(attachedDatabase, alias);
  }
}

class AudioAnalysisRecord extends DataClass
    implements Insertable<AudioAnalysisRecord> {
  final String songId;
  final String? audioPayloadSha256;
  final String? acousticFingerprint;
  final int? durationMs;
  final int? bitrateKbps;
  final String? format;
  final bool isLossless;
  final bool isCorrupted;
  final String corruptionReasons;
  final DateTime analyzedAt;
  const AudioAnalysisRecord({
    required this.songId,
    this.audioPayloadSha256,
    this.acousticFingerprint,
    this.durationMs,
    this.bitrateKbps,
    this.format,
    required this.isLossless,
    required this.isCorrupted,
    required this.corruptionReasons,
    required this.analyzedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['song_id'] = Variable<String>(songId);
    if (!nullToAbsent || audioPayloadSha256 != null) {
      map['audio_payload_sha256'] = Variable<String>(audioPayloadSha256);
    }
    if (!nullToAbsent || acousticFingerprint != null) {
      map['acoustic_fingerprint'] = Variable<String>(acousticFingerprint);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || bitrateKbps != null) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    map['is_lossless'] = Variable<bool>(isLossless);
    map['is_corrupted'] = Variable<bool>(isCorrupted);
    map['corruption_reasons'] = Variable<String>(corruptionReasons);
    map['analyzed_at'] = Variable<DateTime>(analyzedAt);
    return map;
  }

  AudioAnalysisRecordsCompanion toCompanion(bool nullToAbsent) {
    return AudioAnalysisRecordsCompanion(
      songId: Value(songId),
      audioPayloadSha256: audioPayloadSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(audioPayloadSha256),
      acousticFingerprint: acousticFingerprint == null && nullToAbsent
          ? const Value.absent()
          : Value(acousticFingerprint),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      bitrateKbps: bitrateKbps == null && nullToAbsent
          ? const Value.absent()
          : Value(bitrateKbps),
      format: format == null && nullToAbsent
          ? const Value.absent()
          : Value(format),
      isLossless: Value(isLossless),
      isCorrupted: Value(isCorrupted),
      corruptionReasons: Value(corruptionReasons),
      analyzedAt: Value(analyzedAt),
    );
  }

  factory AudioAnalysisRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AudioAnalysisRecord(
      songId: serializer.fromJson<String>(json['songId']),
      audioPayloadSha256: serializer.fromJson<String?>(
        json['audioPayloadSha256'],
      ),
      acousticFingerprint: serializer.fromJson<String?>(
        json['acousticFingerprint'],
      ),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      bitrateKbps: serializer.fromJson<int?>(json['bitrateKbps']),
      format: serializer.fromJson<String?>(json['format']),
      isLossless: serializer.fromJson<bool>(json['isLossless']),
      isCorrupted: serializer.fromJson<bool>(json['isCorrupted']),
      corruptionReasons: serializer.fromJson<String>(json['corruptionReasons']),
      analyzedAt: serializer.fromJson<DateTime>(json['analyzedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'songId': serializer.toJson<String>(songId),
      'audioPayloadSha256': serializer.toJson<String?>(audioPayloadSha256),
      'acousticFingerprint': serializer.toJson<String?>(acousticFingerprint),
      'durationMs': serializer.toJson<int?>(durationMs),
      'bitrateKbps': serializer.toJson<int?>(bitrateKbps),
      'format': serializer.toJson<String?>(format),
      'isLossless': serializer.toJson<bool>(isLossless),
      'isCorrupted': serializer.toJson<bool>(isCorrupted),
      'corruptionReasons': serializer.toJson<String>(corruptionReasons),
      'analyzedAt': serializer.toJson<DateTime>(analyzedAt),
    };
  }

  AudioAnalysisRecord copyWith({
    String? songId,
    Value<String?> audioPayloadSha256 = const Value.absent(),
    Value<String?> acousticFingerprint = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> bitrateKbps = const Value.absent(),
    Value<String?> format = const Value.absent(),
    bool? isLossless,
    bool? isCorrupted,
    String? corruptionReasons,
    DateTime? analyzedAt,
  }) => AudioAnalysisRecord(
    songId: songId ?? this.songId,
    audioPayloadSha256: audioPayloadSha256.present
        ? audioPayloadSha256.value
        : this.audioPayloadSha256,
    acousticFingerprint: acousticFingerprint.present
        ? acousticFingerprint.value
        : this.acousticFingerprint,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    bitrateKbps: bitrateKbps.present ? bitrateKbps.value : this.bitrateKbps,
    format: format.present ? format.value : this.format,
    isLossless: isLossless ?? this.isLossless,
    isCorrupted: isCorrupted ?? this.isCorrupted,
    corruptionReasons: corruptionReasons ?? this.corruptionReasons,
    analyzedAt: analyzedAt ?? this.analyzedAt,
  );
  AudioAnalysisRecord copyWithCompanion(AudioAnalysisRecordsCompanion data) {
    return AudioAnalysisRecord(
      songId: data.songId.present ? data.songId.value : this.songId,
      audioPayloadSha256: data.audioPayloadSha256.present
          ? data.audioPayloadSha256.value
          : this.audioPayloadSha256,
      acousticFingerprint: data.acousticFingerprint.present
          ? data.acousticFingerprint.value
          : this.acousticFingerprint,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      bitrateKbps: data.bitrateKbps.present
          ? data.bitrateKbps.value
          : this.bitrateKbps,
      format: data.format.present ? data.format.value : this.format,
      isLossless: data.isLossless.present
          ? data.isLossless.value
          : this.isLossless,
      isCorrupted: data.isCorrupted.present
          ? data.isCorrupted.value
          : this.isCorrupted,
      corruptionReasons: data.corruptionReasons.present
          ? data.corruptionReasons.value
          : this.corruptionReasons,
      analyzedAt: data.analyzedAt.present
          ? data.analyzedAt.value
          : this.analyzedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AudioAnalysisRecord(')
          ..write('songId: $songId, ')
          ..write('audioPayloadSha256: $audioPayloadSha256, ')
          ..write('acousticFingerprint: $acousticFingerprint, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('format: $format, ')
          ..write('isLossless: $isLossless, ')
          ..write('isCorrupted: $isCorrupted, ')
          ..write('corruptionReasons: $corruptionReasons, ')
          ..write('analyzedAt: $analyzedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    songId,
    audioPayloadSha256,
    acousticFingerprint,
    durationMs,
    bitrateKbps,
    format,
    isLossless,
    isCorrupted,
    corruptionReasons,
    analyzedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AudioAnalysisRecord &&
          other.songId == this.songId &&
          other.audioPayloadSha256 == this.audioPayloadSha256 &&
          other.acousticFingerprint == this.acousticFingerprint &&
          other.durationMs == this.durationMs &&
          other.bitrateKbps == this.bitrateKbps &&
          other.format == this.format &&
          other.isLossless == this.isLossless &&
          other.isCorrupted == this.isCorrupted &&
          other.corruptionReasons == this.corruptionReasons &&
          other.analyzedAt == this.analyzedAt);
}

class AudioAnalysisRecordsCompanion
    extends UpdateCompanion<AudioAnalysisRecord> {
  final Value<String> songId;
  final Value<String?> audioPayloadSha256;
  final Value<String?> acousticFingerprint;
  final Value<int?> durationMs;
  final Value<int?> bitrateKbps;
  final Value<String?> format;
  final Value<bool> isLossless;
  final Value<bool> isCorrupted;
  final Value<String> corruptionReasons;
  final Value<DateTime> analyzedAt;
  final Value<int> rowid;
  const AudioAnalysisRecordsCompanion({
    this.songId = const Value.absent(),
    this.audioPayloadSha256 = const Value.absent(),
    this.acousticFingerprint = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrateKbps = const Value.absent(),
    this.format = const Value.absent(),
    this.isLossless = const Value.absent(),
    this.isCorrupted = const Value.absent(),
    this.corruptionReasons = const Value.absent(),
    this.analyzedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AudioAnalysisRecordsCompanion.insert({
    required String songId,
    this.audioPayloadSha256 = const Value.absent(),
    this.acousticFingerprint = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.bitrateKbps = const Value.absent(),
    this.format = const Value.absent(),
    this.isLossless = const Value.absent(),
    this.isCorrupted = const Value.absent(),
    this.corruptionReasons = const Value.absent(),
    required DateTime analyzedAt,
    this.rowid = const Value.absent(),
  }) : songId = Value(songId),
       analyzedAt = Value(analyzedAt);
  static Insertable<AudioAnalysisRecord> custom({
    Expression<String>? songId,
    Expression<String>? audioPayloadSha256,
    Expression<String>? acousticFingerprint,
    Expression<int>? durationMs,
    Expression<int>? bitrateKbps,
    Expression<String>? format,
    Expression<bool>? isLossless,
    Expression<bool>? isCorrupted,
    Expression<String>? corruptionReasons,
    Expression<DateTime>? analyzedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (songId != null) 'song_id': songId,
      if (audioPayloadSha256 != null)
        'audio_payload_sha256': audioPayloadSha256,
      if (acousticFingerprint != null)
        'acoustic_fingerprint': acousticFingerprint,
      if (durationMs != null) 'duration_ms': durationMs,
      if (bitrateKbps != null) 'bitrate_kbps': bitrateKbps,
      if (format != null) 'format': format,
      if (isLossless != null) 'is_lossless': isLossless,
      if (isCorrupted != null) 'is_corrupted': isCorrupted,
      if (corruptionReasons != null) 'corruption_reasons': corruptionReasons,
      if (analyzedAt != null) 'analyzed_at': analyzedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AudioAnalysisRecordsCompanion copyWith({
    Value<String>? songId,
    Value<String?>? audioPayloadSha256,
    Value<String?>? acousticFingerprint,
    Value<int?>? durationMs,
    Value<int?>? bitrateKbps,
    Value<String?>? format,
    Value<bool>? isLossless,
    Value<bool>? isCorrupted,
    Value<String>? corruptionReasons,
    Value<DateTime>? analyzedAt,
    Value<int>? rowid,
  }) {
    return AudioAnalysisRecordsCompanion(
      songId: songId ?? this.songId,
      audioPayloadSha256: audioPayloadSha256 ?? this.audioPayloadSha256,
      acousticFingerprint: acousticFingerprint ?? this.acousticFingerprint,
      durationMs: durationMs ?? this.durationMs,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      format: format ?? this.format,
      isLossless: isLossless ?? this.isLossless,
      isCorrupted: isCorrupted ?? this.isCorrupted,
      corruptionReasons: corruptionReasons ?? this.corruptionReasons,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (audioPayloadSha256.present) {
      map['audio_payload_sha256'] = Variable<String>(audioPayloadSha256.value);
    }
    if (acousticFingerprint.present) {
      map['acoustic_fingerprint'] = Variable<String>(acousticFingerprint.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (bitrateKbps.present) {
      map['bitrate_kbps'] = Variable<int>(bitrateKbps.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (isLossless.present) {
      map['is_lossless'] = Variable<bool>(isLossless.value);
    }
    if (isCorrupted.present) {
      map['is_corrupted'] = Variable<bool>(isCorrupted.value);
    }
    if (corruptionReasons.present) {
      map['corruption_reasons'] = Variable<String>(corruptionReasons.value);
    }
    if (analyzedAt.present) {
      map['analyzed_at'] = Variable<DateTime>(analyzedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AudioAnalysisRecordsCompanion(')
          ..write('songId: $songId, ')
          ..write('audioPayloadSha256: $audioPayloadSha256, ')
          ..write('acousticFingerprint: $acousticFingerprint, ')
          ..write('durationMs: $durationMs, ')
          ..write('bitrateKbps: $bitrateKbps, ')
          ..write('format: $format, ')
          ..write('isLossless: $isLossless, ')
          ..write('isCorrupted: $isCorrupted, ')
          ..write('corruptionReasons: $corruptionReasons, ')
          ..write('analyzedAt: $analyzedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DuplicateGroupRecordsTable extends DuplicateGroupRecords
    with TableInfo<$DuplicateGroupRecordsTable, DuplicateGroupRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuplicateGroupRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchStrategyMeta = const VerificationMeta(
    'matchStrategy',
  );
  @override
  late final GeneratedColumn<String> matchStrategy = GeneratedColumn<String>(
    'match_strategy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recommendedSongIdMeta = const VerificationMeta(
    'recommendedSongId',
  );
  @override
  late final GeneratedColumn<String> recommendedSongId =
      GeneratedColumn<String>(
        'recommended_song_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    matchStrategy,
    recommendedSongId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'duplicate_group_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuplicateGroupRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('match_strategy')) {
      context.handle(
        _matchStrategyMeta,
        matchStrategy.isAcceptableOrUnknown(
          data['match_strategy']!,
          _matchStrategyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_matchStrategyMeta);
    }
    if (data.containsKey('recommended_song_id')) {
      context.handle(
        _recommendedSongIdMeta,
        recommendedSongId.isAcceptableOrUnknown(
          data['recommended_song_id']!,
          _recommendedSongIdMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DuplicateGroupRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuplicateGroupRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      matchStrategy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_strategy'],
      )!,
      recommendedSongId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommended_song_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $DuplicateGroupRecordsTable createAlias(String alias) {
    return $DuplicateGroupRecordsTable(attachedDatabase, alias);
  }
}

class DuplicateGroupRecord extends DataClass
    implements Insertable<DuplicateGroupRecord> {
  final String id;

  /// Highest-confidence strategy that formed the group.
  final String matchStrategy;
  final String? recommendedSongId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  const DuplicateGroupRecord({
    required this.id,
    required this.matchStrategy,
    this.recommendedSongId,
    required this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['match_strategy'] = Variable<String>(matchStrategy);
    if (!nullToAbsent || recommendedSongId != null) {
      map['recommended_song_id'] = Variable<String>(recommendedSongId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  DuplicateGroupRecordsCompanion toCompanion(bool nullToAbsent) {
    return DuplicateGroupRecordsCompanion(
      id: Value(id),
      matchStrategy: Value(matchStrategy),
      recommendedSongId: recommendedSongId == null && nullToAbsent
          ? const Value.absent()
          : Value(recommendedSongId),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory DuplicateGroupRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuplicateGroupRecord(
      id: serializer.fromJson<String>(json['id']),
      matchStrategy: serializer.fromJson<String>(json['matchStrategy']),
      recommendedSongId: serializer.fromJson<String?>(
        json['recommendedSongId'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matchStrategy': serializer.toJson<String>(matchStrategy),
      'recommendedSongId': serializer.toJson<String?>(recommendedSongId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  DuplicateGroupRecord copyWith({
    String? id,
    String? matchStrategy,
    Value<String?> recommendedSongId = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => DuplicateGroupRecord(
    id: id ?? this.id,
    matchStrategy: matchStrategy ?? this.matchStrategy,
    recommendedSongId: recommendedSongId.present
        ? recommendedSongId.value
        : this.recommendedSongId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  DuplicateGroupRecord copyWithCompanion(DuplicateGroupRecordsCompanion data) {
    return DuplicateGroupRecord(
      id: data.id.present ? data.id.value : this.id,
      matchStrategy: data.matchStrategy.present
          ? data.matchStrategy.value
          : this.matchStrategy,
      recommendedSongId: data.recommendedSongId.present
          ? data.recommendedSongId.value
          : this.recommendedSongId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateGroupRecord(')
          ..write('id: $id, ')
          ..write('matchStrategy: $matchStrategy, ')
          ..write('recommendedSongId: $recommendedSongId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, matchStrategy, recommendedSongId, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuplicateGroupRecord &&
          other.id == this.id &&
          other.matchStrategy == this.matchStrategy &&
          other.recommendedSongId == this.recommendedSongId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DuplicateGroupRecordsCompanion
    extends UpdateCompanion<DuplicateGroupRecord> {
  final Value<String> id;
  final Value<String> matchStrategy;
  final Value<String?> recommendedSongId;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const DuplicateGroupRecordsCompanion({
    this.id = const Value.absent(),
    this.matchStrategy = const Value.absent(),
    this.recommendedSongId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DuplicateGroupRecordsCompanion.insert({
    required String id,
    required String matchStrategy,
    this.recommendedSongId = const Value.absent(),
    required DateTime createdAt,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       matchStrategy = Value(matchStrategy),
       createdAt = Value(createdAt);
  static Insertable<DuplicateGroupRecord> custom({
    Expression<String>? id,
    Expression<String>? matchStrategy,
    Expression<String>? recommendedSongId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matchStrategy != null) 'match_strategy': matchStrategy,
      if (recommendedSongId != null) 'recommended_song_id': recommendedSongId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DuplicateGroupRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? matchStrategy,
    Value<String?>? recommendedSongId,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return DuplicateGroupRecordsCompanion(
      id: id ?? this.id,
      matchStrategy: matchStrategy ?? this.matchStrategy,
      recommendedSongId: recommendedSongId ?? this.recommendedSongId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (matchStrategy.present) {
      map['match_strategy'] = Variable<String>(matchStrategy.value);
    }
    if (recommendedSongId.present) {
      map['recommended_song_id'] = Variable<String>(recommendedSongId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateGroupRecordsCompanion(')
          ..write('id: $id, ')
          ..write('matchStrategy: $matchStrategy, ')
          ..write('recommendedSongId: $recommendedSongId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DuplicateGroupMemberRecordsTable extends DuplicateGroupMemberRecords
    with
        TableInfo<
          $DuplicateGroupMemberRecordsTable,
          DuplicateGroupMemberRecord
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuplicateGroupMemberRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityScoreMeta = const VerificationMeta(
    'qualityScore',
  );
  @override
  late final GeneratedColumn<double> qualityScore = GeneratedColumn<double>(
    'quality_score',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isRecommendedMeta = const VerificationMeta(
    'isRecommended',
  );
  @override
  late final GeneratedColumn<bool> isRecommended = GeneratedColumn<bool>(
    'is_recommended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_recommended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    groupId,
    songId,
    qualityScore,
    isRecommended,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'duplicate_group_member_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuplicateGroupMemberRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    } else if (isInserting) {
      context.missing(_songIdMeta);
    }
    if (data.containsKey('quality_score')) {
      context.handle(
        _qualityScoreMeta,
        qualityScore.isAcceptableOrUnknown(
          data['quality_score']!,
          _qualityScoreMeta,
        ),
      );
    }
    if (data.containsKey('is_recommended')) {
      context.handle(
        _isRecommendedMeta,
        isRecommended.isAcceptableOrUnknown(
          data['is_recommended']!,
          _isRecommendedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {groupId, songId};
  @override
  DuplicateGroupMemberRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuplicateGroupMemberRecord(
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      )!,
      qualityScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quality_score'],
      )!,
      isRecommended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_recommended'],
      )!,
    );
  }

  @override
  $DuplicateGroupMemberRecordsTable createAlias(String alias) {
    return $DuplicateGroupMemberRecordsTable(attachedDatabase, alias);
  }
}

class DuplicateGroupMemberRecord extends DataClass
    implements Insertable<DuplicateGroupMemberRecord> {
  final String groupId;
  final String songId;
  final double qualityScore;
  final bool isRecommended;
  const DuplicateGroupMemberRecord({
    required this.groupId,
    required this.songId,
    required this.qualityScore,
    required this.isRecommended,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['group_id'] = Variable<String>(groupId);
    map['song_id'] = Variable<String>(songId);
    map['quality_score'] = Variable<double>(qualityScore);
    map['is_recommended'] = Variable<bool>(isRecommended);
    return map;
  }

  DuplicateGroupMemberRecordsCompanion toCompanion(bool nullToAbsent) {
    return DuplicateGroupMemberRecordsCompanion(
      groupId: Value(groupId),
      songId: Value(songId),
      qualityScore: Value(qualityScore),
      isRecommended: Value(isRecommended),
    );
  }

  factory DuplicateGroupMemberRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuplicateGroupMemberRecord(
      groupId: serializer.fromJson<String>(json['groupId']),
      songId: serializer.fromJson<String>(json['songId']),
      qualityScore: serializer.fromJson<double>(json['qualityScore']),
      isRecommended: serializer.fromJson<bool>(json['isRecommended']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'groupId': serializer.toJson<String>(groupId),
      'songId': serializer.toJson<String>(songId),
      'qualityScore': serializer.toJson<double>(qualityScore),
      'isRecommended': serializer.toJson<bool>(isRecommended),
    };
  }

  DuplicateGroupMemberRecord copyWith({
    String? groupId,
    String? songId,
    double? qualityScore,
    bool? isRecommended,
  }) => DuplicateGroupMemberRecord(
    groupId: groupId ?? this.groupId,
    songId: songId ?? this.songId,
    qualityScore: qualityScore ?? this.qualityScore,
    isRecommended: isRecommended ?? this.isRecommended,
  );
  DuplicateGroupMemberRecord copyWithCompanion(
    DuplicateGroupMemberRecordsCompanion data,
  ) {
    return DuplicateGroupMemberRecord(
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      songId: data.songId.present ? data.songId.value : this.songId,
      qualityScore: data.qualityScore.present
          ? data.qualityScore.value
          : this.qualityScore,
      isRecommended: data.isRecommended.present
          ? data.isRecommended.value
          : this.isRecommended,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateGroupMemberRecord(')
          ..write('groupId: $groupId, ')
          ..write('songId: $songId, ')
          ..write('qualityScore: $qualityScore, ')
          ..write('isRecommended: $isRecommended')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(groupId, songId, qualityScore, isRecommended);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuplicateGroupMemberRecord &&
          other.groupId == this.groupId &&
          other.songId == this.songId &&
          other.qualityScore == this.qualityScore &&
          other.isRecommended == this.isRecommended);
}

class DuplicateGroupMemberRecordsCompanion
    extends UpdateCompanion<DuplicateGroupMemberRecord> {
  final Value<String> groupId;
  final Value<String> songId;
  final Value<double> qualityScore;
  final Value<bool> isRecommended;
  final Value<int> rowid;
  const DuplicateGroupMemberRecordsCompanion({
    this.groupId = const Value.absent(),
    this.songId = const Value.absent(),
    this.qualityScore = const Value.absent(),
    this.isRecommended = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DuplicateGroupMemberRecordsCompanion.insert({
    required String groupId,
    required String songId,
    this.qualityScore = const Value.absent(),
    this.isRecommended = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : groupId = Value(groupId),
       songId = Value(songId);
  static Insertable<DuplicateGroupMemberRecord> custom({
    Expression<String>? groupId,
    Expression<String>? songId,
    Expression<double>? qualityScore,
    Expression<bool>? isRecommended,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (groupId != null) 'group_id': groupId,
      if (songId != null) 'song_id': songId,
      if (qualityScore != null) 'quality_score': qualityScore,
      if (isRecommended != null) 'is_recommended': isRecommended,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DuplicateGroupMemberRecordsCompanion copyWith({
    Value<String>? groupId,
    Value<String>? songId,
    Value<double>? qualityScore,
    Value<bool>? isRecommended,
    Value<int>? rowid,
  }) {
    return DuplicateGroupMemberRecordsCompanion(
      groupId: groupId ?? this.groupId,
      songId: songId ?? this.songId,
      qualityScore: qualityScore ?? this.qualityScore,
      isRecommended: isRecommended ?? this.isRecommended,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (qualityScore.present) {
      map['quality_score'] = Variable<double>(qualityScore.value);
    }
    if (isRecommended.present) {
      map['is_recommended'] = Variable<bool>(isRecommended.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateGroupMemberRecordsCompanion(')
          ..write('groupId: $groupId, ')
          ..write('songId: $songId, ')
          ..write('qualityScore: $qualityScore, ')
          ..write('isRecommended: $isRecommended, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CorruptedFileRecordsTable extends CorruptedFileRecords
    with TableInfo<$CorruptedFileRecordsTable, CorruptedFileRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorruptedFileRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _songIdMeta = const VerificationMeta('songId');
  @override
  late final GeneratedColumn<String> songId = GeneratedColumn<String>(
    'song_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonsJsonMeta = const VerificationMeta(
    'reasonsJson',
  );
  @override
  late final GeneratedColumn<String> reasonsJson = GeneratedColumn<String>(
    'reasons_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectedAtMeta = const VerificationMeta(
    'detectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detectedAt = GeneratedColumn<DateTime>(
    'detected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _inspectionJsonMeta = const VerificationMeta(
    'inspectionJson',
  );
  @override
  late final GeneratedColumn<String> inspectionJson = GeneratedColumn<String>(
    'inspection_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ignoredMeta = const VerificationMeta(
    'ignored',
  );
  @override
  late final GeneratedColumn<bool> ignored = GeneratedColumn<bool>(
    'ignored',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ignored" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    filePath,
    songId,
    reasonsJson,
    detectedAt,
    inspectionJson,
    ignored,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrupted_file_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CorruptedFileRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('song_id')) {
      context.handle(
        _songIdMeta,
        songId.isAcceptableOrUnknown(data['song_id']!, _songIdMeta),
      );
    }
    if (data.containsKey('reasons_json')) {
      context.handle(
        _reasonsJsonMeta,
        reasonsJson.isAcceptableOrUnknown(
          data['reasons_json']!,
          _reasonsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reasonsJsonMeta);
    }
    if (data.containsKey('detected_at')) {
      context.handle(
        _detectedAtMeta,
        detectedAt.isAcceptableOrUnknown(data['detected_at']!, _detectedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_detectedAtMeta);
    }
    if (data.containsKey('inspection_json')) {
      context.handle(
        _inspectionJsonMeta,
        inspectionJson.isAcceptableOrUnknown(
          data['inspection_json']!,
          _inspectionJsonMeta,
        ),
      );
    }
    if (data.containsKey('ignored')) {
      context.handle(
        _ignoredMeta,
        ignored.isAcceptableOrUnknown(data['ignored']!, _ignoredMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CorruptedFileRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CorruptedFileRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      songId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}song_id'],
      ),
      reasonsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reasons_json'],
      )!,
      detectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}detected_at'],
      )!,
      inspectionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}inspection_json'],
      ),
      ignored: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ignored'],
      )!,
    );
  }

  @override
  $CorruptedFileRecordsTable createAlias(String alias) {
    return $CorruptedFileRecordsTable(attachedDatabase, alias);
  }
}

class CorruptedFileRecord extends DataClass
    implements Insertable<CorruptedFileRecord> {
  final String id;
  final String filePath;
  final String? songId;
  final String reasonsJson;
  final DateTime detectedAt;
  final String? inspectionJson;
  final bool ignored;
  const CorruptedFileRecord({
    required this.id,
    required this.filePath,
    this.songId,
    required this.reasonsJson,
    required this.detectedAt,
    this.inspectionJson,
    required this.ignored,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || songId != null) {
      map['song_id'] = Variable<String>(songId);
    }
    map['reasons_json'] = Variable<String>(reasonsJson);
    map['detected_at'] = Variable<DateTime>(detectedAt);
    if (!nullToAbsent || inspectionJson != null) {
      map['inspection_json'] = Variable<String>(inspectionJson);
    }
    map['ignored'] = Variable<bool>(ignored);
    return map;
  }

  CorruptedFileRecordsCompanion toCompanion(bool nullToAbsent) {
    return CorruptedFileRecordsCompanion(
      id: Value(id),
      filePath: Value(filePath),
      songId: songId == null && nullToAbsent
          ? const Value.absent()
          : Value(songId),
      reasonsJson: Value(reasonsJson),
      detectedAt: Value(detectedAt),
      inspectionJson: inspectionJson == null && nullToAbsent
          ? const Value.absent()
          : Value(inspectionJson),
      ignored: Value(ignored),
    );
  }

  factory CorruptedFileRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CorruptedFileRecord(
      id: serializer.fromJson<String>(json['id']),
      filePath: serializer.fromJson<String>(json['filePath']),
      songId: serializer.fromJson<String?>(json['songId']),
      reasonsJson: serializer.fromJson<String>(json['reasonsJson']),
      detectedAt: serializer.fromJson<DateTime>(json['detectedAt']),
      inspectionJson: serializer.fromJson<String?>(json['inspectionJson']),
      ignored: serializer.fromJson<bool>(json['ignored']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'filePath': serializer.toJson<String>(filePath),
      'songId': serializer.toJson<String?>(songId),
      'reasonsJson': serializer.toJson<String>(reasonsJson),
      'detectedAt': serializer.toJson<DateTime>(detectedAt),
      'inspectionJson': serializer.toJson<String?>(inspectionJson),
      'ignored': serializer.toJson<bool>(ignored),
    };
  }

  CorruptedFileRecord copyWith({
    String? id,
    String? filePath,
    Value<String?> songId = const Value.absent(),
    String? reasonsJson,
    DateTime? detectedAt,
    Value<String?> inspectionJson = const Value.absent(),
    bool? ignored,
  }) => CorruptedFileRecord(
    id: id ?? this.id,
    filePath: filePath ?? this.filePath,
    songId: songId.present ? songId.value : this.songId,
    reasonsJson: reasonsJson ?? this.reasonsJson,
    detectedAt: detectedAt ?? this.detectedAt,
    inspectionJson: inspectionJson.present
        ? inspectionJson.value
        : this.inspectionJson,
    ignored: ignored ?? this.ignored,
  );
  CorruptedFileRecord copyWithCompanion(CorruptedFileRecordsCompanion data) {
    return CorruptedFileRecord(
      id: data.id.present ? data.id.value : this.id,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      songId: data.songId.present ? data.songId.value : this.songId,
      reasonsJson: data.reasonsJson.present
          ? data.reasonsJson.value
          : this.reasonsJson,
      detectedAt: data.detectedAt.present
          ? data.detectedAt.value
          : this.detectedAt,
      inspectionJson: data.inspectionJson.present
          ? data.inspectionJson.value
          : this.inspectionJson,
      ignored: data.ignored.present ? data.ignored.value : this.ignored,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CorruptedFileRecord(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('songId: $songId, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('inspectionJson: $inspectionJson, ')
          ..write('ignored: $ignored')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    filePath,
    songId,
    reasonsJson,
    detectedAt,
    inspectionJson,
    ignored,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CorruptedFileRecord &&
          other.id == this.id &&
          other.filePath == this.filePath &&
          other.songId == this.songId &&
          other.reasonsJson == this.reasonsJson &&
          other.detectedAt == this.detectedAt &&
          other.inspectionJson == this.inspectionJson &&
          other.ignored == this.ignored);
}

class CorruptedFileRecordsCompanion
    extends UpdateCompanion<CorruptedFileRecord> {
  final Value<String> id;
  final Value<String> filePath;
  final Value<String?> songId;
  final Value<String> reasonsJson;
  final Value<DateTime> detectedAt;
  final Value<String?> inspectionJson;
  final Value<bool> ignored;
  final Value<int> rowid;
  const CorruptedFileRecordsCompanion({
    this.id = const Value.absent(),
    this.filePath = const Value.absent(),
    this.songId = const Value.absent(),
    this.reasonsJson = const Value.absent(),
    this.detectedAt = const Value.absent(),
    this.inspectionJson = const Value.absent(),
    this.ignored = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorruptedFileRecordsCompanion.insert({
    required String id,
    required String filePath,
    this.songId = const Value.absent(),
    required String reasonsJson,
    required DateTime detectedAt,
    this.inspectionJson = const Value.absent(),
    this.ignored = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       filePath = Value(filePath),
       reasonsJson = Value(reasonsJson),
       detectedAt = Value(detectedAt);
  static Insertable<CorruptedFileRecord> custom({
    Expression<String>? id,
    Expression<String>? filePath,
    Expression<String>? songId,
    Expression<String>? reasonsJson,
    Expression<DateTime>? detectedAt,
    Expression<String>? inspectionJson,
    Expression<bool>? ignored,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (filePath != null) 'file_path': filePath,
      if (songId != null) 'song_id': songId,
      if (reasonsJson != null) 'reasons_json': reasonsJson,
      if (detectedAt != null) 'detected_at': detectedAt,
      if (inspectionJson != null) 'inspection_json': inspectionJson,
      if (ignored != null) 'ignored': ignored,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorruptedFileRecordsCompanion copyWith({
    Value<String>? id,
    Value<String>? filePath,
    Value<String?>? songId,
    Value<String>? reasonsJson,
    Value<DateTime>? detectedAt,
    Value<String?>? inspectionJson,
    Value<bool>? ignored,
    Value<int>? rowid,
  }) {
    return CorruptedFileRecordsCompanion(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      songId: songId ?? this.songId,
      reasonsJson: reasonsJson ?? this.reasonsJson,
      detectedAt: detectedAt ?? this.detectedAt,
      inspectionJson: inspectionJson ?? this.inspectionJson,
      ignored: ignored ?? this.ignored,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (songId.present) {
      map['song_id'] = Variable<String>(songId.value);
    }
    if (reasonsJson.present) {
      map['reasons_json'] = Variable<String>(reasonsJson.value);
    }
    if (detectedAt.present) {
      map['detected_at'] = Variable<DateTime>(detectedAt.value);
    }
    if (inspectionJson.present) {
      map['inspection_json'] = Variable<String>(inspectionJson.value);
    }
    if (ignored.present) {
      map['ignored'] = Variable<bool>(ignored.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorruptedFileRecordsCompanion(')
          ..write('id: $id, ')
          ..write('filePath: $filePath, ')
          ..write('songId: $songId, ')
          ..write('reasonsJson: $reasonsJson, ')
          ..write('detectedAt: $detectedAt, ')
          ..write('inspectionJson: $inspectionJson, ')
          ..write('ignored: $ignored, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppMetasTable appMetas = $AppMetasTable(this);
  late final $JobRecordsTable jobRecords = $JobRecordsTable(this);
  late final $ImportSessionRecordsTable importSessionRecords =
      $ImportSessionRecordsTable(this);
  late final $ImportEntryRecordsTable importEntryRecords =
      $ImportEntryRecordsTable(this);
  late final $SongRecordsTable songRecords = $SongRecordsTable(this);
  late final $ProviderResponseCachesTable providerResponseCaches =
      $ProviderResponseCachesTable(this);
  late final $AudioAnalysisRecordsTable audioAnalysisRecords =
      $AudioAnalysisRecordsTable(this);
  late final $DuplicateGroupRecordsTable duplicateGroupRecords =
      $DuplicateGroupRecordsTable(this);
  late final $DuplicateGroupMemberRecordsTable duplicateGroupMemberRecords =
      $DuplicateGroupMemberRecordsTable(this);
  late final $CorruptedFileRecordsTable corruptedFileRecords =
      $CorruptedFileRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appMetas,
    jobRecords,
    importSessionRecords,
    importEntryRecords,
    songRecords,
    providerResponseCaches,
    audioAnalysisRecords,
    duplicateGroupRecords,
    duplicateGroupMemberRecords,
    corruptedFileRecords,
  ];
}

typedef $$AppMetasTableCreateCompanionBuilder =
    AppMetasCompanion Function({
      Value<int> id,
      required String key,
      required String value,
    });
typedef $$AppMetasTableUpdateCompanionBuilder =
    AppMetasCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> value,
    });

class $$AppMetasTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetasTable> {
  $$AppMetasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetasTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetasTable> {
  $$AppMetasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetasTable> {
  $$AppMetasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetasTable,
          AppMeta,
          $$AppMetasTableFilterComposer,
          $$AppMetasTableOrderingComposer,
          $$AppMetasTableAnnotationComposer,
          $$AppMetasTableCreateCompanionBuilder,
          $$AppMetasTableUpdateCompanionBuilder,
          (AppMeta, BaseReferences<_$AppDatabase, $AppMetasTable, AppMeta>),
          AppMeta,
          PrefetchHooks Function()
        > {
  $$AppMetasTableTableManager(_$AppDatabase db, $AppMetasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
              }) => AppMetasCompanion(id: id, key: key, value: value),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String value,
              }) => AppMetasCompanion.insert(id: id, key: key, value: value),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppMetasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetasTable,
      AppMeta,
      $$AppMetasTableFilterComposer,
      $$AppMetasTableOrderingComposer,
      $$AppMetasTableAnnotationComposer,
      $$AppMetasTableCreateCompanionBuilder,
      $$AppMetasTableUpdateCompanionBuilder,
      (AppMeta, BaseReferences<_$AppDatabase, $AppMetasTable, AppMeta>),
      AppMeta,
      PrefetchHooks Function()
    >;
typedef $$JobRecordsTableCreateCompanionBuilder =
    JobRecordsCompanion Function({
      required String id,
      required String type,
      required String status,
      Value<double> progress,
      required DateTime createdAt,
      Value<DateTime?> updatedAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<String?> errorMessage,
      Value<String> payloadJson,
      Value<String?> leaseToken,
      Value<bool> recoveryReview,
      Value<String?> importSessionId,
      Value<String?> importPathKey,
      Value<int> rowid,
    });
typedef $$JobRecordsTableUpdateCompanionBuilder =
    JobRecordsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> status,
      Value<double> progress,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<String?> errorMessage,
      Value<String> payloadJson,
      Value<String?> leaseToken,
      Value<bool> recoveryReview,
      Value<String?> importSessionId,
      Value<String?> importPathKey,
      Value<int> rowid,
    });

class $$JobRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $JobRecordsTable> {
  $$JobRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseToken => $composableBuilder(
    column: $table.leaseToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recoveryReview => $composableBuilder(
    column: $table.recoveryReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importPathKey => $composableBuilder(
    column: $table.importPathKey,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JobRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $JobRecordsTable> {
  $$JobRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseToken => $composableBuilder(
    column: $table.leaseToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recoveryReview => $composableBuilder(
    column: $table.recoveryReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importPathKey => $composableBuilder(
    column: $table.importPathKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JobRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobRecordsTable> {
  $$JobRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leaseToken => $composableBuilder(
    column: $table.leaseToken,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get recoveryReview => $composableBuilder(
    column: $table.recoveryReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importSessionId => $composableBuilder(
    column: $table.importSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importPathKey => $composableBuilder(
    column: $table.importPathKey,
    builder: (column) => column,
  );
}

class $$JobRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobRecordsTable,
          JobRecord,
          $$JobRecordsTableFilterComposer,
          $$JobRecordsTableOrderingComposer,
          $$JobRecordsTableAnnotationComposer,
          $$JobRecordsTableCreateCompanionBuilder,
          $$JobRecordsTableUpdateCompanionBuilder,
          (
            JobRecord,
            BaseReferences<_$AppDatabase, $JobRecordsTable, JobRecord>,
          ),
          JobRecord,
          PrefetchHooks Function()
        > {
  $$JobRecordsTableTableManager(_$AppDatabase db, $JobRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> leaseToken = const Value.absent(),
                Value<bool> recoveryReview = const Value.absent(),
                Value<String?> importSessionId = const Value.absent(),
                Value<String?> importPathKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRecordsCompanion(
                id: id,
                type: type,
                status: status,
                progress: progress,
                createdAt: createdAt,
                updatedAt: updatedAt,
                startedAt: startedAt,
                completedAt: completedAt,
                errorMessage: errorMessage,
                payloadJson: payloadJson,
                leaseToken: leaseToken,
                recoveryReview: recoveryReview,
                importSessionId: importSessionId,
                importPathKey: importPathKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String status,
                Value<double> progress = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> leaseToken = const Value.absent(),
                Value<bool> recoveryReview = const Value.absent(),
                Value<String?> importSessionId = const Value.absent(),
                Value<String?> importPathKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobRecordsCompanion.insert(
                id: id,
                type: type,
                status: status,
                progress: progress,
                createdAt: createdAt,
                updatedAt: updatedAt,
                startedAt: startedAt,
                completedAt: completedAt,
                errorMessage: errorMessage,
                payloadJson: payloadJson,
                leaseToken: leaseToken,
                recoveryReview: recoveryReview,
                importSessionId: importSessionId,
                importPathKey: importPathKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JobRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobRecordsTable,
      JobRecord,
      $$JobRecordsTableFilterComposer,
      $$JobRecordsTableOrderingComposer,
      $$JobRecordsTableAnnotationComposer,
      $$JobRecordsTableCreateCompanionBuilder,
      $$JobRecordsTableUpdateCompanionBuilder,
      (JobRecord, BaseReferences<_$AppDatabase, $JobRecordsTable, JobRecord>),
      JobRecord,
      PrefetchHooks Function()
    >;
typedef $$ImportSessionRecordsTableCreateCompanionBuilder =
    ImportSessionRecordsCompanion Function({
      required String id,
      required String rootPath,
      required String state,
      Value<bool> scanComplete,
      Value<String?> scanLease,
      Value<int> total,
      Value<int> discovered,
      Value<int> queued,
      Value<int> processed,
      Value<int> skipped,
      Value<int> failed,
      Value<int> cancelled,
      Value<int> scanErrors,
      Value<String?> errorMessage,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ImportSessionRecordsTableUpdateCompanionBuilder =
    ImportSessionRecordsCompanion Function({
      Value<String> id,
      Value<String> rootPath,
      Value<String> state,
      Value<bool> scanComplete,
      Value<String?> scanLease,
      Value<int> total,
      Value<int> discovered,
      Value<int> queued,
      Value<int> processed,
      Value<int> skipped,
      Value<int> failed,
      Value<int> cancelled,
      Value<int> scanErrors,
      Value<String?> errorMessage,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ImportSessionRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ImportSessionRecordsTable,
          ImportSessionRecord
        > {
  $$ImportSessionRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ImportEntryRecordsTable, List<ImportEntryRecord>>
  _importEntryRecordsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.importEntryRecords,
        aliasName:
            'import_session_records__id__import_entry_records__session_id',
      );

  $$ImportEntryRecordsTableProcessedTableManager get importEntryRecordsRefs {
    final manager = $$ImportEntryRecordsTableTableManager(
      $_db,
      $_db.importEntryRecords,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _importEntryRecordsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ImportSessionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportSessionRecordsTable> {
  $$ImportSessionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scanComplete => $composableBuilder(
    column: $table.scanComplete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scanLease => $composableBuilder(
    column: $table.scanLease,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discovered => $composableBuilder(
    column: $table.discovered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get queued => $composableBuilder(
    column: $table.queued,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get processed => $composableBuilder(
    column: $table.processed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scanErrors => $composableBuilder(
    column: $table.scanErrors,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> importEntryRecordsRefs(
    Expression<bool> Function($$ImportEntryRecordsTableFilterComposer f) f,
  ) {
    final $$ImportEntryRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.importEntryRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportEntryRecordsTableFilterComposer(
            $db: $db,
            $table: $db.importEntryRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ImportSessionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportSessionRecordsTable> {
  $$ImportSessionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rootPath => $composableBuilder(
    column: $table.rootPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scanComplete => $composableBuilder(
    column: $table.scanComplete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scanLease => $composableBuilder(
    column: $table.scanLease,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discovered => $composableBuilder(
    column: $table.discovered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get queued => $composableBuilder(
    column: $table.queued,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get processed => $composableBuilder(
    column: $table.processed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failed => $composableBuilder(
    column: $table.failed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cancelled => $composableBuilder(
    column: $table.cancelled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scanErrors => $composableBuilder(
    column: $table.scanErrors,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportSessionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportSessionRecordsTable> {
  $$ImportSessionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rootPath =>
      $composableBuilder(column: $table.rootPath, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<bool> get scanComplete => $composableBuilder(
    column: $table.scanComplete,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scanLease =>
      $composableBuilder(column: $table.scanLease, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<int> get discovered => $composableBuilder(
    column: $table.discovered,
    builder: (column) => column,
  );

  GeneratedColumn<int> get queued =>
      $composableBuilder(column: $table.queued, builder: (column) => column);

  GeneratedColumn<int> get processed =>
      $composableBuilder(column: $table.processed, builder: (column) => column);

  GeneratedColumn<int> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<int> get failed =>
      $composableBuilder(column: $table.failed, builder: (column) => column);

  GeneratedColumn<int> get cancelled =>
      $composableBuilder(column: $table.cancelled, builder: (column) => column);

  GeneratedColumn<int> get scanErrors => $composableBuilder(
    column: $table.scanErrors,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> importEntryRecordsRefs<T extends Object>(
    Expression<T> Function($$ImportEntryRecordsTableAnnotationComposer a) f,
  ) {
    final $$ImportEntryRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.importEntryRecords,
          getReferencedColumn: (t) => t.sessionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ImportEntryRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.importEntryRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ImportSessionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportSessionRecordsTable,
          ImportSessionRecord,
          $$ImportSessionRecordsTableFilterComposer,
          $$ImportSessionRecordsTableOrderingComposer,
          $$ImportSessionRecordsTableAnnotationComposer,
          $$ImportSessionRecordsTableCreateCompanionBuilder,
          $$ImportSessionRecordsTableUpdateCompanionBuilder,
          (ImportSessionRecord, $$ImportSessionRecordsTableReferences),
          ImportSessionRecord,
          PrefetchHooks Function({bool importEntryRecordsRefs})
        > {
  $$ImportSessionRecordsTableTableManager(
    _$AppDatabase db,
    $ImportSessionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportSessionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportSessionRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ImportSessionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> rootPath = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<bool> scanComplete = const Value.absent(),
                Value<String?> scanLease = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> discovered = const Value.absent(),
                Value<int> queued = const Value.absent(),
                Value<int> processed = const Value.absent(),
                Value<int> skipped = const Value.absent(),
                Value<int> failed = const Value.absent(),
                Value<int> cancelled = const Value.absent(),
                Value<int> scanErrors = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportSessionRecordsCompanion(
                id: id,
                rootPath: rootPath,
                state: state,
                scanComplete: scanComplete,
                scanLease: scanLease,
                total: total,
                discovered: discovered,
                queued: queued,
                processed: processed,
                skipped: skipped,
                failed: failed,
                cancelled: cancelled,
                scanErrors: scanErrors,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String rootPath,
                required String state,
                Value<bool> scanComplete = const Value.absent(),
                Value<String?> scanLease = const Value.absent(),
                Value<int> total = const Value.absent(),
                Value<int> discovered = const Value.absent(),
                Value<int> queued = const Value.absent(),
                Value<int> processed = const Value.absent(),
                Value<int> skipped = const Value.absent(),
                Value<int> failed = const Value.absent(),
                Value<int> cancelled = const Value.absent(),
                Value<int> scanErrors = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ImportSessionRecordsCompanion.insert(
                id: id,
                rootPath: rootPath,
                state: state,
                scanComplete: scanComplete,
                scanLease: scanLease,
                total: total,
                discovered: discovered,
                queued: queued,
                processed: processed,
                skipped: skipped,
                failed: failed,
                cancelled: cancelled,
                scanErrors: scanErrors,
                errorMessage: errorMessage,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ImportSessionRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({importEntryRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (importEntryRecordsRefs) db.importEntryRecords,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (importEntryRecordsRefs)
                    await $_getPrefetchedData<
                      ImportSessionRecord,
                      $ImportSessionRecordsTable,
                      ImportEntryRecord
                    >(
                      currentTable: table,
                      referencedTable: $$ImportSessionRecordsTableReferences
                          ._importEntryRecordsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ImportSessionRecordsTableReferences(
                            db,
                            table,
                            p0,
                          ).importEntryRecordsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sessionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ImportSessionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportSessionRecordsTable,
      ImportSessionRecord,
      $$ImportSessionRecordsTableFilterComposer,
      $$ImportSessionRecordsTableOrderingComposer,
      $$ImportSessionRecordsTableAnnotationComposer,
      $$ImportSessionRecordsTableCreateCompanionBuilder,
      $$ImportSessionRecordsTableUpdateCompanionBuilder,
      (ImportSessionRecord, $$ImportSessionRecordsTableReferences),
      ImportSessionRecord,
      PrefetchHooks Function({bool importEntryRecordsRefs})
    >;
typedef $$ImportEntryRecordsTableCreateCompanionBuilder =
    ImportEntryRecordsCompanion Function({
      required String sessionId,
      required String pathKey,
      required String filePath,
      required String disposition,
      Value<String?> errorMessage,
      Value<int> rowid,
    });
typedef $$ImportEntryRecordsTableUpdateCompanionBuilder =
    ImportEntryRecordsCompanion Function({
      Value<String> sessionId,
      Value<String> pathKey,
      Value<String> filePath,
      Value<String> disposition,
      Value<String?> errorMessage,
      Value<int> rowid,
    });

final class $$ImportEntryRecordsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ImportEntryRecordsTable,
          ImportEntryRecord
        > {
  $$ImportEntryRecordsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ImportSessionRecordsTable _sessionIdTable(_$AppDatabase db) =>
      db.importSessionRecords.createAlias(
        'import_entry_records__session_id__import_session_records__id',
      );

  $$ImportSessionRecordsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$ImportSessionRecordsTableTableManager(
      $_db,
      $_db.importSessionRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ImportEntryRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $ImportEntryRecordsTable> {
  $$ImportEntryRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pathKey => $composableBuilder(
    column: $table.pathKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disposition => $composableBuilder(
    column: $table.disposition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnFilters(column),
  );

  $$ImportSessionRecordsTableFilterComposer get sessionId {
    final $$ImportSessionRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.importSessionRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ImportSessionRecordsTableFilterComposer(
            $db: $db,
            $table: $db.importSessionRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ImportEntryRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportEntryRecordsTable> {
  $$ImportEntryRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pathKey => $composableBuilder(
    column: $table.pathKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disposition => $composableBuilder(
    column: $table.disposition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => ColumnOrderings(column),
  );

  $$ImportSessionRecordsTableOrderingComposer get sessionId {
    final $$ImportSessionRecordsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.importSessionRecords,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ImportSessionRecordsTableOrderingComposer(
                $db: $db,
                $table: $db.importSessionRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ImportEntryRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportEntryRecordsTable> {
  $$ImportEntryRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pathKey =>
      $composableBuilder(column: $table.pathKey, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get disposition => $composableBuilder(
    column: $table.disposition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get errorMessage => $composableBuilder(
    column: $table.errorMessage,
    builder: (column) => column,
  );

  $$ImportSessionRecordsTableAnnotationComposer get sessionId {
    final $$ImportSessionRecordsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sessionId,
          referencedTable: $db.importSessionRecords,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ImportSessionRecordsTableAnnotationComposer(
                $db: $db,
                $table: $db.importSessionRecords,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ImportEntryRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportEntryRecordsTable,
          ImportEntryRecord,
          $$ImportEntryRecordsTableFilterComposer,
          $$ImportEntryRecordsTableOrderingComposer,
          $$ImportEntryRecordsTableAnnotationComposer,
          $$ImportEntryRecordsTableCreateCompanionBuilder,
          $$ImportEntryRecordsTableUpdateCompanionBuilder,
          (ImportEntryRecord, $$ImportEntryRecordsTableReferences),
          ImportEntryRecord,
          PrefetchHooks Function({bool sessionId})
        > {
  $$ImportEntryRecordsTableTableManager(
    _$AppDatabase db,
    $ImportEntryRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportEntryRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportEntryRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportEntryRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> pathKey = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> disposition = const Value.absent(),
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportEntryRecordsCompanion(
                sessionId: sessionId,
                pathKey: pathKey,
                filePath: filePath,
                disposition: disposition,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String pathKey,
                required String filePath,
                required String disposition,
                Value<String?> errorMessage = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportEntryRecordsCompanion.insert(
                sessionId: sessionId,
                pathKey: pathKey,
                filePath: filePath,
                disposition: disposition,
                errorMessage: errorMessage,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ImportEntryRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$ImportEntryRecordsTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$ImportEntryRecordsTableReferences
                                        ._sessionIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ImportEntryRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportEntryRecordsTable,
      ImportEntryRecord,
      $$ImportEntryRecordsTableFilterComposer,
      $$ImportEntryRecordsTableOrderingComposer,
      $$ImportEntryRecordsTableAnnotationComposer,
      $$ImportEntryRecordsTableCreateCompanionBuilder,
      $$ImportEntryRecordsTableUpdateCompanionBuilder,
      (ImportEntryRecord, $$ImportEntryRecordsTableReferences),
      ImportEntryRecord,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$SongRecordsTableCreateCompanionBuilder =
    SongRecordsCompanion Function({
      required String id,
      required String filePath,
      required String title,
      Value<String?> albumId,
      Value<String?> artistId,
      Value<int?> trackNumber,
      Value<int?> discNumber,
      Value<int?> durationMs,
      Value<int?> year,
      Value<String?> genre,
      Value<String?> acousticFingerprintId,
      Value<DateTime?> lastScannedAt,
      Value<int> rowid,
    });
typedef $$SongRecordsTableUpdateCompanionBuilder =
    SongRecordsCompanion Function({
      Value<String> id,
      Value<String> filePath,
      Value<String> title,
      Value<String?> albumId,
      Value<String?> artistId,
      Value<int?> trackNumber,
      Value<int?> discNumber,
      Value<int?> durationMs,
      Value<int?> year,
      Value<String?> genre,
      Value<String?> acousticFingerprintId,
      Value<DateTime?> lastScannedAt,
      Value<int> rowid,
    });

class $$SongRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SongRecordsTable> {
  $$SongRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acousticFingerprintId => $composableBuilder(
    column: $table.acousticFingerprintId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SongRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SongRecordsTable> {
  $$SongRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get albumId => $composableBuilder(
    column: $table.albumId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artistId => $composableBuilder(
    column: $table.artistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acousticFingerprintId => $composableBuilder(
    column: $table.acousticFingerprintId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SongRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SongRecordsTable> {
  $$SongRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get albumId =>
      $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get artistId =>
      $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<int> get trackNumber => $composableBuilder(
    column: $table.trackNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discNumber => $composableBuilder(
    column: $table.discNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get acousticFingerprintId => $composableBuilder(
    column: $table.acousticFingerprintId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => column,
  );
}

class $$SongRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SongRecordsTable,
          SongRecord,
          $$SongRecordsTableFilterComposer,
          $$SongRecordsTableOrderingComposer,
          $$SongRecordsTableAnnotationComposer,
          $$SongRecordsTableCreateCompanionBuilder,
          $$SongRecordsTableUpdateCompanionBuilder,
          (
            SongRecord,
            BaseReferences<_$AppDatabase, $SongRecordsTable, SongRecord>,
          ),
          SongRecord,
          PrefetchHooks Function()
        > {
  $$SongRecordsTableTableManager(_$AppDatabase db, $SongRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SongRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SongRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SongRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String?> artistId = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> acousticFingerprintId = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongRecordsCompanion(
                id: id,
                filePath: filePath,
                title: title,
                albumId: albumId,
                artistId: artistId,
                trackNumber: trackNumber,
                discNumber: discNumber,
                durationMs: durationMs,
                year: year,
                genre: genre,
                acousticFingerprintId: acousticFingerprintId,
                lastScannedAt: lastScannedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String filePath,
                required String title,
                Value<String?> albumId = const Value.absent(),
                Value<String?> artistId = const Value.absent(),
                Value<int?> trackNumber = const Value.absent(),
                Value<int?> discNumber = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String?> genre = const Value.absent(),
                Value<String?> acousticFingerprintId = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SongRecordsCompanion.insert(
                id: id,
                filePath: filePath,
                title: title,
                albumId: albumId,
                artistId: artistId,
                trackNumber: trackNumber,
                discNumber: discNumber,
                durationMs: durationMs,
                year: year,
                genre: genre,
                acousticFingerprintId: acousticFingerprintId,
                lastScannedAt: lastScannedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SongRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SongRecordsTable,
      SongRecord,
      $$SongRecordsTableFilterComposer,
      $$SongRecordsTableOrderingComposer,
      $$SongRecordsTableAnnotationComposer,
      $$SongRecordsTableCreateCompanionBuilder,
      $$SongRecordsTableUpdateCompanionBuilder,
      (
        SongRecord,
        BaseReferences<_$AppDatabase, $SongRecordsTable, SongRecord>,
      ),
      SongRecord,
      PrefetchHooks Function()
    >;
typedef $$ProviderResponseCachesTableCreateCompanionBuilder =
    ProviderResponseCachesCompanion Function({
      required String cacheKey,
      required String providerId,
      required String requestUrl,
      required String responseBody,
      required int statusCode,
      required DateTime cachedAt,
      Value<DateTime?> expiresAt,
      Value<int> rowid,
    });
typedef $$ProviderResponseCachesTableUpdateCompanionBuilder =
    ProviderResponseCachesCompanion Function({
      Value<String> cacheKey,
      Value<String> providerId,
      Value<String> requestUrl,
      Value<String> responseBody,
      Value<int> statusCode,
      Value<DateTime> cachedAt,
      Value<DateTime?> expiresAt,
      Value<int> rowid,
    });

class $$ProviderResponseCachesTableFilterComposer
    extends Composer<_$AppDatabase, $ProviderResponseCachesTable> {
  $$ProviderResponseCachesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requestUrl => $composableBuilder(
    column: $table.requestUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProviderResponseCachesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProviderResponseCachesTable> {
  $$ProviderResponseCachesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requestUrl => $composableBuilder(
    column: $table.requestUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProviderResponseCachesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProviderResponseCachesTable> {
  $$ProviderResponseCachesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requestUrl => $composableBuilder(
    column: $table.requestUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get responseBody => $composableBuilder(
    column: $table.responseBody,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statusCode => $composableBuilder(
    column: $table.statusCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$ProviderResponseCachesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProviderResponseCachesTable,
          ProviderResponseCache,
          $$ProviderResponseCachesTableFilterComposer,
          $$ProviderResponseCachesTableOrderingComposer,
          $$ProviderResponseCachesTableAnnotationComposer,
          $$ProviderResponseCachesTableCreateCompanionBuilder,
          $$ProviderResponseCachesTableUpdateCompanionBuilder,
          (
            ProviderResponseCache,
            BaseReferences<
              _$AppDatabase,
              $ProviderResponseCachesTable,
              ProviderResponseCache
            >,
          ),
          ProviderResponseCache,
          PrefetchHooks Function()
        > {
  $$ProviderResponseCachesTableTableManager(
    _$AppDatabase db,
    $ProviderResponseCachesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProviderResponseCachesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProviderResponseCachesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProviderResponseCachesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<String> requestUrl = const Value.absent(),
                Value<String> responseBody = const Value.absent(),
                Value<int> statusCode = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProviderResponseCachesCompanion(
                cacheKey: cacheKey,
                providerId: providerId,
                requestUrl: requestUrl,
                responseBody: responseBody,
                statusCode: statusCode,
                cachedAt: cachedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String providerId,
                required String requestUrl,
                required String responseBody,
                required int statusCode,
                required DateTime cachedAt,
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProviderResponseCachesCompanion.insert(
                cacheKey: cacheKey,
                providerId: providerId,
                requestUrl: requestUrl,
                responseBody: responseBody,
                statusCode: statusCode,
                cachedAt: cachedAt,
                expiresAt: expiresAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProviderResponseCachesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProviderResponseCachesTable,
      ProviderResponseCache,
      $$ProviderResponseCachesTableFilterComposer,
      $$ProviderResponseCachesTableOrderingComposer,
      $$ProviderResponseCachesTableAnnotationComposer,
      $$ProviderResponseCachesTableCreateCompanionBuilder,
      $$ProviderResponseCachesTableUpdateCompanionBuilder,
      (
        ProviderResponseCache,
        BaseReferences<
          _$AppDatabase,
          $ProviderResponseCachesTable,
          ProviderResponseCache
        >,
      ),
      ProviderResponseCache,
      PrefetchHooks Function()
    >;
typedef $$AudioAnalysisRecordsTableCreateCompanionBuilder =
    AudioAnalysisRecordsCompanion Function({
      required String songId,
      Value<String?> audioPayloadSha256,
      Value<String?> acousticFingerprint,
      Value<int?> durationMs,
      Value<int?> bitrateKbps,
      Value<String?> format,
      Value<bool> isLossless,
      Value<bool> isCorrupted,
      Value<String> corruptionReasons,
      required DateTime analyzedAt,
      Value<int> rowid,
    });
typedef $$AudioAnalysisRecordsTableUpdateCompanionBuilder =
    AudioAnalysisRecordsCompanion Function({
      Value<String> songId,
      Value<String?> audioPayloadSha256,
      Value<String?> acousticFingerprint,
      Value<int?> durationMs,
      Value<int?> bitrateKbps,
      Value<String?> format,
      Value<bool> isLossless,
      Value<bool> isCorrupted,
      Value<String> corruptionReasons,
      Value<DateTime> analyzedAt,
      Value<int> rowid,
    });

class $$AudioAnalysisRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AudioAnalysisRecordsTable> {
  $$AudioAnalysisRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioPayloadSha256 => $composableBuilder(
    column: $table.audioPayloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get acousticFingerprint => $composableBuilder(
    column: $table.acousticFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLossless => $composableBuilder(
    column: $table.isLossless,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corruptionReasons => $composableBuilder(
    column: $table.corruptionReasons,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AudioAnalysisRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AudioAnalysisRecordsTable> {
  $$AudioAnalysisRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioPayloadSha256 => $composableBuilder(
    column: $table.audioPayloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get acousticFingerprint => $composableBuilder(
    column: $table.acousticFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLossless => $composableBuilder(
    column: $table.isLossless,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corruptionReasons => $composableBuilder(
    column: $table.corruptionReasons,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AudioAnalysisRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AudioAnalysisRecordsTable> {
  $$AudioAnalysisRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get audioPayloadSha256 => $composableBuilder(
    column: $table.audioPayloadSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get acousticFingerprint => $composableBuilder(
    column: $table.acousticFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bitrateKbps => $composableBuilder(
    column: $table.bitrateKbps,
    builder: (column) => column,
  );

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<bool> get isLossless => $composableBuilder(
    column: $table.isLossless,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCorrupted => $composableBuilder(
    column: $table.isCorrupted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get corruptionReasons => $composableBuilder(
    column: $table.corruptionReasons,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get analyzedAt => $composableBuilder(
    column: $table.analyzedAt,
    builder: (column) => column,
  );
}

class $$AudioAnalysisRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AudioAnalysisRecordsTable,
          AudioAnalysisRecord,
          $$AudioAnalysisRecordsTableFilterComposer,
          $$AudioAnalysisRecordsTableOrderingComposer,
          $$AudioAnalysisRecordsTableAnnotationComposer,
          $$AudioAnalysisRecordsTableCreateCompanionBuilder,
          $$AudioAnalysisRecordsTableUpdateCompanionBuilder,
          (
            AudioAnalysisRecord,
            BaseReferences<
              _$AppDatabase,
              $AudioAnalysisRecordsTable,
              AudioAnalysisRecord
            >,
          ),
          AudioAnalysisRecord,
          PrefetchHooks Function()
        > {
  $$AudioAnalysisRecordsTableTableManager(
    _$AppDatabase db,
    $AudioAnalysisRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AudioAnalysisRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AudioAnalysisRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AudioAnalysisRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> songId = const Value.absent(),
                Value<String?> audioPayloadSha256 = const Value.absent(),
                Value<String?> acousticFingerprint = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrateKbps = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> isLossless = const Value.absent(),
                Value<bool> isCorrupted = const Value.absent(),
                Value<String> corruptionReasons = const Value.absent(),
                Value<DateTime> analyzedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AudioAnalysisRecordsCompanion(
                songId: songId,
                audioPayloadSha256: audioPayloadSha256,
                acousticFingerprint: acousticFingerprint,
                durationMs: durationMs,
                bitrateKbps: bitrateKbps,
                format: format,
                isLossless: isLossless,
                isCorrupted: isCorrupted,
                corruptionReasons: corruptionReasons,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String songId,
                Value<String?> audioPayloadSha256 = const Value.absent(),
                Value<String?> acousticFingerprint = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> bitrateKbps = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<bool> isLossless = const Value.absent(),
                Value<bool> isCorrupted = const Value.absent(),
                Value<String> corruptionReasons = const Value.absent(),
                required DateTime analyzedAt,
                Value<int> rowid = const Value.absent(),
              }) => AudioAnalysisRecordsCompanion.insert(
                songId: songId,
                audioPayloadSha256: audioPayloadSha256,
                acousticFingerprint: acousticFingerprint,
                durationMs: durationMs,
                bitrateKbps: bitrateKbps,
                format: format,
                isLossless: isLossless,
                isCorrupted: isCorrupted,
                corruptionReasons: corruptionReasons,
                analyzedAt: analyzedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AudioAnalysisRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AudioAnalysisRecordsTable,
      AudioAnalysisRecord,
      $$AudioAnalysisRecordsTableFilterComposer,
      $$AudioAnalysisRecordsTableOrderingComposer,
      $$AudioAnalysisRecordsTableAnnotationComposer,
      $$AudioAnalysisRecordsTableCreateCompanionBuilder,
      $$AudioAnalysisRecordsTableUpdateCompanionBuilder,
      (
        AudioAnalysisRecord,
        BaseReferences<
          _$AppDatabase,
          $AudioAnalysisRecordsTable,
          AudioAnalysisRecord
        >,
      ),
      AudioAnalysisRecord,
      PrefetchHooks Function()
    >;
typedef $$DuplicateGroupRecordsTableCreateCompanionBuilder =
    DuplicateGroupRecordsCompanion Function({
      required String id,
      required String matchStrategy,
      Value<String?> recommendedSongId,
      required DateTime createdAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$DuplicateGroupRecordsTableUpdateCompanionBuilder =
    DuplicateGroupRecordsCompanion Function({
      Value<String> id,
      Value<String> matchStrategy,
      Value<String?> recommendedSongId,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

class $$DuplicateGroupRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DuplicateGroupRecordsTable> {
  $$DuplicateGroupRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchStrategy => $composableBuilder(
    column: $table.matchStrategy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendedSongId => $composableBuilder(
    column: $table.recommendedSongId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuplicateGroupRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DuplicateGroupRecordsTable> {
  $$DuplicateGroupRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchStrategy => $composableBuilder(
    column: $table.matchStrategy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendedSongId => $composableBuilder(
    column: $table.recommendedSongId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuplicateGroupRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DuplicateGroupRecordsTable> {
  $$DuplicateGroupRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matchStrategy => $composableBuilder(
    column: $table.matchStrategy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recommendedSongId => $composableBuilder(
    column: $table.recommendedSongId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DuplicateGroupRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DuplicateGroupRecordsTable,
          DuplicateGroupRecord,
          $$DuplicateGroupRecordsTableFilterComposer,
          $$DuplicateGroupRecordsTableOrderingComposer,
          $$DuplicateGroupRecordsTableAnnotationComposer,
          $$DuplicateGroupRecordsTableCreateCompanionBuilder,
          $$DuplicateGroupRecordsTableUpdateCompanionBuilder,
          (
            DuplicateGroupRecord,
            BaseReferences<
              _$AppDatabase,
              $DuplicateGroupRecordsTable,
              DuplicateGroupRecord
            >,
          ),
          DuplicateGroupRecord,
          PrefetchHooks Function()
        > {
  $$DuplicateGroupRecordsTableTableManager(
    _$AppDatabase db,
    $DuplicateGroupRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuplicateGroupRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DuplicateGroupRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DuplicateGroupRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> matchStrategy = const Value.absent(),
                Value<String?> recommendedSongId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuplicateGroupRecordsCompanion(
                id: id,
                matchStrategy: matchStrategy,
                recommendedSongId: recommendedSongId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String matchStrategy,
                Value<String?> recommendedSongId = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuplicateGroupRecordsCompanion.insert(
                id: id,
                matchStrategy: matchStrategy,
                recommendedSongId: recommendedSongId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DuplicateGroupRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DuplicateGroupRecordsTable,
      DuplicateGroupRecord,
      $$DuplicateGroupRecordsTableFilterComposer,
      $$DuplicateGroupRecordsTableOrderingComposer,
      $$DuplicateGroupRecordsTableAnnotationComposer,
      $$DuplicateGroupRecordsTableCreateCompanionBuilder,
      $$DuplicateGroupRecordsTableUpdateCompanionBuilder,
      (
        DuplicateGroupRecord,
        BaseReferences<
          _$AppDatabase,
          $DuplicateGroupRecordsTable,
          DuplicateGroupRecord
        >,
      ),
      DuplicateGroupRecord,
      PrefetchHooks Function()
    >;
typedef $$DuplicateGroupMemberRecordsTableCreateCompanionBuilder =
    DuplicateGroupMemberRecordsCompanion Function({
      required String groupId,
      required String songId,
      Value<double> qualityScore,
      Value<bool> isRecommended,
      Value<int> rowid,
    });
typedef $$DuplicateGroupMemberRecordsTableUpdateCompanionBuilder =
    DuplicateGroupMemberRecordsCompanion Function({
      Value<String> groupId,
      Value<String> songId,
      Value<double> qualityScore,
      Value<bool> isRecommended,
      Value<int> rowid,
    });

class $$DuplicateGroupMemberRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DuplicateGroupMemberRecordsTable> {
  $$DuplicateGroupMemberRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qualityScore => $composableBuilder(
    column: $table.qualityScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRecommended => $composableBuilder(
    column: $table.isRecommended,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuplicateGroupMemberRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DuplicateGroupMemberRecordsTable> {
  $$DuplicateGroupMemberRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qualityScore => $composableBuilder(
    column: $table.qualityScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRecommended => $composableBuilder(
    column: $table.isRecommended,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuplicateGroupMemberRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DuplicateGroupMemberRecordsTable> {
  $$DuplicateGroupMemberRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<double> get qualityScore => $composableBuilder(
    column: $table.qualityScore,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRecommended => $composableBuilder(
    column: $table.isRecommended,
    builder: (column) => column,
  );
}

class $$DuplicateGroupMemberRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DuplicateGroupMemberRecordsTable,
          DuplicateGroupMemberRecord,
          $$DuplicateGroupMemberRecordsTableFilterComposer,
          $$DuplicateGroupMemberRecordsTableOrderingComposer,
          $$DuplicateGroupMemberRecordsTableAnnotationComposer,
          $$DuplicateGroupMemberRecordsTableCreateCompanionBuilder,
          $$DuplicateGroupMemberRecordsTableUpdateCompanionBuilder,
          (
            DuplicateGroupMemberRecord,
            BaseReferences<
              _$AppDatabase,
              $DuplicateGroupMemberRecordsTable,
              DuplicateGroupMemberRecord
            >,
          ),
          DuplicateGroupMemberRecord,
          PrefetchHooks Function()
        > {
  $$DuplicateGroupMemberRecordsTableTableManager(
    _$AppDatabase db,
    $DuplicateGroupMemberRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuplicateGroupMemberRecordsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DuplicateGroupMemberRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DuplicateGroupMemberRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> groupId = const Value.absent(),
                Value<String> songId = const Value.absent(),
                Value<double> qualityScore = const Value.absent(),
                Value<bool> isRecommended = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuplicateGroupMemberRecordsCompanion(
                groupId: groupId,
                songId: songId,
                qualityScore: qualityScore,
                isRecommended: isRecommended,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String groupId,
                required String songId,
                Value<double> qualityScore = const Value.absent(),
                Value<bool> isRecommended = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DuplicateGroupMemberRecordsCompanion.insert(
                groupId: groupId,
                songId: songId,
                qualityScore: qualityScore,
                isRecommended: isRecommended,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DuplicateGroupMemberRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DuplicateGroupMemberRecordsTable,
      DuplicateGroupMemberRecord,
      $$DuplicateGroupMemberRecordsTableFilterComposer,
      $$DuplicateGroupMemberRecordsTableOrderingComposer,
      $$DuplicateGroupMemberRecordsTableAnnotationComposer,
      $$DuplicateGroupMemberRecordsTableCreateCompanionBuilder,
      $$DuplicateGroupMemberRecordsTableUpdateCompanionBuilder,
      (
        DuplicateGroupMemberRecord,
        BaseReferences<
          _$AppDatabase,
          $DuplicateGroupMemberRecordsTable,
          DuplicateGroupMemberRecord
        >,
      ),
      DuplicateGroupMemberRecord,
      PrefetchHooks Function()
    >;
typedef $$CorruptedFileRecordsTableCreateCompanionBuilder =
    CorruptedFileRecordsCompanion Function({
      required String id,
      required String filePath,
      Value<String?> songId,
      required String reasonsJson,
      required DateTime detectedAt,
      Value<String?> inspectionJson,
      Value<bool> ignored,
      Value<int> rowid,
    });
typedef $$CorruptedFileRecordsTableUpdateCompanionBuilder =
    CorruptedFileRecordsCompanion Function({
      Value<String> id,
      Value<String> filePath,
      Value<String?> songId,
      Value<String> reasonsJson,
      Value<DateTime> detectedAt,
      Value<String?> inspectionJson,
      Value<bool> ignored,
      Value<int> rowid,
    });

class $$CorruptedFileRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CorruptedFileRecordsTable> {
  $$CorruptedFileRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get inspectionJson => $composableBuilder(
    column: $table.inspectionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ignored => $composableBuilder(
    column: $table.ignored,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CorruptedFileRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CorruptedFileRecordsTable> {
  $$CorruptedFileRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get songId => $composableBuilder(
    column: $table.songId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inspectionJson => $composableBuilder(
    column: $table.inspectionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ignored => $composableBuilder(
    column: $table.ignored,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CorruptedFileRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CorruptedFileRecordsTable> {
  $$CorruptedFileRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get songId =>
      $composableBuilder(column: $table.songId, builder: (column) => column);

  GeneratedColumn<String> get reasonsJson => $composableBuilder(
    column: $table.reasonsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get detectedAt => $composableBuilder(
    column: $table.detectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get inspectionJson => $composableBuilder(
    column: $table.inspectionJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ignored =>
      $composableBuilder(column: $table.ignored, builder: (column) => column);
}

class $$CorruptedFileRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CorruptedFileRecordsTable,
          CorruptedFileRecord,
          $$CorruptedFileRecordsTableFilterComposer,
          $$CorruptedFileRecordsTableOrderingComposer,
          $$CorruptedFileRecordsTableAnnotationComposer,
          $$CorruptedFileRecordsTableCreateCompanionBuilder,
          $$CorruptedFileRecordsTableUpdateCompanionBuilder,
          (
            CorruptedFileRecord,
            BaseReferences<
              _$AppDatabase,
              $CorruptedFileRecordsTable,
              CorruptedFileRecord
            >,
          ),
          CorruptedFileRecord,
          PrefetchHooks Function()
        > {
  $$CorruptedFileRecordsTableTableManager(
    _$AppDatabase db,
    $CorruptedFileRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorruptedFileRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorruptedFileRecordsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CorruptedFileRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String?> songId = const Value.absent(),
                Value<String> reasonsJson = const Value.absent(),
                Value<DateTime> detectedAt = const Value.absent(),
                Value<String?> inspectionJson = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorruptedFileRecordsCompanion(
                id: id,
                filePath: filePath,
                songId: songId,
                reasonsJson: reasonsJson,
                detectedAt: detectedAt,
                inspectionJson: inspectionJson,
                ignored: ignored,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String filePath,
                Value<String?> songId = const Value.absent(),
                required String reasonsJson,
                required DateTime detectedAt,
                Value<String?> inspectionJson = const Value.absent(),
                Value<bool> ignored = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorruptedFileRecordsCompanion.insert(
                id: id,
                filePath: filePath,
                songId: songId,
                reasonsJson: reasonsJson,
                detectedAt: detectedAt,
                inspectionJson: inspectionJson,
                ignored: ignored,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CorruptedFileRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CorruptedFileRecordsTable,
      CorruptedFileRecord,
      $$CorruptedFileRecordsTableFilterComposer,
      $$CorruptedFileRecordsTableOrderingComposer,
      $$CorruptedFileRecordsTableAnnotationComposer,
      $$CorruptedFileRecordsTableCreateCompanionBuilder,
      $$CorruptedFileRecordsTableUpdateCompanionBuilder,
      (
        CorruptedFileRecord,
        BaseReferences<
          _$AppDatabase,
          $CorruptedFileRecordsTable,
          CorruptedFileRecord
        >,
      ),
      CorruptedFileRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppMetasTableTableManager get appMetas =>
      $$AppMetasTableTableManager(_db, _db.appMetas);
  $$JobRecordsTableTableManager get jobRecords =>
      $$JobRecordsTableTableManager(_db, _db.jobRecords);
  $$ImportSessionRecordsTableTableManager get importSessionRecords =>
      $$ImportSessionRecordsTableTableManager(_db, _db.importSessionRecords);
  $$ImportEntryRecordsTableTableManager get importEntryRecords =>
      $$ImportEntryRecordsTableTableManager(_db, _db.importEntryRecords);
  $$SongRecordsTableTableManager get songRecords =>
      $$SongRecordsTableTableManager(_db, _db.songRecords);
  $$ProviderResponseCachesTableTableManager get providerResponseCaches =>
      $$ProviderResponseCachesTableTableManager(
        _db,
        _db.providerResponseCaches,
      );
  $$AudioAnalysisRecordsTableTableManager get audioAnalysisRecords =>
      $$AudioAnalysisRecordsTableTableManager(_db, _db.audioAnalysisRecords);
  $$DuplicateGroupRecordsTableTableManager get duplicateGroupRecords =>
      $$DuplicateGroupRecordsTableTableManager(_db, _db.duplicateGroupRecords);
  $$DuplicateGroupMemberRecordsTableTableManager
  get duplicateGroupMemberRecords =>
      $$DuplicateGroupMemberRecordsTableTableManager(
        _db,
        _db.duplicateGroupMemberRecords,
      );
  $$CorruptedFileRecordsTableTableManager get corruptedFileRecords =>
      $$CorruptedFileRecordsTableTableManager(_db, _db.corruptedFileRecords);
}
