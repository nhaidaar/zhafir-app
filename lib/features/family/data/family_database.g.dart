// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'family_database.dart';

// ignore_for_file: type=lint
class $FamilySavesTable extends FamilySaves
    with TableInfo<$FamilySavesTable, FamilySave> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamilySavesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotMeta = const VerificationMeta(
    'snapshot',
  );
  @override
  late final GeneratedColumn<String> snapshot = GeneratedColumn<String>(
    'snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [owner, snapshot];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'family_saves';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilySave> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('snapshot')) {
      context.handle(
        _snapshotMeta,
        snapshot.isAcceptableOrUnknown(data['snapshot']!, _snapshotMeta),
      );
    } else if (isInserting) {
      context.missing(_snapshotMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner};
  @override
  FamilySave map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilySave(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      snapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot'],
      )!,
    );
  }

  @override
  $FamilySavesTable createAlias(String alias) {
    return $FamilySavesTable(attachedDatabase, alias);
  }
}

class FamilySave extends DataClass implements Insertable<FamilySave> {
  final String owner;
  final String snapshot;
  const FamilySave({required this.owner, required this.snapshot});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['snapshot'] = Variable<String>(snapshot);
    return map;
  }

  FamilySavesCompanion toCompanion(bool nullToAbsent) {
    return FamilySavesCompanion(owner: Value(owner), snapshot: Value(snapshot));
  }

  factory FamilySave.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilySave(
      owner: serializer.fromJson<String>(json['owner']),
      snapshot: serializer.fromJson<String>(json['snapshot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'snapshot': serializer.toJson<String>(snapshot),
    };
  }

  FamilySave copyWith({String? owner, String? snapshot}) => FamilySave(
    owner: owner ?? this.owner,
    snapshot: snapshot ?? this.snapshot,
  );
  FamilySave copyWithCompanion(FamilySavesCompanion data) {
    return FamilySave(
      owner: data.owner.present ? data.owner.value : this.owner,
      snapshot: data.snapshot.present ? data.snapshot.value : this.snapshot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilySave(')
          ..write('owner: $owner, ')
          ..write('snapshot: $snapshot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(owner, snapshot);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilySave &&
          other.owner == this.owner &&
          other.snapshot == this.snapshot);
}

class FamilySavesCompanion extends UpdateCompanion<FamilySave> {
  final Value<String> owner;
  final Value<String> snapshot;
  final Value<int> rowid;
  const FamilySavesCompanion({
    this.owner = const Value.absent(),
    this.snapshot = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamilySavesCompanion.insert({
    required String owner,
    required String snapshot,
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       snapshot = Value(snapshot);
  static Insertable<FamilySave> custom({
    Expression<String>? owner,
    Expression<String>? snapshot,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (snapshot != null) 'snapshot': snapshot,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamilySavesCompanion copyWith({
    Value<String>? owner,
    Value<String>? snapshot,
    Value<int>? rowid,
  }) {
    return FamilySavesCompanion(
      owner: owner ?? this.owner,
      snapshot: snapshot ?? this.snapshot,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (snapshot.present) {
      map['snapshot'] = Variable<String>(snapshot.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamilySavesCompanion(')
          ..write('owner: $owner, ')
          ..write('snapshot: $snapshot, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncedLevelsTable extends SyncedLevels
    with TableInfo<$SyncedLevelsTable, SyncedLevel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncedLevelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _childMeta = const VerificationMeta('child');
  @override
  late final GeneratedColumn<String> child = GeneratedColumn<String>(
    'child',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<int> grade = GeneratedColumn<int>(
    'grade',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<String> level = GeneratedColumn<String>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    owner,
    child,
    grade,
    path,
    level,
    xp,
    stars,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'synced_levels';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncedLevel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('child')) {
      context.handle(
        _childMeta,
        child.isAcceptableOrUnknown(data['child']!, _childMeta),
      );
    } else if (isInserting) {
      context.missing(_childMeta);
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    } else if (isInserting) {
      context.missing(_starsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner, child, grade, path, level};
  @override
  SyncedLevel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncedLevel(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      child: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}child'],
      )!,
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grade'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level'],
      )!,
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
    );
  }

  @override
  $SyncedLevelsTable createAlias(String alias) {
    return $SyncedLevelsTable(attachedDatabase, alias);
  }
}

class SyncedLevel extends DataClass implements Insertable<SyncedLevel> {
  final String owner;
  final String child;
  final int grade;
  final String path;
  final String level;
  final int xp;
  final int stars;
  const SyncedLevel({
    required this.owner,
    required this.child,
    required this.grade,
    required this.path,
    required this.level,
    required this.xp,
    required this.stars,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['child'] = Variable<String>(child);
    map['grade'] = Variable<int>(grade);
    map['path'] = Variable<String>(path);
    map['level'] = Variable<String>(level);
    map['xp'] = Variable<int>(xp);
    map['stars'] = Variable<int>(stars);
    return map;
  }

  SyncedLevelsCompanion toCompanion(bool nullToAbsent) {
    return SyncedLevelsCompanion(
      owner: Value(owner),
      child: Value(child),
      grade: Value(grade),
      path: Value(path),
      level: Value(level),
      xp: Value(xp),
      stars: Value(stars),
    );
  }

  factory SyncedLevel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncedLevel(
      owner: serializer.fromJson<String>(json['owner']),
      child: serializer.fromJson<String>(json['child']),
      grade: serializer.fromJson<int>(json['grade']),
      path: serializer.fromJson<String>(json['path']),
      level: serializer.fromJson<String>(json['level']),
      xp: serializer.fromJson<int>(json['xp']),
      stars: serializer.fromJson<int>(json['stars']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'child': serializer.toJson<String>(child),
      'grade': serializer.toJson<int>(grade),
      'path': serializer.toJson<String>(path),
      'level': serializer.toJson<String>(level),
      'xp': serializer.toJson<int>(xp),
      'stars': serializer.toJson<int>(stars),
    };
  }

  SyncedLevel copyWith({
    String? owner,
    String? child,
    int? grade,
    String? path,
    String? level,
    int? xp,
    int? stars,
  }) => SyncedLevel(
    owner: owner ?? this.owner,
    child: child ?? this.child,
    grade: grade ?? this.grade,
    path: path ?? this.path,
    level: level ?? this.level,
    xp: xp ?? this.xp,
    stars: stars ?? this.stars,
  );
  SyncedLevel copyWithCompanion(SyncedLevelsCompanion data) {
    return SyncedLevel(
      owner: data.owner.present ? data.owner.value : this.owner,
      child: data.child.present ? data.child.value : this.child,
      grade: data.grade.present ? data.grade.value : this.grade,
      path: data.path.present ? data.path.value : this.path,
      level: data.level.present ? data.level.value : this.level,
      xp: data.xp.present ? data.xp.value : this.xp,
      stars: data.stars.present ? data.stars.value : this.stars,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncedLevel(')
          ..write('owner: $owner, ')
          ..write('child: $child, ')
          ..write('grade: $grade, ')
          ..write('path: $path, ')
          ..write('level: $level, ')
          ..write('xp: $xp, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(owner, child, grade, path, level, xp, stars);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncedLevel &&
          other.owner == this.owner &&
          other.child == this.child &&
          other.grade == this.grade &&
          other.path == this.path &&
          other.level == this.level &&
          other.xp == this.xp &&
          other.stars == this.stars);
}

class SyncedLevelsCompanion extends UpdateCompanion<SyncedLevel> {
  final Value<String> owner;
  final Value<String> child;
  final Value<int> grade;
  final Value<String> path;
  final Value<String> level;
  final Value<int> xp;
  final Value<int> stars;
  final Value<int> rowid;
  const SyncedLevelsCompanion({
    this.owner = const Value.absent(),
    this.child = const Value.absent(),
    this.grade = const Value.absent(),
    this.path = const Value.absent(),
    this.level = const Value.absent(),
    this.xp = const Value.absent(),
    this.stars = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncedLevelsCompanion.insert({
    required String owner,
    required String child,
    required int grade,
    required String path,
    required String level,
    required int xp,
    required int stars,
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       child = Value(child),
       grade = Value(grade),
       path = Value(path),
       level = Value(level),
       xp = Value(xp),
       stars = Value(stars);
  static Insertable<SyncedLevel> custom({
    Expression<String>? owner,
    Expression<String>? child,
    Expression<int>? grade,
    Expression<String>? path,
    Expression<String>? level,
    Expression<int>? xp,
    Expression<int>? stars,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (child != null) 'child': child,
      if (grade != null) 'grade': grade,
      if (path != null) 'path': path,
      if (level != null) 'level': level,
      if (xp != null) 'xp': xp,
      if (stars != null) 'stars': stars,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncedLevelsCompanion copyWith({
    Value<String>? owner,
    Value<String>? child,
    Value<int>? grade,
    Value<String>? path,
    Value<String>? level,
    Value<int>? xp,
    Value<int>? stars,
    Value<int>? rowid,
  }) {
    return SyncedLevelsCompanion(
      owner: owner ?? this.owner,
      child: child ?? this.child,
      grade: grade ?? this.grade,
      path: path ?? this.path,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      stars: stars ?? this.stars,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (child.present) {
      map['child'] = Variable<String>(child.value);
    }
    if (grade.present) {
      map['grade'] = Variable<int>(grade.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(level.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncedLevelsCompanion(')
          ..write('owner: $owner, ')
          ..write('child: $child, ')
          ..write('grade: $grade, ')
          ..write('path: $path, ')
          ..write('level: $level, ')
          ..write('xp: $xp, ')
          ..write('stars: $stars, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$FamilyDatabase extends GeneratedDatabase {
  _$FamilyDatabase(QueryExecutor e) : super(e);
  $FamilyDatabaseManager get managers => $FamilyDatabaseManager(this);
  late final $FamilySavesTable familySaves = $FamilySavesTable(this);
  late final $SyncedLevelsTable syncedLevels = $SyncedLevelsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    familySaves,
    syncedLevels,
  ];
}

typedef $$FamilySavesTableCreateCompanionBuilder =
    FamilySavesCompanion Function({
      required String owner,
      required String snapshot,
      Value<int> rowid,
    });
typedef $$FamilySavesTableUpdateCompanionBuilder =
    FamilySavesCompanion Function({
      Value<String> owner,
      Value<String> snapshot,
      Value<int> rowid,
    });

class $$FamilySavesTableFilterComposer
    extends Composer<_$FamilyDatabase, $FamilySavesTable> {
  $$FamilySavesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FamilySavesTableOrderingComposer
    extends Composer<_$FamilyDatabase, $FamilySavesTable> {
  $$FamilySavesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshot => $composableBuilder(
    column: $table.snapshot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamilySavesTableAnnotationComposer
    extends Composer<_$FamilyDatabase, $FamilySavesTable> {
  $$FamilySavesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get snapshot =>
      $composableBuilder(column: $table.snapshot, builder: (column) => column);
}

class $$FamilySavesTableTableManager
    extends
        RootTableManager<
          _$FamilyDatabase,
          $FamilySavesTable,
          FamilySave,
          $$FamilySavesTableFilterComposer,
          $$FamilySavesTableOrderingComposer,
          $$FamilySavesTableAnnotationComposer,
          $$FamilySavesTableCreateCompanionBuilder,
          $$FamilySavesTableUpdateCompanionBuilder,
          (
            FamilySave,
            BaseReferences<_$FamilyDatabase, $FamilySavesTable, FamilySave>,
          ),
          FamilySave,
          PrefetchHooks Function()
        > {
  $$FamilySavesTableTableManager(_$FamilyDatabase db, $FamilySavesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamilySavesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamilySavesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamilySavesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> snapshot = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamilySavesCompanion(
                owner: owner,
                snapshot: snapshot,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String snapshot,
                Value<int> rowid = const Value.absent(),
              }) => FamilySavesCompanion.insert(
                owner: owner,
                snapshot: snapshot,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamilySavesTable, FamilySave>(table),
                  BaseReferences<
                    _$FamilyDatabase,
                    $FamilySavesTable,
                    FamilySave
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FamilySavesTableProcessedTableManager =
    ProcessedTableManager<
      _$FamilyDatabase,
      $FamilySavesTable,
      FamilySave,
      $$FamilySavesTableFilterComposer,
      $$FamilySavesTableOrderingComposer,
      $$FamilySavesTableAnnotationComposer,
      $$FamilySavesTableCreateCompanionBuilder,
      $$FamilySavesTableUpdateCompanionBuilder,
      (
        FamilySave,
        BaseReferences<_$FamilyDatabase, $FamilySavesTable, FamilySave>,
      ),
      FamilySave,
      PrefetchHooks Function()
    >;
typedef $$SyncedLevelsTableCreateCompanionBuilder =
    SyncedLevelsCompanion Function({
      required String owner,
      required String child,
      required int grade,
      required String path,
      required String level,
      required int xp,
      required int stars,
      Value<int> rowid,
    });
typedef $$SyncedLevelsTableUpdateCompanionBuilder =
    SyncedLevelsCompanion Function({
      Value<String> owner,
      Value<String> child,
      Value<int> grade,
      Value<String> path,
      Value<String> level,
      Value<int> xp,
      Value<int> stars,
      Value<int> rowid,
    });

class $$SyncedLevelsTableFilterComposer
    extends Composer<_$FamilyDatabase, $SyncedLevelsTable> {
  $$SyncedLevelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get child => $composableBuilder(
    column: $table.child,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncedLevelsTableOrderingComposer
    extends Composer<_$FamilyDatabase, $SyncedLevelsTable> {
  $$SyncedLevelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get child => $composableBuilder(
    column: $table.child,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncedLevelsTableAnnotationComposer
    extends Composer<_$FamilyDatabase, $SyncedLevelsTable> {
  $$SyncedLevelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get child =>
      $composableBuilder(column: $table.child, builder: (column) => column);

  GeneratedColumn<int> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);
}

class $$SyncedLevelsTableTableManager
    extends
        RootTableManager<
          _$FamilyDatabase,
          $SyncedLevelsTable,
          SyncedLevel,
          $$SyncedLevelsTableFilterComposer,
          $$SyncedLevelsTableOrderingComposer,
          $$SyncedLevelsTableAnnotationComposer,
          $$SyncedLevelsTableCreateCompanionBuilder,
          $$SyncedLevelsTableUpdateCompanionBuilder,
          (
            SyncedLevel,
            BaseReferences<_$FamilyDatabase, $SyncedLevelsTable, SyncedLevel>,
          ),
          SyncedLevel,
          PrefetchHooks Function()
        > {
  $$SyncedLevelsTableTableManager(_$FamilyDatabase db, $SyncedLevelsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncedLevelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncedLevelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncedLevelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> child = const Value.absent(),
                Value<int> grade = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> level = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<int> stars = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncedLevelsCompanion(
                owner: owner,
                child: child,
                grade: grade,
                path: path,
                level: level,
                xp: xp,
                stars: stars,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String child,
                required int grade,
                required String path,
                required String level,
                required int xp,
                required int stars,
                Value<int> rowid = const Value.absent(),
              }) => SyncedLevelsCompanion.insert(
                owner: owner,
                child: child,
                grade: grade,
                path: path,
                level: level,
                xp: xp,
                stars: stars,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncedLevelsTable, SyncedLevel>(table),
                  BaseReferences<
                    _$FamilyDatabase,
                    $SyncedLevelsTable,
                    SyncedLevel
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncedLevelsTableProcessedTableManager =
    ProcessedTableManager<
      _$FamilyDatabase,
      $SyncedLevelsTable,
      SyncedLevel,
      $$SyncedLevelsTableFilterComposer,
      $$SyncedLevelsTableOrderingComposer,
      $$SyncedLevelsTableAnnotationComposer,
      $$SyncedLevelsTableCreateCompanionBuilder,
      $$SyncedLevelsTableUpdateCompanionBuilder,
      (
        SyncedLevel,
        BaseReferences<_$FamilyDatabase, $SyncedLevelsTable, SyncedLevel>,
      ),
      SyncedLevel,
      PrefetchHooks Function()
    >;

class $FamilyDatabaseManager {
  final _$FamilyDatabase _db;
  $FamilyDatabaseManager(this._db);
  $$FamilySavesTableTableManager get familySaves =>
      $$FamilySavesTableTableManager(_db, _db.familySaves);
  $$SyncedLevelsTableTableManager get syncedLevels =>
      $$SyncedLevelsTableTableManager(_db, _db.syncedLevels);
}
