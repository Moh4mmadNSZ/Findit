import 'dart:io';

import 'package:findit/src/data/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Opens an isolated SQLite database in a temporary directory.
///
/// Tests never touch the real application database: every call gets a fresh
/// file that is deleted afterwards.
///
/// The isolate-free FFI factory is used deliberately: the default
/// `databaseFactoryFfi` spawns an isolate whose port messages never resolve
/// inside the fake-async zone of widget tests, which would hang any query.
Future<TestDatabase> openTestDatabase() async {
  sqfliteFfiInit();

  final dir = await Directory.systemTemp.createTemp('findit_test_');
  final db = await DatabaseHelper.openDatabase(
    path: '${dir.path}/test.db',
    factory: databaseFactoryFfiNoIsolate,
  );
  return TestDatabase(db: db, dir: dir);
}

class TestDatabase {
  TestDatabase({required this.db, required this.dir});

  final Database db;
  final Directory dir;

  Future<void> close() async {
    if (db.isOpen) {
      await db.close();
    }
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }
}
