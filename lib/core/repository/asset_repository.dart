import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/query.dart';

/// 资产仓储。
class AssetRepository {
  AssetRepository(this._db);

  final DatabaseConnection _db;

  static const String _columns = '''
a.id, a.project_id, a.path, a.original_name, a.alias, a.note, a.tags, a.type, a.role,
a.size, a.modified_at, a.added_at, a.width, a.height, a.duration_ms, a.thumb_path,
a.is_missing, a.is_deleted, a.deleted_at''';

  /// 构造 WHERE 子句与参数。
  (String, List<Object?>) _buildWhere(AssetQuery query, List<int> descendantIds) {
    final clauses = <String>[];
    final args = <Object?>[];

    if (query.trashOnly) {
      clauses.add('a.is_deleted = 1');
    } else {
      clauses.add('a.is_deleted = 0');
    }

    switch (query.smartView) {
      case SmartView.uncategorized:
        clauses.add('a.project_id IS NULL');
      case SmartView.recent:
      case SmartView.all:
      case SmartView.favorites:
      case SmartView.trash:
        break;
      case null:
        if (query.projectId != null) {
          if (query.includeDescendants && descendantIds.isNotEmpty) {
            final placeholders = List<String>.filled(descendantIds.length + 1, '?').join(',');
            clauses.add('a.project_id IN ($placeholders)');
            args.addAll(<Object?>[query.projectId, ...descendantIds]);
          } else {
            clauses.add('a.project_id = ?');
            args.add(query.projectId);
          }
        }
    }

    final projectIds = query.projectIds;
    if (projectIds != null) {
      if (projectIds.isEmpty) {
        clauses.add('0 = 1');
      } else {
        final placeholders = List<String>.filled(projectIds.length, '?').join(',');
        clauses.add('a.project_id IN ($placeholders)');
        args.addAll(projectIds);
      }
    }

    final addedAfter = query.addedAfter;
    if (addedAfter != null) {
      clauses.add('a.added_at >= ?');
      args.add(addedAfter);
    }

    final search = query.search.trim();
    if (search.isNotEmpty) {
      clauses.add(
        '(a.original_name LIKE ? OR IFNULL(a.alias, \'\') LIKE ? '
        'OR IFNULL(a.note, \'\') LIKE ? OR a.tags LIKE ?)',
      );
      final pattern = '%$search%';
      args.addAll(<Object?>[pattern, pattern, pattern, pattern]);
    }

    if (query.type != null) {
      clauses.add('a.type = ?');
      args.add(query.type!.value);
    }
    if (query.role != null) {
      clauses.add('a.role = ?');
      args.add(query.role!.value);
    }

    return (clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}', args);
  }

  static String _orderBy(SortField field, bool ascending) {
    final direction = ascending ? 'ASC' : 'DESC';
    return switch (field) {
      SortField.fileName => 'ORDER BY a.original_name COLLATE NOCASE $direction, a.id ASC',
      SortField.size => 'ORDER BY a.size $direction, a.id ASC',
      SortField.modifiedAt => 'ORDER BY a.modified_at $direction, a.id ASC',
      SortField.addedAt => 'ORDER BY a.added_at $direction, a.id ASC',
    };
  }

  /// 分页查询。[descendantIds] 由调用方提供（项目子树）。
  Future<AssetPage> query(AssetQuery query, {List<int> descendantIds = const <int>[]}) async {
    final (where, args) = _buildWhere(query, descendantIds);
    final countRows = await _db.query('SELECT COUNT(*) AS c FROM assets a $where', arguments: args);
    final total = countRows.first['c'] as int? ?? 0;

    final rows = await _db.query(
      'SELECT $_columns FROM assets a $where ${_orderBy(query.sortField, query.ascending)} LIMIT ? OFFSET ?',
      arguments: <Object?>[...args, query.limit, query.offset],
    );
    return AssetPage(items: [for (final row in rows) Asset.fromRow(row)], total: total);
  }

  Future<Asset?> findById(int id) async {
    final rows = await _db.query('SELECT $_columns FROM assets a WHERE a.id = ?', arguments: <Object?>[id]);
    return rows.isEmpty ? null : Asset.fromRow(rows.first);
  }

  Future<Asset?> findByPath(String path) async {
    final rows = await _db.query('SELECT $_columns FROM assets a WHERE a.path = ?', arguments: <Object?>[path]);
    return rows.isEmpty ? null : Asset.fromRow(rows.first);
  }

  /// 已登记路径集合（用于扫描去重）。
  Future<Set<String>> allPaths() async {
    final rows = await _db.query('SELECT path FROM assets');
    return <String>{for (final row in rows) row['path']! as String};
  }

