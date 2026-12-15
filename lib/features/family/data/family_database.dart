import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:zhafir/shared/models/study_path.dart';

part 'family_database.g.dart';

class FamilySaves extends Table {
  TextColumn get owner => text()();
  TextColumn get snapshot => text()();
  @override
  Set<Column> get primaryKey => {owner};
}

class SyncedLevels extends Table {
  TextColumn get owner => text()();
  TextColumn get child => text()();
  IntColumn get grade => integer()();
  TextColumn get path => text()();
  TextColumn get level => text()();
  IntColumn get xp => integer()();
  IntColumn get stars => integer()();
  @override
  Set<Column> get primaryKey => {owner, child, grade, path, level};
}

typedef CachedFamily = ({Map<String, dynamic> data, LevelScores scores});

@DriftDatabase(tables: [FamilySaves, SyncedLevels])
class FamilyDatabase extends _$FamilyDatabase {
  FamilyDatabase(File file) : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  Future<CachedFamily?> read(String owner) => transaction(() async {
    final row = await (select(
      familySaves,
    )..where((s) => s.owner.equals(owner))).getSingleOrNull();
    if (row == null) return null;
    final levels = await (select(
      syncedLevels,
    )..where((s) => s.owner.equals(owner))).get();
    return (
      data: jsonDecode(row.snapshot) as Map<String, dynamic>,
      scores: <LevelKey, LevelScore>{
        for (final l in levels)
          (child: l.child, grade: l.grade, path: l.path, level: l.level): (
            xp: l.xp,
            stars: l.stars,
          ),
      },
    );
  });

  // Only replace the server records on refresh and profile removal, not on every local answer.
  Future<void> save(
    String owner,
    Map<String, dynamic> data, [
    LevelScores? scores,
  ]) => transaction(() async {
    await into(familySaves).insertOnConflictUpdate(
      FamilySave(owner: owner, snapshot: jsonEncode(data)),
    );
    if (scores == null) return;
    await (delete(syncedLevels)..where((s) => s.owner.equals(owner))).go();
    await batch(
      (b) => b.insertAll(syncedLevels, [
        for (final MapEntry(key: key, value: score) in scores.entries)
          SyncedLevel(
            owner: owner,
            child: key.child as String,
            grade: key.grade,
            path: key.path,
            level: key.level,
            xp: score.xp,
            stars: score.stars,
          ),
      ]),
    );
  });

  Future<void> erase(String owner) => transaction(() async {
    await (delete(syncedLevels)..where((s) => s.owner.equals(owner))).go();
    await (delete(familySaves)..where((s) => s.owner.equals(owner))).go();
  });
}
