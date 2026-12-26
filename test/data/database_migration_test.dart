import 'dart:io';

import 'package:findit/src/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies the schema migration path:
/// an old version-1 database (without `status` / `updated_at`) is upgraded
/// in place when the current app opens it — existing rows survive.
void main() {
  late Directory dir;

  setUpAll(() {
    sqfliteFfiInit();
    // Isolate-free factory: deterministic inside the test zone.
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('findit_migration_');
  });

  tearDown(() async {
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  });

  test(
    'version 1 database is upgraded to version 2 with data preserved',
    () async {
      final path = '${dir.path}/legacy.db';

      // 1. Build a legacy database shaped like schema version 1.
      final legacy = await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE reports (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL,
            location TEXT NOT NULL,
            relevant_date INTEGER NOT NULL,
            image_path TEXT,
            created_at INTEGER NOT NULL
          )
        ''');
        },
      );
      await legacy.insert('reports', {
        'title': 'Old report',
        'type': 'lost',
        'category': 'keys',
        'description': 'Saved before the upgrade',
        'location': 'Gate 2',
        'relevant_date': DateTime(2026, 1, 10).millisecondsSinceEpoch,
        'image_path': null,
        'created_at': DateTime(2026, 1, 10).millisecondsSinceEpoch,
      });
      await legacy.close();

      // 2. Open it with the current schema version → onUpgrade(1 → 2) runs.
      final db = await DatabaseHelper.openDatabase(
        path: path,
        factory: databaseFactoryFfiNoIsolate,
      );

      final rows = await db.query('reports');
      expect(rows, hasLength(1));
      final row = rows.first;
      expect(row['title'], 'Old report');
      // Migration defaults: the old row is now an active report.
      expect(row['status'], 'active');
      expect(row['updated_at'], 0);

      // 3. The upgrade also created the filter indexes.
      final indexes = await db.query(
        'sqlite_master',
        where: "type = 'index' AND name LIKE 'idx_reports_%'",
      );
      expect(indexes, hasLength(3));

      await db.close();
    },
  );

  test('a fresh database is created at the current version', () async {
    final path = '${dir.path}/fresh.db';
    final db = await DatabaseHelper.openDatabase(
      path: path,
      factory: databaseFactoryFfiNoIsolate,
    );

    final version = await db.getVersion();
    expect(version, DatabaseHelper.schemaVersion);

    final tables = await db.query(
      'sqlite_master',
      where: "type = 'table' AND name = 'reports'",
    );
    expect(tables, hasLength(1));

    await db.close();
  });
}
