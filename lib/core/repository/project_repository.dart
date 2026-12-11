import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/project.dart';

/// 项目仓储。
class ProjectRepository {
  ProjectRepository(this._db);

  final DatabaseConnection _db;

  static const String _select = '''
SELECT p.*,
  (SELECT COUNT(*) FROM assets a WHERE a.project_id = p.id AND a.is_deleted = 0) AS asset_count
FROM projects p''';

  /// 全部未删除项目（置顶优先，其次排序值，再按名称）。
  Future<List<Project>> listActive() async {
    final rows = await _db.query(
      '$_select WHERE p.is_deleted = 0 '
      'ORDER BY p.is_pinned DESC, p.sort_order ASC, p.name COLLATE NOCASE ASC',
    );
    return [for (final row in rows) Project.fromRow(row, assetCount: row['asset_count'] as int? ?? 0)];
  }

  /// 回收站中的项目。
  Future<List<Project>> listTrashed() async {
    final rows = await _db.query(
      '$_select WHERE p.is_deleted = 1 ORDER BY p.deleted_at DESC, p.id DESC',
    );
    return [for (final row in rows) Project.fromRow(row, assetCount: row['asset_count'] as int? ?? 0)];
  }

  Future<Project?> findById(int id) async {
    final rows = await _db.query('$_select WHERE p.id = ?', arguments: <Object?>[id]);
    if (rows.isEmpty) return null;
    final row = rows.first;
    return Project.fromRow(row, assetCount: row['asset_count'] as int? ?? 0);
  }

  /// 某个项目的全部后代 id（不含自身）。
  Future<List<int>> descendantIds(int id) async {
    final result = <int>[];
    var frontier = <int>[id];
    while (frontier.isNotEmpty) {
      final placeholders = List<String>.filled(frontier.length, '?').join(',');
      final rows = await _db.query(
        'SELECT id FROM projects WHERE parent_id IN ($placeholders) AND is_deleted = 0',
        arguments: frontier,
      );
      final next = <int>[for (final row in rows) row['id']! as int];
      result.addAll(next);
      frontier = next;
    }
    return result;
  }

  /// 项目深度（根为 0）。
  Future<int> depthOf(int id) async {
    var depth = 0;
    var current = await findById(id);
    while (current != null && current.parentId != null) {
      depth++;
      current = await findById(current.parentId!);
      if (depth > 64) break; // 防环保护
    }
    return depth;
  }

  /// 判断 [candidateId] 是否为 [ancestorId] 的后代（含自身）。
  Future<bool> isSelfOrDescendant({required int ancestorId, required int candidateId}) async {
    if (ancestorId == candidateId) return true;
    final descendants = await descendantIds(ancestorId);
    return descendants.contains(candidateId);
  }

  Future<int> create({
    required String name,
    int? parentId,
    String? description,
    String? folderPath,
    required int now,
  }) async {
    return _db.insert(
      'INSERT INTO projects (parent_id, name, description, folder_path, is_favorite, is_pinned, '
      'is_deleted, sort_order, created_at, updated_at) VALUES (?, ?, ?, ?, 0, 0, 0, 0, ?, ?)',
      <Object?>[parentId, name, description, folderPath, now, now],
    );
  }

  Future<void> rename({required int id, required String name, required int now}) async {
    await _db.update('UPDATE projects SET name = ?, updated_at = ? WHERE id = ?', <Object?>[name, now, id]);
  }

  Future<void> updateDescription({required int id, required String? description, required int now}) async {
    await _db.update('UPDATE projects SET description = ?, updated_at = ? WHERE id = ?', <Object?>[
      description,
      now,
      id,
    ]);
  }

  Future<void> setFolder({required int id, required String? folderPath, required int now}) async {
    await _db.update('UPDATE projects SET folder_path = ?, updated_at = ? WHERE id = ?', <Object?>[
      folderPath,
      now,
      id,
    ]);
  }

  Future<void> setCover({required int id, required int? assetId, required int now}) async {
    await _db.update('UPDATE projects SET cover_asset_id = ?, updated_at = ? WHERE id = ?', <Object?>[
      assetId,
      now,
      id,
    ]);
  }

  Future<void> setFavorite({required int id, required bool value, required int now}) async {
    await _db.update('UPDATE projects SET is_favorite = ?, updated_at = ? WHERE id = ?', <Object?>[
      value ? 1 : 0,
      now,
      id,
    ]);
  }

  Future<void> setPinned({required int id, required bool value, required int now}) async {
    await _db.update('UPDATE projects SET is_pinned = ?, updated_at = ? WHERE id = ?', <Object?>[
      value ? 1 : 0,
      now,
      id,
    ]);
  }

  /// 移动项目；调用方需先用 [isSelfOrDescendant] 排除环。
  Future<void> move({required int id, required int? newParentId, required int now}) async {
    await _db.update('UPDATE projects SET parent_id = ?, updated_at = ? WHERE id = ?', <Object?>[
      newParentId,
      now,
      id,
    ]);
  }

  /// 软删除项目及其全部后代。
  Future<void> moveToTrash({required int id, required int now}) async {
    final ids = <int>[id, ...await descendantIds(id)];
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update(
      'UPDATE projects SET is_deleted = 1, deleted_at = ?, updated_at = ? WHERE id IN ($placeholders)',
      <Object?>[now, now, ...ids],
    );
  }

  Future<void> restore({required int id, required int now}) async {
    await _db.update(
      'UPDATE projects SET is_deleted = 0, deleted_at = NULL, updated_at = ? WHERE id = ?',
      <Object?>[now, id],
    );
  }

  /// 彻底移除项目元数据（递归删除子树）。
  Future<void> deleteForever(int id) async {
    final ids = <int>[id];
    var frontier = <int>[id];
    while (frontier.isNotEmpty) {
      final placeholders = List<String>.filled(frontier.length, '?').join(',');
      final rows = await _db.query(
        'SELECT id FROM projects WHERE parent_id IN ($placeholders)',
        arguments: frontier,
      );
      final next = <int>[for (final row in rows) row['id']! as int];
      ids.addAll(next);
      frontier = next;
    }
    final placeholders = List<String>.filled(ids.length, '?').join(',');
    await _db.update('UPDATE assets SET project_id = NULL WHERE project_id IN ($placeholders)', ids);
    await _db.delete('DELETE FROM projects WHERE id IN ($placeholders)', ids);
  }

  /// 清空回收站中的全部项目。
  Future<void> purgeTrash() async {
    final trashed = await listTrashed();
    for (final project in trashed) {
      await deleteForever(project.id);
    }
  }

  /// 收藏的项目。
  Future<List<Project>> listFavorites() async {
    final rows = await _db.query(
      '$_select WHERE p.is_deleted = 0 AND p.is_favorite = 1 '
      'ORDER BY p.is_pinned DESC, p.name COLLATE NOCASE ASC',
    );
    return [for (final row in rows) Project.fromRow(row, assetCount: row['asset_count'] as int? ?? 0)];
  }

  /// 所有绑定了文件夹的项目。
  Future<List<Project>> listBound() async {
    final rows = await _db.query(
      '$_select WHERE p.is_deleted = 0 AND p.folder_path IS NOT NULL AND p.folder_path <> \'\'',
    );
    return [for (final row in rows) Project.fromRow(row, assetCount: row['asset_count'] as int? ?? 0)];
  }
}
