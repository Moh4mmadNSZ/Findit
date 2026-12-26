import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sql;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Owns the SQLite database: where the file lives, the schema, and upgrades.
///
/// Platform strategy (verified against the installed SDK):
/// - Android uses the native `sqflite` implementation.
/// - Linux desktop uses `sqflite_common_ffi`, the maintained FFI backend,
///   because the `sqflite` platform channel has no Linux implementation.
/// - Tests call [openDatabase] with an explicit temporary path, so they can
///   never touch the real application database.
class DatabaseHelper {
  DatabaseHelper._internal();

  /// Shared instance used by the app (created once in `main`).
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String databaseName = 'findit.db';

  /// Current schema version. Bump this and add an `onUpgrade` case whenever
  /// the table shape changes so existing installs migrate instead of losing
  /// data.
  static const int schemaVersion = 2;

  sql.Database? _database;

  Future<sql.Database> get database async {
    return _database ??= await openDatabase();
  }

  /// Opens the application database.
  ///
  /// Pass [path] (a temporary file) in tests to isolate them from real data.
  /// Pass [factory] to override the desktop backend: widget tests use the
  /// isolate-free FFI factory because isolate port messages do not resolve
  /// inside the fake-async zone of `testWidgets`.
  static Future<sql.Database> openDatabase({
    String? path,
    sql.DatabaseFactory? factory,
  }) async {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      sqfliteFfiInit();
      sql.databaseFactory = factory ?? databaseFactoryFfi;
    }

    final dbPath = path ?? await _defaultDatabasePath();
    return sql.openDatabase(
      dbPath,
      version: schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// The database lives in the application support directory: private to the
  /// app on every platform and never overwritten by sample data.
  static Future<String> _defaultDatabasePath() async {
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, databaseName);
  }

  static Future<void> _onCreate(sql.Database db, int version) async {
    // Version 2 schema: the full current table.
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
        status TEXT NOT NULL DEFAULT 'active',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await _createIndexes(db);
  }

  /// Migration path from schema version 1 to version 2.
  ///
  /// Version 1 had the same table without the `status` and `updated_at`
  /// columns. Upgrading adds them with safe defaults so previously saved
  /// reports survive the update and appear as active.
  static Future<void> _onUpgrade(
    sql.Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE reports ADD COLUMN status TEXT NOT NULL DEFAULT 'active'",
      );
      await db.execute(
        'ALTER TABLE reports ADD COLUMN updated_at INTEGER NOT NULL DEFAULT 0',
      );
      await _createIndexes(db);
    }
  }

  /// Indexes speed up the filters used on the home and manage screens.
  static Future<void> _createIndexes(sql.Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_reports_type ON reports (type)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_reports_status ON reports (status)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_reports_category ON reports (category)',
    );
  }
}
