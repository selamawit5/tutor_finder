// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
mixin _$CachedTutorsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CachedTutorsTable get cachedTutors => attachedDatabase.cachedTutors;
  CachedTutorsDaoManager get managers => CachedTutorsDaoManager(this);
}

class CachedTutorsDaoManager {
  final _$CachedTutorsDaoMixin _db;
  CachedTutorsDaoManager(this._db);
  $$CachedTutorsTableTableManager get cachedTutors =>
      $$CachedTutorsTableTableManager(_db.attachedDatabase, _db.cachedTutors);
}

class $CachedTutorsTable extends CachedTutors
    with TableInfo<$CachedTutorsTable, CachedTutor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedTutorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tutorIdMeta = const VerificationMeta(
    'tutorId',
  );
  @override
  late final GeneratedColumn<String> tutorId = GeneratedColumn<String>(
    'tutor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileJsonMeta = const VerificationMeta(
    'profileJson',
  );
  @override
  late final GeneratedColumn<String> profileJson = GeneratedColumn<String>(
    'profile_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [tutorId, profileJson, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_tutors';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedTutor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tutor_id')) {
      context.handle(
        _tutorIdMeta,
        tutorId.isAcceptableOrUnknown(data['tutor_id']!, _tutorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tutorIdMeta);
    }
    if (data.containsKey('profile_json')) {
      context.handle(
        _profileJsonMeta,
        profileJson.isAcceptableOrUnknown(
          data['profile_json']!,
          _profileJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profileJsonMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tutorId};
  @override
  CachedTutor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedTutor(
      tutorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tutor_id'],
      )!,
      profileJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_json'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $CachedTutorsTable createAlias(String alias) {
    return $CachedTutorsTable(attachedDatabase, alias);
  }
}

class CachedTutor extends DataClass implements Insertable<CachedTutor> {
  final String tutorId;
  final String profileJson;
  final DateTime savedAt;
  const CachedTutor({
    required this.tutorId,
    required this.profileJson,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tutor_id'] = Variable<String>(tutorId);
    map['profile_json'] = Variable<String>(profileJson);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  CachedTutorsCompanion toCompanion(bool nullToAbsent) {
    return CachedTutorsCompanion(
      tutorId: Value(tutorId),
      profileJson: Value(profileJson),
      savedAt: Value(savedAt),
    );
  }

  factory CachedTutor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedTutor(
      tutorId: serializer.fromJson<String>(json['tutorId']),
      profileJson: serializer.fromJson<String>(json['profileJson']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tutorId': serializer.toJson<String>(tutorId),
      'profileJson': serializer.toJson<String>(profileJson),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  CachedTutor copyWith({
    String? tutorId,
    String? profileJson,
    DateTime? savedAt,
  }) => CachedTutor(
    tutorId: tutorId ?? this.tutorId,
    profileJson: profileJson ?? this.profileJson,
    savedAt: savedAt ?? this.savedAt,
  );
  CachedTutor copyWithCompanion(CachedTutorsCompanion data) {
    return CachedTutor(
      tutorId: data.tutorId.present ? data.tutorId.value : this.tutorId,
      profileJson: data.profileJson.present
          ? data.profileJson.value
          : this.profileJson,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedTutor(')
          ..write('tutorId: $tutorId, ')
          ..write('profileJson: $profileJson, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tutorId, profileJson, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedTutor &&
          other.tutorId == this.tutorId &&
          other.profileJson == this.profileJson &&
          other.savedAt == this.savedAt);
}

class CachedTutorsCompanion extends UpdateCompanion<CachedTutor> {
  final Value<String> tutorId;
  final Value<String> profileJson;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const CachedTutorsCompanion({
    this.tutorId = const Value.absent(),
    this.profileJson = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedTutorsCompanion.insert({
    required String tutorId,
    required String profileJson,
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tutorId = Value(tutorId),
       profileJson = Value(profileJson);
  static Insertable<CachedTutor> custom({
    Expression<String>? tutorId,
    Expression<String>? profileJson,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tutorId != null) 'tutor_id': tutorId,
      if (profileJson != null) 'profile_json': profileJson,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedTutorsCompanion copyWith({
    Value<String>? tutorId,
    Value<String>? profileJson,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return CachedTutorsCompanion(
      tutorId: tutorId ?? this.tutorId,
      profileJson: profileJson ?? this.profileJson,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tutorId.present) {
      map['tutor_id'] = Variable<String>(tutorId.value);
    }
    if (profileJson.present) {
      map['profile_json'] = Variable<String>(profileJson.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedTutorsCompanion(')
          ..write('tutorId: $tutorId, ')
          ..write('profileJson: $profileJson, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedTutorsTable cachedTutors = $CachedTutorsTable(this);
  late final CachedTutorsDao cachedTutorsDao = CachedTutorsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedTutors];
}

typedef $$CachedTutorsTableCreateCompanionBuilder =
    CachedTutorsCompanion Function({
      required String tutorId,
      required String profileJson,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });
typedef $$CachedTutorsTableUpdateCompanionBuilder =
    CachedTutorsCompanion Function({
      Value<String> tutorId,
      Value<String> profileJson,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$CachedTutorsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedTutorsTable> {
  $$CachedTutorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tutorId => $composableBuilder(
    column: $table.tutorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedTutorsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedTutorsTable> {
  $$CachedTutorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tutorId => $composableBuilder(
    column: $table.tutorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedTutorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedTutorsTable> {
  $$CachedTutorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tutorId =>
      $composableBuilder(column: $table.tutorId, builder: (column) => column);

  GeneratedColumn<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedTutorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedTutorsTable,
          CachedTutor,
          $$CachedTutorsTableFilterComposer,
          $$CachedTutorsTableOrderingComposer,
          $$CachedTutorsTableAnnotationComposer,
          $$CachedTutorsTableCreateCompanionBuilder,
          $$CachedTutorsTableUpdateCompanionBuilder,
          (
            CachedTutor,
            BaseReferences<_$AppDatabase, $CachedTutorsTable, CachedTutor>,
          ),
          CachedTutor,
          PrefetchHooks Function()
        > {
  $$CachedTutorsTableTableManager(_$AppDatabase db, $CachedTutorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedTutorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedTutorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedTutorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tutorId = const Value.absent(),
                Value<String> profileJson = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTutorsCompanion(
                tutorId: tutorId,
                profileJson: profileJson,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tutorId,
                required String profileJson,
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedTutorsCompanion.insert(
                tutorId: tutorId,
                profileJson: profileJson,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedTutorsTable, CachedTutor>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedTutorsTable,
                    CachedTutor
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedTutorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedTutorsTable,
      CachedTutor,
      $$CachedTutorsTableFilterComposer,
      $$CachedTutorsTableOrderingComposer,
      $$CachedTutorsTableAnnotationComposer,
      $$CachedTutorsTableCreateCompanionBuilder,
      $$CachedTutorsTableUpdateCompanionBuilder,
      (
        CachedTutor,
        BaseReferences<_$AppDatabase, $CachedTutorsTable, CachedTutor>,
      ),
      CachedTutor,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedTutorsTableTableManager get cachedTutors =>
      $$CachedTutorsTableTableManager(_db, _db.cachedTutors);
}
