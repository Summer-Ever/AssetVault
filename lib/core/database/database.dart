import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:assetvault_m4/core/database/schema.dart';

/// 数据库连接抽象：生产用 SQLite，测试可注入内存实现。
abstract interface class DatabaseConnection {
  Future<List<Map<String, Object?>>> query(
    String sql, {
    List<Object?>? arguments,
  });

  Future<int> insert(String sql, List<Object?> arguments);

  Future<int> update(String sql, List<Object?> arguments);

  Future<int> delete(String sql, List<Object?> arguments);

  Future<void> execute(String sql, [List<Object?>? arguments]);

  Future<T> transaction<T>(Future<T> Function(DatabaseConnection tx) action);

  Future<void> close();
}

/// 库目录布局。
class LibraryPaths {
  const LibraryPaths(this.root);

  final String root;

  String get databaseFile => p.join(root, 'assetvault.db');
  String get thumbnailsDir => p.join(root, 'thumbnails');
  String get importsDir => p.join(root, 'imports');

  /// 库自身的目录名集合，扫描时需要跳过。
  Set<String> get managedDirs => <String>{thumbnailsDir, importsDir};

  /// [path] 是否位于库自身管理的目录内（含库根目录本身）。
  bool isManaged(String path) {
    final normalized = p.normalize(path);
    if (p.equals(normalized, root)) return true;
    return managedDirs.any((String dir) => p.isWithin(dir, normalized));
  }

  Future<void> ensureCreated() async {
    await Directory(root).create(recursive: true);
    await Directory(thumbnailsDir).create(recursive: true);
    await Directory(importsDir).create(recursive: true);
  }
}

/// SQLite 连接实现。
class SqliteConnection implements DatabaseConnection {
  SqliteConnection(this._db);

  final Database _db;

  @override
  Future<List<Map<String, Object?>>> query(String sql, {List<Object?>? arguments}) =>
      _db.rawQuery(sql, arguments);

  @override
  Future<int> insert(String sql, List<Object?> arguments) => _db.rawInsert(sql, arguments);

  @override
  Future<int> update(String sql, List<Object?> arguments) => _db.rawUpdate(sql, arguments);

  @override
  Future<int> delete(String sql, List<Object?> arguments) => _db.rawDelete(sql, arguments);

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) => _db.execute(sql, arguments);

  @override
  Future<T> transaction<T>(Future<T> Function(DatabaseConnection tx) action) =>
      _db.transaction<T>((tx) => action(_SqliteTransactionConnection(tx)));

  @override
  Future<void> close() => _db.close();
}

class _SqliteTransactionConnection implements DatabaseConnection {
  _SqliteTransactionConnection(this._tx);

  final Transaction _tx;

  @override
  Future<List<Map<String, Object?>>> query(String sql, {List<Object?>? arguments}) =>
      _tx.rawQuery(sql, arguments);

  @override
  Future<int> insert(String sql, List<Object?> arguments) => _tx.rawInsert(sql, arguments);

  @override
  Future<int> update(String sql, List<Object?> arguments) => _tx.rawUpdate(sql, arguments);

  @override
  Future<int> delete(String sql, List<Object?> arguments) => _tx.rawDelete(sql, arguments);

  @override
  Future<void> execute(String sql, [List<Object?>? arguments]) => _tx.execute(sql, arguments);

  @override
  Future<T> transaction<T>(Future<T> Function(DatabaseConnection tx) action) => action(this);

  @override
  Future<void> close() async {}
}

/// 数据库工厂：负责初始化 FFI、打开库、建表与迁移。
abstract final class AppDatabase {
  static bool _initialized = false;

  /// 初始化 sqflite FFI（幂等）。
  static void ensureInitialized() {
    if (_initialized) return;
    sqfliteFfiInit();
    _initialized = true;
  }

  /// 打开库数据库；[inMemory] 用于测试。
  static Future<DatabaseConnection> open({required String path, bool inMemory = false}) async {
    ensureInitialized();
    final db = await databaseFactoryFfi.openDatabase(
      inMemory ? inMemoryDatabasePath : path,
      options: OpenDatabaseOptions(
        version: DatabaseSchema.version,
        onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          for (final statement in DatabaseSchema.createStatements) {
            await db.execute(statement);
          }
          await db.insert(DatabaseSchema.metaTable, <String, Object?>{
            'key': DatabaseSchema.schemaVersionKey,
            'value': '$version',
          });
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          for (final statement in DatabaseSchema.createStatements) {
            await db.execute(statement);
          }
          await db.insert(DatabaseSchema.metaTable, <String, Object?>{
            'key': DatabaseSchema.schemaVersionKey,
            'value': '$newVersion',
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        },
      ),
    );
    return SqliteConnection(db);
  }
}
