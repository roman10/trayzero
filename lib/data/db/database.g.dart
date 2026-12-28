// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AreasTable extends Areas with TableInfo<$AreasTable, AreaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AreasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'areas';
  @override
  VerificationContext validateIntegrity(
    Insertable<AreaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AreaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AreaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $AreasTable createAlias(String alias) {
    return $AreasTable(attachedDatabase, alias);
  }
}

class AreaRow extends DataClass implements Insertable<AreaRow> {
  final String id;
  final String name;
  const AreaRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  AreasCompanion toCompanion(bool nullToAbsent) {
    return AreasCompanion(id: Value(id), name: Value(name));
  }

  factory AreaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AreaRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  AreaRow copyWith({String? id, String? name}) =>
      AreaRow(id: id ?? this.id, name: name ?? this.name);
  AreaRow copyWithCompanion(AreasCompanion data) {
    return AreaRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AreaRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AreaRow && other.id == this.id && other.name == this.name);
}

class AreasCompanion extends UpdateCompanion<AreaRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const AreasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AreasCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<AreaRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AreasCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return AreasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AreasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectsTable extends Projects
    with TableInfo<$ProjectsTable, ProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProjectStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('active'),
      ).withConverter<ProjectStatus>($ProjectsTable.$converterstatus);
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _sequentialMeta = const VerificationMeta(
    'sequential',
  );
  @override
  late final GeneratedColumn<bool> sequential = GeneratedColumn<bool>(
    'sequential',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sequential" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedByMeta = const VerificationMeta(
    'addedBy',
  );
  @override
  late final GeneratedColumn<String> addedBy = GeneratedColumn<String>(
    'added_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultContextIdMeta = const VerificationMeta(
    'defaultContextId',
  );
  @override
  late final GeneratedColumn<String> defaultContextId = GeneratedColumn<String>(
    'default_context_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phasedMeta = const VerificationMeta('phased');
  @override
  late final GeneratedColumn<bool> phased = GeneratedColumn<bool>(
    'phased',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("phased" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    outcome,
    areaId,
    status,
    dueAt,
    createdAt,
    updatedAt,
    lastReviewedAt,
    sequential,
    addedBy,
    defaultContextId,
    phased,
    dueDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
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
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    if (data.containsKey('sequential')) {
      context.handle(
        _sequentialMeta,
        sequential.isAcceptableOrUnknown(data['sequential']!, _sequentialMeta),
      );
    }
    if (data.containsKey('added_by')) {
      context.handle(
        _addedByMeta,
        addedBy.isAcceptableOrUnknown(data['added_by']!, _addedByMeta),
      );
    }
    if (data.containsKey('default_context_id')) {
      context.handle(
        _defaultContextIdMeta,
        defaultContextId.isAcceptableOrUnknown(
          data['default_context_id']!,
          _defaultContextIdMeta,
        ),
      );
    }
    if (data.containsKey('phased')) {
      context.handle(
        _phasedMeta,
        phased.isAcceptableOrUnknown(data['phased']!, _phasedMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      status: $ProjectsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
      sequential: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sequential'],
      )!,
      addedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_by'],
      ),
      defaultContextId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_context_id'],
      ),
      phased: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}phased'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
    );
  }

  @override
  $ProjectsTable createAlias(String alias) {
    return $ProjectsTable(attachedDatabase, alias);
  }

  static TypeConverter<ProjectStatus, String> $converterstatus =
      const ProjectStatusConverter();
}

class ProjectRow extends DataClass implements Insertable<ProjectRow> {
  final String id;
  final String title;
  final String? outcome;
  final String? areaId;
  final ProjectStatus status;
  final DateTime? dueAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Last time the Project was marked reviewed in the Weekly Review.
  final DateTime? lastReviewedAt;

  /// Sequential projects surface only their first open step as a next
  /// action (see `domain/project_sequence.dart`). False = parallel.
  final bool sequential;

  /// The AI assistant that created the Project (ADR 0023 §7), or null.
  final String? addedBy;

  /// The context new next actions of this Project get (ADR 0027), or null
  /// for none.
  final String? defaultContextId;
  final bool phased;