  /// 批量插入；已存在路径跳过并返回跳过数。
  Future<int> insertAll(List<Asset> assets) async {
    if (assets.isEmpty) return 0;
    var inserted = 0;
    await _db.transaction((tx) async {
      for (final asset in assets) {
        final id = await tx.insert(
          'INSERT OR IGNORE INTO assets (project_id, path, original_name, alias, note, tags, type, role, '
          'size, modified_at, added_at, width, height, duration_ms, thumb_path, is_missing, is_deleted, deleted_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          <Object?>[
            asset.projectId,
            asset.path,
            asset.originalName,
            asset.alias,
            asset.note,
            asset.tags,
            asset.type.value,
            asset.role.value,
            asset.size,
            asset.modifiedAt,
            asset.addedAt,
            asset.width,
            asset.height,
            asset.durationMs,
            asset.thumbPath,
            asset.isMissing ? 1 : 0,
            asset.isDeleted ? 1 : 0,
            asset.deletedAt,
          ],
        );
        if (id > 0) inserted++;
      }
    });
    return inserted;
  }

  Future<void> updateMetadata({
    required int id,
    String? alias,
    String? note,
    String? tags,
  }) async {
    await _db.update(
      'UPDATE assets SET alias = ?, note = ?, tags = ? WHERE id = ?',
      <Object?>[alias, note, tags, id],
    );
  }

  Future<void> setRole({required List<int> ids, required AssetRole role}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update('UPDATE assets SET role = ? WHERE id IN ($placeholders)', <Object?>[role.value, ...ids]);
  }

  Future<void> setProject({required List<int> ids, required int? projectId}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update('UPDATE assets SET project_id = ? WHERE id IN ($placeholders)', <Object?>[projectId, ...ids]);
  }

  /// 批量追加标签（去重）。
  Future<void> addTags({required List<int> ids, required String tags}) async {
    if (ids.isEmpty) return;
    final normalized = Asset.normalizeTags(tags);
    if (normalized.isEmpty) return;
    await _db.transaction((tx) async {
      for (final id in ids) {
        final rows = await tx.query('SELECT tags FROM assets WHERE id = ?', arguments: <Object?>[id]);
        if (rows.isEmpty) continue;
        final current = rows.first['tags'] as String? ?? '';
        final merged = Asset.normalizeTags(<String>[
          if (current.isNotEmpty) current,
          normalized,
        ].join(','));
        await tx.update('UPDATE assets SET tags = ? WHERE id = ?', <Object?>[merged, id]);
      }
    });
  }

  Future<void> moveToTrash({required List<int> ids, required int now}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update(
      'UPDATE assets SET is_deleted = 1, deleted_at = ? WHERE id IN ($placeholders)',
      <Object?>[now, ...ids],
    );
  }

  Future<void> restore({required List<int> ids}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update(
      'UPDATE assets SET is_deleted = 0, deleted_at = NULL WHERE id IN ($placeholders)',
      ids,
    );
  }

  /// 彻底移除元数据行（不触碰源文件）。
  Future<void> deleteForever({required List<int> ids}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.delete('DELETE FROM assets WHERE id IN ($placeholders)', ids);
  }

  /// 标记丢失 / 恢复。
  Future<void> setMissing({required List<int> ids, required bool missing}) async {
    if (ids.isEmpty) return;
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update('UPDATE assets SET is_missing = ? WHERE id IN ($placeholders)', <Object?>[missing ? 1 : 0, ...ids]);
  }

  /// 更新文件属性（大小、修改时间、缩略图）。
  Future<void> updateFileState({
    required int id,
    required int size,
    required int modifiedAt,
    String? thumbPath,
    bool? isMissing,
  }) async {
    await _db.update(
      'UPDATE assets SET size = ?, modified_at = ?, thumb_path = COALESCE(?, thumb_path), '
      'is_missing = COALESCE(?, is_missing) WHERE id = ?',
      <Object?>[size, modifiedAt, thumbPath, isMissing == null ? null : (isMissing ? 1 : 0), id],
    );
  }

  Future<void> setThumbnail({required int id, required String? thumbPath}) async {
    await _db.update('UPDATE assets SET thumb_path = ? WHERE id = ?', <Object?>[thumbPath, id]);
  }

  /// 标记某个路径及其子路径下的资产为丢失（文件或目录被删除 / 移走）。
  Future<int> markMissingUnderPath(String path) async {
    final backslash = '$path\\';
    final slash = '$path/';
    return _db.update(
      'UPDATE assets SET is_missing = 1 WHERE is_deleted = 0 AND ('
      'path = ? OR substr(path, 1, length(?)) = ? OR substr(path, 1, length(?)) = ?)',
      <Object?>[path, backslash, backslash, slash, slash],
    );
  }

  /// 清空回收站（只删元数据行，不触碰源文件）。
  Future<int> purgeTrash() async => _db.delete('DELETE FROM assets WHERE is_deleted = 1', <Object?>[]);

  /// 未归类数量。
  Future<int> countUncategorized() async {
    final rows = await _db.query(
      'SELECT COUNT(*) AS c FROM assets WHERE project_id IS NULL AND is_deleted = 0',
    );
    return rows.first['c'] as int? ?? 0;
  }

  /// 全部资产数量（不含回收站）。
  Future<int> countActive() async {
    final rows = await _db.query('SELECT COUNT(*) AS c FROM assets WHERE is_deleted = 0');
    return rows.first['c'] as int? ?? 0;
  }

  /// 回收站资产数量。
  Future<int> countTrashed() async {
    final rows = await _db.query('SELECT COUNT(*) AS c FROM assets WHERE is_deleted = 1');
    return rows.first['c'] as int? ?? 0;
  }
}