  /// The day of a date-only [dueAt], as on Items (ADR 0032).
  final String? dueDate;
  const ProjectRow({
    required this.id,
    required this.title,
    this.outcome,
    this.areaId,
    required this.status,
    this.dueAt,
    required this.createdAt,
    required this.updatedAt,
    this.lastReviewedAt,
    required this.sequential,
    this.addedBy,
    this.defaultContextId,
    required this.phased,
    this.dueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    {
      map['status'] = Variable<String>(
        $ProjectsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    map['sequential'] = Variable<bool>(sequential);
    if (!nullToAbsent || addedBy != null) {
      map['added_by'] = Variable<String>(addedBy);
    }
    if (!nullToAbsent || defaultContextId != null) {
      map['default_context_id'] = Variable<String>(defaultContextId);
    }
    map['phased'] = Variable<bool>(phased);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    return map;
  }

  ProjectsCompanion toCompanion(bool nullToAbsent) {
    return ProjectsCompanion(
      id: Value(id),
      title: Value(title),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      status: Value(status),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      sequential: Value(sequential),
      addedBy: addedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(addedBy),
      defaultContextId: defaultContextId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultContextId),
      phased: Value(phased),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
    );
  }

  factory ProjectRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      status: serializer.fromJson<ProjectStatus>(json['status']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      sequential: serializer.fromJson<bool>(json['sequential']),
      addedBy: serializer.fromJson<String?>(json['addedBy']),
      defaultContextId: serializer.fromJson<String?>(json['defaultContextId']),
      phased: serializer.fromJson<bool>(json['phased']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'outcome': serializer.toJson<String?>(outcome),
      'areaId': serializer.toJson<String?>(areaId),
      'status': serializer.toJson<ProjectStatus>(status),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'sequential': serializer.toJson<bool>(sequential),
      'addedBy': serializer.toJson<String?>(addedBy),
      'defaultContextId': serializer.toJson<String?>(defaultContextId),
      'phased': serializer.toJson<bool>(phased),
      'dueDate': serializer.toJson<String?>(dueDate),
    };
  }

  ProjectRow copyWith({
    String? id,
    String? title,
    Value<String?> outcome = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    ProjectStatus? status,
    Value<DateTime?> dueAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    bool? sequential,
    Value<String?> addedBy = const Value.absent(),
    Value<String?> defaultContextId = const Value.absent(),
    bool? phased,
    Value<String?> dueDate = const Value.absent(),
  }) => ProjectRow(
    id: id ?? this.id,
    title: title ?? this.title,
    outcome: outcome.present ? outcome.value : this.outcome,
    areaId: areaId.present ? areaId.value : this.areaId,
    status: status ?? this.status,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    sequential: sequential ?? this.sequential,
    addedBy: addedBy.present ? addedBy.value : this.addedBy,
    defaultContextId: defaultContextId.present
        ? defaultContextId.value
        : this.defaultContextId,
    phased: phased ?? this.phased,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
  );
  ProjectRow copyWithCompanion(ProjectsCompanion data) {
    return ProjectRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      status: data.status.present ? data.status.value : this.status,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      sequential: data.sequential.present
          ? data.sequential.value
          : this.sequential,
      addedBy: data.addedBy.present ? data.addedBy.value : this.addedBy,
      defaultContextId: data.defaultContextId.present
          ? data.defaultContextId.value
          : this.defaultContextId,
      phased: data.phased.present ? data.phased.value : this.phased,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('outcome: $outcome, ')
          ..write('areaId: $areaId, ')
          ..write('status: $status, ')
          ..write('dueAt: $dueAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('sequential: $sequential, ')
          ..write('addedBy: $addedBy, ')
          ..write('defaultContextId: $defaultContextId, ')
          ..write('phased: $phased, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    outcome,
    areaId,
    status,
    dueAt,
    createdAt,
    updatedAt,
    lastReviewedAt,
    sequential,
    addedBy,
    defaultContextId,
    phased,
    dueDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.outcome == this.outcome &&
          other.areaId == this.areaId &&
          other.status == this.status &&
          other.dueAt == this.dueAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.sequential == this.sequential &&
          other.addedBy == this.addedBy &&
          other.defaultContextId == this.defaultContextId &&
          other.phased == this.phased &&
          other.dueDate == this.dueDate);
}

class ProjectsCompanion extends UpdateCompanion<ProjectRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> outcome;
  final Value<String?> areaId;
  final Value<ProjectStatus> status;
  final Value<DateTime?> dueAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<bool> sequential;
  final Value<String?> addedBy;
  final Value<String?> defaultContextId;
  final Value<bool> phased;
  final Value<String?> dueDate;
  final Value<int> rowid;
  const ProjectsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.outcome = const Value.absent(),
    this.areaId = const Value.absent(),
    this.status = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.sequential = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.defaultContextId = const Value.absent(),
    this.phased = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectsCompanion.insert({
    required String id,
    required String title,
    this.outcome = const Value.absent(),
    this.areaId = const Value.absent(),
    this.status = const Value.absent(),
    this.dueAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.lastReviewedAt = const Value.absent(),
    this.sequential = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.defaultContextId = const Value.absent(),
    this.phased = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ProjectRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? outcome,
    Expression<String>? areaId,
    Expression<String>? status,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<bool>? sequential,
    Expression<String>? addedBy,
    Expression<String>? defaultContextId,
    Expression<bool>? phased,
    Expression<String>? dueDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (outcome != null) 'outcome': outcome,
      if (areaId != null) 'area_id': areaId,
      if (status != null) 'status': status,
      if (dueAt != null) 'due_at': dueAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (sequential != null) 'sequential': sequential,
      if (addedBy != null) 'added_by': addedBy,
      if (defaultContextId != null) 'default_context_id': defaultContextId,
      if (phased != null) 'phased': phased,
      if (dueDate != null) 'due_date': dueDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? outcome,
    Value<String?>? areaId,
    Value<ProjectStatus>? status,
    Value<DateTime?>? dueAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? lastReviewedAt,
    Value<bool>? sequential,
    Value<String?>? addedBy,
    Value<String?>? defaultContextId,
    Value<bool>? phased,
    Value<String?>? dueDate,
    Value<int>? rowid,
  }) {
    return ProjectsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      outcome: outcome ?? this.outcome,
      areaId: areaId ?? this.areaId,
      status: status ?? this.status,
      dueAt: dueAt ?? this.dueAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      sequential: sequential ?? this.sequential,
      addedBy: addedBy ?? this.addedBy,
      defaultContextId: defaultContextId ?? this.defaultContextId,
      phased: phased ?? this.phased,
      dueDate: dueDate ?? this.dueDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ProjectsTable.$converterstatus.toSql(status.value),
      );
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (sequential.present) {
      map['sequential'] = Variable<bool>(sequential.value);
    }
    if (addedBy.present) {
      map['added_by'] = Variable<String>(addedBy.value);
    }
    if (defaultContextId.present) {
      map['default_context_id'] = Variable<String>(defaultContextId.value);
    }
    if (phased.present) {
      map['phased'] = Variable<bool>(phased.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('outcome: $outcome, ')
          ..write('areaId: $areaId, ')
          ..write('status: $status, ')
          ..write('dueAt: $dueAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('sequential: $sequential, ')
          ..write('addedBy: $addedBy, ')
          ..write('defaultContextId: $defaultContextId, ')
          ..write('phased: $phased, ')
          ..write('dueDate: $dueDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProjectSectionsTable extends ProjectSections
    with TableInfo<$ProjectSectionsTable, ProjectSectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProjectSectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES projects (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _oneAtATimeMeta = const VerificationMeta(
    'oneAtATime',
  );
  @override
  late final GeneratedColumn<bool> oneAtATime = GeneratedColumn<bool>(
    'one_at_a_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("one_at_a_time" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    projectId,
    title,
    sortOrder,
    oneAtATime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'project_sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProjectSectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    } else if (isInserting) {
      context.missing(_projectIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('one_at_a_time')) {
      context.handle(
        _oneAtATimeMeta,
        oneAtATime.isAcceptableOrUnknown(
          data['one_at_a_time']!,
          _oneAtATimeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProjectSectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProjectSectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      oneAtATime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}one_at_a_time'],
      )!,
    );
  }

  @override
  $ProjectSectionsTable createAlias(String alias) {
    return $ProjectSectionsTable(attachedDatabase, alias);
  }
}

class ProjectSectionRow extends DataClass
    implements Insertable<ProjectSectionRow> {
  final String id;
  final String projectId;
  final String title;
  final int sortOrder;
  final bool oneAtATime;
  const ProjectSectionRow({
    required this.id,
    required this.projectId,
    required this.title,
    required this.sortOrder,
    required this.oneAtATime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['project_id'] = Variable<String>(projectId);
    map['title'] = Variable<String>(title);
    map['sort_order'] = Variable<int>(sortOrder);
    map['one_at_a_time'] = Variable<bool>(oneAtATime);
    return map;
  }

  ProjectSectionsCompanion toCompanion(bool nullToAbsent) {
    return ProjectSectionsCompanion(
      id: Value(id),
      projectId: Value(projectId),
      title: Value(title),
      sortOrder: Value(sortOrder),
      oneAtATime: Value(oneAtATime),
    );
  }

  factory ProjectSectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProjectSectionRow(
      id: serializer.fromJson<String>(json['id']),
      projectId: serializer.fromJson<String>(json['projectId']),
      title: serializer.fromJson<String>(json['title']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      oneAtATime: serializer.fromJson<bool>(json['oneAtATime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'projectId': serializer.toJson<String>(projectId),
      'title': serializer.toJson<String>(title),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'oneAtATime': serializer.toJson<bool>(oneAtATime),
    };
  }

  ProjectSectionRow copyWith({
    String? id,
    String? projectId,
    String? title,
    int? sortOrder,
    bool? oneAtATime,
  }) => ProjectSectionRow(
    id: id ?? this.id,
    projectId: projectId ?? this.projectId,
    title: title ?? this.title,
    sortOrder: sortOrder ?? this.sortOrder,
    oneAtATime: oneAtATime ?? this.oneAtATime,
  );
  ProjectSectionRow copyWithCompanion(ProjectSectionsCompanion data) {
    return ProjectSectionRow(
      id: data.id.present ? data.id.value : this.id,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      title: data.title.present ? data.title.value : this.title,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      oneAtATime: data.oneAtATime.present
          ? data.oneAtATime.value
          : this.oneAtATime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSectionRow(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('oneAtATime: $oneAtATime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, projectId, title, sortOrder, oneAtATime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProjectSectionRow &&
          other.id == this.id &&
          other.projectId == this.projectId &&
          other.title == this.title &&
          other.sortOrder == this.sortOrder &&
          other.oneAtATime == this.oneAtATime);
}

class ProjectSectionsCompanion extends UpdateCompanion<ProjectSectionRow> {
  final Value<String> id;
  final Value<String> projectId;
  final Value<String> title;
  final Value<int> sortOrder;
  final Value<bool> oneAtATime;
  final Value<int> rowid;
  const ProjectSectionsCompanion({
    this.id = const Value.absent(),
    this.projectId = const Value.absent(),
    this.title = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.oneAtATime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProjectSectionsCompanion.insert({
    required String id,
    required String projectId,
    required String title,
    this.sortOrder = const Value.absent(),
    this.oneAtATime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       projectId = Value(projectId),
       title = Value(title);
  static Insertable<ProjectSectionRow> custom({
    Expression<String>? id,
    Expression<String>? projectId,
    Expression<String>? title,
    Expression<int>? sortOrder,
    Expression<bool>? oneAtATime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (projectId != null) 'project_id': projectId,
      if (title != null) 'title': title,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (oneAtATime != null) 'one_at_a_time': oneAtATime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProjectSectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? projectId,
    Value<String>? title,
    Value<int>? sortOrder,
    Value<bool>? oneAtATime,
    Value<int>? rowid,
  }) {
    return ProjectSectionsCompanion(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      title: title ?? this.title,
      sortOrder: sortOrder ?? this.sortOrder,
      oneAtATime: oneAtATime ?? this.oneAtATime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (oneAtATime.present) {
      map['one_at_a_time'] = Variable<bool>(oneAtATime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProjectSectionsCompanion(')
          ..write('id: $id, ')
          ..write('projectId: $projectId, ')
          ..write('title: $title, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('oneAtATime: $oneAtATime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('inbox'),
      ).withConverter<ItemStatus>($ItemsTable.$converterstatus);
  static const VerificationMeta _projectIdMeta = const VerificationMeta(
    'projectId',
  );
  @override
  late final GeneratedColumn<String> projectId = GeneratedColumn<String>(
    'project_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contextIdMeta = const VerificationMeta(
    'contextId',
  );
  @override
  late final GeneratedColumn<String> contextId = GeneratedColumn<String>(
    'context_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deferUntilMeta = const VerificationMeta(
    'deferUntil',
  );
  @override
  late final GeneratedColumn<DateTime> deferUntil = GeneratedColumn<DateTime>(
    'defer_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waitingOnMeta = const VerificationMeta(
    'waitingOn',
  );
  @override
  late final GeneratedColumn<String> waitingOn = GeneratedColumn<String>(
    'waiting_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Energy?, String> energy =
      GeneratedColumn<String>(
        'energy',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Energy?>($ItemsTable.$converterenergyn);
  static const VerificationMeta _timeEstimateMinutesMeta =
      const VerificationMeta('timeEstimateMinutes');
  @override
  late final GeneratedColumn<int> timeEstimateMinutes = GeneratedColumn<int>(
    'time_estimate_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isTwoMinMeta = const VerificationMeta(
    'isTwoMin',
  );
  @override
  late final GeneratedColumn<bool> isTwoMin = GeneratedColumn<bool>(
    'is_two_min',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_two_min" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  late final GeneratedColumnWithTypeConverter<ItemStatus?, String>
  previousStatus = GeneratedColumn<String>(
    'previous_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ItemStatus?>($ItemsTable.$converterpreviousStatusn);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _projectSortOrderMeta = const VerificationMeta(
    'projectSortOrder',
  );
  @override
  late final GeneratedColumn<int> projectSortOrder = GeneratedColumn<int>(
    'project_sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Recurrence?, String> recurrence =
      GeneratedColumn<String>(
        'recurrence',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Recurrence?>($ItemsTable.$converterrecurrencen);
  static const VerificationMeta _recurrenceIntervalMeta =
      const VerificationMeta('recurrenceInterval');
  @override
  late final GeneratedColumn<int> recurrenceInterval = GeneratedColumn<int>(
    'recurrence_interval',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _recurrenceUntilMeta = const VerificationMeta(
    'recurrenceUntil',
  );
  @override
  late final GeneratedColumn<DateTime> recurrenceUntil =
      GeneratedColumn<DateTime>(
        'recurrence_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _recurrenceCountMeta = const VerificationMeta(
    'recurrenceCount',
  );
  @override
  late final GeneratedColumn<int> recurrenceCount = GeneratedColumn<int>(
    'recurrence_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceDoneCountMeta =
      const VerificationMeta('recurrenceDoneCount');
  @override
  late final GeneratedColumn<int> recurrenceDoneCount = GeneratedColumn<int>(
    'recurrence_done_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recurrenceByWeekdaysMeta =
      const VerificationMeta('recurrenceByWeekdays');
  @override
  late final GeneratedColumn<String> recurrenceByWeekdays =
      GeneratedColumn<String>(
        'recurrence_by_weekdays',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _recurrenceMonthlyWeekMeta =
      const VerificationMeta('recurrenceMonthlyWeek');
  @override
  late final GeneratedColumn<int> recurrenceMonthlyWeek = GeneratedColumn<int>(
    'recurrence_monthly_week',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceMonthlyWeekdayMeta =
      const VerificationMeta('recurrenceMonthlyWeekday');
  @override
  late final GeneratedColumn<int> recurrenceMonthlyWeekday =
      GeneratedColumn<int>(
        'recurrence_monthly_weekday',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _calendarEventIdMeta = const VerificationMeta(
    'calendarEventId',
  );
  @override
  late final GeneratedColumn<String> calendarEventId = GeneratedColumn<String>(
    'calendar_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _focusedAtMeta = const VerificationMeta(
    'focusedAt',
  );
  @override
  late final GeneratedColumn<DateTime> focusedAt = GeneratedColumn<DateTime>(
    'focused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES areas (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActionPriority?, String>
  priority = GeneratedColumn<String>(
    'priority',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<ActionPriority?>($ItemsTable.$converterpriorityn);
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES project_sections (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _isAppointmentMeta = const VerificationMeta(
    'isAppointment',
  );
  @override
  late final GeneratedColumn<bool> isAppointment = GeneratedColumn<bool>(
    'is_appointment',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_appointment" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isAllDayMeta = const VerificationMeta(
    'isAllDay',
  );
  @override
  late final GeneratedColumn<bool> isAllDay = GeneratedColumn<bool>(
    'is_all_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_all_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _focusRankMeta = const VerificationMeta(
    'focusRank',
  );
  @override
  late final GeneratedColumn<int> focusRank = GeneratedColumn<int>(
    'focus_rank',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedByMeta = const VerificationMeta(
    'addedBy',
  );
  @override
  late final GeneratedColumn<String> addedBy = GeneratedColumn<String>(
    'added_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deferDateMeta = const VerificationMeta(
    'deferDate',
  );
  @override
  late final GeneratedColumn<String> deferDate = GeneratedColumn<String>(
    'defer_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recurrenceUntilDateMeta =
      const VerificationMeta('recurrenceUntilDate');
  @override
  late final GeneratedColumn<String> recurrenceUntilDate =
      GeneratedColumn<String>(
        'recurrence_until_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    notes,
    status,
    projectId,
    contextId,
    dueAt,
    deferUntil,
    waitingOn,
    energy,
    timeEstimateMinutes,
    isTwoMin,
    createdAt,
    updatedAt,
    completedAt,
    previousStatus,
    sortOrder,
    projectSortOrder,
    recurrence,
    recurrenceInterval,
    recurrenceUntil,
    recurrenceCount,
    recurrenceDoneCount,
    recurrenceByWeekdays,
    recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday,
    calendarEventId,
    searchText,
    focusedAt,
    areaId,
    priority,
    sectionId,
    isAppointment,
    isAllDay,
    focusRank,
    addedBy,
    dueDate,
    deferDate,
    recurrenceUntilDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('project_id')) {
      context.handle(
        _projectIdMeta,
        projectId.isAcceptableOrUnknown(data['project_id']!, _projectIdMeta),
      );
    }
    if (data.containsKey('context_id')) {
      context.handle(
        _contextIdMeta,
        contextId.isAcceptableOrUnknown(data['context_id']!, _contextIdMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    }
    if (data.containsKey('defer_until')) {
      context.handle(
        _deferUntilMeta,
        deferUntil.isAcceptableOrUnknown(data['defer_until']!, _deferUntilMeta),
      );
    }
    if (data.containsKey('waiting_on')) {
      context.handle(
        _waitingOnMeta,
        waitingOn.isAcceptableOrUnknown(data['waiting_on']!, _waitingOnMeta),
      );
    }
    if (data.containsKey('time_estimate_minutes')) {
      context.handle(
        _timeEstimateMinutesMeta,
        timeEstimateMinutes.isAcceptableOrUnknown(
          data['time_estimate_minutes']!,
          _timeEstimateMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_two_min')) {
      context.handle(
        _isTwoMinMeta,
        isTwoMin.isAcceptableOrUnknown(data['is_two_min']!, _isTwoMinMeta),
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
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('project_sort_order')) {
      context.handle(
        _projectSortOrderMeta,
        projectSortOrder.isAcceptableOrUnknown(
          data['project_sort_order']!,
          _projectSortOrderMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_interval')) {
      context.handle(
        _recurrenceIntervalMeta,
        recurrenceInterval.isAcceptableOrUnknown(
          data['recurrence_interval']!,
          _recurrenceIntervalMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_until')) {
      context.handle(
        _recurrenceUntilMeta,
        recurrenceUntil.isAcceptableOrUnknown(
          data['recurrence_until']!,
          _recurrenceUntilMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_count')) {
      context.handle(
        _recurrenceCountMeta,
        recurrenceCount.isAcceptableOrUnknown(
          data['recurrence_count']!,
          _recurrenceCountMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_done_count')) {
      context.handle(
        _recurrenceDoneCountMeta,
        recurrenceDoneCount.isAcceptableOrUnknown(
          data['recurrence_done_count']!,
          _recurrenceDoneCountMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_by_weekdays')) {
      context.handle(
        _recurrenceByWeekdaysMeta,
        recurrenceByWeekdays.isAcceptableOrUnknown(
          data['recurrence_by_weekdays']!,
          _recurrenceByWeekdaysMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_monthly_week')) {
      context.handle(
        _recurrenceMonthlyWeekMeta,
        recurrenceMonthlyWeek.isAcceptableOrUnknown(
          data['recurrence_monthly_week']!,
          _recurrenceMonthlyWeekMeta,
        ),
      );
    }
    if (data.containsKey('recurrence_monthly_weekday')) {
      context.handle(
        _recurrenceMonthlyWeekdayMeta,
        recurrenceMonthlyWeekday.isAcceptableOrUnknown(
          data['recurrence_monthly_weekday']!,
          _recurrenceMonthlyWeekdayMeta,
        ),
      );
    }
    if (data.containsKey('calendar_event_id')) {
      context.handle(
        _calendarEventIdMeta,
        calendarEventId.isAcceptableOrUnknown(
          data['calendar_event_id']!,
          _calendarEventIdMeta,
        ),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    if (data.containsKey('focused_at')) {
      context.handle(
        _focusedAtMeta,
        focusedAt.isAcceptableOrUnknown(data['focused_at']!, _focusedAtMeta),
      );
    }
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    }
    if (data.containsKey('is_appointment')) {
      context.handle(
        _isAppointmentMeta,
        isAppointment.isAcceptableOrUnknown(
          data['is_appointment']!,
          _isAppointmentMeta,
        ),
      );
    }
    if (data.containsKey('is_all_day')) {
      context.handle(
        _isAllDayMeta,
        isAllDay.isAcceptableOrUnknown(data['is_all_day']!, _isAllDayMeta),
      );
    }
    if (data.containsKey('focus_rank')) {
      context.handle(
        _focusRankMeta,
        focusRank.isAcceptableOrUnknown(data['focus_rank']!, _focusRankMeta),
      );
    }
    if (data.containsKey('added_by')) {
      context.handle(
        _addedByMeta,
        addedBy.isAcceptableOrUnknown(data['added_by']!, _addedByMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('defer_date')) {
      context.handle(
        _deferDateMeta,
        deferDate.isAcceptableOrUnknown(data['defer_date']!, _deferDateMeta),
      );
    }
    if (data.containsKey('recurrence_until_date')) {
      context.handle(
        _recurrenceUntilDateMeta,
        recurrenceUntilDate.isAcceptableOrUnknown(
          data['recurrence_until_date']!,
          _recurrenceUntilDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      status: $ItemsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      projectId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}project_id'],
      ),
      contextId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}context_id'],
      ),
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      ),
      deferUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}defer_until'],
      ),
      waitingOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}waiting_on'],
      ),
      energy: $ItemsTable.$converterenergyn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}energy'],
        ),
      ),
      timeEstimateMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_estimate_minutes'],
      ),
      isTwoMin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_two_min'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      previousStatus: $ItemsTable.$converterpreviousStatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}previous_status'],
        ),
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      projectSortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}project_sort_order'],
      )!,
      recurrence: $ItemsTable.$converterrecurrencen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recurrence'],
        ),
      ),
      recurrenceInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_interval'],
      )!,
      recurrenceUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recurrence_until'],
      ),
      recurrenceCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_count'],
      ),
      recurrenceDoneCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_done_count'],
      )!,
      recurrenceByWeekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_by_weekdays'],
      ),
      recurrenceMonthlyWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_monthly_week'],
      ),
      recurrenceMonthlyWeekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurrence_monthly_weekday'],
      ),
      calendarEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_event_id'],
      ),
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
      focusedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}focused_at'],
      ),
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      ),
      priority: $ItemsTable.$converterpriorityn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priority'],
        ),
      ),
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      ),
      isAppointment: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_appointment'],
      )!,
      isAllDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_all_day'],
      )!,
      focusRank: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}focus_rank'],
      ),
      addedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}added_by'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      ),
      deferDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defer_date'],
      ),
      recurrenceUntilDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recurrence_until_date'],
      ),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<ItemStatus, String> $converterstatus =
      const ItemStatusConverter();
  static TypeConverter<Energy, String> $converterenergy =
      const EnergyConverter();
  static TypeConverter<Energy?, String?> $converterenergyn =
      NullAwareTypeConverter.wrap($converterenergy);
  static TypeConverter<ItemStatus, String> $converterpreviousStatus =
      const ItemStatusConverter();
  static TypeConverter<ItemStatus?, String?> $converterpreviousStatusn =
      NullAwareTypeConverter.wrap($converterpreviousStatus);
  static TypeConverter<Recurrence, String> $converterrecurrence =
      const RecurrenceConverter();
  static TypeConverter<Recurrence?, String?> $converterrecurrencen =
      NullAwareTypeConverter.wrap($converterrecurrence);
  static JsonTypeConverter2<ActionPriority, String, String> $converterpriority =
      const EnumNameConverter<ActionPriority>(ActionPriority.values);
  static JsonTypeConverter2<ActionPriority?, String?, String?>
  $converterpriorityn = JsonTypeConverter2.asNullable($converterpriority);
}

class ItemRow extends DataClass implements Insertable<ItemRow> {
  final String id;
  final String title;
  final String? notes;
  final ItemStatus status;
  final String? projectId;
  final String? contextId;
  final DateTime? dueAt;
  final DateTime? deferUntil;
  final String? waitingOn;
  final Energy? energy;
  final int? timeEstimateMinutes;
  final bool isTwoMin;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final ItemStatus? previousStatus;
  final int sortOrder;

  /// Manual order within the owning project (isolated from [sortOrder], the
  /// Do/Engage key). Non-nullable with a `0` default so the v8→v9
  /// `addColumn` backfills every existing row to `0` — equivalent to the
  /// pre-feature `createdAt`-only project ordering until the first reorder.
  final int projectSortOrder;
  final Recurrence? recurrence;
  final int recurrenceInterval;

  /// Recurrence end condition. [recurrenceUntil] stops the series after this
  /// date; [recurrenceCount] caps total occurrences; [recurrenceDoneCount]
  /// tracks how many have completed so the cap can be enforced. Both caps
  /// null = repeats indefinitely.
  final DateTime? recurrenceUntil;
  final int? recurrenceCount;
  final int recurrenceDoneCount;

  /// Structured pattern qualifiers. [recurrenceByWeekdays] is a CSV of
  /// weekday ints (1=Mon..7=Sun) for weekly rules; null/empty = anchor's
  /// own weekday. [recurrenceMonthlyWeek] (1..5 or -1=last) +
  /// [recurrenceMonthlyWeekday] express "Nth weekday of month"; both null =
  /// day-of-month. See domain RecurrenceRule.
  final String? recurrenceByWeekdays;
  final int? recurrenceMonthlyWeek;
  final int? recurrenceMonthlyWeekday;

  /// Platform event id of the calendar event this item is mirrored to, if
  /// any. Owned by the calendar-sync feature; lets mirror-out update the
  /// same event in place instead of duplicating it on every run.
  final String? calendarEventId;

  /// Derived, normalised "title\nnotes" for accent/case-insensitive search
  /// (see core/search_text.dart). Never read back into the `Item` entity —
  /// a persistence concern only. Kept in sync exclusively via
  /// `ItemMapper.toCompanion()`, which recomputes it on every upsert; the
  /// partial updates (markCompleted/reopen/setCalendarEventId) don't touch
  /// title/notes, so they correctly leave this untouched.
  final String searchText;

  /// When the Item was committed to Today (ADR 0007). In Today while this
  /// falls on the current local day; an earlier day means carried over.
  final DateTime? focusedAt;
  final String? areaId;
  final ActionPriority? priority;

  /// The project section this Item is grouped under (ADR 0015). Deleting the
  /// section ungroups its Items rather than deleting them.
  final String? sectionId;

  /// Attendance-only Calendar item that completes itself once ended
  /// (ADR 0016). Defaults to `false`, so the v23→v24 column add keeps every
  /// existing Calendar item an action that waits to be checked off.
  final bool isAppointment;

  /// Calendar item for a day, not a time (ADR 0019); its day is [dueDate]
  /// (ADR 0032). Defaults to `false`, so the v24→v25 column add keeps every
  /// existing Calendar item timed.
  final bool isAllDay;

  /// The user's manual place in Today (ADR 0021), lowest first. Only read
  /// while [focusedAt] is set; a fresh star clears it so the Item joins the
  /// end of Today. Null for every row the v29→v30 column add touches.
  final int? focusRank;

  /// The AI assistant that captured the Item, by its client name ("Claude
  /// Code"; ADR 0023 §7). Null for everything the person added. Synced, so
  /// other devices show where an Inbox item came from.
  final String? addedBy;

  /// The day of a date-only [dueAt], [deferUntil] and [recurrenceUntil]
  /// (ADR 0032), `YYYY-MM-DD`: the same day in every time zone. The instant
  /// column beside each then holds that day's local midnight where it was
  /// saved, for versions before schema v37, the home-screen widget's quick
  /// checks and `IS NULL` tests; this version reads the day. Null: the
  /// instant is a moment (or there is no value). Empty: written by a version
  /// before v37 and received through sync, so the instant is read as such
  /// versions read it, until this device saves the Item again. Kept last,
  /// matching the v36 → v37 column add.
  final String? dueDate;
  final String? deferDate;
  final String? recurrenceUntilDate;
  const ItemRow({
    required this.id,
    required this.title,
    this.notes,
    required this.status,
    this.projectId,
    this.contextId,
    this.dueAt,
    this.deferUntil,
    this.waitingOn,
    this.energy,
    this.timeEstimateMinutes,
    required this.isTwoMin,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.previousStatus,
    required this.sortOrder,
    required this.projectSortOrder,
    this.recurrence,
    required this.recurrenceInterval,
    this.recurrenceUntil,
    this.recurrenceCount,
    required this.recurrenceDoneCount,
    this.recurrenceByWeekdays,
    this.recurrenceMonthlyWeek,
    this.recurrenceMonthlyWeekday,
    this.calendarEventId,
    required this.searchText,
    this.focusedAt,
    this.areaId,
    this.priority,
    this.sectionId,
    required this.isAppointment,
    required this.isAllDay,
    this.focusRank,
    this.addedBy,
    this.dueDate,
    this.deferDate,
    this.recurrenceUntilDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    {
      map['status'] = Variable<String>(
        $ItemsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || projectId != null) {
      map['project_id'] = Variable<String>(projectId);
    }
    if (!nullToAbsent || contextId != null) {
      map['context_id'] = Variable<String>(contextId);
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<DateTime>(dueAt);
    }
    if (!nullToAbsent || deferUntil != null) {
      map['defer_until'] = Variable<DateTime>(deferUntil);
    }
    if (!nullToAbsent || waitingOn != null) {
      map['waiting_on'] = Variable<String>(waitingOn);
    }
    if (!nullToAbsent || energy != null) {
      map['energy'] = Variable<String>(
        $ItemsTable.$converterenergyn.toSql(energy),
      );
    }
    if (!nullToAbsent || timeEstimateMinutes != null) {
      map['time_estimate_minutes'] = Variable<int>(timeEstimateMinutes);
    }
    map['is_two_min'] = Variable<bool>(isTwoMin);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || previousStatus != null) {
      map['previous_status'] = Variable<String>(
        $ItemsTable.$converterpreviousStatusn.toSql(previousStatus),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['project_sort_order'] = Variable<int>(projectSortOrder);
    if (!nullToAbsent || recurrence != null) {
      map['recurrence'] = Variable<String>(
        $ItemsTable.$converterrecurrencen.toSql(recurrence),
      );
    }
    map['recurrence_interval'] = Variable<int>(recurrenceInterval);
    if (!nullToAbsent || recurrenceUntil != null) {
      map['recurrence_until'] = Variable<DateTime>(recurrenceUntil);
    }
    if (!nullToAbsent || recurrenceCount != null) {
      map['recurrence_count'] = Variable<int>(recurrenceCount);
    }
    map['recurrence_done_count'] = Variable<int>(recurrenceDoneCount);
    if (!nullToAbsent || recurrenceByWeekdays != null) {
      map['recurrence_by_weekdays'] = Variable<String>(recurrenceByWeekdays);
    }
    if (!nullToAbsent || recurrenceMonthlyWeek != null) {
      map['recurrence_monthly_week'] = Variable<int>(recurrenceMonthlyWeek);
    }
    if (!nullToAbsent || recurrenceMonthlyWeekday != null) {
      map['recurrence_monthly_weekday'] = Variable<int>(
        recurrenceMonthlyWeekday,
      );
    }
    if (!nullToAbsent || calendarEventId != null) {
      map['calendar_event_id'] = Variable<String>(calendarEventId);
    }
    map['search_text'] = Variable<String>(searchText);
    if (!nullToAbsent || focusedAt != null) {
      map['focused_at'] = Variable<DateTime>(focusedAt);
    }
    if (!nullToAbsent || areaId != null) {
      map['area_id'] = Variable<String>(areaId);
    }
    if (!nullToAbsent || priority != null) {
      map['priority'] = Variable<String>(
        $ItemsTable.$converterpriorityn.toSql(priority),
      );
    }
    if (!nullToAbsent || sectionId != null) {
      map['section_id'] = Variable<String>(sectionId);
    }
    map['is_appointment'] = Variable<bool>(isAppointment);
    map['is_all_day'] = Variable<bool>(isAllDay);
    if (!nullToAbsent || focusRank != null) {
      map['focus_rank'] = Variable<int>(focusRank);
    }
    if (!nullToAbsent || addedBy != null) {
      map['added_by'] = Variable<String>(addedBy);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(dueDate);
    }
    if (!nullToAbsent || deferDate != null) {
      map['defer_date'] = Variable<String>(deferDate);
    }
    if (!nullToAbsent || recurrenceUntilDate != null) {
      map['recurrence_until_date'] = Variable<String>(recurrenceUntilDate);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      title: Value(title),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      status: Value(status),
      projectId: projectId == null && nullToAbsent
          ? const Value.absent()
          : Value(projectId),
      contextId: contextId == null && nullToAbsent
          ? const Value.absent()
          : Value(contextId),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      deferUntil: deferUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(deferUntil),
      waitingOn: waitingOn == null && nullToAbsent
          ? const Value.absent()
          : Value(waitingOn),
      energy: energy == null && nullToAbsent
          ? const Value.absent()
          : Value(energy),
      timeEstimateMinutes: timeEstimateMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(timeEstimateMinutes),
      isTwoMin: Value(isTwoMin),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      previousStatus: previousStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStatus),
      sortOrder: Value(sortOrder),
      projectSortOrder: Value(projectSortOrder),
      recurrence: recurrence == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrence),
      recurrenceInterval: Value(recurrenceInterval),
      recurrenceUntil: recurrenceUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceUntil),
      recurrenceCount: recurrenceCount == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceCount),
      recurrenceDoneCount: Value(recurrenceDoneCount),
      recurrenceByWeekdays: recurrenceByWeekdays == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceByWeekdays),
      recurrenceMonthlyWeek: recurrenceMonthlyWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceMonthlyWeek),
      recurrenceMonthlyWeekday: recurrenceMonthlyWeekday == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceMonthlyWeekday),
      calendarEventId: calendarEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(calendarEventId),
      searchText: Value(searchText),
      focusedAt: focusedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(focusedAt),
      areaId: areaId == null && nullToAbsent
          ? const Value.absent()
          : Value(areaId),
      priority: priority == null && nullToAbsent
          ? const Value.absent()
          : Value(priority),
      sectionId: sectionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sectionId),
      isAppointment: Value(isAppointment),
      isAllDay: Value(isAllDay),
      focusRank: focusRank == null && nullToAbsent
          ? const Value.absent()
          : Value(focusRank),
      addedBy: addedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(addedBy),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      deferDate: deferDate == null && nullToAbsent
          ? const Value.absent()
          : Value(deferDate),
      recurrenceUntilDate: recurrenceUntilDate == null && nullToAbsent
          ? const Value.absent()
          : Value(recurrenceUntilDate),
    );
  }

  factory ItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String?>(json['notes']),
      status: serializer.fromJson<ItemStatus>(json['status']),
      projectId: serializer.fromJson<String?>(json['projectId']),
      contextId: serializer.fromJson<String?>(json['contextId']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      deferUntil: serializer.fromJson<DateTime?>(json['deferUntil']),
      waitingOn: serializer.fromJson<String?>(json['waitingOn']),
      energy: serializer.fromJson<Energy?>(json['energy']),
      timeEstimateMinutes: serializer.fromJson<int?>(
        json['timeEstimateMinutes'],
      ),
      isTwoMin: serializer.fromJson<bool>(json['isTwoMin']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      previousStatus: serializer.fromJson<ItemStatus?>(json['previousStatus']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      projectSortOrder: serializer.fromJson<int>(json['projectSortOrder']),
      recurrence: serializer.fromJson<Recurrence?>(json['recurrence']),
      recurrenceInterval: serializer.fromJson<int>(json['recurrenceInterval']),
      recurrenceUntil: serializer.fromJson<DateTime?>(json['recurrenceUntil']),
      recurrenceCount: serializer.fromJson<int?>(json['recurrenceCount']),
      recurrenceDoneCount: serializer.fromJson<int>(
        json['recurrenceDoneCount'],
      ),
      recurrenceByWeekdays: serializer.fromJson<String?>(
        json['recurrenceByWeekdays'],
      ),
      recurrenceMonthlyWeek: serializer.fromJson<int?>(
        json['recurrenceMonthlyWeek'],
      ),
      recurrenceMonthlyWeekday: serializer.fromJson<int?>(
        json['recurrenceMonthlyWeekday'],
      ),
      calendarEventId: serializer.fromJson<String?>(json['calendarEventId']),
      searchText: serializer.fromJson<String>(json['searchText']),
      focusedAt: serializer.fromJson<DateTime?>(json['focusedAt']),
      areaId: serializer.fromJson<String?>(json['areaId']),
      priority: $ItemsTable.$converterpriorityn.fromJson(
        serializer.fromJson<String?>(json['priority']),
      ),
      sectionId: serializer.fromJson<String?>(json['sectionId']),
      isAppointment: serializer.fromJson<bool>(json['isAppointment']),
      isAllDay: serializer.fromJson<bool>(json['isAllDay']),
      focusRank: serializer.fromJson<int?>(json['focusRank']),
      addedBy: serializer.fromJson<String?>(json['addedBy']),
      dueDate: serializer.fromJson<String?>(json['dueDate']),
      deferDate: serializer.fromJson<String?>(json['deferDate']),
      recurrenceUntilDate: serializer.fromJson<String?>(
        json['recurrenceUntilDate'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String?>(notes),
      'status': serializer.toJson<ItemStatus>(status),
      'projectId': serializer.toJson<String?>(projectId),
      'contextId': serializer.toJson<String?>(contextId),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'deferUntil': serializer.toJson<DateTime?>(deferUntil),
      'waitingOn': serializer.toJson<String?>(waitingOn),
      'energy': serializer.toJson<Energy?>(energy),
      'timeEstimateMinutes': serializer.toJson<int?>(timeEstimateMinutes),
      'isTwoMin': serializer.toJson<bool>(isTwoMin),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'previousStatus': serializer.toJson<ItemStatus?>(previousStatus),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'projectSortOrder': serializer.toJson<int>(projectSortOrder),
      'recurrence': serializer.toJson<Recurrence?>(recurrence),
      'recurrenceInterval': serializer.toJson<int>(recurrenceInterval),
      'recurrenceUntil': serializer.toJson<DateTime?>(recurrenceUntil),
      'recurrenceCount': serializer.toJson<int?>(recurrenceCount),
      'recurrenceDoneCount': serializer.toJson<int>(recurrenceDoneCount),
      'recurrenceByWeekdays': serializer.toJson<String?>(recurrenceByWeekdays),
      'recurrenceMonthlyWeek': serializer.toJson<int?>(recurrenceMonthlyWeek),
      'recurrenceMonthlyWeekday': serializer.toJson<int?>(
        recurrenceMonthlyWeekday,
      ),
      'calendarEventId': serializer.toJson<String?>(calendarEventId),
      'searchText': serializer.toJson<String>(searchText),
      'focusedAt': serializer.toJson<DateTime?>(focusedAt),
      'areaId': serializer.toJson<String?>(areaId),
      'priority': serializer.toJson<String?>(
        $ItemsTable.$converterpriorityn.toJson(priority),
      ),
      'sectionId': serializer.toJson<String?>(sectionId),
      'isAppointment': serializer.toJson<bool>(isAppointment),
      'isAllDay': serializer.toJson<bool>(isAllDay),
      'focusRank': serializer.toJson<int?>(focusRank),
      'addedBy': serializer.toJson<String?>(addedBy),
      'dueDate': serializer.toJson<String?>(dueDate),
      'deferDate': serializer.toJson<String?>(deferDate),
      'recurrenceUntilDate': serializer.toJson<String?>(recurrenceUntilDate),
    };
  }

  ItemRow copyWith({
    String? id,
    String? title,
    Value<String?> notes = const Value.absent(),
    ItemStatus? status,
    Value<String?> projectId = const Value.absent(),
    Value<String?> contextId = const Value.absent(),
    Value<DateTime?> dueAt = const Value.absent(),
    Value<DateTime?> deferUntil = const Value.absent(),
    Value<String?> waitingOn = const Value.absent(),
    Value<Energy?> energy = const Value.absent(),
    Value<int?> timeEstimateMinutes = const Value.absent(),
    bool? isTwoMin,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<ItemStatus?> previousStatus = const Value.absent(),
    int? sortOrder,
    int? projectSortOrder,
    Value<Recurrence?> recurrence = const Value.absent(),
    int? recurrenceInterval,
    Value<DateTime?> recurrenceUntil = const Value.absent(),
    Value<int?> recurrenceCount = const Value.absent(),
    int? recurrenceDoneCount,
    Value<String?> recurrenceByWeekdays = const Value.absent(),
    Value<int?> recurrenceMonthlyWeek = const Value.absent(),
    Value<int?> recurrenceMonthlyWeekday = const Value.absent(),
    Value<String?> calendarEventId = const Value.absent(),
    String? searchText,
    Value<DateTime?> focusedAt = const Value.absent(),
    Value<String?> areaId = const Value.absent(),
    Value<ActionPriority?> priority = const Value.absent(),
    Value<String?> sectionId = const Value.absent(),
    bool? isAppointment,
    bool? isAllDay,
    Value<int?> focusRank = const Value.absent(),
    Value<String?> addedBy = const Value.absent(),
    Value<String?> dueDate = const Value.absent(),
    Value<String?> deferDate = const Value.absent(),
    Value<String?> recurrenceUntilDate = const Value.absent(),
  }) => ItemRow(
    id: id ?? this.id,
    title: title ?? this.title,
    notes: notes.present ? notes.value : this.notes,
    status: status ?? this.status,
    projectId: projectId.present ? projectId.value : this.projectId,
    contextId: contextId.present ? contextId.value : this.contextId,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    deferUntil: deferUntil.present ? deferUntil.value : this.deferUntil,
    waitingOn: waitingOn.present ? waitingOn.value : this.waitingOn,
    energy: energy.present ? energy.value : this.energy,
    timeEstimateMinutes: timeEstimateMinutes.present
        ? timeEstimateMinutes.value
        : this.timeEstimateMinutes,
    isTwoMin: isTwoMin ?? this.isTwoMin,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    previousStatus: previousStatus.present
        ? previousStatus.value
        : this.previousStatus,
    sortOrder: sortOrder ?? this.sortOrder,
    projectSortOrder: projectSortOrder ?? this.projectSortOrder,
    recurrence: recurrence.present ? recurrence.value : this.recurrence,
    recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
    recurrenceUntil: recurrenceUntil.present
        ? recurrenceUntil.value
        : this.recurrenceUntil,
    recurrenceCount: recurrenceCount.present
        ? recurrenceCount.value
        : this.recurrenceCount,
    recurrenceDoneCount: recurrenceDoneCount ?? this.recurrenceDoneCount,
    recurrenceByWeekdays: recurrenceByWeekdays.present
        ? recurrenceByWeekdays.value
        : this.recurrenceByWeekdays,
    recurrenceMonthlyWeek: recurrenceMonthlyWeek.present
        ? recurrenceMonthlyWeek.value
        : this.recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday: recurrenceMonthlyWeekday.present
        ? recurrenceMonthlyWeekday.value
        : this.recurrenceMonthlyWeekday,
    calendarEventId: calendarEventId.present
        ? calendarEventId.value
        : this.calendarEventId,
    searchText: searchText ?? this.searchText,
    focusedAt: focusedAt.present ? focusedAt.value : this.focusedAt,
    areaId: areaId.present ? areaId.value : this.areaId,
    priority: priority.present ? priority.value : this.priority,
    sectionId: sectionId.present ? sectionId.value : this.sectionId,
    isAppointment: isAppointment ?? this.isAppointment,
    isAllDay: isAllDay ?? this.isAllDay,
    focusRank: focusRank.present ? focusRank.value : this.focusRank,
    addedBy: addedBy.present ? addedBy.value : this.addedBy,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    deferDate: deferDate.present ? deferDate.value : this.deferDate,
    recurrenceUntilDate: recurrenceUntilDate.present
        ? recurrenceUntilDate.value
        : this.recurrenceUntilDate,
  );
  ItemRow copyWithCompanion(ItemsCompanion data) {
    return ItemRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      status: data.status.present ? data.status.value : this.status,
      projectId: data.projectId.present ? data.projectId.value : this.projectId,
      contextId: data.contextId.present ? data.contextId.value : this.contextId,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      deferUntil: data.deferUntil.present
          ? data.deferUntil.value
          : this.deferUntil,
      waitingOn: data.waitingOn.present ? data.waitingOn.value : this.waitingOn,
      energy: data.energy.present ? data.energy.value : this.energy,
      timeEstimateMinutes: data.timeEstimateMinutes.present
          ? data.timeEstimateMinutes.value
          : this.timeEstimateMinutes,
      isTwoMin: data.isTwoMin.present ? data.isTwoMin.value : this.isTwoMin,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      previousStatus: data.previousStatus.present
          ? data.previousStatus.value
          : this.previousStatus,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      projectSortOrder: data.projectSortOrder.present
          ? data.projectSortOrder.value
          : this.projectSortOrder,
      recurrence: data.recurrence.present
          ? data.recurrence.value
          : this.recurrence,
      recurrenceInterval: data.recurrenceInterval.present
          ? data.recurrenceInterval.value
          : this.recurrenceInterval,
      recurrenceUntil: data.recurrenceUntil.present
          ? data.recurrenceUntil.value
          : this.recurrenceUntil,
      recurrenceCount: data.recurrenceCount.present
          ? data.recurrenceCount.value
          : this.recurrenceCount,
      recurrenceDoneCount: data.recurrenceDoneCount.present
          ? data.recurrenceDoneCount.value
          : this.recurrenceDoneCount,
      recurrenceByWeekdays: data.recurrenceByWeekdays.present
          ? data.recurrenceByWeekdays.value
          : this.recurrenceByWeekdays,
      recurrenceMonthlyWeek: data.recurrenceMonthlyWeek.present
          ? data.recurrenceMonthlyWeek.value
          : this.recurrenceMonthlyWeek,
      recurrenceMonthlyWeekday: data.recurrenceMonthlyWeekday.present
          ? data.recurrenceMonthlyWeekday.value
          : this.recurrenceMonthlyWeekday,
      calendarEventId: data.calendarEventId.present
          ? data.calendarEventId.value
          : this.calendarEventId,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
      focusedAt: data.focusedAt.present ? data.focusedAt.value : this.focusedAt,
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      priority: data.priority.present ? data.priority.value : this.priority,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
      isAppointment: data.isAppointment.present
          ? data.isAppointment.value
          : this.isAppointment,
      isAllDay: data.isAllDay.present ? data.isAllDay.value : this.isAllDay,
      focusRank: data.focusRank.present ? data.focusRank.value : this.focusRank,
      addedBy: data.addedBy.present ? data.addedBy.value : this.addedBy,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      deferDate: data.deferDate.present ? data.deferDate.value : this.deferDate,
      recurrenceUntilDate: data.recurrenceUntilDate.present
          ? data.recurrenceUntilDate.value
          : this.recurrenceUntilDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('projectId: $projectId, ')
          ..write('contextId: $contextId, ')
          ..write('dueAt: $dueAt, ')
          ..write('deferUntil: $deferUntil, ')
          ..write('waitingOn: $waitingOn, ')
          ..write('energy: $energy, ')
          ..write('timeEstimateMinutes: $timeEstimateMinutes, ')
          ..write('isTwoMin: $isTwoMin, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('projectSortOrder: $projectSortOrder, ')
          ..write('recurrence: $recurrence, ')
          ..write('recurrenceInterval: $recurrenceInterval, ')
          ..write('recurrenceUntil: $recurrenceUntil, ')
          ..write('recurrenceCount: $recurrenceCount, ')
          ..write('recurrenceDoneCount: $recurrenceDoneCount, ')
          ..write('recurrenceByWeekdays: $recurrenceByWeekdays, ')
          ..write('recurrenceMonthlyWeek: $recurrenceMonthlyWeek, ')
          ..write('recurrenceMonthlyWeekday: $recurrenceMonthlyWeekday, ')
          ..write('calendarEventId: $calendarEventId, ')
          ..write('searchText: $searchText, ')
          ..write('focusedAt: $focusedAt, ')
          ..write('areaId: $areaId, ')
          ..write('priority: $priority, ')
          ..write('sectionId: $sectionId, ')
          ..write('isAppointment: $isAppointment, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('focusRank: $focusRank, ')
          ..write('addedBy: $addedBy, ')
          ..write('dueDate: $dueDate, ')
          ..write('deferDate: $deferDate, ')
          ..write('recurrenceUntilDate: $recurrenceUntilDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    notes,
    status,
    projectId,
    contextId,
    dueAt,
    deferUntil,
    waitingOn,
    energy,
    timeEstimateMinutes,
    isTwoMin,
    createdAt,
    updatedAt,
    completedAt,
    previousStatus,
    sortOrder,
    projectSortOrder,
    recurrence,
    recurrenceInterval,
    recurrenceUntil,
    recurrenceCount,
    recurrenceDoneCount,
    recurrenceByWeekdays,
    recurrenceMonthlyWeek,
    recurrenceMonthlyWeekday,
    calendarEventId,
    searchText,
    focusedAt,
    areaId,
    priority,
    sectionId,
    isAppointment,
    isAllDay,
    focusRank,
    addedBy,
    dueDate,
    deferDate,
    recurrenceUntilDate,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.status == this.status &&
          other.projectId == this.projectId &&
          other.contextId == this.contextId &&
          other.dueAt == this.dueAt &&
          other.deferUntil == this.deferUntil &&
          other.waitingOn == this.waitingOn &&
          other.energy == this.energy &&
          other.timeEstimateMinutes == this.timeEstimateMinutes &&
          other.isTwoMin == this.isTwoMin &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.completedAt == this.completedAt &&
          other.previousStatus == this.previousStatus &&
          other.sortOrder == this.sortOrder &&
          other.projectSortOrder == this.projectSortOrder &&
          other.recurrence == this.recurrence &&
          other.recurrenceInterval == this.recurrenceInterval &&
          other.recurrenceUntil == this.recurrenceUntil &&
          other.recurrenceCount == this.recurrenceCount &&
          other.recurrenceDoneCount == this.recurrenceDoneCount &&
          other.recurrenceByWeekdays == this.recurrenceByWeekdays &&
          other.recurrenceMonthlyWeek == this.recurrenceMonthlyWeek &&
          other.recurrenceMonthlyWeekday == this.recurrenceMonthlyWeekday &&
          other.calendarEventId == this.calendarEventId &&
          other.searchText == this.searchText &&
          other.focusedAt == this.focusedAt &&
          other.areaId == this.areaId &&
          other.priority == this.priority &&
          other.sectionId == this.sectionId &&
          other.isAppointment == this.isAppointment &&
          other.isAllDay == this.isAllDay &&
          other.focusRank == this.focusRank &&
          other.addedBy == this.addedBy &&
          other.dueDate == this.dueDate &&
          other.deferDate == this.deferDate &&
          other.recurrenceUntilDate == this.recurrenceUntilDate);
}

class ItemsCompanion extends UpdateCompanion<ItemRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> notes;
  final Value<ItemStatus> status;
  final Value<String?> projectId;
  final Value<String?> contextId;
  final Value<DateTime?> dueAt;
  final Value<DateTime?> deferUntil;
  final Value<String?> waitingOn;
  final Value<Energy?> energy;
  final Value<int?> timeEstimateMinutes;
  final Value<bool> isTwoMin;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> completedAt;
  final Value<ItemStatus?> previousStatus;
  final Value<int> sortOrder;
  final Value<int> projectSortOrder;
  final Value<Recurrence?> recurrence;
  final Value<int> recurrenceInterval;
  final Value<DateTime?> recurrenceUntil;
  final Value<int?> recurrenceCount;
  final Value<int> recurrenceDoneCount;
  final Value<String?> recurrenceByWeekdays;
  final Value<int?> recurrenceMonthlyWeek;
  final Value<int?> recurrenceMonthlyWeekday;
  final Value<String?> calendarEventId;
  final Value<String> searchText;
  final Value<DateTime?> focusedAt;
  final Value<String?> areaId;
  final Value<ActionPriority?> priority;
  final Value<String?> sectionId;
  final Value<bool> isAppointment;
  final Value<bool> isAllDay;
  final Value<int?> focusRank;
  final Value<String?> addedBy;
  final Value<String?> dueDate;
  final Value<String?> deferDate;
  final Value<String?> recurrenceUntilDate;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.projectId = const Value.absent(),
    this.contextId = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.deferUntil = const Value.absent(),
    this.waitingOn = const Value.absent(),
    this.energy = const Value.absent(),
    this.timeEstimateMinutes = const Value.absent(),
    this.isTwoMin = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.projectSortOrder = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.recurrenceInterval = const Value.absent(),
    this.recurrenceUntil = const Value.absent(),
    this.recurrenceCount = const Value.absent(),
    this.recurrenceDoneCount = const Value.absent(),
    this.recurrenceByWeekdays = const Value.absent(),
    this.recurrenceMonthlyWeek = const Value.absent(),
    this.recurrenceMonthlyWeekday = const Value.absent(),
    this.calendarEventId = const Value.absent(),
    this.searchText = const Value.absent(),
    this.focusedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.priority = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.isAppointment = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.focusRank = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.deferDate = const Value.absent(),
    this.recurrenceUntilDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required String title,
    this.notes = const Value.absent(),
    this.status = const Value.absent(),
    this.projectId = const Value.absent(),
    this.contextId = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.deferUntil = const Value.absent(),
    this.waitingOn = const Value.absent(),
    this.energy = const Value.absent(),
    this.timeEstimateMinutes = const Value.absent(),
    this.isTwoMin = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.completedAt = const Value.absent(),
    this.previousStatus = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.projectSortOrder = const Value.absent(),
    this.recurrence = const Value.absent(),
    this.recurrenceInterval = const Value.absent(),
    this.recurrenceUntil = const Value.absent(),
    this.recurrenceCount = const Value.absent(),
    this.recurrenceDoneCount = const Value.absent(),
    this.recurrenceByWeekdays = const Value.absent(),
    this.recurrenceMonthlyWeek = const Value.absent(),
    this.recurrenceMonthlyWeekday = const Value.absent(),
    this.calendarEventId = const Value.absent(),
    this.searchText = const Value.absent(),
    this.focusedAt = const Value.absent(),
    this.areaId = const Value.absent(),
    this.priority = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.isAppointment = const Value.absent(),
    this.isAllDay = const Value.absent(),
    this.focusRank = const Value.absent(),
    this.addedBy = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.deferDate = const Value.absent(),
    this.recurrenceUntilDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ItemRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? status,
    Expression<String>? projectId,
    Expression<String>? contextId,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? deferUntil,
    Expression<String>? waitingOn,
    Expression<String>? energy,
    Expression<int>? timeEstimateMinutes,
    Expression<bool>? isTwoMin,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? previousStatus,
    Expression<int>? sortOrder,
    Expression<int>? projectSortOrder,
    Expression<String>? recurrence,
    Expression<int>? recurrenceInterval,
    Expression<DateTime>? recurrenceUntil,
    Expression<int>? recurrenceCount,
    Expression<int>? recurrenceDoneCount,
    Expression<String>? recurrenceByWeekdays,
    Expression<int>? recurrenceMonthlyWeek,
    Expression<int>? recurrenceMonthlyWeekday,
    Expression<String>? calendarEventId,
    Expression<String>? searchText,
    Expression<DateTime>? focusedAt,
    Expression<String>? areaId,
    Expression<String>? priority,
    Expression<String>? sectionId,
    Expression<bool>? isAppointment,
    Expression<bool>? isAllDay,
    Expression<int>? focusRank,
    Expression<String>? addedBy,
    Expression<String>? dueDate,
    Expression<String>? deferDate,
    Expression<String>? recurrenceUntilDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (status != null) 'status': status,
      if (projectId != null) 'project_id': projectId,
      if (contextId != null) 'context_id': contextId,
      if (dueAt != null) 'due_at': dueAt,
      if (deferUntil != null) 'defer_until': deferUntil,
      if (waitingOn != null) 'waiting_on': waitingOn,
      if (energy != null) 'energy': energy,
      if (timeEstimateMinutes != null)
        'time_estimate_minutes': timeEstimateMinutes,
      if (isTwoMin != null) 'is_two_min': isTwoMin,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (previousStatus != null) 'previous_status': previousStatus,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (projectSortOrder != null) 'project_sort_order': projectSortOrder,
      if (recurrence != null) 'recurrence': recurrence,
      if (recurrenceInterval != null) 'recurrence_interval': recurrenceInterval,
      if (recurrenceUntil != null) 'recurrence_until': recurrenceUntil,
      if (recurrenceCount != null) 'recurrence_count': recurrenceCount,
      if (recurrenceDoneCount != null)
        'recurrence_done_count': recurrenceDoneCount,
      if (recurrenceByWeekdays != null)
        'recurrence_by_weekdays': recurrenceByWeekdays,
      if (recurrenceMonthlyWeek != null)
        'recurrence_monthly_week': recurrenceMonthlyWeek,
      if (recurrenceMonthlyWeekday != null)
        'recurrence_monthly_weekday': recurrenceMonthlyWeekday,
      if (calendarEventId != null) 'calendar_event_id': calendarEventId,
      if (searchText != null) 'search_text': searchText,
      if (focusedAt != null) 'focused_at': focusedAt,
      if (areaId != null) 'area_id': areaId,
      if (priority != null) 'priority': priority,
      if (sectionId != null) 'section_id': sectionId,
      if (isAppointment != null) 'is_appointment': isAppointment,
      if (isAllDay != null) 'is_all_day': isAllDay,
      if (focusRank != null) 'focus_rank': focusRank,
      if (addedBy != null) 'added_by': addedBy,
      if (dueDate != null) 'due_date': dueDate,
      if (deferDate != null) 'defer_date': deferDate,
      if (recurrenceUntilDate != null)
        'recurrence_until_date': recurrenceUntilDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? notes,
    Value<ItemStatus>? status,
    Value<String?>? projectId,
    Value<String?>? contextId,
    Value<DateTime?>? dueAt,
    Value<DateTime?>? deferUntil,
    Value<String?>? waitingOn,
    Value<Energy?>? energy,
    Value<int?>? timeEstimateMinutes,
    Value<bool>? isTwoMin,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? completedAt,
    Value<ItemStatus?>? previousStatus,
    Value<int>? sortOrder,
    Value<int>? projectSortOrder,
    Value<Recurrence?>? recurrence,
    Value<int>? recurrenceInterval,
    Value<DateTime?>? recurrenceUntil,
    Value<int?>? recurrenceCount,
    Value<int>? recurrenceDoneCount,
    Value<String?>? recurrenceByWeekdays,
    Value<int?>? recurrenceMonthlyWeek,
    Value<int?>? recurrenceMonthlyWeekday,
    Value<String?>? calendarEventId,
    Value<String>? searchText,
    Value<DateTime?>? focusedAt,
    Value<String?>? areaId,
    Value<ActionPriority?>? priority,
    Value<String?>? sectionId,
    Value<bool>? isAppointment,
    Value<bool>? isAllDay,
    Value<int?>? focusRank,
    Value<String?>? addedBy,
    Value<String?>? dueDate,
    Value<String?>? deferDate,
    Value<String?>? recurrenceUntilDate,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      contextId: contextId ?? this.contextId,
      dueAt: dueAt ?? this.dueAt,
      deferUntil: deferUntil ?? this.deferUntil,
      waitingOn: waitingOn ?? this.waitingOn,
      energy: energy ?? this.energy,
      timeEstimateMinutes: timeEstimateMinutes ?? this.timeEstimateMinutes,
      isTwoMin: isTwoMin ?? this.isTwoMin,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      previousStatus: previousStatus ?? this.previousStatus,
      sortOrder: sortOrder ?? this.sortOrder,
      projectSortOrder: projectSortOrder ?? this.projectSortOrder,
      recurrence: recurrence ?? this.recurrence,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      recurrenceUntil: recurrenceUntil ?? this.recurrenceUntil,
      recurrenceCount: recurrenceCount ?? this.recurrenceCount,
      recurrenceDoneCount: recurrenceDoneCount ?? this.recurrenceDoneCount,
      recurrenceByWeekdays: recurrenceByWeekdays ?? this.recurrenceByWeekdays,
      recurrenceMonthlyWeek:
          recurrenceMonthlyWeek ?? this.recurrenceMonthlyWeek,
      recurrenceMonthlyWeekday:
          recurrenceMonthlyWeekday ?? this.recurrenceMonthlyWeekday,
      calendarEventId: calendarEventId ?? this.calendarEventId,
      searchText: searchText ?? this.searchText,
      focusedAt: focusedAt ?? this.focusedAt,
      areaId: areaId ?? this.areaId,
      priority: priority ?? this.priority,
      sectionId: sectionId ?? this.sectionId,
      isAppointment: isAppointment ?? this.isAppointment,
      isAllDay: isAllDay ?? this.isAllDay,
      focusRank: focusRank ?? this.focusRank,
      addedBy: addedBy ?? this.addedBy,
      dueDate: dueDate ?? this.dueDate,
      deferDate: deferDate ?? this.deferDate,
      recurrenceUntilDate: recurrenceUntilDate ?? this.recurrenceUntilDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ItemsTable.$converterstatus.toSql(status.value),
      );
    }
    if (projectId.present) {
      map['project_id'] = Variable<String>(projectId.value);
    }
    if (contextId.present) {
      map['context_id'] = Variable<String>(contextId.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (deferUntil.present) {
      map['defer_until'] = Variable<DateTime>(deferUntil.value);
    }
    if (waitingOn.present) {
      map['waiting_on'] = Variable<String>(waitingOn.value);
    }
    if (energy.present) {
      map['energy'] = Variable<String>(
        $ItemsTable.$converterenergyn.toSql(energy.value),
      );
    }
    if (timeEstimateMinutes.present) {
      map['time_estimate_minutes'] = Variable<int>(timeEstimateMinutes.value);
    }
    if (isTwoMin.present) {
      map['is_two_min'] = Variable<bool>(isTwoMin.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (previousStatus.present) {
      map['previous_status'] = Variable<String>(
        $ItemsTable.$converterpreviousStatusn.toSql(previousStatus.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (projectSortOrder.present) {
      map['project_sort_order'] = Variable<int>(projectSortOrder.value);
    }
    if (recurrence.present) {
      map['recurrence'] = Variable<String>(
        $ItemsTable.$converterrecurrencen.toSql(recurrence.value),
      );
    }
    if (recurrenceInterval.present) {
      map['recurrence_interval'] = Variable<int>(recurrenceInterval.value);
    }
    if (recurrenceUntil.present) {
      map['recurrence_until'] = Variable<DateTime>(recurrenceUntil.value);
    }
    if (recurrenceCount.present) {
      map['recurrence_count'] = Variable<int>(recurrenceCount.value);
    }
    if (recurrenceDoneCount.present) {
      map['recurrence_done_count'] = Variable<int>(recurrenceDoneCount.value);
    }
    if (recurrenceByWeekdays.present) {
      map['recurrence_by_weekdays'] = Variable<String>(
        recurrenceByWeekdays.value,
      );
    }
    if (recurrenceMonthlyWeek.present) {
      map['recurrence_monthly_week'] = Variable<int>(
        recurrenceMonthlyWeek.value,
      );
    }
    if (recurrenceMonthlyWeekday.present) {
      map['recurrence_monthly_weekday'] = Variable<int>(
        recurrenceMonthlyWeekday.value,
      );
    }
    if (calendarEventId.present) {
      map['calendar_event_id'] = Variable<String>(calendarEventId.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (focusedAt.present) {
      map['focused_at'] = Variable<DateTime>(focusedAt.value);
    }
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (priority.present) {
      map['priority'] = Variable<String>(
        $ItemsTable.$converterpriorityn.toSql(priority.value),
      );
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (isAppointment.present) {
      map['is_appointment'] = Variable<bool>(isAppointment.value);
    }
    if (isAllDay.present) {
      map['is_all_day'] = Variable<bool>(isAllDay.value);
    }
    if (focusRank.present) {
      map['focus_rank'] = Variable<int>(focusRank.value);
    }
    if (addedBy.present) {
      map['added_by'] = Variable<String>(addedBy.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (deferDate.present) {
      map['defer_date'] = Variable<String>(deferDate.value);
    }
    if (recurrenceUntilDate.present) {
      map['recurrence_until_date'] = Variable<String>(
        recurrenceUntilDate.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('status: $status, ')
          ..write('projectId: $projectId, ')
          ..write('contextId: $contextId, ')
          ..write('dueAt: $dueAt, ')
          ..write('deferUntil: $deferUntil, ')
          ..write('waitingOn: $waitingOn, ')
          ..write('energy: $energy, ')
          ..write('timeEstimateMinutes: $timeEstimateMinutes, ')
          ..write('isTwoMin: $isTwoMin, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('previousStatus: $previousStatus, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('projectSortOrder: $projectSortOrder, ')
          ..write('recurrence: $recurrence, ')
          ..write('recurrenceInterval: $recurrenceInterval, ')
          ..write('recurrenceUntil: $recurrenceUntil, ')
          ..write('recurrenceCount: $recurrenceCount, ')
          ..write('recurrenceDoneCount: $recurrenceDoneCount, ')
          ..write('recurrenceByWeekdays: $recurrenceByWeekdays, ')
          ..write('recurrenceMonthlyWeek: $recurrenceMonthlyWeek, ')
          ..write('recurrenceMonthlyWeekday: $recurrenceMonthlyWeekday, ')
          ..write('calendarEventId: $calendarEventId, ')
          ..write('searchText: $searchText, ')
          ..write('focusedAt: $focusedAt, ')
          ..write('areaId: $areaId, ')
          ..write('priority: $priority, ')
          ..write('sectionId: $sectionId, ')
          ..write('isAppointment: $isAppointment, ')
          ..write('isAllDay: $isAllDay, ')
          ..write('focusRank: $focusRank, ')
          ..write('addedBy: $addedBy, ')
          ..write('dueDate: $dueDate, ')
          ..write('deferDate: $deferDate, ')
          ..write('recurrenceUntilDate: $recurrenceUntilDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContextsTable extends Contexts
    with TableInfo<$ContextsTable, ContextRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('label'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFF6750A4),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, icon, color, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contexts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContextRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContextRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContextRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $ContextsTable createAlias(String alias) {
    return $ContextsTable(attachedDatabase, alias);
  }
}

class ContextRow extends DataClass implements Insertable<ContextRow> {
  final String id;
  final String name;
  final String icon;
  final int color;
  final int sortOrder;
  const ContextRow({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<int>(color);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  ContextsCompanion toCompanion(bool nullToAbsent) {
    return ContextsCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      sortOrder: Value(sortOrder),
    );
  }

  factory ContextRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContextRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<int>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<int>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  ContextRow copyWith({
    String? id,
    String? name,
    String? icon,
    int? color,
    int? sortOrder,
  }) => ContextRow(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  ContextRow copyWithCompanion(ContextsCompanion data) {
    return ContextRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContextRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, icon, color, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContextRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder);
}

class ContextsCompanion extends UpdateCompanion<ContextRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<int> color;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const ContextsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContextsCompanion.insert({
    required String id,
    required String name,
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ContextRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? color,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContextsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<int>? color,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return ContextsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContextsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, AttachmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileExtensionMeta = const VerificationMeta(
    'fileExtension',
  );
  @override
  late final GeneratedColumn<String> fileExtension = GeneratedColumn<String>(
    'file_extension',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localHashMeta = const VerificationMeta(
    'localHash',
  );
  @override
  late final GeneratedColumn<String> localHash = GeneratedColumn<String>(
    'local_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    kind,
    path,
    name,
    sizeBytes,
    createdAt,
    contentHash,
    fileExtension,
    localHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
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
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    if (data.containsKey('file_extension')) {
      context.handle(
        _fileExtensionMeta,
        fileExtension.isAcceptableOrUnknown(
          data['file_extension']!,
          _fileExtensionMeta,
        ),
      );
    }
    if (data.containsKey('local_hash')) {
      context.handle(
        _localHashMeta,
        localHash.isAcceptableOrUnknown(data['local_hash']!, _localHashMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttachmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
      fileExtension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_extension'],
      ),
      localHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_hash'],
      ),
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class AttachmentRow extends DataClass implements Insertable<AttachmentRow> {
  final String id;
  final String itemId;
  final String kind;
  final String path;
  final String? name;
  final int? sizeBytes;
  final DateTime createdAt;
  final String? contentHash;
  final String? fileExtension;
  final String? localHash;
  const AttachmentRow({
    required this.id,
    required this.itemId,
    required this.kind,
    required this.path,
    this.name,
    this.sizeBytes,
    required this.createdAt,
    this.contentHash,
    this.fileExtension,
    this.localHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['kind'] = Variable<String>(kind);
    map['path'] = Variable<String>(path);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    if (!nullToAbsent || fileExtension != null) {
      map['file_extension'] = Variable<String>(fileExtension);
    }
    if (!nullToAbsent || localHash != null) {
      map['local_hash'] = Variable<String>(localHash);
    }
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      kind: Value(kind),
      path: Value(path),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      createdAt: Value(createdAt),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      fileExtension: fileExtension == null && nullToAbsent
          ? const Value.absent()
          : Value(fileExtension),
      localHash: localHash == null && nullToAbsent
          ? const Value.absent()
          : Value(localHash),
    );
  }

  factory AttachmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentRow(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      kind: serializer.fromJson<String>(json['kind']),
      path: serializer.fromJson<String>(json['path']),
      name: serializer.fromJson<String?>(json['name']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      fileExtension: serializer.fromJson<String?>(json['fileExtension']),
      localHash: serializer.fromJson<String?>(json['localHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'kind': serializer.toJson<String>(kind),
      'path': serializer.toJson<String>(path),
      'name': serializer.toJson<String?>(name),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'contentHash': serializer.toJson<String?>(contentHash),
      'fileExtension': serializer.toJson<String?>(fileExtension),
      'localHash': serializer.toJson<String?>(localHash),
    };
  }

  AttachmentRow copyWith({
    String? id,
    String? itemId,
    String? kind,
    String? path,
    Value<String?> name = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    DateTime? createdAt,
    Value<String?> contentHash = const Value.absent(),
    Value<String?> fileExtension = const Value.absent(),
    Value<String?> localHash = const Value.absent(),
  }) => AttachmentRow(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    kind: kind ?? this.kind,
    path: path ?? this.path,
    name: name.present ? name.value : this.name,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
    fileExtension: fileExtension.present
        ? fileExtension.value
        : this.fileExtension,
    localHash: localHash.present ? localHash.value : this.localHash,
  );
  AttachmentRow copyWithCompanion(AttachmentsCompanion data) {
    return AttachmentRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      kind: data.kind.present ? data.kind.value : this.kind,
      path: data.path.present ? data.path.value : this.path,
      name: data.name.present ? data.name.value : this.name,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
      fileExtension: data.fileExtension.present
          ? data.fileExtension.value
          : this.fileExtension,
      localHash: data.localHash.present ? data.localHash.value : this.localHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('contentHash: $contentHash, ')
          ..write('fileExtension: $fileExtension, ')
          ..write('localHash: $localHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    kind,
    path,
    name,
    sizeBytes,
    createdAt,
    contentHash,
    fileExtension,
    localHash,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.kind == this.kind &&
          other.path == this.path &&
          other.name == this.name &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt &&
          other.contentHash == this.contentHash &&
          other.fileExtension == this.fileExtension &&
          other.localHash == this.localHash);
}

class AttachmentsCompanion extends UpdateCompanion<AttachmentRow> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> kind;
  final Value<String> path;
  final Value<String?> name;
  final Value<int?> sizeBytes;
  final Value<DateTime> createdAt;
  final Value<String?> contentHash;
  final Value<String?> fileExtension;
  final Value<String?> localHash;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.path = const Value.absent(),
    this.name = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.fileExtension = const Value.absent(),
    this.localHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String itemId,
    required String kind,
    required String path,
    this.name = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required DateTime createdAt,
    this.contentHash = const Value.absent(),
    this.fileExtension = const Value.absent(),
    this.localHash = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       kind = Value(kind),
       path = Value(path),
       createdAt = Value(createdAt);
  static Insertable<AttachmentRow> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? kind,
    Expression<String>? path,
    Expression<String>? name,
    Expression<int>? sizeBytes,
    Expression<DateTime>? createdAt,
    Expression<String>? contentHash,
    Expression<String>? fileExtension,
    Expression<String>? localHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (kind != null) 'kind': kind,
      if (path != null) 'path': path,
      if (name != null) 'name': name,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (contentHash != null) 'content_hash': contentHash,
      if (fileExtension != null) 'file_extension': fileExtension,
      if (localHash != null) 'local_hash': localHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? kind,
    Value<String>? path,
    Value<String?>? name,
    Value<int?>? sizeBytes,
    Value<DateTime>? createdAt,
    Value<String?>? contentHash,
    Value<String?>? fileExtension,
    Value<String?>? localHash,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      kind: kind ?? this.kind,
      path: path ?? this.path,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      contentHash: contentHash ?? this.contentHash,
      fileExtension: fileExtension ?? this.fileExtension,
      localHash: localHash ?? this.localHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (fileExtension.present) {
      map['file_extension'] = Variable<String>(fileExtension.value);
    }
    if (localHash.present) {
      map['local_hash'] = Variable<String>(localHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('name: $name, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('contentHash: $contentHash, ')
          ..write('fileExtension: $fileExtension, ')
          ..write('localHash: $localHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, ReviewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReviewType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReviewType>($ReviewsTable.$convertertype);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentStepMeta = const VerificationMeta(
    'currentStep',
  );
  @override
  late final GeneratedColumn<String> currentStep = GeneratedColumn<String>(
    'current_step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('capture'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    startedAt,
    completedAt,
    notes,
    currentStep,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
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
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('current_step')) {
      context.handle(
        _currentStepMeta,
        currentStep.isAcceptableOrUnknown(
          data['current_step']!,
          _currentStepMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $ReviewsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      currentStep: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_step'],
      )!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }

  static TypeConverter<ReviewType, String> $convertertype =
      const ReviewTypeConverter();
}

class ReviewRow extends DataClass implements Insertable<ReviewRow> {
  final String id;
  final ReviewType type;
  final DateTime startedAt;
  final DateTime? completedAt;
  final String? notes;
  final String currentStep;
  const ReviewRow({
    required this.id,
    required this.type,
    required this.startedAt,
    this.completedAt,
    this.notes,
    required this.currentStep,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['type'] = Variable<String>($ReviewsTable.$convertertype.toSql(type));
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['current_step'] = Variable<String>(currentStep);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      id: Value(id),
      type: Value(type),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      currentStep: Value(currentStep),
    );
  }

  factory ReviewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<ReviewType>(json['type']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      currentStep: serializer.fromJson<String>(json['currentStep']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<ReviewType>(type),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'notes': serializer.toJson<String?>(notes),
      'currentStep': serializer.toJson<String>(currentStep),
    };
  }

  ReviewRow copyWith({
    String? id,
    ReviewType? type,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? currentStep,
  }) => ReviewRow(
    id: id ?? this.id,
    type: type ?? this.type,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    notes: notes.present ? notes.value : this.notes,
    currentStep: currentStep ?? this.currentStep,
  );
  ReviewRow copyWithCompanion(ReviewsCompanion data) {
    return ReviewRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      currentStep: data.currentStep.present
          ? data.currentStep.value
          : this.currentStep,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes, ')
          ..write('currentStep: $currentStep')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, type, startedAt, completedAt, notes, currentStep);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.notes == this.notes &&
          other.currentStep == this.currentStep);
}

class ReviewsCompanion extends UpdateCompanion<ReviewRow> {
  final Value<String> id;
  final Value<ReviewType> type;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<String?> notes;
  final Value<String> currentStep;
  final Value<int> rowid;
  const ReviewsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewsCompanion.insert({
    required String id,
    required ReviewType type,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.currentStep = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       startedAt = Value(startedAt);
  static Insertable<ReviewRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<String>? notes,
    Expression<String>? currentStep,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (notes != null) 'notes': notes,
      if (currentStep != null) 'current_step': currentStep,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewsCompanion copyWith({
    Value<String>? id,
    Value<ReviewType>? type,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<String?>? notes,
    Value<String>? currentStep,
    Value<int>? rowid,
  }) {
    return ReviewsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      currentStep: currentStep ?? this.currentStep,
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
      map['type'] = Variable<String>(
        $ReviewsTable.$convertertype.toSql(type.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (currentStep.present) {
      map['current_step'] = Variable<String>(currentStep.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('notes: $notes, ')
          ..write('currentStep: $currentStep, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CalendarMirrorsTable extends CalendarMirrors
    with TableInfo<$CalendarMirrorsTable, CalendarMirrorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalendarMirrorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _calendarIdMeta = const VerificationMeta(
    'calendarId',
  );
  @override
  late final GeneratedColumn<String> calendarId = GeneratedColumn<String>(
    'calendar_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCurrentMeta = const VerificationMeta(
    'isCurrent',
  );
  @override
  late final GeneratedColumn<bool> isCurrent = GeneratedColumn<bool>(
    'is_current',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_current" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    calendarId,
    eventId,
    itemId,
    isCurrent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calendar_mirrors';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalendarMirrorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('calendar_id')) {
      context.handle(
        _calendarIdMeta,
        calendarId.isAcceptableOrUnknown(data['calendar_id']!, _calendarIdMeta),
      );
    } else if (isInserting) {
      context.missing(_calendarIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('is_current')) {
      context.handle(
        _isCurrentMeta,
        isCurrent.isAcceptableOrUnknown(data['is_current']!, _isCurrentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {calendarId, eventId};
  @override
  CalendarMirrorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalendarMirrorRow(
      calendarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calendar_id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      isCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_current'],
      )!,
    );
  }

  @override
  $CalendarMirrorsTable createAlias(String alias) {
    return $CalendarMirrorsTable(attachedDatabase, alias);
  }
}

class CalendarMirrorRow extends DataClass
    implements Insertable<CalendarMirrorRow> {
  final String calendarId;
  final String eventId;
  final String itemId;
  final bool isCurrent;
  const CalendarMirrorRow({
    required this.calendarId,
    required this.eventId,
    required this.itemId,
    required this.isCurrent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['calendar_id'] = Variable<String>(calendarId);
    map['event_id'] = Variable<String>(eventId);
    map['item_id'] = Variable<String>(itemId);
    map['is_current'] = Variable<bool>(isCurrent);
    return map;
  }

  CalendarMirrorsCompanion toCompanion(bool nullToAbsent) {
    return CalendarMirrorsCompanion(
      calendarId: Value(calendarId),
      eventId: Value(eventId),
      itemId: Value(itemId),
      isCurrent: Value(isCurrent),
    );
  }

  factory CalendarMirrorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalendarMirrorRow(
      calendarId: serializer.fromJson<String>(json['calendarId']),
      eventId: serializer.fromJson<String>(json['eventId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      isCurrent: serializer.fromJson<bool>(json['isCurrent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'calendarId': serializer.toJson<String>(calendarId),
      'eventId': serializer.toJson<String>(eventId),
      'itemId': serializer.toJson<String>(itemId),
      'isCurrent': serializer.toJson<bool>(isCurrent),
    };
  }

  CalendarMirrorRow copyWith({
    String? calendarId,
    String? eventId,
    String? itemId,
    bool? isCurrent,
  }) => CalendarMirrorRow(
    calendarId: calendarId ?? this.calendarId,
    eventId: eventId ?? this.eventId,
    itemId: itemId ?? this.itemId,
    isCurrent: isCurrent ?? this.isCurrent,
  );
  CalendarMirrorRow copyWithCompanion(CalendarMirrorsCompanion data) {
    return CalendarMirrorRow(
      calendarId: data.calendarId.present
          ? data.calendarId.value
          : this.calendarId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      isCurrent: data.isCurrent.present ? data.isCurrent.value : this.isCurrent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalendarMirrorRow(')
          ..write('calendarId: $calendarId, ')
          ..write('eventId: $eventId, ')
          ..write('itemId: $itemId, ')
          ..write('isCurrent: $isCurrent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(calendarId, eventId, itemId, isCurrent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalendarMirrorRow &&
          other.calendarId == this.calendarId &&
          other.eventId == this.eventId &&
          other.itemId == this.itemId &&
          other.isCurrent == this.isCurrent);
}

class CalendarMirrorsCompanion extends UpdateCompanion<CalendarMirrorRow> {
  final Value<String> calendarId;
  final Value<String> eventId;
  final Value<String> itemId;
  final Value<bool> isCurrent;
  final Value<int> rowid;
  const CalendarMirrorsCompanion({
    this.calendarId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.isCurrent = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CalendarMirrorsCompanion.insert({
    required String calendarId,
    required String eventId,
    required String itemId,
    this.isCurrent = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : calendarId = Value(calendarId),
       eventId = Value(eventId),
       itemId = Value(itemId);
  static Insertable<CalendarMirrorRow> custom({
    Expression<String>? calendarId,
    Expression<String>? eventId,
    Expression<String>? itemId,
    Expression<bool>? isCurrent,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (calendarId != null) 'calendar_id': calendarId,
      if (eventId != null) 'event_id': eventId,
      if (itemId != null) 'item_id': itemId,
      if (isCurrent != null) 'is_current': isCurrent,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CalendarMirrorsCompanion copyWith({
    Value<String>? calendarId,
    Value<String>? eventId,
    Value<String>? itemId,
    Value<bool>? isCurrent,
    Value<int>? rowid,
  }) {
    return CalendarMirrorsCompanion(
      calendarId: calendarId ?? this.calendarId,
      eventId: eventId ?? this.eventId,
      itemId: itemId ?? this.itemId,
      isCurrent: isCurrent ?? this.isCurrent,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (calendarId.present) {
      map['calendar_id'] = Variable<String>(calendarId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (isCurrent.present) {
      map['is_current'] = Variable<bool>(isCurrent.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalendarMirrorsCompanion(')
          ..write('calendarId: $calendarId, ')
          ..write('eventId: $eventId, ')
          ..write('itemId: $itemId, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPersonMeta = const VerificationMeta(
    'isPerson',
  );
  @override
  late final GeneratedColumn<bool> isPerson = GeneratedColumn<bool>(
    'is_person',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_person" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [id, name, isPerson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_person')) {
      context.handle(
        _isPersonMeta,
        isPerson.isAcceptableOrUnknown(data['is_person']!, _isPersonMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isPerson: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_person'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final String id;
  final String name;

  /// A person: the tag also keeps an Agenda.
  final bool isPerson;
  final DateTime createdAt;
  const TagRow({
    required this.id,
    required this.name,
    required this.isPerson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_person'] = Variable<bool>(isPerson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      isPerson: Value(isPerson),
      createdAt: Value(createdAt),
    );
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isPerson: serializer.fromJson<bool>(json['isPerson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isPerson': serializer.toJson<bool>(isPerson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TagRow copyWith({
    String? id,
    String? name,
    bool? isPerson,
    DateTime? createdAt,
  }) => TagRow(
    id: id ?? this.id,
    name: name ?? this.name,
    isPerson: isPerson ?? this.isPerson,
    createdAt: createdAt ?? this.createdAt,
  );
  TagRow copyWithCompanion(TagsCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isPerson: data.isPerson.present ? data.isPerson.value : this.isPerson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isPerson: $isPerson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, isPerson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.isPerson == this.isPerson &&
          other.createdAt == this.createdAt);
}

class TagsCompanion extends UpdateCompanion<TagRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isPerson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isPerson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    this.isPerson = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<TagRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isPerson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isPerson != null) 'is_person': isPerson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isPerson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isPerson: isPerson ?? this.isPerson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isPerson.present) {
      map['is_person'] = Variable<bool>(isPerson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isPerson: $isPerson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemTagsTable extends ItemTags
    with TableInfo<$ItemTagsTable, ItemTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, tagId};
  @override
  ItemTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemTagRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $ItemTagsTable createAlias(String alias) {
    return $ItemTagsTable(attachedDatabase, alias);
  }
}

class ItemTagRow extends DataClass implements Insertable<ItemTagRow> {
  final String itemId;
  final String tagId;
  const ItemTagRow({required this.itemId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['tag_id'] = Variable<String>(tagId);
    return map;
  }

  ItemTagsCompanion toCompanion(bool nullToAbsent) {
    return ItemTagsCompanion(itemId: Value(itemId), tagId: Value(tagId));
  }

  factory ItemTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemTagRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  ItemTagRow copyWith({String? itemId, String? tagId}) =>
      ItemTagRow(itemId: itemId ?? this.itemId, tagId: tagId ?? this.tagId);
  ItemTagRow copyWithCompanion(ItemTagsCompanion data) {
    return ItemTagRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemTagRow(')
          ..write('itemId: $itemId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemTagRow &&
          other.itemId == this.itemId &&
          other.tagId == this.tagId);
}

class ItemTagsCompanion extends UpdateCompanion<ItemTagRow> {
  final Value<String> itemId;
  final Value<String> tagId;
  final Value<int> rowid;
  const ItemTagsCompanion({
    this.itemId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemTagsCompanion.insert({
    required String itemId,
    required String tagId,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       tagId = Value(tagId);
  static Insertable<ItemTagRow> custom({
    Expression<String>? itemId,
    Expression<String>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemTagsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? tagId,
    Value<int>? rowid,
  }) {
    return ItemTagsCompanion(
      itemId: itemId ?? this.itemId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemTagsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ImportBatchesTable extends ImportBatches
    with TableInfo<$ImportBatchesTable, ImportBatchRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImportBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiptMeta = const VerificationMeta(
    'receipt',
  );
  @override
  late final GeneratedColumn<String> receipt = GeneratedColumn<String>(
    'mindwtr_receipt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, fingerprint, receipt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'import_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportBatchRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('mindwtr_receipt')) {
      context.handle(
        _receiptMeta,
        receipt.isAcceptableOrUnknown(data['mindwtr_receipt']!, _receiptMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportBatchRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportBatchRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      receipt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mindwtr_receipt'],
      ),
    );
  }

  @override
  $ImportBatchesTable createAlias(String alias) {
    return $ImportBatchesTable(attachedDatabase, alias);
  }
}

class ImportBatchRow extends DataClass implements Insertable<ImportBatchRow> {
  final String id;
  final String fingerprint;

  /// Encoded `ImportHistory` for an undoable import from any source. The SQL
  /// column keeps its legacy name from Mindwtr, the first source to keep
  /// one, so renaming it needs no schema change.
  final String? receipt;
  const ImportBatchRow({
    required this.id,
    required this.fingerprint,
    this.receipt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['fingerprint'] = Variable<String>(fingerprint);
    if (!nullToAbsent || receipt != null) {
      map['mindwtr_receipt'] = Variable<String>(receipt);
    }
    return map;
  }

  ImportBatchesCompanion toCompanion(bool nullToAbsent) {
    return ImportBatchesCompanion(
      id: Value(id),
      fingerprint: Value(fingerprint),
      receipt: receipt == null && nullToAbsent
          ? const Value.absent()
          : Value(receipt),
    );
  }

  factory ImportBatchRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportBatchRow(
      id: serializer.fromJson<String>(json['id']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      receipt: serializer.fromJson<String?>(json['receipt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'receipt': serializer.toJson<String?>(receipt),
    };
  }

  ImportBatchRow copyWith({
    String? id,
    String? fingerprint,
    Value<String?> receipt = const Value.absent(),
  }) => ImportBatchRow(
    id: id ?? this.id,
    fingerprint: fingerprint ?? this.fingerprint,
    receipt: receipt.present ? receipt.value : this.receipt,
  );
  ImportBatchRow copyWithCompanion(ImportBatchesCompanion data) {
    return ImportBatchRow(
      id: data.id.present ? data.id.value : this.id,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      receipt: data.receipt.present ? data.receipt.value : this.receipt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchRow(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('receipt: $receipt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, fingerprint, receipt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportBatchRow &&
          other.id == this.id &&
          other.fingerprint == this.fingerprint &&
          other.receipt == this.receipt);
}

class ImportBatchesCompanion extends UpdateCompanion<ImportBatchRow> {
  final Value<String> id;
  final Value<String> fingerprint;
  final Value<String?> receipt;
  final Value<int> rowid;
  const ImportBatchesCompanion({
    this.id = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.receipt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImportBatchesCompanion.insert({
    required String id,
    required String fingerprint,
    this.receipt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fingerprint = Value(fingerprint);
  static Insertable<ImportBatchRow> custom({
    Expression<String>? id,
    Expression<String>? fingerprint,
    Expression<String>? receipt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (receipt != null) 'mindwtr_receipt': receipt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImportBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? fingerprint,
    Value<String?>? receipt,
    Value<int>? rowid,
  }) {
    return ImportBatchesCompanion(
      id: id ?? this.id,
      fingerprint: fingerprint ?? this.fingerprint,
      receipt: receipt ?? this.receipt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (receipt.present) {
      map['mindwtr_receipt'] = Variable<String>(receipt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImportBatchesCompanion(')
          ..write('id: $id, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('receipt: $receipt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InboxWidgetReceiptsTable extends InboxWidgetReceipts
    with TableInfo<$InboxWidgetReceiptsTable, InboxWidgetReceiptRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InboxWidgetReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _successorIdMeta = const VerificationMeta(
    'successorId',
  );
  @override
  late final GeneratedColumn<String> successorId = GeneratedColumn<String>(
    'successor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canUndoMeta = const VerificationMeta(
    'canUndo',
  );
  @override
  late final GeneratedColumn<bool> canUndo = GeneratedColumn<bool>(
    'can_undo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_undo" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, token, successorId, canUndo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'inbox_widget_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<InboxWidgetReceiptRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('successor_id')) {
      context.handle(
        _successorIdMeta,
        successorId.isAcceptableOrUnknown(
          data['successor_id']!,
          _successorIdMeta,
        ),
      );
    }
    if (data.containsKey('can_undo')) {
      context.handle(
        _canUndoMeta,
        canUndo.isAcceptableOrUnknown(data['can_undo']!, _canUndoMeta),
      );
    } else if (isInserting) {
      context.missing(_canUndoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  InboxWidgetReceiptRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InboxWidgetReceiptRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      successorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}successor_id'],
      ),
      canUndo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_undo'],
      )!,
    );
  }

  @override
  $InboxWidgetReceiptsTable createAlias(String alias) {
    return $InboxWidgetReceiptsTable(attachedDatabase, alias);
  }
}

class InboxWidgetReceiptRow extends DataClass
    implements Insertable<InboxWidgetReceiptRow> {
  final String itemId;
  final String token;
  final String? successorId;
  final bool canUndo;
  const InboxWidgetReceiptRow({
    required this.itemId,
    required this.token,
    this.successorId,
    required this.canUndo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['token'] = Variable<String>(token);
    if (!nullToAbsent || successorId != null) {
      map['successor_id'] = Variable<String>(successorId);
    }
    map['can_undo'] = Variable<bool>(canUndo);
    return map;
  }

  InboxWidgetReceiptsCompanion toCompanion(bool nullToAbsent) {
    return InboxWidgetReceiptsCompanion(
      itemId: Value(itemId),
      token: Value(token),
      successorId: successorId == null && nullToAbsent
          ? const Value.absent()
          : Value(successorId),
      canUndo: Value(canUndo),
    );
  }

  factory InboxWidgetReceiptRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InboxWidgetReceiptRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      token: serializer.fromJson<String>(json['token']),
      successorId: serializer.fromJson<String?>(json['successorId']),
      canUndo: serializer.fromJson<bool>(json['canUndo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'token': serializer.toJson<String>(token),
      'successorId': serializer.toJson<String?>(successorId),
      'canUndo': serializer.toJson<bool>(canUndo),
    };
  }

  InboxWidgetReceiptRow copyWith({
    String? itemId,
    String? token,
    Value<String?> successorId = const Value.absent(),
    bool? canUndo,
  }) => InboxWidgetReceiptRow(
    itemId: itemId ?? this.itemId,
    token: token ?? this.token,
    successorId: successorId.present ? successorId.value : this.successorId,
    canUndo: canUndo ?? this.canUndo,
  );
  InboxWidgetReceiptRow copyWithCompanion(InboxWidgetReceiptsCompanion data) {
    return InboxWidgetReceiptRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      token: data.token.present ? data.token.value : this.token,
      successorId: data.successorId.present
          ? data.successorId.value
          : this.successorId,
      canUndo: data.canUndo.present ? data.canUndo.value : this.canUndo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InboxWidgetReceiptRow(')
          ..write('itemId: $itemId, ')
          ..write('token: $token, ')
          ..write('successorId: $successorId, ')
          ..write('canUndo: $canUndo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, token, successorId, canUndo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InboxWidgetReceiptRow &&
          other.itemId == this.itemId &&
          other.token == this.token &&
          other.successorId == this.successorId &&
          other.canUndo == this.canUndo);
}

class InboxWidgetReceiptsCompanion
    extends UpdateCompanion<InboxWidgetReceiptRow> {
  final Value<String> itemId;
  final Value<String> token;
  final Value<String?> successorId;
  final Value<bool> canUndo;
  final Value<int> rowid;
  const InboxWidgetReceiptsCompanion({
    this.itemId = const Value.absent(),
    this.token = const Value.absent(),
    this.successorId = const Value.absent(),
    this.canUndo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InboxWidgetReceiptsCompanion.insert({
    required String itemId,
    required String token,
    this.successorId = const Value.absent(),
    required bool canUndo,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       token = Value(token),
       canUndo = Value(canUndo);
  static Insertable<InboxWidgetReceiptRow> custom({
    Expression<String>? itemId,
    Expression<String>? token,
    Expression<String>? successorId,
    Expression<bool>? canUndo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (token != null) 'token': token,
      if (successorId != null) 'successor_id': successorId,
      if (canUndo != null) 'can_undo': canUndo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InboxWidgetReceiptsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? token,
    Value<String?>? successorId,
    Value<bool>? canUndo,
    Value<int>? rowid,
  }) {
    return InboxWidgetReceiptsCompanion(
      itemId: itemId ?? this.itemId,
      token: token ?? this.token,
      successorId: successorId ?? this.successorId,
      canUndo: canUndo ?? this.canUndo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (successorId.present) {
      map['successor_id'] = Variable<String>(successorId.value);
    }
    if (canUndo.present) {
      map['can_undo'] = Variable<bool>(canUndo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InboxWidgetReceiptsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('token: $token, ')
          ..write('successorId: $successorId, ')
          ..write('canUndo: $canUndo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReferenceSectionsTable extends ReferenceSections
    with TableInfo<$ReferenceSectionsTable, ReferenceSectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferenceSectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceSectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReferenceSectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceSectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $ReferenceSectionsTable createAlias(String alias) {
    return $ReferenceSectionsTable(attachedDatabase, alias);
  }
}

class ReferenceSectionRow extends DataClass
    implements Insertable<ReferenceSectionRow> {
  final String id;
  final String name;
  const ReferenceSectionRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  ReferenceSectionsCompanion toCompanion(bool nullToAbsent) {
    return ReferenceSectionsCompanion(id: Value(id), name: Value(name));
  }

  factory ReferenceSectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceSectionRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  ReferenceSectionRow copyWith({String? id, String? name}) =>
      ReferenceSectionRow(id: id ?? this.id, name: name ?? this.name);
  ReferenceSectionRow copyWithCompanion(ReferenceSectionsCompanion data) {
    return ReferenceSectionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceSectionRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceSectionRow &&
          other.id == this.id &&
          other.name == this.name);
}

class ReferenceSectionsCompanion extends UpdateCompanion<ReferenceSectionRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const ReferenceSectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceSectionsCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ReferenceSectionRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceSectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return ReferenceSectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceSectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReferenceFilingsTable extends ReferenceFilings
    with TableInfo<$ReferenceFilingsTable, ReferenceFilingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReferenceFilingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reference_sections (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, sectionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reference_filings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReferenceFilingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  ReferenceFilingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReferenceFilingRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
    );
  }

  @override
  $ReferenceFilingsTable createAlias(String alias) {
    return $ReferenceFilingsTable(attachedDatabase, alias);
  }
}

class ReferenceFilingRow extends DataClass
    implements Insertable<ReferenceFilingRow> {
  final String itemId;
  final String sectionId;
  const ReferenceFilingRow({required this.itemId, required this.sectionId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['section_id'] = Variable<String>(sectionId);
    return map;
  }

  ReferenceFilingsCompanion toCompanion(bool nullToAbsent) {
    return ReferenceFilingsCompanion(
      itemId: Value(itemId),
      sectionId: Value(sectionId),
    );
  }

  factory ReferenceFilingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReferenceFilingRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      sectionId: serializer.fromJson<String>(json['sectionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'sectionId': serializer.toJson<String>(sectionId),
    };
  }

  ReferenceFilingRow copyWith({String? itemId, String? sectionId}) =>
      ReferenceFilingRow(
        itemId: itemId ?? this.itemId,
        sectionId: sectionId ?? this.sectionId,
      );
  ReferenceFilingRow copyWithCompanion(ReferenceFilingsCompanion data) {
    return ReferenceFilingRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceFilingRow(')
          ..write('itemId: $itemId, ')
          ..write('sectionId: $sectionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, sectionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReferenceFilingRow &&
          other.itemId == this.itemId &&
          other.sectionId == this.sectionId);
}

class ReferenceFilingsCompanion extends UpdateCompanion<ReferenceFilingRow> {
  final Value<String> itemId;
  final Value<String> sectionId;
  final Value<int> rowid;
  const ReferenceFilingsCompanion({
    this.itemId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReferenceFilingsCompanion.insert({
    required String itemId,
    required String sectionId,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       sectionId = Value(sectionId);
  static Insertable<ReferenceFilingRow> custom({
    Expression<String>? itemId,
    Expression<String>? sectionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (sectionId != null) 'section_id': sectionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReferenceFilingsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? sectionId,
    Value<int>? rowid,
  }) {
    return ReferenceFilingsCompanion(
      itemId: itemId ?? this.itemId,
      sectionId: sectionId ?? this.sectionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReferenceFilingsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('sectionId: $sectionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SomedaySectionsTable extends SomedaySections
    with TableInfo<$SomedaySectionsTable, SomedaySectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SomedaySectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'someday_sections';
  @override
  VerificationContext validateIntegrity(
    Insertable<SomedaySectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SomedaySectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SomedaySectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SomedaySectionsTable createAlias(String alias) {
    return $SomedaySectionsTable(attachedDatabase, alias);
  }
}

class SomedaySectionRow extends DataClass
    implements Insertable<SomedaySectionRow> {
  final String id;
  final String name;
  const SomedaySectionRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  SomedaySectionsCompanion toCompanion(bool nullToAbsent) {
    return SomedaySectionsCompanion(id: Value(id), name: Value(name));
  }

  factory SomedaySectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SomedaySectionRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  SomedaySectionRow copyWith({String? id, String? name}) =>
      SomedaySectionRow(id: id ?? this.id, name: name ?? this.name);
  SomedaySectionRow copyWithCompanion(SomedaySectionsCompanion data) {
    return SomedaySectionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SomedaySectionRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SomedaySectionRow &&
          other.id == this.id &&
          other.name == this.name);
}

class SomedaySectionsCompanion extends UpdateCompanion<SomedaySectionRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const SomedaySectionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SomedaySectionsCompanion.insert({
    required String id,
    required String name,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<SomedaySectionRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SomedaySectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SomedaySectionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SomedaySectionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SomedayFilingsTable extends SomedayFilings
    with TableInfo<$SomedayFilingsTable, SomedayFilingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SomedayFilingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sectionIdMeta = const VerificationMeta(
    'sectionId',
  );
  @override
  late final GeneratedColumn<String> sectionId = GeneratedColumn<String>(
    'section_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES someday_sections (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, sectionId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'someday_filings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SomedayFilingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('section_id')) {
      context.handle(
        _sectionIdMeta,
        sectionId.isAcceptableOrUnknown(data['section_id']!, _sectionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  SomedayFilingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SomedayFilingRow(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      sectionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_id'],
      )!,
    );
  }

  @override
  $SomedayFilingsTable createAlias(String alias) {
    return $SomedayFilingsTable(attachedDatabase, alias);
  }
}

class SomedayFilingRow extends DataClass
    implements Insertable<SomedayFilingRow> {
  final String itemId;
  final String sectionId;
  const SomedayFilingRow({required this.itemId, required this.sectionId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['section_id'] = Variable<String>(sectionId);
    return map;
  }

  SomedayFilingsCompanion toCompanion(bool nullToAbsent) {
    return SomedayFilingsCompanion(
      itemId: Value(itemId),
      sectionId: Value(sectionId),
    );
  }

  factory SomedayFilingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SomedayFilingRow(
      itemId: serializer.fromJson<String>(json['itemId']),
      sectionId: serializer.fromJson<String>(json['sectionId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'sectionId': serializer.toJson<String>(sectionId),
    };
  }

  SomedayFilingRow copyWith({String? itemId, String? sectionId}) =>
      SomedayFilingRow(
        itemId: itemId ?? this.itemId,
        sectionId: sectionId ?? this.sectionId,
      );
  SomedayFilingRow copyWithCompanion(SomedayFilingsCompanion data) {
    return SomedayFilingRow(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      sectionId: data.sectionId.present ? data.sectionId.value : this.sectionId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SomedayFilingRow(')
          ..write('itemId: $itemId, ')
          ..write('sectionId: $sectionId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, sectionId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SomedayFilingRow &&
          other.itemId == this.itemId &&
          other.sectionId == this.sectionId);
}

class SomedayFilingsCompanion extends UpdateCompanion<SomedayFilingRow> {
  final Value<String> itemId;
  final Value<String> sectionId;
  final Value<int> rowid;
  const SomedayFilingsCompanion({
    this.itemId = const Value.absent(),
    this.sectionId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SomedayFilingsCompanion.insert({
    required String itemId,
    required String sectionId,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       sectionId = Value(sectionId);
  static Insertable<SomedayFilingRow> custom({
    Expression<String>? itemId,
    Expression<String>? sectionId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (sectionId != null) 'section_id': sectionId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SomedayFilingsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? sectionId,
    Value<int>? rowid,
  }) {
    return SomedayFilingsCompanion(
      itemId: itemId ?? this.itemId,
      sectionId: sectionId ?? this.sectionId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (sectionId.present) {
      map['section_id'] = Variable<String>(sectionId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SomedayFilingsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('sectionId: $sectionId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChecklistItemsTable extends ChecklistItems
    with TableInfo<$ChecklistItemsTable, ChecklistItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChecklistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id) ON DELETE CASCADE',
    ),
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
  static const VerificationMeta _doneMeta = const VerificationMeta('done');
  @override
  late final GeneratedColumn<bool> done = GeneratedColumn<bool>(
    'done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _searchTextMeta = const VerificationMeta(
    'searchText',
  );
  @override
  late final GeneratedColumn<String> searchText = GeneratedColumn<String>(
    'search_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    title,
    done,
    sortOrder,
    searchText,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'checklist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChecklistItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('done')) {
      context.handle(
        _doneMeta,
        done.isAcceptableOrUnknown(data['done']!, _doneMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('search_text')) {
      context.handle(
        _searchTextMeta,
        searchText.isAcceptableOrUnknown(data['search_text']!, _searchTextMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChecklistItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChecklistItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      done: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}done'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      searchText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_text'],
      )!,
    );
  }

  @override
  $ChecklistItemsTable createAlias(String alias) {
    return $ChecklistItemsTable(attachedDatabase, alias);
  }
}

class ChecklistItemRow extends DataClass
    implements Insertable<ChecklistItemRow> {
  final String id;
  final String itemId;
  final String title;
  final bool done;
  final int sortOrder;

  /// [title] normalised for search, as [Items.searchText]. Device-local.
  final String searchText;
  const ChecklistItemRow({
    required this.id,
    required this.itemId,
    required this.title,
    required this.done,
    required this.sortOrder,
    required this.searchText,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['title'] = Variable<String>(title);
    map['done'] = Variable<bool>(done);
    map['sort_order'] = Variable<int>(sortOrder);
    map['search_text'] = Variable<String>(searchText);
    return map;
  }

  ChecklistItemsCompanion toCompanion(bool nullToAbsent) {
    return ChecklistItemsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      title: Value(title),
      done: Value(done),
      sortOrder: Value(sortOrder),
      searchText: Value(searchText),
    );
  }

  factory ChecklistItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChecklistItemRow(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      title: serializer.fromJson<String>(json['title']),
      done: serializer.fromJson<bool>(json['done']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      searchText: serializer.fromJson<String>(json['searchText']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'title': serializer.toJson<String>(title),
      'done': serializer.toJson<bool>(done),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'searchText': serializer.toJson<String>(searchText),
    };
  }

  ChecklistItemRow copyWith({
    String? id,
    String? itemId,
    String? title,
    bool? done,
    int? sortOrder,
    String? searchText,
  }) => ChecklistItemRow(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    title: title ?? this.title,
    done: done ?? this.done,
    sortOrder: sortOrder ?? this.sortOrder,
    searchText: searchText ?? this.searchText,
  );
  ChecklistItemRow copyWithCompanion(ChecklistItemsCompanion data) {
    return ChecklistItemRow(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      title: data.title.present ? data.title.value : this.title,
      done: data.done.present ? data.done.value : this.done,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      searchText: data.searchText.present
          ? data.searchText.value
          : this.searchText,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItemRow(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('done: $done, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('searchText: $searchText')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, itemId, title, done, sortOrder, searchText);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChecklistItemRow &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.title == this.title &&
          other.done == this.done &&
          other.sortOrder == this.sortOrder &&
          other.searchText == this.searchText);
}

class ChecklistItemsCompanion extends UpdateCompanion<ChecklistItemRow> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> title;
  final Value<bool> done;
  final Value<int> sortOrder;
  final Value<String> searchText;
  final Value<int> rowid;
  const ChecklistItemsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.title = const Value.absent(),
    this.done = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.searchText = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChecklistItemsCompanion.insert({
    required String id,
    required String itemId,
    required String title,
    this.done = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.searchText = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       title = Value(title);
  static Insertable<ChecklistItemRow> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? title,
    Expression<bool>? done,
    Expression<int>? sortOrder,
    Expression<String>? searchText,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (title != null) 'title': title,
      if (done != null) 'done': done,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (searchText != null) 'search_text': searchText,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChecklistItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? title,
    Value<bool>? done,
    Value<int>? sortOrder,
    Value<String>? searchText,
    Value<int>? rowid,
  }) {
    return ChecklistItemsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      title: title ?? this.title,
      done: done ?? this.done,
      sortOrder: sortOrder ?? this.sortOrder,
      searchText: searchText ?? this.searchText,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (done.present) {
      map['done'] = Variable<bool>(done.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (searchText.present) {
      map['search_text'] = Variable<String>(searchText.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChecklistItemsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('done: $done, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('searchText: $searchText, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _applyingMeta = const VerificationMeta(
    'applying',
  );
  @override
  late final GeneratedColumn<bool> applying = GeneratedColumn<bool>(
    'applying',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("applying" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _forgottenMeta = const VerificationMeta(
    'forgotten',
  );
  @override
  late final GeneratedColumn<String> forgotten = GeneratedColumn<String>(
    'forgotten',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    spaceId,
    deviceName,
    location,
    enabled,
    applying,
    hlc,
    forgotten,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('applying')) {
      context.handle(
        _applyingMeta,
        applying.isAcceptableOrUnknown(data['applying']!, _applyingMeta),
      );
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('forgotten')) {
      context.handle(
        _forgottenMeta,
        forgotten.isAcceptableOrUnknown(data['forgotten']!, _forgottenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      applying: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}applying'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      forgotten: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}forgotten'],
      ),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final int id;

  /// This device's id in the sync space and in every clock stamp it issues.
  final String deviceId;

  /// The space this device joined; its key is in the keystore under this id.
  final String spaceId;

  /// The name other devices see, e.g. "Luca's iPhone".
  final String deviceName;

  /// How this device reaches the space: an encoded `SyncLocation`.
  final String location;

  /// Whether changes are being recorded for sync.
  final bool enabled;

  /// Set while remote changes are written, so the capture triggers do not
  /// record them as this device's own. Only ever set inside the
  /// transaction that clears it again.
  final bool applying;

  /// The last clock stamp this device issued or received.
  final String hlc;

  /// JSON map of device id to the newest stamp from that device among the
  /// deleted rows this device has forgotten (ADR 0020 §11). Told to the
  /// others in the device record: a device that has not read that far starts
  /// from a snapshot.
  final String? forgotten;
  const SyncStateRow({
    required this.id,
    required this.deviceId,
    required this.spaceId,
    required this.deviceName,
    required this.location,
    required this.enabled,
    required this.applying,
    required this.hlc,
    this.forgotten,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['space_id'] = Variable<String>(spaceId);
    map['device_name'] = Variable<String>(deviceName);
    map['location'] = Variable<String>(location);
    map['enabled'] = Variable<bool>(enabled);
    map['applying'] = Variable<bool>(applying);
    map['hlc'] = Variable<String>(hlc);
    if (!nullToAbsent || forgotten != null) {
      map['forgotten'] = Variable<String>(forgotten);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      spaceId: Value(spaceId),
      deviceName: Value(deviceName),
      location: Value(location),
      enabled: Value(enabled),
      applying: Value(applying),
      hlc: Value(hlc),
      forgotten: forgotten == null && nullToAbsent
          ? const Value.absent()
          : Value(forgotten),
    );
  }

  factory SyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      spaceId: serializer.fromJson<String>(json['spaceId']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      location: serializer.fromJson<String>(json['location']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      applying: serializer.fromJson<bool>(json['applying']),
      hlc: serializer.fromJson<String>(json['hlc']),
      forgotten: serializer.fromJson<String?>(json['forgotten']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'spaceId': serializer.toJson<String>(spaceId),
      'deviceName': serializer.toJson<String>(deviceName),
      'location': serializer.toJson<String>(location),
      'enabled': serializer.toJson<bool>(enabled),
      'applying': serializer.toJson<bool>(applying),
      'hlc': serializer.toJson<String>(hlc),
      'forgotten': serializer.toJson<String?>(forgotten),
    };
  }

  SyncStateRow copyWith({
    int? id,
    String? deviceId,
    String? spaceId,
    String? deviceName,
    String? location,
    bool? enabled,
    bool? applying,
    String? hlc,
    Value<String?> forgotten = const Value.absent(),
  }) => SyncStateRow(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    spaceId: spaceId ?? this.spaceId,
    deviceName: deviceName ?? this.deviceName,
    location: location ?? this.location,
    enabled: enabled ?? this.enabled,
    applying: applying ?? this.applying,
    hlc: hlc ?? this.hlc,
    forgotten: forgotten.present ? forgotten.value : this.forgotten,
  );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      location: data.location.present ? data.location.value : this.location,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      applying: data.applying.present ? data.applying.value : this.applying,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      forgotten: data.forgotten.present ? data.forgotten.value : this.forgotten,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('spaceId: $spaceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('location: $location, ')
          ..write('enabled: $enabled, ')
          ..write('applying: $applying, ')
          ..write('hlc: $hlc, ')
          ..write('forgotten: $forgotten')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    spaceId,
    deviceName,
    location,
    enabled,
    applying,
    hlc,
    forgotten,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.spaceId == this.spaceId &&
          other.deviceName == this.deviceName &&
          other.location == this.location &&
          other.enabled == this.enabled &&
          other.applying == this.applying &&
          other.hlc == this.hlc &&
          other.forgotten == this.forgotten);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<String> spaceId;
  final Value<String> deviceName;
  final Value<String> location;
  final Value<bool> enabled;
  final Value<bool> applying;
  final Value<String> hlc;
  final Value<String?> forgotten;
  const SyncStateCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.location = const Value.absent(),
    this.enabled = const Value.absent(),
    this.applying = const Value.absent(),
    this.hlc = const Value.absent(),
    this.forgotten = const Value.absent(),
  });
  SyncStateCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    required String spaceId,
    required String deviceName,
    required String location,
    required bool enabled,
    this.applying = const Value.absent(),
    required String hlc,
    this.forgotten = const Value.absent(),
  }) : deviceId = Value(deviceId),
       spaceId = Value(spaceId),
       deviceName = Value(deviceName),
       location = Value(location),
       enabled = Value(enabled),
       hlc = Value(hlc);
  static Insertable<SyncStateRow> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? spaceId,
    Expression<String>? deviceName,
    Expression<String>? location,
    Expression<bool>? enabled,
    Expression<bool>? applying,
    Expression<String>? hlc,
    Expression<String>? forgotten,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (spaceId != null) 'space_id': spaceId,
      if (deviceName != null) 'device_name': deviceName,
      if (location != null) 'location': location,
      if (enabled != null) 'enabled': enabled,
      if (applying != null) 'applying': applying,
      if (hlc != null) 'hlc': hlc,
      if (forgotten != null) 'forgotten': forgotten,
    });
  }

  SyncStateCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<String>? spaceId,
    Value<String>? deviceName,
    Value<String>? location,
    Value<bool>? enabled,
    Value<bool>? applying,
    Value<String>? hlc,
    Value<String?>? forgotten,
  }) {
    return SyncStateCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      spaceId: spaceId ?? this.spaceId,
      deviceName: deviceName ?? this.deviceName,
      location: location ?? this.location,
      enabled: enabled ?? this.enabled,
      applying: applying ?? this.applying,
      hlc: hlc ?? this.hlc,
      forgotten: forgotten ?? this.forgotten,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (applying.present) {
      map['applying'] = Variable<bool>(applying.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (forgotten.present) {
      map['forgotten'] = Variable<String>(forgotten.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('spaceId: $spaceId, ')
          ..write('deviceName: $deviceName, ')
          ..write('location: $location, ')
          ..write('enabled: $enabled, ')
          ..write('applying: $applying, ')
          ..write('hlc: $hlc, ')
          ..write('forgotten: $forgotten')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedColumnsMeta = const VerificationMeta(
    'changedColumns',
  );
  @override
  late final GeneratedColumn<String> changedColumns = GeneratedColumn<String>(
    'changed_columns',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<int> changedAt = GeneratedColumn<int>(
    'changed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    entity,
    rowId,
    kind,
    changedColumns,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('table_name')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['table_name']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('changed_columns')) {
      context.handle(
        _changedColumnsMeta,
        changedColumns.isAcceptableOrUnknown(
          data['changed_columns']!,
          _changedColumnsMeta,
        ),
      );
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  SyncOutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      changedColumns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changed_columns'],
      ),
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}changed_at'],
      ),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxRow extends DataClass implements Insertable<SyncOutboxRow> {
  final int seq;
  final String entity;
  final String rowId;

  /// A `SyncOpKind` name.
  final String kind;

  /// For an update, the changed columns, comma-separated.
  final String? changedColumns;

  /// When the change was made, in Unix milliseconds: what stamps it, not
  /// when it is sent (schema v36). Null for a change recorded by an older
  /// schema's triggers; it counts as made when it is sent.
  final int? changedAt;
  const SyncOutboxRow({
    required this.seq,
    required this.entity,
    required this.rowId,
    required this.kind,
    this.changedColumns,
    this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['table_name'] = Variable<String>(entity);
    map['row_id'] = Variable<String>(rowId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || changedColumns != null) {
      map['changed_columns'] = Variable<String>(changedColumns);
    }
    if (!nullToAbsent || changedAt != null) {
      map['changed_at'] = Variable<int>(changedAt);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      seq: Value(seq),
      entity: Value(entity),
      rowId: Value(rowId),
      kind: Value(kind),
      changedColumns: changedColumns == null && nullToAbsent
          ? const Value.absent()
          : Value(changedColumns),
      changedAt: changedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(changedAt),
    );
  }

  factory SyncOutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      entity: serializer.fromJson<String>(json['entity']),
      rowId: serializer.fromJson<String>(json['rowId']),
      kind: serializer.fromJson<String>(json['kind']),
      changedColumns: serializer.fromJson<String?>(json['changedColumns']),
      changedAt: serializer.fromJson<int?>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'entity': serializer.toJson<String>(entity),
      'rowId': serializer.toJson<String>(rowId),
      'kind': serializer.toJson<String>(kind),
      'changedColumns': serializer.toJson<String?>(changedColumns),
      'changedAt': serializer.toJson<int?>(changedAt),
    };
  }

  SyncOutboxRow copyWith({
    int? seq,
    String? entity,
    String? rowId,
    String? kind,
    Value<String?> changedColumns = const Value.absent(),
    Value<int?> changedAt = const Value.absent(),
  }) => SyncOutboxRow(
    seq: seq ?? this.seq,
    entity: entity ?? this.entity,
    rowId: rowId ?? this.rowId,
    kind: kind ?? this.kind,
    changedColumns: changedColumns.present
        ? changedColumns.value
        : this.changedColumns,
    changedAt: changedAt.present ? changedAt.value : this.changedAt,
  );
  SyncOutboxRow copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      entity: data.entity.present ? data.entity.value : this.entity,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      kind: data.kind.present ? data.kind.value : this.kind,
      changedColumns: data.changedColumns.present
          ? data.changedColumns.value
          : this.changedColumns,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxRow(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('kind: $kind, ')
          ..write('changedColumns: $changedColumns, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(seq, entity, rowId, kind, changedColumns, changedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxRow &&
          other.seq == this.seq &&
          other.entity == this.entity &&
          other.rowId == this.rowId &&
          other.kind == this.kind &&
          other.changedColumns == this.changedColumns &&
          other.changedAt == this.changedAt);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxRow> {
  final Value<int> seq;
  final Value<String> entity;
  final Value<String> rowId;
  final Value<String> kind;
  final Value<String?> changedColumns;
  final Value<int?> changedAt;
  const SyncOutboxCompanion({
    this.seq = const Value.absent(),
    this.entity = const Value.absent(),
    this.rowId = const Value.absent(),
    this.kind = const Value.absent(),
    this.changedColumns = const Value.absent(),
    this.changedAt = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String entity,
    required String rowId,
    required String kind,
    this.changedColumns = const Value.absent(),
    this.changedAt = const Value.absent(),
  }) : entity = Value(entity),
       rowId = Value(rowId),
       kind = Value(kind);
  static Insertable<SyncOutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? entity,
    Expression<String>? rowId,
    Expression<String>? kind,
    Expression<String>? changedColumns,
    Expression<int>? changedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (entity != null) 'table_name': entity,
      if (rowId != null) 'row_id': rowId,
      if (kind != null) 'kind': kind,
      if (changedColumns != null) 'changed_columns': changedColumns,
      if (changedAt != null) 'changed_at': changedAt,
    });
  }

  SyncOutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? entity,
    Value<String>? rowId,
    Value<String>? kind,
    Value<String?>? changedColumns,
    Value<int?>? changedAt,
  }) {
    return SyncOutboxCompanion(
      seq: seq ?? this.seq,
      entity: entity ?? this.entity,
      rowId: rowId ?? this.rowId,
      kind: kind ?? this.kind,
      changedColumns: changedColumns ?? this.changedColumns,
      changedAt: changedAt ?? this.changedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (entity.present) {
      map['table_name'] = Variable<String>(entity.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (changedColumns.present) {
      map['changed_columns'] = Variable<String>(changedColumns.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<int>(changedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('kind: $kind, ')
          ..write('changedColumns: $changedColumns, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncRowsTable extends SyncRows
    with TableInfo<$SyncRowsTable, SyncRowRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>(
    'row_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fieldClocksMeta = const VerificationMeta(
    'fieldClocks',
  );
  @override
  late final GeneratedColumn<String> fieldClocks = GeneratedColumn<String>(
    'field_clocks',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _withheldMeta = const VerificationMeta(
    'withheld',
  );
  @override
  late final GeneratedColumn<String> withheld = GeneratedColumn<String>(
    'withheld',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entity,
    rowId,
    hlc,
    deleted,
    fieldClocks,
    withheld,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncRowRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['table_name']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    } else if (isInserting) {
      context.missing(_deletedMeta);
    }
    if (data.containsKey('field_clocks')) {
      context.handle(
        _fieldClocksMeta,
        fieldClocks.isAcceptableOrUnknown(
          data['field_clocks']!,
          _fieldClocksMeta,
        ),
      );
    }
    if (data.containsKey('withheld')) {
      context.handle(
        _withheldMeta,
        withheld.isAcceptableOrUnknown(data['withheld']!, _withheldMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, rowId};
  @override
  SyncRowRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncRowRow(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}row_id'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      fieldClocks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_clocks'],
      )!,
      withheld: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}withheld'],
      ),
    );
  }

  @override
  $SyncRowsTable createAlias(String alias) {
    return $SyncRowsTable(attachedDatabase, alias);
  }
}

class SyncRowRow extends DataClass implements Insertable<SyncRowRow> {
  final String entity;
  final String rowId;

  /// The stamp of the row's insert or delete, whichever was last. A field
  /// missing from [fieldClocks] last changed with it.
  final String hlc;
  final bool deleted;

  /// JSON object of column name to stamp, for fields changed since [hlc].
  final String fieldClocks;

  /// JSON object of column name to merged value, for what the row's own
  /// table does not show as merged (ADR 0020 §3, `RowState.withheld`): a
  /// reference to a row that is gone, a whole row whose parent is gone, an
  /// edit made after the row's delete. Null when nothing is withheld.
  final String? withheld;
  const SyncRowRow({
    required this.entity,
    required this.rowId,
    required this.hlc,
    required this.deleted,
    required this.fieldClocks,
    this.withheld,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(entity);
    map['row_id'] = Variable<String>(rowId);
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['field_clocks'] = Variable<String>(fieldClocks);
    if (!nullToAbsent || withheld != null) {
      map['withheld'] = Variable<String>(withheld);
    }
    return map;
  }

  SyncRowsCompanion toCompanion(bool nullToAbsent) {
    return SyncRowsCompanion(
      entity: Value(entity),
      rowId: Value(rowId),
      hlc: Value(hlc),
      deleted: Value(deleted),
      fieldClocks: Value(fieldClocks),
      withheld: withheld == null && nullToAbsent
          ? const Value.absent()
          : Value(withheld),
    );
  }

  factory SyncRowRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncRowRow(
      entity: serializer.fromJson<String>(json['entity']),
      rowId: serializer.fromJson<String>(json['rowId']),
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      fieldClocks: serializer.fromJson<String>(json['fieldClocks']),
      withheld: serializer.fromJson<String?>(json['withheld']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'rowId': serializer.toJson<String>(rowId),
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'fieldClocks': serializer.toJson<String>(fieldClocks),
      'withheld': serializer.toJson<String?>(withheld),
    };
  }

  SyncRowRow copyWith({
    String? entity,
    String? rowId,
    String? hlc,
    bool? deleted,
    String? fieldClocks,
    Value<String?> withheld = const Value.absent(),
  }) => SyncRowRow(
    entity: entity ?? this.entity,
    rowId: rowId ?? this.rowId,
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    fieldClocks: fieldClocks ?? this.fieldClocks,
    withheld: withheld.present ? withheld.value : this.withheld,
  );
  SyncRowRow copyWithCompanion(SyncRowsCompanion data) {
    return SyncRowRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      fieldClocks: data.fieldClocks.present
          ? data.fieldClocks.value
          : this.fieldClocks,
      withheld: data.withheld.present ? data.withheld.value : this.withheld,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncRowRow(')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('fieldClocks: $fieldClocks, ')
          ..write('withheld: $withheld')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entity, rowId, hlc, deleted, fieldClocks, withheld);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncRowRow &&
          other.entity == this.entity &&
          other.rowId == this.rowId &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.fieldClocks == this.fieldClocks &&
          other.withheld == this.withheld);
}

class SyncRowsCompanion extends UpdateCompanion<SyncRowRow> {
  final Value<String> entity;
  final Value<String> rowId;
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> fieldClocks;
  final Value<String?> withheld;
  final Value<int> rowid;
  const SyncRowsCompanion({
    this.entity = const Value.absent(),
    this.rowId = const Value.absent(),
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.fieldClocks = const Value.absent(),
    this.withheld = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncRowsCompanion.insert({
    required String entity,
    required String rowId,
    required String hlc,
    required bool deleted,
    this.fieldClocks = const Value.absent(),
    this.withheld = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       rowId = Value(rowId),
       hlc = Value(hlc),
       deleted = Value(deleted);
  static Insertable<SyncRowRow> custom({
    Expression<String>? entity,
    Expression<String>? rowId,
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? fieldClocks,
    Expression<String>? withheld,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'table_name': entity,
      if (rowId != null) 'row_id': rowId,
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (fieldClocks != null) 'field_clocks': fieldClocks,
      if (withheld != null) 'withheld': withheld,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncRowsCompanion copyWith({
    Value<String>? entity,
    Value<String>? rowId,
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? fieldClocks,
    Value<String?>? withheld,
    Value<int>? rowid,
  }) {
    return SyncRowsCompanion(
      entity: entity ?? this.entity,
      rowId: rowId ?? this.rowId,
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      fieldClocks: fieldClocks ?? this.fieldClocks,
      withheld: withheld ?? this.withheld,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['table_name'] = Variable<String>(entity.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (fieldClocks.present) {
      map['field_clocks'] = Variable<String>(fieldClocks.value);
    }
    if (withheld.present) {
      map['withheld'] = Variable<String>(withheld.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncRowsCompanion(')
          ..write('entity: $entity, ')
          ..write('rowId: $rowId, ')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('fieldClocks: $fieldClocks, ')
          ..write('withheld: $withheld, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncLogTable extends SyncLog with TableInfo<$SyncLogTable, SyncLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedMeta = const VerificationMeta(
    'published',
  );
  @override
  late final GeneratedColumn<bool> published = GeneratedColumn<bool>(
    'published',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("published" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [seq, payload, published];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('published')) {
      context.handle(
        _publishedMeta,
        published.isAcceptableOrUnknown(data['published']!, _publishedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  SyncLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncLogRow(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      published: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}published'],
      )!,
    );
  }

  @override
  $SyncLogTable createAlias(String alias) {
    return $SyncLogTable(attachedDatabase, alias);
  }
}

class SyncLogRow extends DataClass implements Insertable<SyncLogRow> {
  final int seq;

  /// The encoded `SyncSegment`.
  final String payload;
  final bool published;
  const SyncLogRow({
    required this.seq,
    required this.payload,
    required this.published,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['payload'] = Variable<String>(payload);
    map['published'] = Variable<bool>(published);
    return map;
  }

  SyncLogCompanion toCompanion(bool nullToAbsent) {
    return SyncLogCompanion(
      seq: Value(seq),
      payload: Value(payload),
      published: Value(published),
    );
  }

  factory SyncLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncLogRow(
      seq: serializer.fromJson<int>(json['seq']),
      payload: serializer.fromJson<String>(json['payload']),
      published: serializer.fromJson<bool>(json['published']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'payload': serializer.toJson<String>(payload),
      'published': serializer.toJson<bool>(published),
    };
  }

  SyncLogRow copyWith({int? seq, String? payload, bool? published}) =>
      SyncLogRow(
        seq: seq ?? this.seq,
        payload: payload ?? this.payload,
        published: published ?? this.published,
      );
  SyncLogRow copyWithCompanion(SyncLogCompanion data) {
    return SyncLogRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      payload: data.payload.present ? data.payload.value : this.payload,
      published: data.published.present ? data.published.value : this.published,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogRow(')
          ..write('seq: $seq, ')
          ..write('payload: $payload, ')
          ..write('published: $published')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, payload, published);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncLogRow &&
          other.seq == this.seq &&
          other.payload == this.payload &&
          other.published == this.published);
}

class SyncLogCompanion extends UpdateCompanion<SyncLogRow> {
  final Value<int> seq;
  final Value<String> payload;
  final Value<bool> published;
  const SyncLogCompanion({
    this.seq = const Value.absent(),
    this.payload = const Value.absent(),
    this.published = const Value.absent(),
  });
  SyncLogCompanion.insert({
    this.seq = const Value.absent(),
    required String payload,
    this.published = const Value.absent(),
  }) : payload = Value(payload);
  static Insertable<SyncLogRow> custom({
    Expression<int>? seq,
    Expression<String>? payload,
    Expression<bool>? published,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (payload != null) 'payload': payload,
      if (published != null) 'published': published,
    });
  }

  SyncLogCompanion copyWith({
    Value<int>? seq,
    Value<String>? payload,
    Value<bool>? published,
  }) {
    return SyncLogCompanion(
      seq: seq ?? this.seq,
      payload: payload ?? this.payload,
      published: published ?? this.published,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (published.present) {
      map['published'] = Variable<bool>(published.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncLogCompanion(')
          ..write('seq: $seq, ')
          ..write('payload: $payload, ')
          ..write('published: $published')
          ..write(')'))
        .toString();
  }
}

class $SyncPeersTable extends SyncPeers
    with TableInfo<$SyncPeersTable, SyncPeerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncPeersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedSeqMeta = const VerificationMeta(
    'appliedSeq',
  );
  @override
  late final GeneratedColumn<int> appliedSeq = GeneratedColumn<int>(
    'applied_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appliedHlcMeta = const VerificationMeta(
    'appliedHlc',
  );
  @override
  late final GeneratedColumn<String> appliedHlc = GeneratedColumn<String>(
    'applied_hlc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [deviceId, appliedSeq, appliedHlc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_peers';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncPeerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('applied_seq')) {
      context.handle(
        _appliedSeqMeta,
        appliedSeq.isAcceptableOrUnknown(data['applied_seq']!, _appliedSeqMeta),
      );
    } else if (isInserting) {
      context.missing(_appliedSeqMeta);
    }
    if (data.containsKey('applied_hlc')) {
      context.handle(
        _appliedHlcMeta,
        appliedHlc.isAcceptableOrUnknown(data['applied_hlc']!, _appliedHlcMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  SyncPeerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPeerRow(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      appliedSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}applied_seq'],
      )!,
      appliedHlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}applied_hlc'],
      ),
    );
  }

  @override
  $SyncPeersTable createAlias(String alias) {
    return $SyncPeersTable(attachedDatabase, alias);
  }
}

class SyncPeerRow extends DataClass implements Insertable<SyncPeerRow> {
  final String deviceId;
  final int appliedSeq;

  /// The stamp of the last change in the last segment applied: what the
  /// device's own stamps say it has read of that peer. Null before the first
  /// segment (and for ones applied by an older build).
  final String? appliedHlc;
  const SyncPeerRow({
    required this.deviceId,
    required this.appliedSeq,
    this.appliedHlc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['applied_seq'] = Variable<int>(appliedSeq);
    if (!nullToAbsent || appliedHlc != null) {
      map['applied_hlc'] = Variable<String>(appliedHlc);
    }
    return map;
  }

  SyncPeersCompanion toCompanion(bool nullToAbsent) {
    return SyncPeersCompanion(
      deviceId: Value(deviceId),
      appliedSeq: Value(appliedSeq),
      appliedHlc: appliedHlc == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedHlc),
    );
  }

  factory SyncPeerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPeerRow(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      appliedSeq: serializer.fromJson<int>(json['appliedSeq']),
      appliedHlc: serializer.fromJson<String?>(json['appliedHlc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'appliedSeq': serializer.toJson<int>(appliedSeq),
      'appliedHlc': serializer.toJson<String?>(appliedHlc),
    };
  }

  SyncPeerRow copyWith({
    String? deviceId,
    int? appliedSeq,
    Value<String?> appliedHlc = const Value.absent(),
  }) => SyncPeerRow(
    deviceId: deviceId ?? this.deviceId,
    appliedSeq: appliedSeq ?? this.appliedSeq,
    appliedHlc: appliedHlc.present ? appliedHlc.value : this.appliedHlc,
  );
  SyncPeerRow copyWithCompanion(SyncPeersCompanion data) {
    return SyncPeerRow(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      appliedSeq: data.appliedSeq.present
          ? data.appliedSeq.value
          : this.appliedSeq,
      appliedHlc: data.appliedHlc.present
          ? data.appliedHlc.value
          : this.appliedHlc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncPeerRow(')
          ..write('deviceId: $deviceId, ')
          ..write('appliedSeq: $appliedSeq, ')
          ..write('appliedHlc: $appliedHlc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deviceId, appliedSeq, appliedHlc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncPeerRow &&
          other.deviceId == this.deviceId &&
          other.appliedSeq == this.appliedSeq &&
          other.appliedHlc == this.appliedHlc);
}

class SyncPeersCompanion extends UpdateCompanion<SyncPeerRow> {
  final Value<String> deviceId;
  final Value<int> appliedSeq;
  final Value<String?> appliedHlc;
  final Value<int> rowid;
  const SyncPeersCompanion({
    this.deviceId = const Value.absent(),
    this.appliedSeq = const Value.absent(),
    this.appliedHlc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncPeersCompanion.insert({
    required String deviceId,
    required int appliedSeq,
    this.appliedHlc = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       appliedSeq = Value(appliedSeq);
  static Insertable<SyncPeerRow> custom({
    Expression<String>? deviceId,
    Expression<int>? appliedSeq,
    Expression<String>? appliedHlc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (appliedSeq != null) 'applied_seq': appliedSeq,
      if (appliedHlc != null) 'applied_hlc': appliedHlc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncPeersCompanion copyWith({
    Value<String>? deviceId,
    Value<int>? appliedSeq,
    Value<String?>? appliedHlc,
    Value<int>? rowid,
  }) {
    return SyncPeersCompanion(
      deviceId: deviceId ?? this.deviceId,
      appliedSeq: appliedSeq ?? this.appliedSeq,
      appliedHlc: appliedHlc ?? this.appliedHlc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (appliedSeq.present) {
      map['applied_seq'] = Variable<int>(appliedSeq.value);
    }
    if (appliedHlc.present) {
      map['applied_hlc'] = Variable<String>(appliedHlc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPeersCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('appliedSeq: $appliedSeq, ')
          ..write('appliedHlc: $appliedHlc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncParkedTable extends SyncParked
    with TableInfo<$SyncParkedTable, SyncParkedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncParkedTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_parked';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncParkedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncParkedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncParkedRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $SyncParkedTable createAlias(String alias) {
    return $SyncParkedTable(attachedDatabase, alias);
  }
}

class SyncParkedRow extends DataClass implements Insertable<SyncParkedRow> {
  final int id;

  /// The `SyncOp` as JSON.
  final String payload;
  const SyncParkedRow({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  SyncParkedCompanion toCompanion(bool nullToAbsent) {
    return SyncParkedCompanion(id: Value(id), payload: Value(payload));
  }

  factory SyncParkedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncParkedRow(
      id: serializer.fromJson<int>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  SyncParkedRow copyWith({int? id, String? payload}) =>
      SyncParkedRow(id: id ?? this.id, payload: payload ?? this.payload);
  SyncParkedRow copyWithCompanion(SyncParkedCompanion data) {
    return SyncParkedRow(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncParkedRow(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncParkedRow &&
          other.id == this.id &&
          other.payload == this.payload);
}

class SyncParkedCompanion extends UpdateCompanion<SyncParkedRow> {
  final Value<int> id;
  final Value<String> payload;
  const SyncParkedCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
  });
  SyncParkedCompanion.insert({
    this.id = const Value.absent(),
    required String payload,
  }) : payload = Value(payload);
  static Insertable<SyncParkedRow> custom({
    Expression<int>? id,
    Expression<String>? payload,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
    });
  }

  SyncParkedCompanion copyWith({Value<int>? id, Value<String>? payload}) {
    return SyncParkedCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncParkedCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }
}

class $IdAliasesTable extends IdAliases
    with TableInfo<$IdAliasesTable, IdAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'table_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<String> fromId = GeneratedColumn<String>(
    'from_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  @override
  late final GeneratedColumn<String> toId = GeneratedColumn<String>(
    'to_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entity, fromId, toId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'id_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<IdAliasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['table_name']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('to_id')) {
      context.handle(
        _toIdMeta,
        toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entity, fromId};
  @override
  IdAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdAliasRow(
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_name'],
      )!,
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_id'],
      )!,
      toId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_id'],
      )!,
    );
  }

  @override
  $IdAliasesTable createAlias(String alias) {
    return $IdAliasesTable(attachedDatabase, alias);
  }
}

class IdAliasRow extends DataClass implements Insertable<IdAliasRow> {
  final String entity;
  final String fromId;
  final String toId;
  const IdAliasRow({
    required this.entity,
    required this.fromId,
    required this.toId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(entity);
    map['from_id'] = Variable<String>(fromId);
    map['to_id'] = Variable<String>(toId);
    return map;
  }

  IdAliasesCompanion toCompanion(bool nullToAbsent) {
    return IdAliasesCompanion(
      entity: Value(entity),
      fromId: Value(fromId),
      toId: Value(toId),
    );
  }

  factory IdAliasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdAliasRow(
      entity: serializer.fromJson<String>(json['entity']),
      fromId: serializer.fromJson<String>(json['fromId']),
      toId: serializer.fromJson<String>(json['toId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entity': serializer.toJson<String>(entity),
      'fromId': serializer.toJson<String>(fromId),
      'toId': serializer.toJson<String>(toId),
    };
  }

  IdAliasRow copyWith({String? entity, String? fromId, String? toId}) =>
      IdAliasRow(
        entity: entity ?? this.entity,
        fromId: fromId ?? this.fromId,
        toId: toId ?? this.toId,
      );
  IdAliasRow copyWithCompanion(IdAliasesCompanion data) {
    return IdAliasRow(
      entity: data.entity.present ? data.entity.value : this.entity,
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toId: data.toId.present ? data.toId.value : this.toId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdAliasRow(')
          ..write('entity: $entity, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entity, fromId, toId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdAliasRow &&
          other.entity == this.entity &&
          other.fromId == this.fromId &&
          other.toId == this.toId);
}

class IdAliasesCompanion extends UpdateCompanion<IdAliasRow> {
  final Value<String> entity;
  final Value<String> fromId;
  final Value<String> toId;
  final Value<int> rowid;
  const IdAliasesCompanion({
    this.entity = const Value.absent(),
    this.fromId = const Value.absent(),
    this.toId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IdAliasesCompanion.insert({
    required String entity,
    required String fromId,
    required String toId,
    this.rowid = const Value.absent(),
  }) : entity = Value(entity),
       fromId = Value(fromId),
       toId = Value(toId);
  static Insertable<IdAliasRow> custom({
    Expression<String>? entity,
    Expression<String>? fromId,
    Expression<String>? toId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entity != null) 'table_name': entity,
      if (fromId != null) 'from_id': fromId,
      if (toId != null) 'to_id': toId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IdAliasesCompanion copyWith({
    Value<String>? entity,
    Value<String>? fromId,
    Value<String>? toId,
    Value<int>? rowid,
  }) {
    return IdAliasesCompanion(
      entity: entity ?? this.entity,
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entity.present) {
      map['table_name'] = Variable<String>(entity.value);
    }
    if (fromId.present) {
      map['from_id'] = Variable<String>(fromId.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<String>(toId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdAliasesCompanion(')
          ..write('entity: $entity, ')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentFileRemovalsTable extends AttachmentFileRemovals
    with TableInfo<$AttachmentFileRemovalsTable, AttachmentFileRemovalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentFileRemovalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [path];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachment_file_removals';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttachmentFileRemovalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {path};
  @override
  AttachmentFileRemovalRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttachmentFileRemovalRow(
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
    );
  }

  @override
  $AttachmentFileRemovalsTable createAlias(String alias) {
    return $AttachmentFileRemovalsTable(attachedDatabase, alias);
  }
}

class AttachmentFileRemovalRow extends DataClass
    implements Insertable<AttachmentFileRemovalRow> {
  final String path;
  const AttachmentFileRemovalRow({required this.path});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path'] = Variable<String>(path);
    return map;
  }

  AttachmentFileRemovalsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentFileRemovalsCompanion(path: Value(path));
  }

  factory AttachmentFileRemovalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttachmentFileRemovalRow(
      path: serializer.fromJson<String>(json['path']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'path': serializer.toJson<String>(path)};
  }

  AttachmentFileRemovalRow copyWith({String? path}) =>
      AttachmentFileRemovalRow(path: path ?? this.path);
  AttachmentFileRemovalRow copyWithCompanion(
    AttachmentFileRemovalsCompanion data,
  ) {
    return AttachmentFileRemovalRow(
      path: data.path.present ? data.path.value : this.path,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentFileRemovalRow(')
          ..write('path: $path')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => path.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttachmentFileRemovalRow && other.path == this.path);
}

class AttachmentFileRemovalsCompanion
    extends UpdateCompanion<AttachmentFileRemovalRow> {
  final Value<String> path;
  final Value<int> rowid;
  const AttachmentFileRemovalsCompanion({
    this.path = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentFileRemovalsCompanion.insert({
    required String path,
    this.rowid = const Value.absent(),
  }) : path = Value(path);
  static Insertable<AttachmentFileRemovalRow> custom({
    Expression<String>? path,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (path != null) 'path': path,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentFileRemovalsCompanion copyWith({
    Value<String>? path,
    Value<int>? rowid,
  }) {
    return AttachmentFileRemovalsCompanion(
      path: path ?? this.path,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentFileRemovalsCompanion(')
          ..write('path: $path, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncBlobCandidatesTable extends SyncBlobCandidates
    with TableInfo<$SyncBlobCandidatesTable, SyncBlobCandidateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncBlobCandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _blobNameMeta = const VerificationMeta(
    'blobName',
  );
  @override
  late final GeneratedColumn<String> blobName = GeneratedColumn<String>(
    'blob_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<DateTime> since = GeneratedColumn<DateTime>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [blobName, since];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_blob_candidates';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncBlobCandidateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('blob_name')) {
      context.handle(
        _blobNameMeta,
        blobName.isAcceptableOrUnknown(data['blob_name']!, _blobNameMeta),
      );
    } else if (isInserting) {
      context.missing(_blobNameMeta);
    }
    if (data.containsKey('since')) {
      context.handle(
        _sinceMeta,
        since.isAcceptableOrUnknown(data['since']!, _sinceMeta),
      );
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {blobName};
  @override
  SyncBlobCandidateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncBlobCandidateRow(
      blobName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blob_name'],
      )!,
      since: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}since'],
      )!,
    );
  }

  @override
  $SyncBlobCandidatesTable createAlias(String alias) {
    return $SyncBlobCandidatesTable(attachedDatabase, alias);
  }
}

class SyncBlobCandidateRow extends DataClass
    implements Insertable<SyncBlobCandidateRow> {
  final String blobName;
  final DateTime since;
  const SyncBlobCandidateRow({required this.blobName, required this.since});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['blob_name'] = Variable<String>(blobName);
    map['since'] = Variable<DateTime>(since);
    return map;
  }

  SyncBlobCandidatesCompanion toCompanion(bool nullToAbsent) {
    return SyncBlobCandidatesCompanion(
      blobName: Value(blobName),
      since: Value(since),
    );
  }

  factory SyncBlobCandidateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncBlobCandidateRow(
      blobName: serializer.fromJson<String>(json['blobName']),
      since: serializer.fromJson<DateTime>(json['since']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'blobName': serializer.toJson<String>(blobName),
      'since': serializer.toJson<DateTime>(since),
    };
  }

  SyncBlobCandidateRow copyWith({String? blobName, DateTime? since}) =>
      SyncBlobCandidateRow(
        blobName: blobName ?? this.blobName,
        since: since ?? this.since,
      );
  SyncBlobCandidateRow copyWithCompanion(SyncBlobCandidatesCompanion data) {
    return SyncBlobCandidateRow(
      blobName: data.blobName.present ? data.blobName.value : this.blobName,
      since: data.since.present ? data.since.value : this.since,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncBlobCandidateRow(')
          ..write('blobName: $blobName, ')
          ..write('since: $since')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(blobName, since);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncBlobCandidateRow &&
          other.blobName == this.blobName &&
          other.since == this.since);
}

class SyncBlobCandidatesCompanion
    extends UpdateCompanion<SyncBlobCandidateRow> {
  final Value<String> blobName;
  final Value<DateTime> since;
  final Value<int> rowid;
  const SyncBlobCandidatesCompanion({
    this.blobName = const Value.absent(),
    this.since = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncBlobCandidatesCompanion.insert({
    required String blobName,
    required DateTime since,
    this.rowid = const Value.absent(),
  }) : blobName = Value(blobName),
       since = Value(since);
  static Insertable<SyncBlobCandidateRow> custom({
    Expression<String>? blobName,
    Expression<DateTime>? since,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (blobName != null) 'blob_name': blobName,
      if (since != null) 'since': since,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncBlobCandidatesCompanion copyWith({
    Value<String>? blobName,
    Value<DateTime>? since,
    Value<int>? rowid,
  }) {
    return SyncBlobCandidatesCompanion(
      blobName: blobName ?? this.blobName,
      since: since ?? this.since,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (blobName.present) {
      map['blob_name'] = Variable<String>(blobName.value);
    }
    if (since.present) {
      map['since'] = Variable<DateTime>(since.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncBlobCandidatesCompanion(')
          ..write('blobName: $blobName, ')
          ..write('since: $since, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncAwayTable extends SyncAway
    with TableInfo<$SyncAwayTable, SyncAwayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncAwayTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _spaceIdMeta = const VerificationMeta(
    'spaceId',
  );
  @override
  late final GeneratedColumn<String> spaceId = GeneratedColumn<String>(
    'space_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leftAtMeta = const VerificationMeta('leftAt');
  @override
  late final GeneratedColumn<int> leftAt = GeneratedColumn<int>(
    'left_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, spaceId, leftAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_away';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncAwayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('space_id')) {
      context.handle(
        _spaceIdMeta,
        spaceId.isAcceptableOrUnknown(data['space_id']!, _spaceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_spaceIdMeta);
    }
    if (data.containsKey('left_at')) {
      context.handle(
        _leftAtMeta,
        leftAt.isAcceptableOrUnknown(data['left_at']!, _leftAtMeta),
      );
    } else if (isInserting) {
      context.missing(_leftAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncAwayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncAwayRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      spaceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}space_id'],
      )!,
      leftAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_at'],
      )!,
    );
  }

  @override
  $SyncAwayTable createAlias(String alias) {
    return $SyncAwayTable(attachedDatabase, alias);
  }
}

class SyncAwayRow extends DataClass implements Insertable<SyncAwayRow> {
  final int id;
  final String spaceId;

  /// When this device left, in Unix milliseconds by the capture clock.
  final int leftAt;
  const SyncAwayRow({
    required this.id,
    required this.spaceId,
    required this.leftAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['space_id'] = Variable<String>(spaceId);
    map['left_at'] = Variable<int>(leftAt);
    return map;
  }

  SyncAwayCompanion toCompanion(bool nullToAbsent) {
    return SyncAwayCompanion(
      id: Value(id),
      spaceId: Value(spaceId),
      leftAt: Value(leftAt),
    );
  }

  factory SyncAwayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncAwayRow(
      id: serializer.fromJson<int>(json['id']),
      spaceId: serializer.fromJson<String>(json['spaceId']),
      leftAt: serializer.fromJson<int>(json['leftAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'spaceId': serializer.toJson<String>(spaceId),
      'leftAt': serializer.toJson<int>(leftAt),
    };
  }

  SyncAwayRow copyWith({int? id, String? spaceId, int? leftAt}) => SyncAwayRow(
    id: id ?? this.id,
    spaceId: spaceId ?? this.spaceId,
    leftAt: leftAt ?? this.leftAt,
  );
  SyncAwayRow copyWithCompanion(SyncAwayCompanion data) {
    return SyncAwayRow(
      id: data.id.present ? data.id.value : this.id,
      spaceId: data.spaceId.present ? data.spaceId.value : this.spaceId,
      leftAt: data.leftAt.present ? data.leftAt.value : this.leftAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncAwayRow(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('leftAt: $leftAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, spaceId, leftAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncAwayRow &&
          other.id == this.id &&
          other.spaceId == this.spaceId &&
          other.leftAt == this.leftAt);
}

class SyncAwayCompanion extends UpdateCompanion<SyncAwayRow> {
  final Value<int> id;
  final Value<String> spaceId;
  final Value<int> leftAt;
  const SyncAwayCompanion({
    this.id = const Value.absent(),
    this.spaceId = const Value.absent(),
    this.leftAt = const Value.absent(),
  });
  SyncAwayCompanion.insert({
    this.id = const Value.absent(),
    required String spaceId,
    required int leftAt,
  }) : spaceId = Value(spaceId),
       leftAt = Value(leftAt);
  static Insertable<SyncAwayRow> custom({
    Expression<int>? id,
    Expression<String>? spaceId,
    Expression<int>? leftAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (spaceId != null) 'space_id': spaceId,
      if (leftAt != null) 'left_at': leftAt,
    });
  }

  SyncAwayCompanion copyWith({
    Value<int>? id,
    Value<String>? spaceId,
    Value<int>? leftAt,
  }) {
    return SyncAwayCompanion(
      id: id ?? this.id,
      spaceId: spaceId ?? this.spaceId,
      leftAt: leftAt ?? this.leftAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (spaceId.present) {
      map['space_id'] = Variable<String>(spaceId.value);
    }
    if (leftAt.present) {
      map['left_at'] = Variable<int>(leftAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncAwayCompanion(')
          ..write('id: $id, ')
          ..write('spaceId: $spaceId, ')
          ..write('leftAt: $leftAt')
          ..write(')'))
        .toString();
  }
}

class $AssistantClientsTable extends AssistantClients
    with TableInfo<$AssistantClientsTable, AssistantClientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantClientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientKeyMeta = const VerificationMeta(
    'clientKey',
  );
  @override
  late final GeneratedColumn<String> clientKey = GeneratedColumn<String>(
    'client_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentPathMeta = const VerificationMeta(
    'parentPath',
  );
  @override
  late final GeneratedColumn<String> parentPath = GeneratedColumn<String>(
    'parent_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accessMeta = const VerificationMeta('access');
  @override
  late final GeneratedColumn<String> access = GeneratedColumn<String>(
    'access',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _approvedAtMeta = const VerificationMeta(
    'approvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> approvedAt = GeneratedColumn<DateTime>(
    'approved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _asksFirstMeta = const VerificationMeta(
    'asksFirst',
  );
  @override
  late final GeneratedColumn<bool> asksFirst = GeneratedColumn<bool>(
    'asks_first',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("asks_first" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    clientKey,
    name,
    parentPath,
    access,
    approvedAt,
    lastUsedAt,
    asksFirst,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_clients';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantClientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_key')) {
      context.handle(
        _clientKeyMeta,
        clientKey.isAcceptableOrUnknown(data['client_key']!, _clientKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_clientKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_path')) {
      context.handle(
        _parentPathMeta,
        parentPath.isAcceptableOrUnknown(data['parent_path']!, _parentPathMeta),
      );
    }
    if (data.containsKey('access')) {
      context.handle(
        _accessMeta,
        access.isAcceptableOrUnknown(data['access']!, _accessMeta),
      );
    } else if (isInserting) {
      context.missing(_accessMeta);
    }
    if (data.containsKey('approved_at')) {
      context.handle(
        _approvedAtMeta,
        approvedAt.isAcceptableOrUnknown(data['approved_at']!, _approvedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_approvedAtMeta);
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('asks_first')) {
      context.handle(
        _asksFirstMeta,
        asksFirst.isAcceptableOrUnknown(data['asks_first']!, _asksFirstMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientKey};
  @override
  AssistantClientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantClientRow(
      clientKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parentPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_path'],
      ),
      access: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}access'],
      )!,
      approvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}approved_at'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
      asksFirst: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}asks_first'],
      )!,
    );
  }

  @override
  $AssistantClientsTable createAlias(String alias) {
    return $AssistantClientsTable(attachedDatabase, alias);
  }
}

class AssistantClientRow extends DataClass
    implements Insertable<AssistantClientRow> {
  /// The client key: `clientInfo.name` and the helper's parent executable
  /// path, joined (see `AssistantClientKey`).
  final String clientKey;
  final String name;
  final String? parentPath;

  /// An `AssistantAccess` name.
  final String access;
  final DateTime approvedAt;
  final DateTime? lastUsedAt;

  /// False once the person chose not to be asked about this app's changes
  /// (ADR 0023 §5). Every approval starts with asking.
  final bool asksFirst;
  const AssistantClientRow({
    required this.clientKey,
    required this.name,
    this.parentPath,
    required this.access,
    required this.approvedAt,
    this.lastUsedAt,
    required this.asksFirst,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_key'] = Variable<String>(clientKey);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentPath != null) {
      map['parent_path'] = Variable<String>(parentPath);
    }
    map['access'] = Variable<String>(access);
    map['approved_at'] = Variable<DateTime>(approvedAt);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    map['asks_first'] = Variable<bool>(asksFirst);
    return map;
  }

  AssistantClientsCompanion toCompanion(bool nullToAbsent) {
    return AssistantClientsCompanion(
      clientKey: Value(clientKey),
      name: Value(name),
      parentPath: parentPath == null && nullToAbsent
          ? const Value.absent()
          : Value(parentPath),
      access: Value(access),
      approvedAt: Value(approvedAt),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      asksFirst: Value(asksFirst),
    );
  }

  factory AssistantClientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantClientRow(
      clientKey: serializer.fromJson<String>(json['clientKey']),
      name: serializer.fromJson<String>(json['name']),
      parentPath: serializer.fromJson<String?>(json['parentPath']),
      access: serializer.fromJson<String>(json['access']),
      approvedAt: serializer.fromJson<DateTime>(json['approvedAt']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
      asksFirst: serializer.fromJson<bool>(json['asksFirst']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientKey': serializer.toJson<String>(clientKey),
      'name': serializer.toJson<String>(name),
      'parentPath': serializer.toJson<String?>(parentPath),
      'access': serializer.toJson<String>(access),
      'approvedAt': serializer.toJson<DateTime>(approvedAt),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
      'asksFirst': serializer.toJson<bool>(asksFirst),
    };
  }

  AssistantClientRow copyWith({
    String? clientKey,
    String? name,
    Value<String?> parentPath = const Value.absent(),
    String? access,
    DateTime? approvedAt,
    Value<DateTime?> lastUsedAt = const Value.absent(),
    bool? asksFirst,
  }) => AssistantClientRow(
    clientKey: clientKey ?? this.clientKey,
    name: name ?? this.name,
    parentPath: parentPath.present ? parentPath.value : this.parentPath,
    access: access ?? this.access,
    approvedAt: approvedAt ?? this.approvedAt,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    asksFirst: asksFirst ?? this.asksFirst,
  );
  AssistantClientRow copyWithCompanion(AssistantClientsCompanion data) {
    return AssistantClientRow(
      clientKey: data.clientKey.present ? data.clientKey.value : this.clientKey,
      name: data.name.present ? data.name.value : this.name,
      parentPath: data.parentPath.present
          ? data.parentPath.value
          : this.parentPath,
      access: data.access.present ? data.access.value : this.access,
      approvedAt: data.approvedAt.present
          ? data.approvedAt.value
          : this.approvedAt,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      asksFirst: data.asksFirst.present ? data.asksFirst.value : this.asksFirst,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantClientRow(')
          ..write('clientKey: $clientKey, ')
          ..write('name: $name, ')
          ..write('parentPath: $parentPath, ')
          ..write('access: $access, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('asksFirst: $asksFirst')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    clientKey,
    name,
    parentPath,
    access,
    approvedAt,
    lastUsedAt,
    asksFirst,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantClientRow &&
          other.clientKey == this.clientKey &&
          other.name == this.name &&
          other.parentPath == this.parentPath &&
          other.access == this.access &&
          other.approvedAt == this.approvedAt &&
          other.lastUsedAt == this.lastUsedAt &&
          other.asksFirst == this.asksFirst);
}

class AssistantClientsCompanion extends UpdateCompanion<AssistantClientRow> {
  final Value<String> clientKey;
  final Value<String> name;
  final Value<String?> parentPath;
  final Value<String> access;
  final Value<DateTime> approvedAt;
  final Value<DateTime?> lastUsedAt;
  final Value<bool> asksFirst;
  final Value<int> rowid;
  const AssistantClientsCompanion({
    this.clientKey = const Value.absent(),
    this.name = const Value.absent(),
    this.parentPath = const Value.absent(),
    this.access = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.asksFirst = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssistantClientsCompanion.insert({
    required String clientKey,
    required String name,
    this.parentPath = const Value.absent(),
    required String access,
    required DateTime approvedAt,
    this.lastUsedAt = const Value.absent(),
    this.asksFirst = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : clientKey = Value(clientKey),
       name = Value(name),
       access = Value(access),
       approvedAt = Value(approvedAt);
  static Insertable<AssistantClientRow> custom({
    Expression<String>? clientKey,
    Expression<String>? name,
    Expression<String>? parentPath,
    Expression<String>? access,
    Expression<DateTime>? approvedAt,
    Expression<DateTime>? lastUsedAt,
    Expression<bool>? asksFirst,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientKey != null) 'client_key': clientKey,
      if (name != null) 'name': name,
      if (parentPath != null) 'parent_path': parentPath,
      if (access != null) 'access': access,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (asksFirst != null) 'asks_first': asksFirst,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssistantClientsCompanion copyWith({
    Value<String>? clientKey,
    Value<String>? name,
    Value<String?>? parentPath,
    Value<String>? access,
    Value<DateTime>? approvedAt,
    Value<DateTime?>? lastUsedAt,
    Value<bool>? asksFirst,
    Value<int>? rowid,
  }) {
    return AssistantClientsCompanion(
      clientKey: clientKey ?? this.clientKey,
      name: name ?? this.name,
      parentPath: parentPath ?? this.parentPath,
      access: access ?? this.access,
      approvedAt: approvedAt ?? this.approvedAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      asksFirst: asksFirst ?? this.asksFirst,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientKey.present) {
      map['client_key'] = Variable<String>(clientKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentPath.present) {
      map['parent_path'] = Variable<String>(parentPath.value);
    }
    if (access.present) {
      map['access'] = Variable<String>(access.value);
    }
    if (approvedAt.present) {
      map['approved_at'] = Variable<DateTime>(approvedAt.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    if (asksFirst.present) {
      map['asks_first'] = Variable<bool>(asksFirst.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantClientsCompanion(')
          ..write('clientKey: $clientKey, ')
          ..write('name: $name, ')
          ..write('parentPath: $parentPath, ')
          ..write('access: $access, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('asksFirst: $asksFirst, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssistantHiddenAreasTable extends AssistantHiddenAreas
    with TableInfo<$AssistantHiddenAreasTable, AssistantHiddenAreaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantHiddenAreasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _areaIdMeta = const VerificationMeta('areaId');
  @override
  late final GeneratedColumn<String> areaId = GeneratedColumn<String>(
    'area_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [areaId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_hidden_areas';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantHiddenAreaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('area_id')) {
      context.handle(
        _areaIdMeta,
        areaId.isAcceptableOrUnknown(data['area_id']!, _areaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_areaIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {areaId};
  @override
  AssistantHiddenAreaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantHiddenAreaRow(
      areaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $AssistantHiddenAreasTable createAlias(String alias) {
    return $AssistantHiddenAreasTable(attachedDatabase, alias);
  }
}

class AssistantHiddenAreaRow extends DataClass
    implements Insertable<AssistantHiddenAreaRow> {
  final String areaId;

  /// The Area's name, kept current by a trigger. An Area with this name
  /// counts as hidden too, as when a restore or sync brings it back under
  /// another id.
  final String name;
  const AssistantHiddenAreaRow({required this.areaId, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['area_id'] = Variable<String>(areaId);
    map['name'] = Variable<String>(name);
    return map;
  }

  AssistantHiddenAreasCompanion toCompanion(bool nullToAbsent) {
    return AssistantHiddenAreasCompanion(
      areaId: Value(areaId),
      name: Value(name),
    );
  }

  factory AssistantHiddenAreaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantHiddenAreaRow(
      areaId: serializer.fromJson<String>(json['areaId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'areaId': serializer.toJson<String>(areaId),
      'name': serializer.toJson<String>(name),
    };
  }

  AssistantHiddenAreaRow copyWith({String? areaId, String? name}) =>
      AssistantHiddenAreaRow(
        areaId: areaId ?? this.areaId,
        name: name ?? this.name,
      );
  AssistantHiddenAreaRow copyWithCompanion(AssistantHiddenAreasCompanion data) {
    return AssistantHiddenAreaRow(
      areaId: data.areaId.present ? data.areaId.value : this.areaId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantHiddenAreaRow(')
          ..write('areaId: $areaId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(areaId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantHiddenAreaRow &&
          other.areaId == this.areaId &&
          other.name == this.name);
}

class AssistantHiddenAreasCompanion
    extends UpdateCompanion<AssistantHiddenAreaRow> {
  final Value<String> areaId;
  final Value<String> name;
  final Value<int> rowid;
  const AssistantHiddenAreasCompanion({
    this.areaId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssistantHiddenAreasCompanion.insert({
    required String areaId,
    required String name,
    this.rowid = const Value.absent(),
  }) : areaId = Value(areaId),
       name = Value(name);
  static Insertable<AssistantHiddenAreaRow> custom({
    Expression<String>? areaId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (areaId != null) 'area_id': areaId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssistantHiddenAreasCompanion copyWith({
    Value<String>? areaId,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return AssistantHiddenAreasCompanion(
      areaId: areaId ?? this.areaId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (areaId.present) {
      map['area_id'] = Variable<String>(areaId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantHiddenAreasCompanion(')
          ..write('areaId: $areaId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssistantSettingsTable extends AssistantSettings
    with TableInfo<$AssistantSettingsTable, AssistantSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  AssistantSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantSettingRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AssistantSettingsTable createAlias(String alias) {
    return $AssistantSettingsTable(attachedDatabase, alias);
  }
}

class AssistantSettingRow extends DataClass
    implements Insertable<AssistantSettingRow> {
  final String name;
  final String value;
  const AssistantSettingRow({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  AssistantSettingsCompanion toCompanion(bool nullToAbsent) {
    return AssistantSettingsCompanion(name: Value(name), value: Value(value));
  }

  factory AssistantSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantSettingRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  AssistantSettingRow copyWith({String? name, String? value}) =>
      AssistantSettingRow(name: name ?? this.name, value: value ?? this.value);
  AssistantSettingRow copyWithCompanion(AssistantSettingsCompanion data) {
    return AssistantSettingRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantSettingRow(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantSettingRow &&
          other.name == this.name &&
          other.value == this.value);
}

class AssistantSettingsCompanion extends UpdateCompanion<AssistantSettingRow> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const AssistantSettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssistantSettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<AssistantSettingRow> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssistantSettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AssistantSettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantSettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AssistantActivitiesTable extends AssistantActivities
    with TableInfo<$AssistantActivitiesTable, AssistantActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantActivitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clientKeyMeta = const VerificationMeta(
    'clientKey',
  );
  @override
  late final GeneratedColumn<String> clientKey = GeneratedColumn<String>(
    'client_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toolMeta = const VerificationMeta('tool');
  @override
  late final GeneratedColumn<String> tool = GeneratedColumn<String>(
    'tool',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _callsMeta = const VerificationMeta('calls');
  @override
  late final GeneratedColumn<int> calls = GeneratedColumn<int>(
    'calls',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientKey,
    tool,
    at,
    calls,
    state,
    detail,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_activity';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantActivityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_key')) {
      context.handle(
        _clientKeyMeta,
        clientKey.isAcceptableOrUnknown(data['client_key']!, _clientKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_clientKeyMeta);
    }
    if (data.containsKey('tool')) {
      context.handle(
        _toolMeta,
        tool.isAcceptableOrUnknown(data['tool']!, _toolMeta),
      );
    } else if (isInserting) {
      context.missing(_toolMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('calls')) {
      context.handle(
        _callsMeta,
        calls.isAcceptableOrUnknown(data['calls']!, _callsMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    } else if (isInserting) {
      context.missing(_detailMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssistantActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantActivityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_key'],
      )!,
      tool: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      calls: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}calls'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  $AssistantActivitiesTable createAlias(String alias) {
    return $AssistantActivitiesTable(attachedDatabase, alias);
  }
}

class AssistantActivityRow extends DataClass
    implements Insertable<AssistantActivityRow> {
  final int id;

  /// An `AssistantClientKey` value.
  final String clientKey;

  /// The MCP tool's name.
  final String tool;

  /// The latest call the row stands for.
  final DateTime at;

  /// How many reads the row stands for.
  final int calls;

  /// An `AssistantActivityState` name.
  final String state;

  /// JSON: what was asked, never what was found.
  final String detail;
  const AssistantActivityRow({
    required this.id,
    required this.clientKey,
    required this.tool,
    required this.at,
    required this.calls,
    required this.state,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_key'] = Variable<String>(clientKey);
    map['tool'] = Variable<String>(tool);
    map['at'] = Variable<DateTime>(at);
    map['calls'] = Variable<int>(calls);
    map['state'] = Variable<String>(state);
    map['detail'] = Variable<String>(detail);
    return map;
  }

  AssistantActivitiesCompanion toCompanion(bool nullToAbsent) {
    return AssistantActivitiesCompanion(
      id: Value(id),
      clientKey: Value(clientKey),
      tool: Value(tool),
      at: Value(at),
      calls: Value(calls),
      state: Value(state),
      detail: Value(detail),
    );
  }

  factory AssistantActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantActivityRow(
      id: serializer.fromJson<int>(json['id']),
      clientKey: serializer.fromJson<String>(json['clientKey']),
      tool: serializer.fromJson<String>(json['tool']),
      at: serializer.fromJson<DateTime>(json['at']),
      calls: serializer.fromJson<int>(json['calls']),
      state: serializer.fromJson<String>(json['state']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientKey': serializer.toJson<String>(clientKey),
      'tool': serializer.toJson<String>(tool),
      'at': serializer.toJson<DateTime>(at),
      'calls': serializer.toJson<int>(calls),
      'state': serializer.toJson<String>(state),
      'detail': serializer.toJson<String>(detail),
    };
  }

  AssistantActivityRow copyWith({
    int? id,
    String? clientKey,
    String? tool,
    DateTime? at,
    int? calls,
    String? state,
    String? detail,
  }) => AssistantActivityRow(
    id: id ?? this.id,
    clientKey: clientKey ?? this.clientKey,
    tool: tool ?? this.tool,
    at: at ?? this.at,
    calls: calls ?? this.calls,
    state: state ?? this.state,
    detail: detail ?? this.detail,
  );
  AssistantActivityRow copyWithCompanion(AssistantActivitiesCompanion data) {
    return AssistantActivityRow(
      id: data.id.present ? data.id.value : this.id,
      clientKey: data.clientKey.present ? data.clientKey.value : this.clientKey,
      tool: data.tool.present ? data.tool.value : this.tool,
      at: data.at.present ? data.at.value : this.at,
      calls: data.calls.present ? data.calls.value : this.calls,
      state: data.state.present ? data.state.value : this.state,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantActivityRow(')
          ..write('id: $id, ')
          ..write('clientKey: $clientKey, ')
          ..write('tool: $tool, ')
          ..write('at: $at, ')
          ..write('calls: $calls, ')
          ..write('state: $state, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, clientKey, tool, at, calls, state, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantActivityRow &&
          other.id == this.id &&
          other.clientKey == this.clientKey &&
          other.tool == this.tool &&
          other.at == this.at &&
          other.calls == this.calls &&
          other.state == this.state &&
          other.detail == this.detail);
}

class AssistantActivitiesCompanion
    extends UpdateCompanion<AssistantActivityRow> {
  final Value<int> id;
  final Value<String> clientKey;
  final Value<String> tool;
  final Value<DateTime> at;
  final Value<int> calls;
  final Value<String> state;
  final Value<String> detail;
  const AssistantActivitiesCompanion({
    this.id = const Value.absent(),
    this.clientKey = const Value.absent(),
    this.tool = const Value.absent(),
    this.at = const Value.absent(),
    this.calls = const Value.absent(),
    this.state = const Value.absent(),
    this.detail = const Value.absent(),
  });
  AssistantActivitiesCompanion.insert({
    this.id = const Value.absent(),
    required String clientKey,
    required String tool,
    required DateTime at,
    this.calls = const Value.absent(),
    required String state,
    required String detail,
  }) : clientKey = Value(clientKey),
       tool = Value(tool),
       at = Value(at),
       state = Value(state),
       detail = Value(detail);
  static Insertable<AssistantActivityRow> custom({
    Expression<int>? id,
    Expression<String>? clientKey,
    Expression<String>? tool,
    Expression<DateTime>? at,
    Expression<int>? calls,
    Expression<String>? state,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientKey != null) 'client_key': clientKey,
      if (tool != null) 'tool': tool,
      if (at != null) 'at': at,
      if (calls != null) 'calls': calls,
      if (state != null) 'state': state,
      if (detail != null) 'detail': detail,
    });
  }

  AssistantActivitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? clientKey,
    Value<String>? tool,
    Value<DateTime>? at,
    Value<int>? calls,
    Value<String>? state,
    Value<String>? detail,
  }) {
    return AssistantActivitiesCompanion(
      id: id ?? this.id,
      clientKey: clientKey ?? this.clientKey,
      tool: tool ?? this.tool,
      at: at ?? this.at,
      calls: calls ?? this.calls,
      state: state ?? this.state,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientKey.present) {
      map['client_key'] = Variable<String>(clientKey.value);
    }
    if (tool.present) {
      map['tool'] = Variable<String>(tool.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (calls.present) {
      map['calls'] = Variable<int>(calls.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('clientKey: $clientKey, ')
          ..write('tool: $tool, ')
          ..write('at: $at, ')
          ..write('calls: $calls, ')
          ..write('state: $state, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $AssistantUndoStepsTable extends AssistantUndoSteps
    with TableInfo<$AssistantUndoStepsTable, AssistantUndoStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssistantUndoStepsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _activityIdMeta = const VerificationMeta(
    'activityId',
  );
  @override
  late final GeneratedColumn<int> activityId = GeneratedColumn<int>(
    'activity_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assistant_activity (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<String> step = GeneratedColumn<String>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, activityId, step];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assistant_undo_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<AssistantUndoStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_id')) {
      context.handle(
        _activityIdMeta,
        activityId.isAcceptableOrUnknown(data['activity_id']!, _activityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    } else if (isInserting) {
      context.missing(_stepMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AssistantUndoStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AssistantUndoStepRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}activity_id'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step'],
      )!,
    );
  }

  @override
  $AssistantUndoStepsTable createAlias(String alias) {
    return $AssistantUndoStepsTable(attachedDatabase, alias);
  }
}

class AssistantUndoStepRow extends DataClass
    implements Insertable<AssistantUndoStepRow> {
  final int id;
  final int activityId;

  /// An encoded `AssistantUndoStep`.
  final String step;
  const AssistantUndoStepRow({
    required this.id,
    required this.activityId,
    required this.step,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_id'] = Variable<int>(activityId);
    map['step'] = Variable<String>(step);
    return map;
  }

  AssistantUndoStepsCompanion toCompanion(bool nullToAbsent) {
    return AssistantUndoStepsCompanion(
      id: Value(id),
      activityId: Value(activityId),
      step: Value(step),
    );
  }

  factory AssistantUndoStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AssistantUndoStepRow(
      id: serializer.fromJson<int>(json['id']),
      activityId: serializer.fromJson<int>(json['activityId']),
      step: serializer.fromJson<String>(json['step']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityId': serializer.toJson<int>(activityId),
      'step': serializer.toJson<String>(step),
    };
  }

  AssistantUndoStepRow copyWith({int? id, int? activityId, String? step}) =>
      AssistantUndoStepRow(
        id: id ?? this.id,
        activityId: activityId ?? this.activityId,
        step: step ?? this.step,
      );
  AssistantUndoStepRow copyWithCompanion(AssistantUndoStepsCompanion data) {
    return AssistantUndoStepRow(
      id: data.id.present ? data.id.value : this.id,
      activityId: data.activityId.present
          ? data.activityId.value
          : this.activityId,
      step: data.step.present ? data.step.value : this.step,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AssistantUndoStepRow(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('step: $step')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, activityId, step);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AssistantUndoStepRow &&
          other.id == this.id &&
          other.activityId == this.activityId &&
          other.step == this.step);
}

class AssistantUndoStepsCompanion
    extends UpdateCompanion<AssistantUndoStepRow> {
  final Value<int> id;
  final Value<int> activityId;
  final Value<String> step;
  const AssistantUndoStepsCompanion({
    this.id = const Value.absent(),
    this.activityId = const Value.absent(),
    this.step = const Value.absent(),
  });
  AssistantUndoStepsCompanion.insert({
    this.id = const Value.absent(),
    required int activityId,
    required String step,
  }) : activityId = Value(activityId),
       step = Value(step);
  static Insertable<AssistantUndoStepRow> custom({
    Expression<int>? id,
    Expression<int>? activityId,
    Expression<String>? step,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityId != null) 'activity_id': activityId,
      if (step != null) 'step': step,
    });
  }

  AssistantUndoStepsCompanion copyWith({
    Value<int>? id,
    Value<int>? activityId,
    Value<String>? step,
  }) {
    return AssistantUndoStepsCompanion(
      id: id ?? this.id,
      activityId: activityId ?? this.activityId,
      step: step ?? this.step,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<int>(activityId.value);
    }
    if (step.present) {
      map['step'] = Variable<String>(step.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssistantUndoStepsCompanion(')
          ..write('id: $id, ')
          ..write('activityId: $activityId, ')
          ..write('step: $step')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AreasTable areas = $AreasTable(this);
  late final $ProjectsTable projects = $ProjectsTable(this);
  late final $ProjectSectionsTable projectSections = $ProjectSectionsTable(
    this,
  );
  late final $ItemsTable items = $ItemsTable(this);
  late final $ContextsTable contexts = $ContextsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $CalendarMirrorsTable calendarMirrors = $CalendarMirrorsTable(
    this,
  );
  late final $TagsTable tags = $TagsTable(this);
  late final $ItemTagsTable itemTags = $ItemTagsTable(this);
  late final $ImportBatchesTable importBatches = $ImportBatchesTable(this);
  late final $InboxWidgetReceiptsTable inboxWidgetReceipts =
      $InboxWidgetReceiptsTable(this);
  late final $ReferenceSectionsTable referenceSections =
      $ReferenceSectionsTable(this);
  late final $ReferenceFilingsTable referenceFilings = $ReferenceFilingsTable(
    this,
  );
  late final $SomedaySectionsTable somedaySections = $SomedaySectionsTable(
    this,
  );
  late final $SomedayFilingsTable somedayFilings = $SomedayFilingsTable(this);
  late final $ChecklistItemsTable checklistItems = $ChecklistItemsTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final $SyncRowsTable syncRows = $SyncRowsTable(this);
  late final $SyncLogTable syncLog = $SyncLogTable(this);
  late final $SyncPeersTable syncPeers = $SyncPeersTable(this);
  late final $SyncParkedTable syncParked = $SyncParkedTable(this);
  late final $IdAliasesTable idAliases = $IdAliasesTable(this);
  late final $AttachmentFileRemovalsTable attachmentFileRemovals =
      $AttachmentFileRemovalsTable(this);
  late final $SyncBlobCandidatesTable syncBlobCandidates =
      $SyncBlobCandidatesTable(this);
  late final $SyncAwayTable syncAway = $SyncAwayTable(this);
  late final $AssistantClientsTable assistantClients = $AssistantClientsTable(
    this,
  );
  late final $AssistantHiddenAreasTable assistantHiddenAreas =
      $AssistantHiddenAreasTable(this);
  late final $AssistantSettingsTable assistantSettings =
      $AssistantSettingsTable(this);
  late final $AssistantActivitiesTable assistantActivities =
      $AssistantActivitiesTable(this);
  late final $AssistantUndoStepsTable assistantUndoSteps =
      $AssistantUndoStepsTable(this);
  late final Index itemsProjectId = Index(
    'items_project_id',
    'CREATE INDEX items_project_id ON items (project_id)',
  );
  late final Index itemsStatusCompletedAt = Index(
    'items_status_completed_at',
    'CREATE INDEX items_status_completed_at ON items (status, completed_at)',
  );
  late final Index itemTagsTagId = Index(
    'item_tags_tag_id',
    'CREATE INDEX item_tags_tag_id ON item_tags (tag_id)',
  );
  late final Index importBatchesFingerprint = Index(
    'import_batches_fingerprint',
    'CREATE INDEX import_batches_fingerprint ON import_batches (fingerprint)',
  );
  late final Index inboxWidgetSuccessor = Index(
    'inbox_widget_successor',
    'CREATE INDEX inbox_widget_successor ON inbox_widget_receipts (successor_id)',
  );
  late final Index projectSectionsProjectId = Index(
    'project_sections_project_id',
    'CREATE INDEX project_sections_project_id ON project_sections (project_id)',
  );
  late final Index checklistItemsItemId = Index(
    'checklist_items_item_id',
    'CREATE INDEX checklist_items_item_id ON checklist_items (item_id)',
  );
  late final Index assistantUndoStepsActivity = Index(
    'assistant_undo_steps_activity',
    'CREATE INDEX assistant_undo_steps_activity ON assistant_undo_steps (activity_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    areas,
    projects,
    projectSections,
    items,
    contexts,
    attachments,
    reviews,
    calendarMirrors,
    tags,
    itemTags,
    importBatches,
    inboxWidgetReceipts,
    referenceSections,
    referenceFilings,
    somedaySections,
    somedayFilings,
    checklistItems,
    syncState,
    syncOutbox,
    syncRows,
    syncLog,
    syncPeers,
    syncParked,
    idAliases,
    attachmentFileRemovals,
    syncBlobCandidates,
    syncAway,
    assistantClients,
    assistantHiddenAreas,
    assistantSettings,
    assistantActivities,
    assistantUndoSteps,
    itemsProjectId,
    itemsStatusCompletedAt,
    itemTagsTagId,
    importBatchesFingerprint,
    inboxWidgetSuccessor,
    projectSectionsProjectId,
    checklistItemsItemId,
    assistantUndoStepsActivity,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'projects',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('project_sections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'areas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'project_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('items', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('item_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('item_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('inbox_widget_receipts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reference_filings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'reference_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reference_filings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('someday_filings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'someday_sections',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('someday_filings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('checklist_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assistant_activity',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('assistant_undo_steps', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AreasTableCreateCompanionBuilder =
    AreasCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$AreasTableUpdateCompanionBuilder =
    AreasCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

final class $$AreasTableReferences
    extends BaseReferences<_$AppDatabase, $AreasTable, AreaRow> {
  $$AreasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemsTable, List<ItemRow>> _itemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: $_aliasNameGenerator(db.areas.id, db.items.areaId),
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.areaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AreasTableFilterComposer extends Composer<_$AppDatabase, $AreasTable> {
  $$AreasTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.areaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AreasTableOrderingComposer
    extends Composer<_$AppDatabase, $AreasTable> {
  $$AreasTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AreasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AreasTable> {
  $$AreasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.areaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AreasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AreasTable,
          AreaRow,
          $$AreasTableFilterComposer,
          $$AreasTableOrderingComposer,
          $$AreasTableAnnotationComposer,
          $$AreasTableCreateCompanionBuilder,
          $$AreasTableUpdateCompanionBuilder,
          (AreaRow, $$AreasTableReferences),
          AreaRow,
          PrefetchHooks Function({bool itemsRefs})
        > {
  $$AreasTableTableManager(_$AppDatabase db, $AreasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AreasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AreasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AreasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AreasCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => AreasCompanion.insert(id: id, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$AreasTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedData<AreaRow, $AreasTable, ItemRow>(
                      currentTable: table,
                      referencedTable: $$AreasTableReferences._itemsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$AreasTableReferences(db, table, p0).itemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.areaId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AreasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AreasTable,
      AreaRow,
      $$AreasTableFilterComposer,
      $$AreasTableOrderingComposer,
      $$AreasTableAnnotationComposer,
      $$AreasTableCreateCompanionBuilder,
      $$AreasTableUpdateCompanionBuilder,
      (AreaRow, $$AreasTableReferences),
      AreaRow,
      PrefetchHooks Function({bool itemsRefs})
    >;
typedef $$ProjectsTableCreateCompanionBuilder =
    ProjectsCompanion Function({
      required String id,
      required String title,
      Value<String?> outcome,
      Value<String?> areaId,
      Value<ProjectStatus> status,
      Value<DateTime?> dueAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> lastReviewedAt,
      Value<bool> sequential,
      Value<String?> addedBy,
      Value<String?> defaultContextId,
      Value<bool> phased,
      Value<String?> dueDate,
      Value<int> rowid,
    });
typedef $$ProjectsTableUpdateCompanionBuilder =
    ProjectsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> outcome,
      Value<String?> areaId,
      Value<ProjectStatus> status,
      Value<DateTime?> dueAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> lastReviewedAt,
      Value<bool> sequential,
      Value<String?> addedBy,
      Value<String?> defaultContextId,
      Value<bool> phased,
      Value<String?> dueDate,
      Value<int> rowid,
    });

final class $$ProjectsTableReferences
    extends BaseReferences<_$AppDatabase, $ProjectsTable, ProjectRow> {
  $$ProjectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProjectSectionsTable, List<ProjectSectionRow>>
  _projectSectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.projectSections,
    aliasName: $_aliasNameGenerator(
      db.projects.id,
      db.projectSections.projectId,
    ),
  );

  $$ProjectSectionsTableProcessedTableManager get projectSectionsRefs {
    final manager = $$ProjectSectionsTableTableManager(
      $_db,
      $_db.projectSections,
    ).filter((f) => f.projectId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _projectSectionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProjectStatus, ProjectStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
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

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sequential => $composableBuilder(
    column: $table.sequential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultContextId => $composableBuilder(
    column: $table.defaultContextId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get phased => $composableBuilder(
    column: $table.phased,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> projectSectionsRefs(
    Expression<bool> Function($$ProjectSectionsTableFilterComposer f) f,
  ) {
    final $$ProjectSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectSections,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSectionsTableFilterComposer(
            $db: $db,
            $table: $db.projectSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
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

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sequential => $composableBuilder(
    column: $table.sequential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultContextId => $composableBuilder(
    column: $table.defaultContextId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get phased => $composableBuilder(
    column: $table.phased,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectsTable> {
  $$ProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProjectStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sequential => $composableBuilder(
    column: $table.sequential,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addedBy =>
      $composableBuilder(column: $table.addedBy, builder: (column) => column);

  GeneratedColumn<String> get defaultContextId => $composableBuilder(
    column: $table.defaultContextId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get phased =>
      $composableBuilder(column: $table.phased, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  Expression<T> projectSectionsRefs<T extends Object>(
    Expression<T> Function($$ProjectSectionsTableAnnotationComposer a) f,
  ) {
    final $$ProjectSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.projectSections,
      getReferencedColumn: (t) => t.projectId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.projectSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectsTable,
          ProjectRow,
          $$ProjectsTableFilterComposer,
          $$ProjectsTableOrderingComposer,
          $$ProjectsTableAnnotationComposer,
          $$ProjectsTableCreateCompanionBuilder,
          $$ProjectsTableUpdateCompanionBuilder,
          (ProjectRow, $$ProjectsTableReferences),
          ProjectRow,
          PrefetchHooks Function({bool projectSectionsRefs})
        > {
  $$ProjectsTableTableManager(_$AppDatabase db, $ProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<ProjectStatus> status = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<bool> sequential = const Value.absent(),
                Value<String?> addedBy = const Value.absent(),
                Value<String?> defaultContextId = const Value.absent(),
                Value<bool> phased = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion(
                id: id,
                title: title,
                outcome: outcome,
                areaId: areaId,
                status: status,
                dueAt: dueAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastReviewedAt: lastReviewedAt,
                sequential: sequential,
                addedBy: addedBy,
                defaultContextId: defaultContextId,
                phased: phased,
                dueDate: dueDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> outcome = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<ProjectStatus> status = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<bool> sequential = const Value.absent(),
                Value<String?> addedBy = const Value.absent(),
                Value<String?> defaultContextId = const Value.absent(),
                Value<bool> phased = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectsCompanion.insert(
                id: id,
                title: title,
                outcome: outcome,
                areaId: areaId,
                status: status,
                dueAt: dueAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastReviewedAt: lastReviewedAt,
                sequential: sequential,
                addedBy: addedBy,
                defaultContextId: defaultContextId,
                phased: phased,
                dueDate: dueDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProjectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectSectionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (projectSectionsRefs) db.projectSections,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (projectSectionsRefs)
                    await $_getPrefetchedData<
                      ProjectRow,
                      $ProjectsTable,
                      ProjectSectionRow
                    >(
                      currentTable: table,
                      referencedTable: $$ProjectsTableReferences
                          ._projectSectionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$ProjectsTableReferences(
                        db,
                        table,
                        p0,
                      ).projectSectionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.projectId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectsTable,
      ProjectRow,
      $$ProjectsTableFilterComposer,
      $$ProjectsTableOrderingComposer,
      $$ProjectsTableAnnotationComposer,
      $$ProjectsTableCreateCompanionBuilder,
      $$ProjectsTableUpdateCompanionBuilder,
      (ProjectRow, $$ProjectsTableReferences),
      ProjectRow,
      PrefetchHooks Function({bool projectSectionsRefs})
    >;
typedef $$ProjectSectionsTableCreateCompanionBuilder =
    ProjectSectionsCompanion Function({
      required String id,
      required String projectId,
      required String title,
      Value<int> sortOrder,
      Value<bool> oneAtATime,
      Value<int> rowid,
    });
typedef $$ProjectSectionsTableUpdateCompanionBuilder =
    ProjectSectionsCompanion Function({
      Value<String> id,
      Value<String> projectId,
      Value<String> title,
      Value<int> sortOrder,
      Value<bool> oneAtATime,
      Value<int> rowid,
    });

final class $$ProjectSectionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProjectSectionsTable,
          ProjectSectionRow
        > {
  $$ProjectSectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProjectsTable _projectIdTable(_$AppDatabase db) =>
      db.projects.createAlias(
        $_aliasNameGenerator(db.projectSections.projectId, db.projects.id),
      );

  $$ProjectsTableProcessedTableManager get projectId {
    final $_column = $_itemColumn<String>('project_id')!;

    final manager = $$ProjectsTableTableManager(
      $_db,
      $_db.projects,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_projectIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItemsTable, List<ItemRow>> _itemsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: $_aliasNameGenerator(db.projectSections.id, db.items.sectionId),
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProjectSectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ProjectSectionsTable> {
  $$ProjectSectionsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get oneAtATime => $composableBuilder(
    column: $table.oneAtATime,
    builder: (column) => ColumnFilters(column),
  );

  $$ProjectsTableFilterComposer get projectId {
    final $$ProjectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableFilterComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectSectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProjectSectionsTable> {
  $$ProjectSectionsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get oneAtATime => $composableBuilder(
    column: $table.oneAtATime,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProjectsTableOrderingComposer get projectId {
    final $$ProjectsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableOrderingComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProjectSectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProjectSectionsTable> {
  $$ProjectSectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get oneAtATime => $composableBuilder(
    column: $table.oneAtATime,
    builder: (column) => column,
  );

  $$ProjectsTableAnnotationComposer get projectId {
    final $$ProjectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.projectId,
      referencedTable: $db.projects,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectsTableAnnotationComposer(
            $db: $db,
            $table: $db.projects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProjectSectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProjectSectionsTable,
          ProjectSectionRow,
          $$ProjectSectionsTableFilterComposer,
          $$ProjectSectionsTableOrderingComposer,
          $$ProjectSectionsTableAnnotationComposer,
          $$ProjectSectionsTableCreateCompanionBuilder,
          $$ProjectSectionsTableUpdateCompanionBuilder,
          (ProjectSectionRow, $$ProjectSectionsTableReferences),
          ProjectSectionRow,
          PrefetchHooks Function({bool projectId, bool itemsRefs})
        > {
  $$ProjectSectionsTableTableManager(
    _$AppDatabase db,
    $ProjectSectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProjectSectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProjectSectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProjectSectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> projectId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> oneAtATime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectSectionsCompanion(
                id: id,
                projectId: projectId,
                title: title,
                sortOrder: sortOrder,
                oneAtATime: oneAtATime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String projectId,
                required String title,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> oneAtATime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProjectSectionsCompanion.insert(
                id: id,
                projectId: projectId,
                title: title,
                sortOrder: sortOrder,
                oneAtATime: oneAtATime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProjectSectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({projectId = false, itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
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
                    if (projectId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.projectId,
                                referencedTable:
                                    $$ProjectSectionsTableReferences
                                        ._projectIdTable(db),
                                referencedColumn:
                                    $$ProjectSectionsTableReferences
                                        ._projectIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedData<
                      ProjectSectionRow,
                      $ProjectSectionsTable,
                      ItemRow
                    >(
                      currentTable: table,
                      referencedTable: $$ProjectSectionsTableReferences
                          ._itemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ProjectSectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).itemsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sectionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProjectSectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProjectSectionsTable,
      ProjectSectionRow,
      $$ProjectSectionsTableFilterComposer,
      $$ProjectSectionsTableOrderingComposer,
      $$ProjectSectionsTableAnnotationComposer,
      $$ProjectSectionsTableCreateCompanionBuilder,
      $$ProjectSectionsTableUpdateCompanionBuilder,
      (ProjectSectionRow, $$ProjectSectionsTableReferences),
      ProjectSectionRow,
      PrefetchHooks Function({bool projectId, bool itemsRefs})
    >;
typedef $$ItemsTableCreateCompanionBuilder =
    ItemsCompanion Function({
      required String id,
      required String title,
      Value<String?> notes,
      Value<ItemStatus> status,
      Value<String?> projectId,
      Value<String?> contextId,
      Value<DateTime?> dueAt,
      Value<DateTime?> deferUntil,
      Value<String?> waitingOn,
      Value<Energy?> energy,
      Value<int?> timeEstimateMinutes,
      Value<bool> isTwoMin,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> completedAt,
      Value<ItemStatus?> previousStatus,
      Value<int> sortOrder,
      Value<int> projectSortOrder,
      Value<Recurrence?> recurrence,
      Value<int> recurrenceInterval,
      Value<DateTime?> recurrenceUntil,
      Value<int?> recurrenceCount,
      Value<int> recurrenceDoneCount,
      Value<String?> recurrenceByWeekdays,
      Value<int?> recurrenceMonthlyWeek,
      Value<int?> recurrenceMonthlyWeekday,
      Value<String?> calendarEventId,
      Value<String> searchText,
      Value<DateTime?> focusedAt,
      Value<String?> areaId,
      Value<ActionPriority?> priority,
      Value<String?> sectionId,
      Value<bool> isAppointment,
      Value<bool> isAllDay,
      Value<int?> focusRank,
      Value<String?> addedBy,
      Value<String?> dueDate,
      Value<String?> deferDate,
      Value<String?> recurrenceUntilDate,
      Value<int> rowid,
    });
typedef $$ItemsTableUpdateCompanionBuilder =
    ItemsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> notes,
      Value<ItemStatus> status,
      Value<String?> projectId,
      Value<String?> contextId,
      Value<DateTime?> dueAt,
      Value<DateTime?> deferUntil,
      Value<String?> waitingOn,
      Value<Energy?> energy,
      Value<int?> timeEstimateMinutes,
      Value<bool> isTwoMin,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> completedAt,
      Value<ItemStatus?> previousStatus,
      Value<int> sortOrder,
      Value<int> projectSortOrder,
      Value<Recurrence?> recurrence,
      Value<int> recurrenceInterval,
      Value<DateTime?> recurrenceUntil,
      Value<int?> recurrenceCount,
      Value<int> recurrenceDoneCount,
      Value<String?> recurrenceByWeekdays,
      Value<int?> recurrenceMonthlyWeek,
      Value<int?> recurrenceMonthlyWeekday,
      Value<String?> calendarEventId,
      Value<String> searchText,
      Value<DateTime?> focusedAt,
      Value<String?> areaId,
      Value<ActionPriority?> priority,
      Value<String?> sectionId,
      Value<bool> isAppointment,
      Value<bool> isAllDay,
      Value<int?> focusRank,
      Value<String?> addedBy,
      Value<String?> dueDate,
      Value<String?> deferDate,
      Value<String?> recurrenceUntilDate,
      Value<int> rowid,
    });

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, ItemRow> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AreasTable _areaIdTable(_$AppDatabase db) =>
      db.areas.createAlias($_aliasNameGenerator(db.items.areaId, db.areas.id));

  $$AreasTableProcessedTableManager? get areaId {
    final $_column = $_itemColumn<String>('area_id');
    if ($_column == null) return null;
    final manager = $$AreasTableTableManager(
      $_db,
      $_db.areas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_areaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProjectSectionsTable _sectionIdTable(_$AppDatabase db) =>
      db.projectSections.createAlias(
        $_aliasNameGenerator(db.items.sectionId, db.projectSections.id),
      );

  $$ProjectSectionsTableProcessedTableManager? get sectionId {
    final $_column = $_itemColumn<String>('section_id');
    if ($_column == null) return null;
    final manager = $$ProjectSectionsTableTableManager(
      $_db,
      $_db.projectSections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItemTagsTable, List<ItemTagRow>>
  _itemTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itemTags,
    aliasName: $_aliasNameGenerator(db.items.id, db.itemTags.itemId),
  );

  $$ItemTagsTableProcessedTableManager get itemTagsRefs {
    final manager = $$ItemTagsTableTableManager(
      $_db,
      $_db.itemTags,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InboxWidgetReceiptsTable,
    List<InboxWidgetReceiptRow>
  >
  _inboxWidgetReceiptsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.inboxWidgetReceipts,
        aliasName: $_aliasNameGenerator(
          db.items.id,
          db.inboxWidgetReceipts.itemId,
        ),
      );

  $$InboxWidgetReceiptsTableProcessedTableManager get inboxWidgetReceiptsRefs {
    final manager = $$InboxWidgetReceiptsTableTableManager(
      $_db,
      $_db.inboxWidgetReceipts,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _inboxWidgetReceiptsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReferenceFilingsTable, List<ReferenceFilingRow>>
  _referenceFilingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.referenceFilings,
    aliasName: $_aliasNameGenerator(db.items.id, db.referenceFilings.itemId),
  );

  $$ReferenceFilingsTableProcessedTableManager get referenceFilingsRefs {
    final manager = $$ReferenceFilingsTableTableManager(
      $_db,
      $_db.referenceFilings,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _referenceFilingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SomedayFilingsTable, List<SomedayFilingRow>>
  _somedayFilingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.somedayFilings,
    aliasName: $_aliasNameGenerator(db.items.id, db.somedayFilings.itemId),
  );

  $$SomedayFilingsTableProcessedTableManager get somedayFilingsRefs {
    final manager = $$SomedayFilingsTableTableManager(
      $_db,
      $_db.somedayFilings,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_somedayFilingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChecklistItemsTable, List<ChecklistItemRow>>
  _checklistItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.checklistItems,
    aliasName: $_aliasNameGenerator(db.items.id, db.checklistItems.itemId),
  );

  $$ChecklistItemsTableProcessedTableManager get checklistItemsRefs {
    final manager = $$ChecklistItemsTableTableManager(
      $_db,
      $_db.checklistItems,
    ).filter((f) => f.itemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checklistItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ItemStatus, ItemStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contextId => $composableBuilder(
    column: $table.contextId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deferUntil => $composableBuilder(
    column: $table.deferUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waitingOn => $composableBuilder(
    column: $table.waitingOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Energy?, Energy, String> get energy =>
      $composableBuilder(
        column: $table.energy,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get timeEstimateMinutes => $composableBuilder(
    column: $table.timeEstimateMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTwoMin => $composableBuilder(
    column: $table.isTwoMin,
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

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ItemStatus?, ItemStatus, String>
  get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get projectSortOrder => $composableBuilder(
    column: $table.projectSortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Recurrence?, Recurrence, String>
  get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recurrenceUntil => $composableBuilder(
    column: $table.recurrenceUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceCount => $composableBuilder(
    column: $table.recurrenceCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceDoneCount => $composableBuilder(
    column: $table.recurrenceDoneCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceByWeekdays => $composableBuilder(
    column: $table.recurrenceByWeekdays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceMonthlyWeek => $composableBuilder(
    column: $table.recurrenceMonthlyWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recurrenceMonthlyWeekday => $composableBuilder(
    column: $table.recurrenceMonthlyWeekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get focusedAt => $composableBuilder(
    column: $table.focusedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActionPriority?, ActionPriority, String>
  get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isAppointment => $composableBuilder(
    column: $table.isAppointment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get focusRank => $composableBuilder(
    column: $table.focusRank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deferDate => $composableBuilder(
    column: $table.deferDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recurrenceUntilDate => $composableBuilder(
    column: $table.recurrenceUntilDate,
    builder: (column) => ColumnFilters(column),
  );

  $$AreasTableFilterComposer get areaId {
    final $$AreasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.areas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AreasTableFilterComposer(
            $db: $db,
            $table: $db.areas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectSectionsTableFilterComposer get sectionId {
    final $$ProjectSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.projectSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSectionsTableFilterComposer(
            $db: $db,
            $table: $db.projectSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itemTagsRefs(
    Expression<bool> Function($$ItemTagsTableFilterComposer f) f,
  ) {
    final $$ItemTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemTags,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemTagsTableFilterComposer(
            $db: $db,
            $table: $db.itemTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> inboxWidgetReceiptsRefs(
    Expression<bool> Function($$InboxWidgetReceiptsTableFilterComposer f) f,
  ) {
    final $$InboxWidgetReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.inboxWidgetReceipts,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InboxWidgetReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.inboxWidgetReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> referenceFilingsRefs(
    Expression<bool> Function($$ReferenceFilingsTableFilterComposer f) f,
  ) {
    final $$ReferenceFilingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referenceFilings,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceFilingsTableFilterComposer(
            $db: $db,
            $table: $db.referenceFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> somedayFilingsRefs(
    Expression<bool> Function($$SomedayFilingsTableFilterComposer f) f,
  ) {
    final $$SomedayFilingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.somedayFilings,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedayFilingsTableFilterComposer(
            $db: $db,
            $table: $db.somedayFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checklistItemsRefs(
    Expression<bool> Function($$ChecklistItemsTableFilterComposer f) f,
  ) {
    final $$ChecklistItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableFilterComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get projectId => $composableBuilder(
    column: $table.projectId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contextId => $composableBuilder(
    column: $table.contextId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deferUntil => $composableBuilder(
    column: $table.deferUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waitingOn => $composableBuilder(
    column: $table.waitingOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get energy => $composableBuilder(
    column: $table.energy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeEstimateMinutes => $composableBuilder(
    column: $table.timeEstimateMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTwoMin => $composableBuilder(
    column: $table.isTwoMin,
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

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousStatus => $composableBuilder(
    column: $table.previousStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get projectSortOrder => $composableBuilder(
    column: $table.projectSortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrence => $composableBuilder(
    column: $table.recurrence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recurrenceUntil => $composableBuilder(
    column: $table.recurrenceUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceCount => $composableBuilder(
    column: $table.recurrenceCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceDoneCount => $composableBuilder(
    column: $table.recurrenceDoneCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceByWeekdays => $composableBuilder(
    column: $table.recurrenceByWeekdays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceMonthlyWeek => $composableBuilder(
    column: $table.recurrenceMonthlyWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recurrenceMonthlyWeekday => $composableBuilder(
    column: $table.recurrenceMonthlyWeekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get focusedAt => $composableBuilder(
    column: $table.focusedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAppointment => $composableBuilder(
    column: $table.isAppointment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAllDay => $composableBuilder(
    column: $table.isAllDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get focusRank => $composableBuilder(
    column: $table.focusRank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addedBy => $composableBuilder(
    column: $table.addedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deferDate => $composableBuilder(
    column: $table.deferDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recurrenceUntilDate => $composableBuilder(
    column: $table.recurrenceUntilDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$AreasTableOrderingComposer get areaId {
    final $$AreasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.areas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AreasTableOrderingComposer(
            $db: $db,
            $table: $db.areas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectSectionsTableOrderingComposer get sectionId {
    final $$ProjectSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.projectSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.projectSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get projectId =>
      $composableBuilder(column: $table.projectId, builder: (column) => column);

  GeneratedColumn<String> get contextId =>
      $composableBuilder(column: $table.contextId, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deferUntil => $composableBuilder(
    column: $table.deferUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waitingOn =>
      $composableBuilder(column: $table.waitingOn, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Energy?, String> get energy =>
      $composableBuilder(column: $table.energy, builder: (column) => column);

  GeneratedColumn<int> get timeEstimateMinutes => $composableBuilder(
    column: $table.timeEstimateMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTwoMin =>
      $composableBuilder(column: $table.isTwoMin, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ItemStatus?, String> get previousStatus =>
      $composableBuilder(
        column: $table.previousStatus,
        builder: (column) => column,
      );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get projectSortOrder => $composableBuilder(
    column: $table.projectSortOrder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Recurrence?, String> get recurrence =>
      $composableBuilder(
        column: $table.recurrence,
        builder: (column) => column,
      );

  GeneratedColumn<int> get recurrenceInterval => $composableBuilder(
    column: $table.recurrenceInterval,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get recurrenceUntil => $composableBuilder(
    column: $table.recurrenceUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceCount => $composableBuilder(
    column: $table.recurrenceCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceDoneCount => $composableBuilder(
    column: $table.recurrenceDoneCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recurrenceByWeekdays => $composableBuilder(
    column: $table.recurrenceByWeekdays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceMonthlyWeek => $composableBuilder(
    column: $table.recurrenceMonthlyWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recurrenceMonthlyWeekday => $composableBuilder(
    column: $table.recurrenceMonthlyWeekday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get calendarEventId => $composableBuilder(
    column: $table.calendarEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get focusedAt =>
      $composableBuilder(column: $table.focusedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActionPriority?, String> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<bool> get isAppointment => $composableBuilder(
    column: $table.isAppointment,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAllDay =>
      $composableBuilder(column: $table.isAllDay, builder: (column) => column);

  GeneratedColumn<int> get focusRank =>
      $composableBuilder(column: $table.focusRank, builder: (column) => column);

  GeneratedColumn<String> get addedBy =>
      $composableBuilder(column: $table.addedBy, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get deferDate =>
      $composableBuilder(column: $table.deferDate, builder: (column) => column);

  GeneratedColumn<String> get recurrenceUntilDate => $composableBuilder(
    column: $table.recurrenceUntilDate,
    builder: (column) => column,
  );

  $$AreasTableAnnotationComposer get areaId {
    final $$AreasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.areaId,
      referencedTable: $db.areas,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AreasTableAnnotationComposer(
            $db: $db,
            $table: $db.areas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProjectSectionsTableAnnotationComposer get sectionId {
    final $$ProjectSectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.projectSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProjectSectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.projectSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itemTagsRefs<T extends Object>(
    Expression<T> Function($$ItemTagsTableAnnotationComposer a) f,
  ) {
    final $$ItemTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemTags,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.itemTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> inboxWidgetReceiptsRefs<T extends Object>(
    Expression<T> Function($$InboxWidgetReceiptsTableAnnotationComposer a) f,
  ) {
    final $$InboxWidgetReceiptsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.inboxWidgetReceipts,
          getReferencedColumn: (t) => t.itemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InboxWidgetReceiptsTableAnnotationComposer(
                $db: $db,
                $table: $db.inboxWidgetReceipts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> referenceFilingsRefs<T extends Object>(
    Expression<T> Function($$ReferenceFilingsTableAnnotationComposer a) f,
  ) {
    final $$ReferenceFilingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referenceFilings,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceFilingsTableAnnotationComposer(
            $db: $db,
            $table: $db.referenceFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> somedayFilingsRefs<T extends Object>(
    Expression<T> Function($$SomedayFilingsTableAnnotationComposer a) f,
  ) {
    final $$SomedayFilingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.somedayFilings,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedayFilingsTableAnnotationComposer(
            $db: $db,
            $table: $db.somedayFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checklistItemsRefs<T extends Object>(
    Expression<T> Function($$ChecklistItemsTableAnnotationComposer a) f,
  ) {
    final $$ChecklistItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checklistItems,
      getReferencedColumn: (t) => t.itemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChecklistItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.checklistItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          ItemRow,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemRow, $$ItemsTableReferences),
          ItemRow,
          PrefetchHooks Function({
            bool areaId,
            bool sectionId,
            bool itemTagsRefs,
            bool inboxWidgetReceiptsRefs,
            bool referenceFilingsRefs,
            bool somedayFilingsRefs,
            bool checklistItemsRefs,
          })
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<ItemStatus> status = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> contextId = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<DateTime?> deferUntil = const Value.absent(),
                Value<String?> waitingOn = const Value.absent(),
                Value<Energy?> energy = const Value.absent(),
                Value<int?> timeEstimateMinutes = const Value.absent(),
                Value<bool> isTwoMin = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<ItemStatus?> previousStatus = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> projectSortOrder = const Value.absent(),
                Value<Recurrence?> recurrence = const Value.absent(),
                Value<int> recurrenceInterval = const Value.absent(),
                Value<DateTime?> recurrenceUntil = const Value.absent(),
                Value<int?> recurrenceCount = const Value.absent(),
                Value<int> recurrenceDoneCount = const Value.absent(),
                Value<String?> recurrenceByWeekdays = const Value.absent(),
                Value<int?> recurrenceMonthlyWeek = const Value.absent(),
                Value<int?> recurrenceMonthlyWeekday = const Value.absent(),
                Value<String?> calendarEventId = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<DateTime?> focusedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<ActionPriority?> priority = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<bool> isAppointment = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<int?> focusRank = const Value.absent(),
                Value<String?> addedBy = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> deferDate = const Value.absent(),
                Value<String?> recurrenceUntilDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                title: title,
                notes: notes,
                status: status,
                projectId: projectId,
                contextId: contextId,
                dueAt: dueAt,
                deferUntil: deferUntil,
                waitingOn: waitingOn,
                energy: energy,
                timeEstimateMinutes: timeEstimateMinutes,
                isTwoMin: isTwoMin,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                previousStatus: previousStatus,
                sortOrder: sortOrder,
                projectSortOrder: projectSortOrder,
                recurrence: recurrence,
                recurrenceInterval: recurrenceInterval,
                recurrenceUntil: recurrenceUntil,
                recurrenceCount: recurrenceCount,
                recurrenceDoneCount: recurrenceDoneCount,
                recurrenceByWeekdays: recurrenceByWeekdays,
                recurrenceMonthlyWeek: recurrenceMonthlyWeek,
                recurrenceMonthlyWeekday: recurrenceMonthlyWeekday,
                calendarEventId: calendarEventId,
                searchText: searchText,
                focusedAt: focusedAt,
                areaId: areaId,
                priority: priority,
                sectionId: sectionId,
                isAppointment: isAppointment,
                isAllDay: isAllDay,
                focusRank: focusRank,
                addedBy: addedBy,
                dueDate: dueDate,
                deferDate: deferDate,
                recurrenceUntilDate: recurrenceUntilDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String?> notes = const Value.absent(),
                Value<ItemStatus> status = const Value.absent(),
                Value<String?> projectId = const Value.absent(),
                Value<String?> contextId = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<DateTime?> deferUntil = const Value.absent(),
                Value<String?> waitingOn = const Value.absent(),
                Value<Energy?> energy = const Value.absent(),
                Value<int?> timeEstimateMinutes = const Value.absent(),
                Value<bool> isTwoMin = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<ItemStatus?> previousStatus = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> projectSortOrder = const Value.absent(),
                Value<Recurrence?> recurrence = const Value.absent(),
                Value<int> recurrenceInterval = const Value.absent(),
                Value<DateTime?> recurrenceUntil = const Value.absent(),
                Value<int?> recurrenceCount = const Value.absent(),
                Value<int> recurrenceDoneCount = const Value.absent(),
                Value<String?> recurrenceByWeekdays = const Value.absent(),
                Value<int?> recurrenceMonthlyWeek = const Value.absent(),
                Value<int?> recurrenceMonthlyWeekday = const Value.absent(),
                Value<String?> calendarEventId = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<DateTime?> focusedAt = const Value.absent(),
                Value<String?> areaId = const Value.absent(),
                Value<ActionPriority?> priority = const Value.absent(),
                Value<String?> sectionId = const Value.absent(),
                Value<bool> isAppointment = const Value.absent(),
                Value<bool> isAllDay = const Value.absent(),
                Value<int?> focusRank = const Value.absent(),
                Value<String?> addedBy = const Value.absent(),
                Value<String?> dueDate = const Value.absent(),
                Value<String?> deferDate = const Value.absent(),
                Value<String?> recurrenceUntilDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                title: title,
                notes: notes,
                status: status,
                projectId: projectId,
                contextId: contextId,
                dueAt: dueAt,
                deferUntil: deferUntil,
                waitingOn: waitingOn,
                energy: energy,
                timeEstimateMinutes: timeEstimateMinutes,
                isTwoMin: isTwoMin,
                createdAt: createdAt,
                updatedAt: updatedAt,
                completedAt: completedAt,
                previousStatus: previousStatus,
                sortOrder: sortOrder,
                projectSortOrder: projectSortOrder,
                recurrence: recurrence,
                recurrenceInterval: recurrenceInterval,
                recurrenceUntil: recurrenceUntil,
                recurrenceCount: recurrenceCount,
                recurrenceDoneCount: recurrenceDoneCount,
                recurrenceByWeekdays: recurrenceByWeekdays,
                recurrenceMonthlyWeek: recurrenceMonthlyWeek,
                recurrenceMonthlyWeekday: recurrenceMonthlyWeekday,
                calendarEventId: calendarEventId,
                searchText: searchText,
                focusedAt: focusedAt,
                areaId: areaId,
                priority: priority,
                sectionId: sectionId,
                isAppointment: isAppointment,
                isAllDay: isAllDay,
                focusRank: focusRank,
                addedBy: addedBy,
                dueDate: dueDate,
                deferDate: deferDate,
                recurrenceUntilDate: recurrenceUntilDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$ItemsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                areaId = false,
                sectionId = false,
                itemTagsRefs = false,
                inboxWidgetReceiptsRefs = false,
                referenceFilingsRefs = false,
                somedayFilingsRefs = false,
                checklistItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itemTagsRefs) db.itemTags,
                    if (inboxWidgetReceiptsRefs) db.inboxWidgetReceipts,
                    if (referenceFilingsRefs) db.referenceFilings,
                    if (somedayFilingsRefs) db.somedayFilings,
                    if (checklistItemsRefs) db.checklistItems,
                  ],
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
                        if (areaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.areaId,
                                    referencedTable: $$ItemsTableReferences
                                        ._areaIdTable(db),
                                    referencedColumn: $$ItemsTableReferences
                                        ._areaIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (sectionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sectionId,
                                    referencedTable: $$ItemsTableReferences
                                        ._sectionIdTable(db),
                                    referencedColumn: $$ItemsTableReferences
                                        ._sectionIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itemTagsRefs)
                        await $_getPrefetchedData<
                          ItemRow,
                          $ItemsTable,
                          ItemTagRow
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._itemTagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).itemTagsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (inboxWidgetReceiptsRefs)
                        await $_getPrefetchedData<
                          ItemRow,
                          $ItemsTable,
                          InboxWidgetReceiptRow
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._inboxWidgetReceiptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).inboxWidgetReceiptsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (referenceFilingsRefs)
                        await $_getPrefetchedData<
                          ItemRow,
                          $ItemsTable,
                          ReferenceFilingRow
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._referenceFilingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).referenceFilingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (somedayFilingsRefs)
                        await $_getPrefetchedData<
                          ItemRow,
                          $ItemsTable,
                          SomedayFilingRow
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._somedayFilingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).somedayFilingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (checklistItemsRefs)
                        await $_getPrefetchedData<
                          ItemRow,
                          $ItemsTable,
                          ChecklistItemRow
                        >(
                          currentTable: table,
                          referencedTable: $$ItemsTableReferences
                              ._checklistItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).checklistItemsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.itemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      ItemRow,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemRow, $$ItemsTableReferences),
      ItemRow,
      PrefetchHooks Function({
        bool areaId,
        bool sectionId,
        bool itemTagsRefs,
        bool inboxWidgetReceiptsRefs,
        bool referenceFilingsRefs,
        bool somedayFilingsRefs,
        bool checklistItemsRefs,
      })
    >;
typedef $$ContextsTableCreateCompanionBuilder =
    ContextsCompanion Function({
      required String id,
      required String name,
      Value<String> icon,
      Value<int> color,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$ContextsTableUpdateCompanionBuilder =
    ContextsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> icon,
      Value<int> color,
      Value<int> sortOrder,
      Value<int> rowid,
    });

class $$ContextsTableFilterComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContextsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContextsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContextsTable> {
  $$ContextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$ContextsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContextsTable,
          ContextRow,
          $$ContextsTableFilterComposer,
          $$ContextsTableOrderingComposer,
          $$ContextsTableAnnotationComposer,
          $$ContextsTableCreateCompanionBuilder,
          $$ContextsTableUpdateCompanionBuilder,
          (
            ContextRow,
            BaseReferences<_$AppDatabase, $ContextsTable, ContextRow>,
          ),
          ContextRow,
          PrefetchHooks Function()
        > {
  $$ContextsTableTableManager(_$AppDatabase db, $ContextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion(
                id: id,
                name: name,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> icon = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContextsCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContextsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContextsTable,
      ContextRow,
      $$ContextsTableFilterComposer,
      $$ContextsTableOrderingComposer,
      $$ContextsTableAnnotationComposer,
      $$ContextsTableCreateCompanionBuilder,
      $$ContextsTableUpdateCompanionBuilder,
      (ContextRow, BaseReferences<_$AppDatabase, $ContextsTable, ContextRow>),
      ContextRow,
      PrefetchHooks Function()
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String itemId,
      required String kind,
      required String path,
      Value<String?> name,
      Value<int?> sizeBytes,
      required DateTime createdAt,
      Value<String?> contentHash,
      Value<String?> fileExtension,
      Value<String?> localHash,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String> kind,
      Value<String> path,
      Value<String?> name,
      Value<int?> sizeBytes,
      Value<DateTime> createdAt,
      Value<String?> contentHash,
      Value<String?> fileExtension,
      Value<String?> localHash,
      Value<int> rowid,
    });

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileExtension => $composableBuilder(
    column: $table.fileExtension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localHash => $composableBuilder(
    column: $table.localHash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileExtension => $composableBuilder(
    column: $table.fileExtension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localHash => $composableBuilder(
    column: $table.localHash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileExtension => $composableBuilder(
    column: $table.fileExtension,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localHash =>
      $composableBuilder(column: $table.localHash, builder: (column) => column);
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          AttachmentRow,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (
            AttachmentRow,
            BaseReferences<_$AppDatabase, $AttachmentsTable, AttachmentRow>,
          ),
          AttachmentRow,
          PrefetchHooks Function()
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<String?> fileExtension = const Value.absent(),
                Value<String?> localHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                itemId: itemId,
                kind: kind,
                path: path,
                name: name,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                contentHash: contentHash,
                fileExtension: fileExtension,
                localHash: localHash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String kind,
                required String path,
                Value<String?> name = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                required DateTime createdAt,
                Value<String?> contentHash = const Value.absent(),
                Value<String?> fileExtension = const Value.absent(),
                Value<String?> localHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                itemId: itemId,
                kind: kind,
                path: path,
                name: name,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                contentHash: contentHash,
                fileExtension: fileExtension,
                localHash: localHash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      AttachmentRow,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (
        AttachmentRow,
        BaseReferences<_$AppDatabase, $AttachmentsTable, AttachmentRow>,
      ),
      AttachmentRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewsTableCreateCompanionBuilder =
    ReviewsCompanion Function({
      required String id,
      required ReviewType type,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      Value<String?> notes,
      Value<String> currentStep,
      Value<int> rowid,
    });
typedef $$ReviewsTableUpdateCompanionBuilder =
    ReviewsCompanion Function({
      Value<String> id,
      Value<ReviewType> type,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<String?> notes,
      Value<String> currentStep,
      Value<int> rowid,
    });

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ReviewType, ReviewType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReviewType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get currentStep => $composableBuilder(
    column: $table.currentStep,
    builder: (column) => column,
  );
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewsTable,
          ReviewRow,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (ReviewRow, BaseReferences<_$AppDatabase, $ReviewsTable, ReviewRow>),
          ReviewRow,
          PrefetchHooks Function()
        > {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ReviewType> type = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> currentStep = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion(
                id: id,
                type: type,
                startedAt: startedAt,
                completedAt: completedAt,
                notes: notes,
                currentStep: currentStep,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ReviewType type,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> currentStep = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewsCompanion.insert(
                id: id,
                type: type,
                startedAt: startedAt,
                completedAt: completedAt,
                notes: notes,
                currentStep: currentStep,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewsTable,
      ReviewRow,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (ReviewRow, BaseReferences<_$AppDatabase, $ReviewsTable, ReviewRow>),
      ReviewRow,
      PrefetchHooks Function()
    >;
typedef $$CalendarMirrorsTableCreateCompanionBuilder =
    CalendarMirrorsCompanion Function({
      required String calendarId,
      required String eventId,
      required String itemId,
      Value<bool> isCurrent,
      Value<int> rowid,
    });
typedef $$CalendarMirrorsTableUpdateCompanionBuilder =
    CalendarMirrorsCompanion Function({
      Value<String> calendarId,
      Value<String> eventId,
      Value<String> itemId,
      Value<bool> isCurrent,
      Value<int> rowid,
    });

class $$CalendarMirrorsTableFilterComposer
    extends Composer<_$AppDatabase, $CalendarMirrorsTable> {
  $$CalendarMirrorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalendarMirrorsTableOrderingComposer
    extends Composer<_$AppDatabase, $CalendarMirrorsTable> {
  $$CalendarMirrorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalendarMirrorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalendarMirrorsTable> {
  $$CalendarMirrorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get calendarId => $composableBuilder(
    column: $table.calendarId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<bool> get isCurrent =>
      $composableBuilder(column: $table.isCurrent, builder: (column) => column);
}

class $$CalendarMirrorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalendarMirrorsTable,
          CalendarMirrorRow,
          $$CalendarMirrorsTableFilterComposer,
          $$CalendarMirrorsTableOrderingComposer,
          $$CalendarMirrorsTableAnnotationComposer,
          $$CalendarMirrorsTableCreateCompanionBuilder,
          $$CalendarMirrorsTableUpdateCompanionBuilder,
          (
            CalendarMirrorRow,
            BaseReferences<
              _$AppDatabase,
              $CalendarMirrorsTable,
              CalendarMirrorRow
            >,
          ),
          CalendarMirrorRow,
          PrefetchHooks Function()
        > {
  $$CalendarMirrorsTableTableManager(
    _$AppDatabase db,
    $CalendarMirrorsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalendarMirrorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalendarMirrorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalendarMirrorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> calendarId = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<bool> isCurrent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarMirrorsCompanion(
                calendarId: calendarId,
                eventId: eventId,
                itemId: itemId,
                isCurrent: isCurrent,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String calendarId,
                required String eventId,
                required String itemId,
                Value<bool> isCurrent = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CalendarMirrorsCompanion.insert(
                calendarId: calendarId,
                eventId: eventId,
                itemId: itemId,
                isCurrent: isCurrent,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalendarMirrorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalendarMirrorsTable,
      CalendarMirrorRow,
      $$CalendarMirrorsTableFilterComposer,
      $$CalendarMirrorsTableOrderingComposer,
      $$CalendarMirrorsTableAnnotationComposer,
      $$CalendarMirrorsTableCreateCompanionBuilder,
      $$CalendarMirrorsTableUpdateCompanionBuilder,
      (
        CalendarMirrorRow,
        BaseReferences<_$AppDatabase, $CalendarMirrorsTable, CalendarMirrorRow>,
      ),
      CalendarMirrorRow,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder =
    TagsCompanion Function({
      required String id,
      required String name,
      Value<bool> isPerson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$TagsTableUpdateCompanionBuilder =
    TagsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isPerson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, TagRow> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ItemTagsTable, List<ItemTagRow>>
  _itemTagsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.itemTags,
    aliasName: $_aliasNameGenerator(db.tags.id, db.itemTags.tagId),
  );

  $$ItemTagsTableProcessedTableManager get itemTagsRefs {
    final manager = $$ItemTagsTableTableManager(
      $_db,
      $_db.itemTags,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemTagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPerson => $composableBuilder(
    column: $table.isPerson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> itemTagsRefs(
    Expression<bool> Function($$ItemTagsTableFilterComposer f) f,
  ) {
    final $$ItemTagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemTagsTableFilterComposer(
            $db: $db,
            $table: $db.itemTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPerson => $composableBuilder(
    column: $table.isPerson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isPerson =>
      $composableBuilder(column: $table.isPerson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> itemTagsRefs<T extends Object>(
    Expression<T> Function($$ItemTagsTableAnnotationComposer a) f,
  ) {
    final $$ItemTagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemTags,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemTagsTableAnnotationComposer(
            $db: $db,
            $table: $db.itemTags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          TagRow,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (TagRow, $$TagsTableReferences),
          TagRow,
          PrefetchHooks Function({bool itemTagsRefs})
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isPerson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                isPerson: isPerson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isPerson = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                isPerson: isPerson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$TagsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({itemTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemTagsRefs) db.itemTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemTagsRefs)
                    await $_getPrefetchedData<TagRow, $TagsTable, ItemTagRow>(
                      currentTable: table,
                      referencedTable: $$TagsTableReferences._itemTagsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TagsTableReferences(db, table, p0).itemTagsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.tagId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      TagRow,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (TagRow, $$TagsTableReferences),
      TagRow,
      PrefetchHooks Function({bool itemTagsRefs})
    >;
typedef $$ItemTagsTableCreateCompanionBuilder =
    ItemTagsCompanion Function({
      required String itemId,
      required String tagId,
      Value<int> rowid,
    });
typedef $$ItemTagsTableUpdateCompanionBuilder =
    ItemTagsCompanion Function({
      Value<String> itemId,
      Value<String> tagId,
      Value<int> rowid,
    });

final class $$ItemTagsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemTagsTable, ItemTagRow> {
  $$ItemTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.itemTags.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias($_aliasNameGenerator(db.itemTags.tagId, db.tags.id));

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<String>('tag_id')!;

    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItemTagsTableFilterComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemTagsTable,
          ItemTagRow,
          $$ItemTagsTableFilterComposer,
          $$ItemTagsTableOrderingComposer,
          $$ItemTagsTableAnnotationComposer,
          $$ItemTagsTableCreateCompanionBuilder,
          $$ItemTagsTableUpdateCompanionBuilder,
          (ItemTagRow, $$ItemTagsTableReferences),
          ItemTagRow,
          PrefetchHooks Function({bool itemId, bool tagId})
        > {
  $$ItemTagsTableTableManager(_$AppDatabase db, $ItemTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  ItemTagsCompanion(itemId: itemId, tagId: tagId, rowid: rowid),
          createCompanionCallback:
              ({
                required String itemId,
                required String tagId,
                Value<int> rowid = const Value.absent(),
              }) => ItemTagsCompanion.insert(
                itemId: itemId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ItemTagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, tagId = false}) {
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
                    if (itemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.itemId,
                                referencedTable: $$ItemTagsTableReferences
                                    ._itemIdTable(db),
                                referencedColumn: $$ItemTagsTableReferences
                                    ._itemIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (tagId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.tagId,
                                referencedTable: $$ItemTagsTableReferences
                                    ._tagIdTable(db),
                                referencedColumn: $$ItemTagsTableReferences
                                    ._tagIdTable(db)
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

typedef $$ItemTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemTagsTable,
      ItemTagRow,
      $$ItemTagsTableFilterComposer,
      $$ItemTagsTableOrderingComposer,
      $$ItemTagsTableAnnotationComposer,
      $$ItemTagsTableCreateCompanionBuilder,
      $$ItemTagsTableUpdateCompanionBuilder,
      (ItemTagRow, $$ItemTagsTableReferences),
      ItemTagRow,
      PrefetchHooks Function({bool itemId, bool tagId})
    >;
typedef $$ImportBatchesTableCreateCompanionBuilder =
    ImportBatchesCompanion Function({
      required String id,
      required String fingerprint,
      Value<String?> receipt,
      Value<int> rowid,
    });
typedef $$ImportBatchesTableUpdateCompanionBuilder =
    ImportBatchesCompanion Function({
      Value<String> id,
      Value<String> fingerprint,
      Value<String?> receipt,
      Value<int> rowid,
    });

class $$ImportBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableFilterComposer({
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

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImportBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableOrderingComposer({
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

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImportBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ImportBatchesTable> {
  $$ImportBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receipt =>
      $composableBuilder(column: $table.receipt, builder: (column) => column);
}

class $$ImportBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ImportBatchesTable,
          ImportBatchRow,
          $$ImportBatchesTableFilterComposer,
          $$ImportBatchesTableOrderingComposer,
          $$ImportBatchesTableAnnotationComposer,
          $$ImportBatchesTableCreateCompanionBuilder,
          $$ImportBatchesTableUpdateCompanionBuilder,
          (
            ImportBatchRow,
            BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatchRow>,
          ),
          ImportBatchRow,
          PrefetchHooks Function()
        > {
  $$ImportBatchesTableTableManager(_$AppDatabase db, $ImportBatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImportBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImportBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImportBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String?> receipt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion(
                id: id,
                fingerprint: fingerprint,
                receipt: receipt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fingerprint,
                Value<String?> receipt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImportBatchesCompanion.insert(
                id: id,
                fingerprint: fingerprint,
                receipt: receipt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImportBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ImportBatchesTable,
      ImportBatchRow,
      $$ImportBatchesTableFilterComposer,
      $$ImportBatchesTableOrderingComposer,
      $$ImportBatchesTableAnnotationComposer,
      $$ImportBatchesTableCreateCompanionBuilder,
      $$ImportBatchesTableUpdateCompanionBuilder,
      (
        ImportBatchRow,
        BaseReferences<_$AppDatabase, $ImportBatchesTable, ImportBatchRow>,
      ),
      ImportBatchRow,
      PrefetchHooks Function()
    >;
typedef $$InboxWidgetReceiptsTableCreateCompanionBuilder =
    InboxWidgetReceiptsCompanion Function({
      required String itemId,
      required String token,
      Value<String?> successorId,
      required bool canUndo,
      Value<int> rowid,
    });
typedef $$InboxWidgetReceiptsTableUpdateCompanionBuilder =
    InboxWidgetReceiptsCompanion Function({
      Value<String> itemId,
      Value<String> token,
      Value<String?> successorId,
      Value<bool> canUndo,
      Value<int> rowid,
    });

final class $$InboxWidgetReceiptsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InboxWidgetReceiptsTable,
          InboxWidgetReceiptRow
        > {
  $$InboxWidgetReceiptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.inboxWidgetReceipts.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InboxWidgetReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $InboxWidgetReceiptsTable> {
  $$InboxWidgetReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get successorId => $composableBuilder(
    column: $table.successorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canUndo => $composableBuilder(
    column: $table.canUndo,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxWidgetReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $InboxWidgetReceiptsTable> {
  $$InboxWidgetReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get successorId => $composableBuilder(
    column: $table.successorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canUndo => $composableBuilder(
    column: $table.canUndo,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxWidgetReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InboxWidgetReceiptsTable> {
  $$InboxWidgetReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get successorId => $composableBuilder(
    column: $table.successorId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get canUndo =>
      $composableBuilder(column: $table.canUndo, builder: (column) => column);

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InboxWidgetReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InboxWidgetReceiptsTable,
          InboxWidgetReceiptRow,
          $$InboxWidgetReceiptsTableFilterComposer,
          $$InboxWidgetReceiptsTableOrderingComposer,
          $$InboxWidgetReceiptsTableAnnotationComposer,
          $$InboxWidgetReceiptsTableCreateCompanionBuilder,
          $$InboxWidgetReceiptsTableUpdateCompanionBuilder,
          (InboxWidgetReceiptRow, $$InboxWidgetReceiptsTableReferences),
          InboxWidgetReceiptRow,
          PrefetchHooks Function({bool itemId})
        > {
  $$InboxWidgetReceiptsTableTableManager(
    _$AppDatabase db,
    $InboxWidgetReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InboxWidgetReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InboxWidgetReceiptsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InboxWidgetReceiptsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String?> successorId = const Value.absent(),
                Value<bool> canUndo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InboxWidgetReceiptsCompanion(
                itemId: itemId,
                token: token,
                successorId: successorId,
                canUndo: canUndo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String token,
                Value<String?> successorId = const Value.absent(),
                required bool canUndo,
                Value<int> rowid = const Value.absent(),
              }) => InboxWidgetReceiptsCompanion.insert(
                itemId: itemId,
                token: token,
                successorId: successorId,
                canUndo: canUndo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$InboxWidgetReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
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
                    if (itemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.itemId,
                                referencedTable:
                                    $$InboxWidgetReceiptsTableReferences
                                        ._itemIdTable(db),
                                referencedColumn:
                                    $$InboxWidgetReceiptsTableReferences
                                        ._itemIdTable(db)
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

typedef $$InboxWidgetReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InboxWidgetReceiptsTable,
      InboxWidgetReceiptRow,
      $$InboxWidgetReceiptsTableFilterComposer,
      $$InboxWidgetReceiptsTableOrderingComposer,
      $$InboxWidgetReceiptsTableAnnotationComposer,
      $$InboxWidgetReceiptsTableCreateCompanionBuilder,
      $$InboxWidgetReceiptsTableUpdateCompanionBuilder,
      (InboxWidgetReceiptRow, $$InboxWidgetReceiptsTableReferences),
      InboxWidgetReceiptRow,
      PrefetchHooks Function({bool itemId})
    >;
typedef $$ReferenceSectionsTableCreateCompanionBuilder =
    ReferenceSectionsCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$ReferenceSectionsTableUpdateCompanionBuilder =
    ReferenceSectionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

final class $$ReferenceSectionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReferenceSectionsTable,
          ReferenceSectionRow
        > {
  $$ReferenceSectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ReferenceFilingsTable, List<ReferenceFilingRow>>
  _referenceFilingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.referenceFilings,
    aliasName: $_aliasNameGenerator(
      db.referenceSections.id,
      db.referenceFilings.sectionId,
    ),
  );

  $$ReferenceFilingsTableProcessedTableManager get referenceFilingsRefs {
    final manager = $$ReferenceFilingsTableTableManager(
      $_db,
      $_db.referenceFilings,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _referenceFilingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReferenceSectionsTableFilterComposer
    extends Composer<_$AppDatabase, $ReferenceSectionsTable> {
  $$ReferenceSectionsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> referenceFilingsRefs(
    Expression<bool> Function($$ReferenceFilingsTableFilterComposer f) f,
  ) {
    final $$ReferenceFilingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referenceFilings,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceFilingsTableFilterComposer(
            $db: $db,
            $table: $db.referenceFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReferenceSectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferenceSectionsTable> {
  $$ReferenceSectionsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReferenceSectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferenceSectionsTable> {
  $$ReferenceSectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> referenceFilingsRefs<T extends Object>(
    Expression<T> Function($$ReferenceFilingsTableAnnotationComposer a) f,
  ) {
    final $$ReferenceFilingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.referenceFilings,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceFilingsTableAnnotationComposer(
            $db: $db,
            $table: $db.referenceFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReferenceSectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferenceSectionsTable,
          ReferenceSectionRow,
          $$ReferenceSectionsTableFilterComposer,
          $$ReferenceSectionsTableOrderingComposer,
          $$ReferenceSectionsTableAnnotationComposer,
          $$ReferenceSectionsTableCreateCompanionBuilder,
          $$ReferenceSectionsTableUpdateCompanionBuilder,
          (ReferenceSectionRow, $$ReferenceSectionsTableReferences),
          ReferenceSectionRow,
          PrefetchHooks Function({bool referenceFilingsRefs})
        > {
  $$ReferenceSectionsTableTableManager(
    _$AppDatabase db,
    $ReferenceSectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferenceSectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferenceSectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferenceSectionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) =>
                  ReferenceSectionsCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => ReferenceSectionsCompanion.insert(
                id: id,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReferenceSectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({referenceFilingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (referenceFilingsRefs) db.referenceFilings,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (referenceFilingsRefs)
                    await $_getPrefetchedData<
                      ReferenceSectionRow,
                      $ReferenceSectionsTable,
                      ReferenceFilingRow
                    >(
                      currentTable: table,
                      referencedTable: $$ReferenceSectionsTableReferences
                          ._referenceFilingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReferenceSectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).referenceFilingsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sectionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReferenceSectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferenceSectionsTable,
      ReferenceSectionRow,
      $$ReferenceSectionsTableFilterComposer,
      $$ReferenceSectionsTableOrderingComposer,
      $$ReferenceSectionsTableAnnotationComposer,
      $$ReferenceSectionsTableCreateCompanionBuilder,
      $$ReferenceSectionsTableUpdateCompanionBuilder,
      (ReferenceSectionRow, $$ReferenceSectionsTableReferences),
      ReferenceSectionRow,
      PrefetchHooks Function({bool referenceFilingsRefs})
    >;
typedef $$ReferenceFilingsTableCreateCompanionBuilder =
    ReferenceFilingsCompanion Function({
      required String itemId,
      required String sectionId,
      Value<int> rowid,
    });
typedef $$ReferenceFilingsTableUpdateCompanionBuilder =
    ReferenceFilingsCompanion Function({
      Value<String> itemId,
      Value<String> sectionId,
      Value<int> rowid,
    });

final class $$ReferenceFilingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReferenceFilingsTable,
          ReferenceFilingRow
        > {
  $$ReferenceFilingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.referenceFilings.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ReferenceSectionsTable _sectionIdTable(_$AppDatabase db) =>
      db.referenceSections.createAlias(
        $_aliasNameGenerator(
          db.referenceFilings.sectionId,
          db.referenceSections.id,
        ),
      );

  $$ReferenceSectionsTableProcessedTableManager get sectionId {
    final $_column = $_itemColumn<String>('section_id')!;

    final manager = $$ReferenceSectionsTableTableManager(
      $_db,
      $_db.referenceSections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReferenceFilingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReferenceFilingsTable> {
  $$ReferenceFilingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReferenceSectionsTableFilterComposer get sectionId {
    final $$ReferenceSectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.referenceSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceSectionsTableFilterComposer(
            $db: $db,
            $table: $db.referenceSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReferenceFilingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReferenceFilingsTable> {
  $$ReferenceFilingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReferenceSectionsTableOrderingComposer get sectionId {
    final $$ReferenceSectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.referenceSections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReferenceSectionsTableOrderingComposer(
            $db: $db,
            $table: $db.referenceSections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReferenceFilingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReferenceFilingsTable> {
  $$ReferenceFilingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReferenceSectionsTableAnnotationComposer get sectionId {
    final $$ReferenceSectionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sectionId,
          referencedTable: $db.referenceSections,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReferenceSectionsTableAnnotationComposer(
                $db: $db,
                $table: $db.referenceSections,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ReferenceFilingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReferenceFilingsTable,
          ReferenceFilingRow,
          $$ReferenceFilingsTableFilterComposer,
          $$ReferenceFilingsTableOrderingComposer,
          $$ReferenceFilingsTableAnnotationComposer,
          $$ReferenceFilingsTableCreateCompanionBuilder,
          $$ReferenceFilingsTableUpdateCompanionBuilder,
          (ReferenceFilingRow, $$ReferenceFilingsTableReferences),
          ReferenceFilingRow,
          PrefetchHooks Function({bool itemId, bool sectionId})
        > {
  $$ReferenceFilingsTableTableManager(
    _$AppDatabase db,
    $ReferenceFilingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReferenceFilingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReferenceFilingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReferenceFilingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReferenceFilingsCompanion(
                itemId: itemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String sectionId,
                Value<int> rowid = const Value.absent(),
              }) => ReferenceFilingsCompanion.insert(
                itemId: itemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ReferenceFilingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, sectionId = false}) {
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
                    if (itemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.itemId,
                                referencedTable:
                                    $$ReferenceFilingsTableReferences
                                        ._itemIdTable(db),
                                referencedColumn:
                                    $$ReferenceFilingsTableReferences
                                        ._itemIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (sectionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sectionId,
                                referencedTable:
                                    $$ReferenceFilingsTableReferences
                                        ._sectionIdTable(db),
                                referencedColumn:
                                    $$ReferenceFilingsTableReferences
                                        ._sectionIdTable(db)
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

typedef $$ReferenceFilingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReferenceFilingsTable,
      ReferenceFilingRow,
      $$ReferenceFilingsTableFilterComposer,
      $$ReferenceFilingsTableOrderingComposer,
      $$ReferenceFilingsTableAnnotationComposer,
      $$ReferenceFilingsTableCreateCompanionBuilder,
      $$ReferenceFilingsTableUpdateCompanionBuilder,
      (ReferenceFilingRow, $$ReferenceFilingsTableReferences),
      ReferenceFilingRow,
      PrefetchHooks Function({bool itemId, bool sectionId})
    >;
typedef $$SomedaySectionsTableCreateCompanionBuilder =
    SomedaySectionsCompanion Function({
      required String id,
      required String name,
      Value<int> rowid,
    });
typedef $$SomedaySectionsTableUpdateCompanionBuilder =
    SomedaySectionsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> rowid,
    });

final class $$SomedaySectionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $SomedaySectionsTable,
          SomedaySectionRow
        > {
  $$SomedaySectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SomedayFilingsTable, List<SomedayFilingRow>>
  _somedayFilingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.somedayFilings,
    aliasName: $_aliasNameGenerator(
      db.somedaySections.id,
      db.somedayFilings.sectionId,
    ),
  );

  $$SomedayFilingsTableProcessedTableManager get somedayFilingsRefs {
    final manager = $$SomedayFilingsTableTableManager(
      $_db,
      $_db.somedayFilings,
    ).filter((f) => f.sectionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_somedayFilingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SomedaySectionsTableFilterComposer
    extends Composer<_$AppDatabase, $SomedaySectionsTable> {
  $$SomedaySectionsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> somedayFilingsRefs(
    Expression<bool> Function($$SomedayFilingsTableFilterComposer f) f,
  ) {
    final $$SomedayFilingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.somedayFilings,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedayFilingsTableFilterComposer(
            $db: $db,
            $table: $db.somedayFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SomedaySectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SomedaySectionsTable> {
  $$SomedaySectionsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SomedaySectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SomedaySectionsTable> {
  $$SomedaySectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> somedayFilingsRefs<T extends Object>(
    Expression<T> Function($$SomedayFilingsTableAnnotationComposer a) f,
  ) {
    final $$SomedayFilingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.somedayFilings,
      getReferencedColumn: (t) => t.sectionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedayFilingsTableAnnotationComposer(
            $db: $db,
            $table: $db.somedayFilings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SomedaySectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SomedaySectionsTable,
          SomedaySectionRow,
          $$SomedaySectionsTableFilterComposer,
          $$SomedaySectionsTableOrderingComposer,
          $$SomedaySectionsTableAnnotationComposer,
          $$SomedaySectionsTableCreateCompanionBuilder,
          $$SomedaySectionsTableUpdateCompanionBuilder,
          (SomedaySectionRow, $$SomedaySectionsTableReferences),
          SomedaySectionRow,
          PrefetchHooks Function({bool somedayFilingsRefs})
        > {
  $$SomedaySectionsTableTableManager(
    _$AppDatabase db,
    $SomedaySectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SomedaySectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SomedaySectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SomedaySectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SomedaySectionsCompanion(id: id, name: name, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => SomedaySectionsCompanion.insert(
                id: id,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SomedaySectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({somedayFilingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (somedayFilingsRefs) db.somedayFilings,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (somedayFilingsRefs)
                    await $_getPrefetchedData<
                      SomedaySectionRow,
                      $SomedaySectionsTable,
                      SomedayFilingRow
                    >(
                      currentTable: table,
                      referencedTable: $$SomedaySectionsTableReferences
                          ._somedayFilingsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SomedaySectionsTableReferences(
                            db,
                            table,
                            p0,
                          ).somedayFilingsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.sectionId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SomedaySectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SomedaySectionsTable,
      SomedaySectionRow,
      $$SomedaySectionsTableFilterComposer,
      $$SomedaySectionsTableOrderingComposer,
      $$SomedaySectionsTableAnnotationComposer,
      $$SomedaySectionsTableCreateCompanionBuilder,
      $$SomedaySectionsTableUpdateCompanionBuilder,
      (SomedaySectionRow, $$SomedaySectionsTableReferences),
      SomedaySectionRow,
      PrefetchHooks Function({bool somedayFilingsRefs})
    >;
typedef $$SomedayFilingsTableCreateCompanionBuilder =
    SomedayFilingsCompanion Function({
      required String itemId,
      required String sectionId,
      Value<int> rowid,
    });
typedef $$SomedayFilingsTableUpdateCompanionBuilder =
    SomedayFilingsCompanion Function({
      Value<String> itemId,
      Value<String> sectionId,
      Value<int> rowid,
    });

final class $$SomedayFilingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $SomedayFilingsTable, SomedayFilingRow> {
  $$SomedayFilingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.somedayFilings.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SomedaySectionsTable _sectionIdTable(_$AppDatabase db) =>
      db.somedaySections.createAlias(
        $_aliasNameGenerator(
          db.somedayFilings.sectionId,
          db.somedaySections.id,
        ),
      );

  $$SomedaySectionsTableProcessedTableManager get sectionId {
    final $_column = $_itemColumn<String>('section_id')!;

    final manager = $$SomedaySectionsTableTableManager(
      $_db,
      $_db.somedaySections,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sectionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SomedayFilingsTableFilterComposer
    extends Composer<_$AppDatabase, $SomedayFilingsTable> {
  $$SomedayFilingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SomedaySectionsTableFilterComposer get sectionId {
    final $$SomedaySectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.somedaySections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedaySectionsTableFilterComposer(
            $db: $db,
            $table: $db.somedaySections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SomedayFilingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SomedayFilingsTable> {
  $$SomedayFilingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SomedaySectionsTableOrderingComposer get sectionId {
    final $$SomedaySectionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.somedaySections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedaySectionsTableOrderingComposer(
            $db: $db,
            $table: $db.somedaySections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SomedayFilingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SomedayFilingsTable> {
  $$SomedayFilingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SomedaySectionsTableAnnotationComposer get sectionId {
    final $$SomedaySectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sectionId,
      referencedTable: $db.somedaySections,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SomedaySectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.somedaySections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SomedayFilingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SomedayFilingsTable,
          SomedayFilingRow,
          $$SomedayFilingsTableFilterComposer,
          $$SomedayFilingsTableOrderingComposer,
          $$SomedayFilingsTableAnnotationComposer,
          $$SomedayFilingsTableCreateCompanionBuilder,
          $$SomedayFilingsTableUpdateCompanionBuilder,
          (SomedayFilingRow, $$SomedayFilingsTableReferences),
          SomedayFilingRow,
          PrefetchHooks Function({bool itemId, bool sectionId})
        > {
  $$SomedayFilingsTableTableManager(
    _$AppDatabase db,
    $SomedayFilingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SomedayFilingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SomedayFilingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SomedayFilingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> sectionId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SomedayFilingsCompanion(
                itemId: itemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String sectionId,
                Value<int> rowid = const Value.absent(),
              }) => SomedayFilingsCompanion.insert(
                itemId: itemId,
                sectionId: sectionId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SomedayFilingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false, sectionId = false}) {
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
                    if (itemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.itemId,
                                referencedTable: $$SomedayFilingsTableReferences
                                    ._itemIdTable(db),
                                referencedColumn:
                                    $$SomedayFilingsTableReferences
                                        ._itemIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (sectionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sectionId,
                                referencedTable: $$SomedayFilingsTableReferences
                                    ._sectionIdTable(db),
                                referencedColumn:
                                    $$SomedayFilingsTableReferences
                                        ._sectionIdTable(db)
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

typedef $$SomedayFilingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SomedayFilingsTable,
      SomedayFilingRow,
      $$SomedayFilingsTableFilterComposer,
      $$SomedayFilingsTableOrderingComposer,
      $$SomedayFilingsTableAnnotationComposer,
      $$SomedayFilingsTableCreateCompanionBuilder,
      $$SomedayFilingsTableUpdateCompanionBuilder,
      (SomedayFilingRow, $$SomedayFilingsTableReferences),
      SomedayFilingRow,
      PrefetchHooks Function({bool itemId, bool sectionId})
    >;
typedef $$ChecklistItemsTableCreateCompanionBuilder =
    ChecklistItemsCompanion Function({
      required String id,
      required String itemId,
      required String title,
      Value<bool> done,
      Value<int> sortOrder,
      Value<String> searchText,
      Value<int> rowid,
    });
typedef $$ChecklistItemsTableUpdateCompanionBuilder =
    ChecklistItemsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String> title,
      Value<bool> done,
      Value<int> sortOrder,
      Value<String> searchText,
      Value<int> rowid,
    });

final class $$ChecklistItemsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ChecklistItemsTable, ChecklistItemRow> {
  $$ChecklistItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ItemsTable _itemIdTable(_$AppDatabase db) => db.items.createAlias(
    $_aliasNameGenerator(db.checklistItems.itemId, db.items.id),
  );

  $$ItemsTableProcessedTableManager get itemId {
    final $_column = $_itemColumn<String>('item_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChecklistItemsTableFilterComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnFilters(column),
  );

  $$ItemsTableFilterComposer get itemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get done => $composableBuilder(
    column: $table.done,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => ColumnOrderings(column),
  );

  $$ItemsTableOrderingComposer get itemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChecklistItemsTable> {
  $$ChecklistItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<bool> get done =>
      $composableBuilder(column: $table.done, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get searchText => $composableBuilder(
    column: $table.searchText,
    builder: (column) => column,
  );

  $$ItemsTableAnnotationComposer get itemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChecklistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChecklistItemsTable,
          ChecklistItemRow,
          $$ChecklistItemsTableFilterComposer,
          $$ChecklistItemsTableOrderingComposer,
          $$ChecklistItemsTableAnnotationComposer,
          $$ChecklistItemsTableCreateCompanionBuilder,
          $$ChecklistItemsTableUpdateCompanionBuilder,
          (ChecklistItemRow, $$ChecklistItemsTableReferences),
          ChecklistItemRow,
          PrefetchHooks Function({bool itemId})
        > {
  $$ChecklistItemsTableTableManager(
    _$AppDatabase db,
    $ChecklistItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChecklistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChecklistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChecklistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<bool> done = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistItemsCompanion(
                id: id,
                itemId: itemId,
                title: title,
                done: done,
                sortOrder: sortOrder,
                searchText: searchText,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String title,
                Value<bool> done = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> searchText = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChecklistItemsCompanion.insert(
                id: id,
                itemId: itemId,
                title: title,
                done: done,
                sortOrder: sortOrder,
                searchText: searchText,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChecklistItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({itemId = false}) {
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
                    if (itemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.itemId,
                                referencedTable: $$ChecklistItemsTableReferences
                                    ._itemIdTable(db),
                                referencedColumn:
                                    $$ChecklistItemsTableReferences
                                        ._itemIdTable(db)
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

typedef $$ChecklistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChecklistItemsTable,
      ChecklistItemRow,
      $$ChecklistItemsTableFilterComposer,
      $$ChecklistItemsTableOrderingComposer,
      $$ChecklistItemsTableAnnotationComposer,
      $$ChecklistItemsTableCreateCompanionBuilder,
      $$ChecklistItemsTableUpdateCompanionBuilder,
      (ChecklistItemRow, $$ChecklistItemsTableReferences),
      ChecklistItemRow,
      PrefetchHooks Function({bool itemId})
    >;
typedef $$SyncStateTableCreateCompanionBuilder =
    SyncStateCompanion Function({
      Value<int> id,
      required String deviceId,
      required String spaceId,
      required String deviceName,
      required String location,
      required bool enabled,
      Value<bool> applying,
      required String hlc,
      Value<String?> forgotten,
    });
typedef $$SyncStateTableUpdateCompanionBuilder =
    SyncStateCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<String> spaceId,
      Value<String> deviceName,
      Value<String> location,
      Value<bool> enabled,
      Value<bool> applying,
      Value<String> hlc,
      Value<String?> forgotten,
    });

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get applying => $composableBuilder(
    column: $table.applying,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get forgotten => $composableBuilder(
    column: $table.forgotten,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get applying => $composableBuilder(
    column: $table.applying,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get forgotten => $composableBuilder(
    column: $table.forgotten,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get applying =>
      $composableBuilder(column: $table.applying, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get forgotten =>
      $composableBuilder(column: $table.forgotten, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (
            SyncStateRow,
            BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
          ),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> applying = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String?> forgotten = const Value.absent(),
              }) => SyncStateCompanion(
                id: id,
                deviceId: deviceId,
                spaceId: spaceId,
                deviceName: deviceName,
                location: location,
                enabled: enabled,
                applying: applying,
                hlc: hlc,
                forgotten: forgotten,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                required String spaceId,
                required String deviceName,
                required String location,
                required bool enabled,
                Value<bool> applying = const Value.absent(),
                required String hlc,
                Value<String?> forgotten = const Value.absent(),
              }) => SyncStateCompanion.insert(
                id: id,
                deviceId: deviceId,
                spaceId: spaceId,
                deviceName: deviceName,
                location: location,
                enabled: enabled,
                applying: applying,
                hlc: hlc,
                forgotten: forgotten,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (
        SyncStateRow,
        BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>,
      ),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$SyncOutboxTableCreateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<int> seq,
      required String entity,
      required String rowId,
      required String kind,
      Value<String?> changedColumns,
      Value<int?> changedAt,
    });
typedef $$SyncOutboxTableUpdateCompanionBuilder =
    SyncOutboxCompanion Function({
      Value<int> seq,
      Value<String> entity,
      Value<String> rowId,
      Value<String> kind,
      Value<String?> changedColumns,
      Value<int?> changedAt,
    });

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changedColumns => $composableBuilder(
    column: $table.changedColumns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changedColumns => $composableBuilder(
    column: $table.changedColumns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get changedColumns => $composableBuilder(
    column: $table.changedColumns,
    builder: (column) => column,
  );

  GeneratedColumn<int> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $$SyncOutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxTable,
          SyncOutboxRow,
          $$SyncOutboxTableFilterComposer,
          $$SyncOutboxTableOrderingComposer,
          $$SyncOutboxTableAnnotationComposer,
          $$SyncOutboxTableCreateCompanionBuilder,
          $$SyncOutboxTableUpdateCompanionBuilder,
          (
            SyncOutboxRow,
            BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
          ),
          SyncOutboxRow,
          PrefetchHooks Function()
        > {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> changedColumns = const Value.absent(),
                Value<int?> changedAt = const Value.absent(),
              }) => SyncOutboxCompanion(
                seq: seq,
                entity: entity,
                rowId: rowId,
                kind: kind,
                changedColumns: changedColumns,
                changedAt: changedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String entity,
                required String rowId,
                required String kind,
                Value<String?> changedColumns = const Value.absent(),
                Value<int?> changedAt = const Value.absent(),
              }) => SyncOutboxCompanion.insert(
                seq: seq,
                entity: entity,
                rowId: rowId,
                kind: kind,
                changedColumns: changedColumns,
                changedAt: changedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxTable,
      SyncOutboxRow,
      $$SyncOutboxTableFilterComposer,
      $$SyncOutboxTableOrderingComposer,
      $$SyncOutboxTableAnnotationComposer,
      $$SyncOutboxTableCreateCompanionBuilder,
      $$SyncOutboxTableUpdateCompanionBuilder,
      (
        SyncOutboxRow,
        BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxRow>,
      ),
      SyncOutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncRowsTableCreateCompanionBuilder =
    SyncRowsCompanion Function({
      required String entity,
      required String rowId,
      required String hlc,
      required bool deleted,
      Value<String> fieldClocks,
      Value<String?> withheld,
      Value<int> rowid,
    });
typedef $$SyncRowsTableUpdateCompanionBuilder =
    SyncRowsCompanion Function({
      Value<String> entity,
      Value<String> rowId,
      Value<String> hlc,
      Value<bool> deleted,
      Value<String> fieldClocks,
      Value<String?> withheld,
      Value<int> rowid,
    });

class $$SyncRowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncRowsTable> {
  $$SyncRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldClocks => $composableBuilder(
    column: $table.fieldClocks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get withheld => $composableBuilder(
    column: $table.withheld,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncRowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncRowsTable> {
  $$SyncRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldClocks => $composableBuilder(
    column: $table.fieldClocks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get withheld => $composableBuilder(
    column: $table.withheld,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncRowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncRowsTable> {
  $$SyncRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get fieldClocks => $composableBuilder(
    column: $table.fieldClocks,
    builder: (column) => column,
  );

  GeneratedColumn<String> get withheld =>
      $composableBuilder(column: $table.withheld, builder: (column) => column);
}

class $$SyncRowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncRowsTable,
          SyncRowRow,
          $$SyncRowsTableFilterComposer,
          $$SyncRowsTableOrderingComposer,
          $$SyncRowsTableAnnotationComposer,
          $$SyncRowsTableCreateCompanionBuilder,
          $$SyncRowsTableUpdateCompanionBuilder,
          (
            SyncRowRow,
            BaseReferences<_$AppDatabase, $SyncRowsTable, SyncRowRow>,
          ),
          SyncRowRow,
          PrefetchHooks Function()
        > {
  $$SyncRowsTableTableManager(_$AppDatabase db, $SyncRowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<String> rowId = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> fieldClocks = const Value.absent(),
                Value<String?> withheld = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncRowsCompanion(
                entity: entity,
                rowId: rowId,
                hlc: hlc,
                deleted: deleted,
                fieldClocks: fieldClocks,
                withheld: withheld,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required String rowId,
                required String hlc,
                required bool deleted,
                Value<String> fieldClocks = const Value.absent(),
                Value<String?> withheld = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncRowsCompanion.insert(
                entity: entity,
                rowId: rowId,
                hlc: hlc,
                deleted: deleted,
                fieldClocks: fieldClocks,
                withheld: withheld,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncRowsTable,
      SyncRowRow,
      $$SyncRowsTableFilterComposer,
      $$SyncRowsTableOrderingComposer,
      $$SyncRowsTableAnnotationComposer,
      $$SyncRowsTableCreateCompanionBuilder,
      $$SyncRowsTableUpdateCompanionBuilder,
      (SyncRowRow, BaseReferences<_$AppDatabase, $SyncRowsTable, SyncRowRow>),
      SyncRowRow,
      PrefetchHooks Function()
    >;
typedef $$SyncLogTableCreateCompanionBuilder =
    SyncLogCompanion Function({
      Value<int> seq,
      required String payload,
      Value<bool> published,
    });
typedef $$SyncLogTableUpdateCompanionBuilder =
    SyncLogCompanion Function({
      Value<int> seq,
      Value<String> payload,
      Value<bool> published,
    });

class $$SyncLogTableFilterComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncLogTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get published => $composableBuilder(
    column: $table.published,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncLogTable> {
  $$SyncLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<bool> get published =>
      $composableBuilder(column: $table.published, builder: (column) => column);
}

class $$SyncLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncLogTable,
          SyncLogRow,
          $$SyncLogTableFilterComposer,
          $$SyncLogTableOrderingComposer,
          $$SyncLogTableAnnotationComposer,
          $$SyncLogTableCreateCompanionBuilder,
          $$SyncLogTableUpdateCompanionBuilder,
          (
            SyncLogRow,
            BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogRow>,
          ),
          SyncLogRow,
          PrefetchHooks Function()
        > {
  $$SyncLogTableTableManager(_$AppDatabase db, $SyncLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<bool> published = const Value.absent(),
              }) => SyncLogCompanion(
                seq: seq,
                payload: payload,
                published: published,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String payload,
                Value<bool> published = const Value.absent(),
              }) => SyncLogCompanion.insert(
                seq: seq,
                payload: payload,
                published: published,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncLogTable,
      SyncLogRow,
      $$SyncLogTableFilterComposer,
      $$SyncLogTableOrderingComposer,
      $$SyncLogTableAnnotationComposer,
      $$SyncLogTableCreateCompanionBuilder,
      $$SyncLogTableUpdateCompanionBuilder,
      (SyncLogRow, BaseReferences<_$AppDatabase, $SyncLogTable, SyncLogRow>),
      SyncLogRow,
      PrefetchHooks Function()
    >;
typedef $$SyncPeersTableCreateCompanionBuilder =
    SyncPeersCompanion Function({
      required String deviceId,
      required int appliedSeq,
      Value<String?> appliedHlc,
      Value<int> rowid,
    });
typedef $$SyncPeersTableUpdateCompanionBuilder =
    SyncPeersCompanion Function({
      Value<String> deviceId,
      Value<int> appliedSeq,
      Value<String?> appliedHlc,
      Value<int> rowid,
    });

class $$SyncPeersTableFilterComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appliedSeq => $composableBuilder(
    column: $table.appliedSeq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appliedHlc => $composableBuilder(
    column: $table.appliedHlc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncPeersTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appliedSeq => $composableBuilder(
    column: $table.appliedSeq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appliedHlc => $composableBuilder(
    column: $table.appliedHlc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncPeersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncPeersTable> {
  $$SyncPeersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<int> get appliedSeq => $composableBuilder(
    column: $table.appliedSeq,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appliedHlc => $composableBuilder(
    column: $table.appliedHlc,
    builder: (column) => column,
  );
}

class $$SyncPeersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncPeersTable,
          SyncPeerRow,
          $$SyncPeersTableFilterComposer,
          $$SyncPeersTableOrderingComposer,
          $$SyncPeersTableAnnotationComposer,
          $$SyncPeersTableCreateCompanionBuilder,
          $$SyncPeersTableUpdateCompanionBuilder,
          (
            SyncPeerRow,
            BaseReferences<_$AppDatabase, $SyncPeersTable, SyncPeerRow>,
          ),
          SyncPeerRow,
          PrefetchHooks Function()
        > {
  $$SyncPeersTableTableManager(_$AppDatabase db, $SyncPeersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncPeersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncPeersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncPeersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<int> appliedSeq = const Value.absent(),
                Value<String?> appliedHlc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncPeersCompanion(
                deviceId: deviceId,
                appliedSeq: appliedSeq,
                appliedHlc: appliedHlc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required int appliedSeq,
                Value<String?> appliedHlc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncPeersCompanion.insert(
                deviceId: deviceId,
                appliedSeq: appliedSeq,
                appliedHlc: appliedHlc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncPeersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncPeersTable,
      SyncPeerRow,
      $$SyncPeersTableFilterComposer,
      $$SyncPeersTableOrderingComposer,
      $$SyncPeersTableAnnotationComposer,
      $$SyncPeersTableCreateCompanionBuilder,
      $$SyncPeersTableUpdateCompanionBuilder,
      (
        SyncPeerRow,
        BaseReferences<_$AppDatabase, $SyncPeersTable, SyncPeerRow>,
      ),
      SyncPeerRow,
      PrefetchHooks Function()
    >;
typedef $$SyncParkedTableCreateCompanionBuilder =
    SyncParkedCompanion Function({Value<int> id, required String payload});
typedef $$SyncParkedTableUpdateCompanionBuilder =
    SyncParkedCompanion Function({Value<int> id, Value<String> payload});

class $$SyncParkedTableFilterComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncParkedTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncParkedTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncParkedTable> {
  $$SyncParkedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$SyncParkedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncParkedTable,
          SyncParkedRow,
          $$SyncParkedTableFilterComposer,
          $$SyncParkedTableOrderingComposer,
          $$SyncParkedTableAnnotationComposer,
          $$SyncParkedTableCreateCompanionBuilder,
          $$SyncParkedTableUpdateCompanionBuilder,
          (
            SyncParkedRow,
            BaseReferences<_$AppDatabase, $SyncParkedTable, SyncParkedRow>,
          ),
          SyncParkedRow,
          PrefetchHooks Function()
        > {
  $$SyncParkedTableTableManager(_$AppDatabase db, $SyncParkedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncParkedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncParkedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncParkedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
              }) => SyncParkedCompanion(id: id, payload: payload),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String payload,
              }) => SyncParkedCompanion.insert(id: id, payload: payload),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncParkedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncParkedTable,
      SyncParkedRow,
      $$SyncParkedTableFilterComposer,
      $$SyncParkedTableOrderingComposer,
      $$SyncParkedTableAnnotationComposer,
      $$SyncParkedTableCreateCompanionBuilder,
      $$SyncParkedTableUpdateCompanionBuilder,
      (
        SyncParkedRow,
        BaseReferences<_$AppDatabase, $SyncParkedTable, SyncParkedRow>,
      ),
      SyncParkedRow,
      PrefetchHooks Function()
    >;
typedef $$IdAliasesTableCreateCompanionBuilder =
    IdAliasesCompanion Function({
      required String entity,
      required String fromId,
      required String toId,
      Value<int> rowid,
    });
typedef $$IdAliasesTableUpdateCompanionBuilder =
    IdAliasesCompanion Function({
      Value<String> entity,
      Value<String> fromId,
      Value<String> toId,
      Value<int> rowid,
    });

class $$IdAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $IdAliasesTable> {
  $$IdAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IdAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $IdAliasesTable> {
  $$IdAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IdAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $IdAliasesTable> {
  $$IdAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get fromId =>
      $composableBuilder(column: $table.fromId, builder: (column) => column);

  GeneratedColumn<String> get toId =>
      $composableBuilder(column: $table.toId, builder: (column) => column);
}

class $$IdAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IdAliasesTable,
          IdAliasRow,
          $$IdAliasesTableFilterComposer,
          $$IdAliasesTableOrderingComposer,
          $$IdAliasesTableAnnotationComposer,
          $$IdAliasesTableCreateCompanionBuilder,
          $$IdAliasesTableUpdateCompanionBuilder,
          (
            IdAliasRow,
            BaseReferences<_$AppDatabase, $IdAliasesTable, IdAliasRow>,
          ),
          IdAliasRow,
          PrefetchHooks Function()
        > {
  $$IdAliasesTableTableManager(_$AppDatabase db, $IdAliasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IdAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entity = const Value.absent(),
                Value<String> fromId = const Value.absent(),
                Value<String> toId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IdAliasesCompanion(
                entity: entity,
                fromId: fromId,
                toId: toId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entity,
                required String fromId,
                required String toId,
                Value<int> rowid = const Value.absent(),
              }) => IdAliasesCompanion.insert(
                entity: entity,
                fromId: fromId,
                toId: toId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IdAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IdAliasesTable,
      IdAliasRow,
      $$IdAliasesTableFilterComposer,
      $$IdAliasesTableOrderingComposer,
      $$IdAliasesTableAnnotationComposer,
      $$IdAliasesTableCreateCompanionBuilder,
      $$IdAliasesTableUpdateCompanionBuilder,
      (IdAliasRow, BaseReferences<_$AppDatabase, $IdAliasesTable, IdAliasRow>),
      IdAliasRow,
      PrefetchHooks Function()
    >;
typedef $$AttachmentFileRemovalsTableCreateCompanionBuilder =
    AttachmentFileRemovalsCompanion Function({
      required String path,
      Value<int> rowid,
    });
typedef $$AttachmentFileRemovalsTableUpdateCompanionBuilder =
    AttachmentFileRemovalsCompanion Function({
      Value<String> path,
      Value<int> rowid,
    });

class $$AttachmentFileRemovalsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentFileRemovalsTable> {
  $$AttachmentFileRemovalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentFileRemovalsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentFileRemovalsTable> {
  $$AttachmentFileRemovalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentFileRemovalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentFileRemovalsTable> {
  $$AttachmentFileRemovalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);
}

class $$AttachmentFileRemovalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentFileRemovalsTable,
          AttachmentFileRemovalRow,
          $$AttachmentFileRemovalsTableFilterComposer,
          $$AttachmentFileRemovalsTableOrderingComposer,
          $$AttachmentFileRemovalsTableAnnotationComposer,
          $$AttachmentFileRemovalsTableCreateCompanionBuilder,
          $$AttachmentFileRemovalsTableUpdateCompanionBuilder,
          (
            AttachmentFileRemovalRow,
            BaseReferences<
              _$AppDatabase,
              $AttachmentFileRemovalsTable,
              AttachmentFileRemovalRow
            >,
          ),
          AttachmentFileRemovalRow,
          PrefetchHooks Function()
        > {
  $$AttachmentFileRemovalsTableTableManager(
    _$AppDatabase db,
    $AttachmentFileRemovalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentFileRemovalsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AttachmentFileRemovalsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttachmentFileRemovalsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> path = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentFileRemovalsCompanion(path: path, rowid: rowid),
          createCompanionCallback:
              ({
                required String path,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentFileRemovalsCompanion.insert(
                path: path,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentFileRemovalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentFileRemovalsTable,
      AttachmentFileRemovalRow,
      $$AttachmentFileRemovalsTableFilterComposer,
      $$AttachmentFileRemovalsTableOrderingComposer,
      $$AttachmentFileRemovalsTableAnnotationComposer,
      $$AttachmentFileRemovalsTableCreateCompanionBuilder,
      $$AttachmentFileRemovalsTableUpdateCompanionBuilder,
      (
        AttachmentFileRemovalRow,
        BaseReferences<
          _$AppDatabase,
          $AttachmentFileRemovalsTable,
          AttachmentFileRemovalRow
        >,
      ),
      AttachmentFileRemovalRow,
      PrefetchHooks Function()
    >;
typedef $$SyncBlobCandidatesTableCreateCompanionBuilder =
    SyncBlobCandidatesCompanion Function({
      required String blobName,
      required DateTime since,
      Value<int> rowid,
    });
typedef $$SyncBlobCandidatesTableUpdateCompanionBuilder =
    SyncBlobCandidatesCompanion Function({
      Value<String> blobName,
      Value<DateTime> since,
      Value<int> rowid,
    });

class $$SyncBlobCandidatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncBlobCandidatesTable> {
  $$SyncBlobCandidatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get blobName => $composableBuilder(
    column: $table.blobName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncBlobCandidatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncBlobCandidatesTable> {
  $$SyncBlobCandidatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get blobName => $composableBuilder(
    column: $table.blobName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get since => $composableBuilder(
    column: $table.since,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncBlobCandidatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncBlobCandidatesTable> {
  $$SyncBlobCandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get blobName =>
      $composableBuilder(column: $table.blobName, builder: (column) => column);

  GeneratedColumn<DateTime> get since =>
      $composableBuilder(column: $table.since, builder: (column) => column);
}

class $$SyncBlobCandidatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncBlobCandidatesTable,
          SyncBlobCandidateRow,
          $$SyncBlobCandidatesTableFilterComposer,
          $$SyncBlobCandidatesTableOrderingComposer,
          $$SyncBlobCandidatesTableAnnotationComposer,
          $$SyncBlobCandidatesTableCreateCompanionBuilder,
          $$SyncBlobCandidatesTableUpdateCompanionBuilder,
          (
            SyncBlobCandidateRow,
            BaseReferences<
              _$AppDatabase,
              $SyncBlobCandidatesTable,
              SyncBlobCandidateRow
            >,
          ),
          SyncBlobCandidateRow,
          PrefetchHooks Function()
        > {
  $$SyncBlobCandidatesTableTableManager(
    _$AppDatabase db,
    $SyncBlobCandidatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncBlobCandidatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncBlobCandidatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncBlobCandidatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> blobName = const Value.absent(),
                Value<DateTime> since = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncBlobCandidatesCompanion(
                blobName: blobName,
                since: since,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String blobName,
                required DateTime since,
                Value<int> rowid = const Value.absent(),
              }) => SyncBlobCandidatesCompanion.insert(
                blobName: blobName,
                since: since,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncBlobCandidatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncBlobCandidatesTable,
      SyncBlobCandidateRow,
      $$SyncBlobCandidatesTableFilterComposer,
      $$SyncBlobCandidatesTableOrderingComposer,
      $$SyncBlobCandidatesTableAnnotationComposer,
      $$SyncBlobCandidatesTableCreateCompanionBuilder,
      $$SyncBlobCandidatesTableUpdateCompanionBuilder,
      (
        SyncBlobCandidateRow,
        BaseReferences<
          _$AppDatabase,
          $SyncBlobCandidatesTable,
          SyncBlobCandidateRow
        >,
      ),
      SyncBlobCandidateRow,
      PrefetchHooks Function()
    >;
typedef $$SyncAwayTableCreateCompanionBuilder =
    SyncAwayCompanion Function({
      Value<int> id,
      required String spaceId,
      required int leftAt,
    });
typedef $$SyncAwayTableUpdateCompanionBuilder =
    SyncAwayCompanion Function({
      Value<int> id,
      Value<String> spaceId,
      Value<int> leftAt,
    });

class $$SyncAwayTableFilterComposer
    extends Composer<_$AppDatabase, $SyncAwayTable> {
  $$SyncAwayTableFilterComposer({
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

  ColumnFilters<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncAwayTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncAwayTable> {
  $$SyncAwayTableOrderingComposer({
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

  ColumnOrderings<String> get spaceId => $composableBuilder(
    column: $table.spaceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftAt => $composableBuilder(
    column: $table.leftAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncAwayTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncAwayTable> {
  $$SyncAwayTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spaceId =>
      $composableBuilder(column: $table.spaceId, builder: (column) => column);

  GeneratedColumn<int> get leftAt =>
      $composableBuilder(column: $table.leftAt, builder: (column) => column);
}

class $$SyncAwayTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncAwayTable,
          SyncAwayRow,
          $$SyncAwayTableFilterComposer,
          $$SyncAwayTableOrderingComposer,
          $$SyncAwayTableAnnotationComposer,
          $$SyncAwayTableCreateCompanionBuilder,
          $$SyncAwayTableUpdateCompanionBuilder,
          (
            SyncAwayRow,
            BaseReferences<_$AppDatabase, $SyncAwayTable, SyncAwayRow>,
          ),
          SyncAwayRow,
          PrefetchHooks Function()
        > {
  $$SyncAwayTableTableManager(_$AppDatabase db, $SyncAwayTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncAwayTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncAwayTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncAwayTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> spaceId = const Value.absent(),
                Value<int> leftAt = const Value.absent(),
              }) => SyncAwayCompanion(id: id, spaceId: spaceId, leftAt: leftAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String spaceId,
                required int leftAt,
              }) => SyncAwayCompanion.insert(
                id: id,
                spaceId: spaceId,
                leftAt: leftAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncAwayTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncAwayTable,
      SyncAwayRow,
      $$SyncAwayTableFilterComposer,
      $$SyncAwayTableOrderingComposer,
      $$SyncAwayTableAnnotationComposer,
      $$SyncAwayTableCreateCompanionBuilder,
      $$SyncAwayTableUpdateCompanionBuilder,
      (SyncAwayRow, BaseReferences<_$AppDatabase, $SyncAwayTable, SyncAwayRow>),
      SyncAwayRow,
      PrefetchHooks Function()
    >;
typedef $$AssistantClientsTableCreateCompanionBuilder =
    AssistantClientsCompanion Function({
      required String clientKey,
      required String name,
      Value<String?> parentPath,
      required String access,
      required DateTime approvedAt,
      Value<DateTime?> lastUsedAt,
      Value<bool> asksFirst,
      Value<int> rowid,
    });
typedef $$AssistantClientsTableUpdateCompanionBuilder =
    AssistantClientsCompanion Function({
      Value<String> clientKey,
      Value<String> name,
      Value<String?> parentPath,
      Value<String> access,
      Value<DateTime> approvedAt,
      Value<DateTime?> lastUsedAt,
      Value<bool> asksFirst,
      Value<int> rowid,
    });

class $$AssistantClientsTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantClientsTable> {
  $$AssistantClientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientKey => $composableBuilder(
    column: $table.clientKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get asksFirst => $composableBuilder(
    column: $table.asksFirst,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssistantClientsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantClientsTable> {
  $$AssistantClientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientKey => $composableBuilder(
    column: $table.clientKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get access => $composableBuilder(
    column: $table.access,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get asksFirst => $composableBuilder(
    column: $table.asksFirst,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssistantClientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantClientsTable> {
  $$AssistantClientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientKey =>
      $composableBuilder(column: $table.clientKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get parentPath => $composableBuilder(
    column: $table.parentPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get access =>
      $composableBuilder(column: $table.access, builder: (column) => column);

  GeneratedColumn<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get asksFirst =>
      $composableBuilder(column: $table.asksFirst, builder: (column) => column);
}

class $$AssistantClientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantClientsTable,
          AssistantClientRow,
          $$AssistantClientsTableFilterComposer,
          $$AssistantClientsTableOrderingComposer,
          $$AssistantClientsTableAnnotationComposer,
          $$AssistantClientsTableCreateCompanionBuilder,
          $$AssistantClientsTableUpdateCompanionBuilder,
          (
            AssistantClientRow,
            BaseReferences<
              _$AppDatabase,
              $AssistantClientsTable,
              AssistantClientRow
            >,
          ),
          AssistantClientRow,
          PrefetchHooks Function()
        > {
  $$AssistantClientsTableTableManager(
    _$AppDatabase db,
    $AssistantClientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantClientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssistantClientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssistantClientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clientKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> parentPath = const Value.absent(),
                Value<String> access = const Value.absent(),
                Value<DateTime> approvedAt = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<bool> asksFirst = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssistantClientsCompanion(
                clientKey: clientKey,
                name: name,
                parentPath: parentPath,
                access: access,
                approvedAt: approvedAt,
                lastUsedAt: lastUsedAt,
                asksFirst: asksFirst,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clientKey,
                required String name,
                Value<String?> parentPath = const Value.absent(),
                required String access,
                required DateTime approvedAt,
                Value<DateTime?> lastUsedAt = const Value.absent(),
                Value<bool> asksFirst = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssistantClientsCompanion.insert(
                clientKey: clientKey,
                name: name,
                parentPath: parentPath,
                access: access,
                approvedAt: approvedAt,
                lastUsedAt: lastUsedAt,
                asksFirst: asksFirst,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssistantClientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantClientsTable,
      AssistantClientRow,
      $$AssistantClientsTableFilterComposer,
      $$AssistantClientsTableOrderingComposer,
      $$AssistantClientsTableAnnotationComposer,
      $$AssistantClientsTableCreateCompanionBuilder,
      $$AssistantClientsTableUpdateCompanionBuilder,
      (
        AssistantClientRow,
        BaseReferences<
          _$AppDatabase,
          $AssistantClientsTable,
          AssistantClientRow
        >,
      ),
      AssistantClientRow,
      PrefetchHooks Function()
    >;
typedef $$AssistantHiddenAreasTableCreateCompanionBuilder =
    AssistantHiddenAreasCompanion Function({
      required String areaId,
      required String name,
      Value<int> rowid,
    });
typedef $$AssistantHiddenAreasTableUpdateCompanionBuilder =
    AssistantHiddenAreasCompanion Function({
      Value<String> areaId,
      Value<String> name,
      Value<int> rowid,
    });

class $$AssistantHiddenAreasTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantHiddenAreasTable> {
  $$AssistantHiddenAreasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssistantHiddenAreasTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantHiddenAreasTable> {
  $$AssistantHiddenAreasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get areaId => $composableBuilder(
    column: $table.areaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssistantHiddenAreasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantHiddenAreasTable> {
  $$AssistantHiddenAreasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get areaId =>
      $composableBuilder(column: $table.areaId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$AssistantHiddenAreasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantHiddenAreasTable,
          AssistantHiddenAreaRow,
          $$AssistantHiddenAreasTableFilterComposer,
          $$AssistantHiddenAreasTableOrderingComposer,
          $$AssistantHiddenAreasTableAnnotationComposer,
          $$AssistantHiddenAreasTableCreateCompanionBuilder,
          $$AssistantHiddenAreasTableUpdateCompanionBuilder,
          (
            AssistantHiddenAreaRow,
            BaseReferences<
              _$AppDatabase,
              $AssistantHiddenAreasTable,
              AssistantHiddenAreaRow
            >,
          ),
          AssistantHiddenAreaRow,
          PrefetchHooks Function()
        > {
  $$AssistantHiddenAreasTableTableManager(
    _$AppDatabase db,
    $AssistantHiddenAreasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantHiddenAreasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssistantHiddenAreasTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AssistantHiddenAreasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> areaId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssistantHiddenAreasCompanion(
                areaId: areaId,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String areaId,
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => AssistantHiddenAreasCompanion.insert(
                areaId: areaId,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssistantHiddenAreasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantHiddenAreasTable,
      AssistantHiddenAreaRow,
      $$AssistantHiddenAreasTableFilterComposer,
      $$AssistantHiddenAreasTableOrderingComposer,
      $$AssistantHiddenAreasTableAnnotationComposer,
      $$AssistantHiddenAreasTableCreateCompanionBuilder,
      $$AssistantHiddenAreasTableUpdateCompanionBuilder,
      (
        AssistantHiddenAreaRow,
        BaseReferences<
          _$AppDatabase,
          $AssistantHiddenAreasTable,
          AssistantHiddenAreaRow
        >,
      ),
      AssistantHiddenAreaRow,
      PrefetchHooks Function()
    >;
typedef $$AssistantSettingsTableCreateCompanionBuilder =
    AssistantSettingsCompanion Function({
      required String name,
      required String value,
      Value<int> rowid,
    });
typedef $$AssistantSettingsTableUpdateCompanionBuilder =
    AssistantSettingsCompanion Function({
      Value<String> name,
      Value<String> value,
      Value<int> rowid,
    });

class $$AssistantSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantSettingsTable> {
  $$AssistantSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssistantSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantSettingsTable> {
  $$AssistantSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssistantSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantSettingsTable> {
  $$AssistantSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AssistantSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantSettingsTable,
          AssistantSettingRow,
          $$AssistantSettingsTableFilterComposer,
          $$AssistantSettingsTableOrderingComposer,
          $$AssistantSettingsTableAnnotationComposer,
          $$AssistantSettingsTableCreateCompanionBuilder,
          $$AssistantSettingsTableUpdateCompanionBuilder,
          (
            AssistantSettingRow,
            BaseReferences<
              _$AppDatabase,
              $AssistantSettingsTable,
              AssistantSettingRow
            >,
          ),
          AssistantSettingRow,
          PrefetchHooks Function()
        > {
  $$AssistantSettingsTableTableManager(
    _$AppDatabase db,
    $AssistantSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssistantSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssistantSettingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssistantSettingsCompanion(
                name: name,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AssistantSettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssistantSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantSettingsTable,
      AssistantSettingRow,
      $$AssistantSettingsTableFilterComposer,
      $$AssistantSettingsTableOrderingComposer,
      $$AssistantSettingsTableAnnotationComposer,
      $$AssistantSettingsTableCreateCompanionBuilder,
      $$AssistantSettingsTableUpdateCompanionBuilder,
      (
        AssistantSettingRow,
        BaseReferences<
          _$AppDatabase,
          $AssistantSettingsTable,
          AssistantSettingRow
        >,
      ),
      AssistantSettingRow,
      PrefetchHooks Function()
    >;
typedef $$AssistantActivitiesTableCreateCompanionBuilder =
    AssistantActivitiesCompanion Function({
      Value<int> id,
      required String clientKey,
      required String tool,
      required DateTime at,
      Value<int> calls,
      required String state,
      required String detail,
    });
typedef $$AssistantActivitiesTableUpdateCompanionBuilder =
    AssistantActivitiesCompanion Function({
      Value<int> id,
      Value<String> clientKey,
      Value<String> tool,
      Value<DateTime> at,
      Value<int> calls,
      Value<String> state,
      Value<String> detail,
    });

final class $$AssistantActivitiesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AssistantActivitiesTable,
          AssistantActivityRow
        > {
  $$AssistantActivitiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $AssistantUndoStepsTable,
    List<AssistantUndoStepRow>
  >
  _assistantUndoStepsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.assistantUndoSteps,
        aliasName: $_aliasNameGenerator(
          db.assistantActivities.id,
          db.assistantUndoSteps.activityId,
        ),
      );

  $$AssistantUndoStepsTableProcessedTableManager get assistantUndoStepsRefs {
    final manager = $$AssistantUndoStepsTableTableManager(
      $_db,
      $_db.assistantUndoSteps,
    ).filter((f) => f.activityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _assistantUndoStepsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssistantActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantActivitiesTable> {
  $$AssistantActivitiesTableFilterComposer({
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

  ColumnFilters<String> get clientKey => $composableBuilder(
    column: $table.clientKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tool => $composableBuilder(
    column: $table.tool,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get calls => $composableBuilder(
    column: $table.calls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> assistantUndoStepsRefs(
    Expression<bool> Function($$AssistantUndoStepsTableFilterComposer f) f,
  ) {
    final $$AssistantUndoStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assistantUndoSteps,
      getReferencedColumn: (t) => t.activityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssistantUndoStepsTableFilterComposer(
            $db: $db,
            $table: $db.assistantUndoSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssistantActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantActivitiesTable> {
  $$AssistantActivitiesTableOrderingComposer({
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

  ColumnOrderings<String> get clientKey => $composableBuilder(
    column: $table.clientKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tool => $composableBuilder(
    column: $table.tool,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get calls => $composableBuilder(
    column: $table.calls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssistantActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantActivitiesTable> {
  $$AssistantActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientKey =>
      $composableBuilder(column: $table.clientKey, builder: (column) => column);

  GeneratedColumn<String> get tool =>
      $composableBuilder(column: $table.tool, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get calls =>
      $composableBuilder(column: $table.calls, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  Expression<T> assistantUndoStepsRefs<T extends Object>(
    Expression<T> Function($$AssistantUndoStepsTableAnnotationComposer a) f,
  ) {
    final $$AssistantUndoStepsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.assistantUndoSteps,
          getReferencedColumn: (t) => t.activityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssistantUndoStepsTableAnnotationComposer(
                $db: $db,
                $table: $db.assistantUndoSteps,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AssistantActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantActivitiesTable,
          AssistantActivityRow,
          $$AssistantActivitiesTableFilterComposer,
          $$AssistantActivitiesTableOrderingComposer,
          $$AssistantActivitiesTableAnnotationComposer,
          $$AssistantActivitiesTableCreateCompanionBuilder,
          $$AssistantActivitiesTableUpdateCompanionBuilder,
          (AssistantActivityRow, $$AssistantActivitiesTableReferences),
          AssistantActivityRow,
          PrefetchHooks Function({bool assistantUndoStepsRefs})
        > {
  $$AssistantActivitiesTableTableManager(
    _$AppDatabase db,
    $AssistantActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssistantActivitiesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AssistantActivitiesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientKey = const Value.absent(),
                Value<String> tool = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> calls = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> detail = const Value.absent(),
              }) => AssistantActivitiesCompanion(
                id: id,
                clientKey: clientKey,
                tool: tool,
                at: at,
                calls: calls,
                state: state,
                detail: detail,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientKey,
                required String tool,
                required DateTime at,
                Value<int> calls = const Value.absent(),
                required String state,
                required String detail,
              }) => AssistantActivitiesCompanion.insert(
                id: id,
                clientKey: clientKey,
                tool: tool,
                at: at,
                calls: calls,
                state: state,
                detail: detail,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AssistantActivitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assistantUndoStepsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (assistantUndoStepsRefs) db.assistantUndoSteps,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (assistantUndoStepsRefs)
                    await $_getPrefetchedData<
                      AssistantActivityRow,
                      $AssistantActivitiesTable,
                      AssistantUndoStepRow
                    >(
                      currentTable: table,
                      referencedTable: $$AssistantActivitiesTableReferences
                          ._assistantUndoStepsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$AssistantActivitiesTableReferences(
                            db,
                            table,
                            p0,
                          ).assistantUndoStepsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.activityId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AssistantActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantActivitiesTable,
      AssistantActivityRow,
      $$AssistantActivitiesTableFilterComposer,
      $$AssistantActivitiesTableOrderingComposer,
      $$AssistantActivitiesTableAnnotationComposer,
      $$AssistantActivitiesTableCreateCompanionBuilder,
      $$AssistantActivitiesTableUpdateCompanionBuilder,
      (AssistantActivityRow, $$AssistantActivitiesTableReferences),
      AssistantActivityRow,
      PrefetchHooks Function({bool assistantUndoStepsRefs})
    >;
typedef $$AssistantUndoStepsTableCreateCompanionBuilder =
    AssistantUndoStepsCompanion Function({
      Value<int> id,
      required int activityId,
      required String step,
    });
typedef $$AssistantUndoStepsTableUpdateCompanionBuilder =
    AssistantUndoStepsCompanion Function({
      Value<int> id,
      Value<int> activityId,
      Value<String> step,
    });

final class $$AssistantUndoStepsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AssistantUndoStepsTable,
          AssistantUndoStepRow
        > {
  $$AssistantUndoStepsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AssistantActivitiesTable _activityIdTable(_$AppDatabase db) =>
      db.assistantActivities.createAlias(
        $_aliasNameGenerator(
          db.assistantUndoSteps.activityId,
          db.assistantActivities.id,
        ),
      );

  $$AssistantActivitiesTableProcessedTableManager get activityId {
    final $_column = $_itemColumn<int>('activity_id')!;

    final manager = $$AssistantActivitiesTableTableManager(
      $_db,
      $_db.assistantActivities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_activityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AssistantUndoStepsTableFilterComposer
    extends Composer<_$AppDatabase, $AssistantUndoStepsTable> {
  $$AssistantUndoStepsTableFilterComposer({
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

  ColumnFilters<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  $$AssistantActivitiesTableFilterComposer get activityId {
    final $$AssistantActivitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.activityId,
      referencedTable: $db.assistantActivities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssistantActivitiesTableFilterComposer(
            $db: $db,
            $table: $db.assistantActivities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssistantUndoStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssistantUndoStepsTable> {
  $$AssistantUndoStepsTableOrderingComposer({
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

  ColumnOrderings<String> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssistantActivitiesTableOrderingComposer get activityId {
    final $$AssistantActivitiesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.activityId,
          referencedTable: $db.assistantActivities,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssistantActivitiesTableOrderingComposer(
                $db: $db,
                $table: $db.assistantActivities,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AssistantUndoStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssistantUndoStepsTable> {
  $$AssistantUndoStepsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  $$AssistantActivitiesTableAnnotationComposer get activityId {
    final $$AssistantActivitiesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.activityId,
          referencedTable: $db.assistantActivities,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AssistantActivitiesTableAnnotationComposer(
                $db: $db,
                $table: $db.assistantActivities,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AssistantUndoStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssistantUndoStepsTable,
          AssistantUndoStepRow,
          $$AssistantUndoStepsTableFilterComposer,
          $$AssistantUndoStepsTableOrderingComposer,
          $$AssistantUndoStepsTableAnnotationComposer,
          $$AssistantUndoStepsTableCreateCompanionBuilder,
          $$AssistantUndoStepsTableUpdateCompanionBuilder,
          (AssistantUndoStepRow, $$AssistantUndoStepsTableReferences),
          AssistantUndoStepRow,
          PrefetchHooks Function({bool activityId})
        > {
  $$AssistantUndoStepsTableTableManager(
    _$AppDatabase db,
    $AssistantUndoStepsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssistantUndoStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssistantUndoStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssistantUndoStepsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> activityId = const Value.absent(),
                Value<String> step = const Value.absent(),
              }) => AssistantUndoStepsCompanion(
                id: id,
                activityId: activityId,
                step: step,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int activityId,
                required String step,
              }) => AssistantUndoStepsCompanion.insert(
                id: id,
                activityId: activityId,
                step: step,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AssistantUndoStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({activityId = false}) {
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
                    if (activityId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.activityId,
                                referencedTable:
                                    $$AssistantUndoStepsTableReferences
                                        ._activityIdTable(db),
                                referencedColumn:
                                    $$AssistantUndoStepsTableReferences
                                        ._activityIdTable(db)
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

typedef $$AssistantUndoStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssistantUndoStepsTable,
      AssistantUndoStepRow,
      $$AssistantUndoStepsTableFilterComposer,
      $$AssistantUndoStepsTableOrderingComposer,
      $$AssistantUndoStepsTableAnnotationComposer,
      $$AssistantUndoStepsTableCreateCompanionBuilder,
      $$AssistantUndoStepsTableUpdateCompanionBuilder,
      (AssistantUndoStepRow, $$AssistantUndoStepsTableReferences),
      AssistantUndoStepRow,
      PrefetchHooks Function({bool activityId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AreasTableTableManager get areas =>
      $$AreasTableTableManager(_db, _db.areas);
  $$ProjectsTableTableManager get projects =>
      $$ProjectsTableTableManager(_db, _db.projects);
  $$ProjectSectionsTableTableManager get projectSections =>
      $$ProjectSectionsTableTableManager(_db, _db.projectSections);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$ContextsTableTableManager get contexts =>
      $$ContextsTableTableManager(_db, _db.contexts);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$CalendarMirrorsTableTableManager get calendarMirrors =>
      $$CalendarMirrorsTableTableManager(_db, _db.calendarMirrors);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$ItemTagsTableTableManager get itemTags =>
      $$ItemTagsTableTableManager(_db, _db.itemTags);
  $$ImportBatchesTableTableManager get importBatches =>
      $$ImportBatchesTableTableManager(_db, _db.importBatches);
  $$InboxWidgetReceiptsTableTableManager get inboxWidgetReceipts =>
      $$InboxWidgetReceiptsTableTableManager(_db, _db.inboxWidgetReceipts);
  $$ReferenceSectionsTableTableManager get referenceSections =>
      $$ReferenceSectionsTableTableManager(_db, _db.referenceSections);
  $$ReferenceFilingsTableTableManager get referenceFilings =>
      $$ReferenceFilingsTableTableManager(_db, _db.referenceFilings);
  $$SomedaySectionsTableTableManager get somedaySections =>
      $$SomedaySectionsTableTableManager(_db, _db.somedaySections);
  $$SomedayFilingsTableTableManager get somedayFilings =>
      $$SomedayFilingsTableTableManager(_db, _db.somedayFilings);
  $$ChecklistItemsTableTableManager get checklistItems =>
      $$ChecklistItemsTableTableManager(_db, _db.checklistItems);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
  $$SyncRowsTableTableManager get syncRows =>
      $$SyncRowsTableTableManager(_db, _db.syncRows);
  $$SyncLogTableTableManager get syncLog =>
      $$SyncLogTableTableManager(_db, _db.syncLog);
  $$SyncPeersTableTableManager get syncPeers =>
      $$SyncPeersTableTableManager(_db, _db.syncPeers);
  $$SyncParkedTableTableManager get syncParked =>
      $$SyncParkedTableTableManager(_db, _db.syncParked);
  $$IdAliasesTableTableManager get idAliases =>
      $$IdAliasesTableTableManager(_db, _db.idAliases);
  $$AttachmentFileRemovalsTableTableManager get attachmentFileRemovals =>
      $$AttachmentFileRemovalsTableTableManager(
        _db,
        _db.attachmentFileRemovals,
      );
  $$SyncBlobCandidatesTableTableManager get syncBlobCandidates =>
      $$SyncBlobCandidatesTableTableManager(_db, _db.syncBlobCandidates);
  $$SyncAwayTableTableManager get syncAway =>
      $$SyncAwayTableTableManager(_db, _db.syncAway);
  $$AssistantClientsTableTableManager get assistantClients =>
      $$AssistantClientsTableTableManager(_db, _db.assistantClients);
  $$AssistantHiddenAreasTableTableManager get assistantHiddenAreas =>
      $$AssistantHiddenAreasTableTableManager(_db, _db.assistantHiddenAreas);
  $$AssistantSettingsTableTableManager get assistantSettings =>
      $$AssistantSettingsTableTableManager(_db, _db.assistantSettings);
  $$AssistantActivitiesTableTableManager get assistantActivities =>
      $$AssistantActivitiesTableTableManager(_db, _db.assistantActivities);
  $$AssistantUndoStepsTableTableManager get assistantUndoSteps =>
      $$AssistantUndoStepsTableTableManager(_db, _db.assistantUndoSteps);
}
