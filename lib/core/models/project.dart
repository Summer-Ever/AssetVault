import 'package:flutter/foundation.dart';

/// 项目模型。
@immutable
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
    this.parentId,
    this.description,
    this.coverAssetId,
    this.folderPath,
    this.isFavorite = false,
    this.isPinned = false,
    this.isDeleted = false,
    this.deletedAt,
    this.sortOrder = 0,
    this.assetCount = 0,
  });

  final int id;
  final int? parentId;
  final String name;
  final String? description;
  final int? coverAssetId;
  final String? folderPath;
  final bool isFavorite;
  final bool isPinned;
  final bool isDeleted;
  final int? deletedAt;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;

  /// 资产计数（不含回收站），由仓储聚合后回填。
  final int assetCount;

  Project copyWith({
    int? id,
    int? Function()? parentId,
    String? name,
    String? Function()? description,
    int? Function()? coverAssetId,
    String? Function()? folderPath,
    bool? isFavorite,
    bool? isPinned,
    bool? isDeleted,
    int? Function()? deletedAt,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
    int? assetCount,
  }) => Project(
    id: id ?? this.id,
    parentId: parentId != null ? parentId() : this.parentId,
    name: name ?? this.name,
    description: description != null ? description() : this.description,
    coverAssetId: coverAssetId != null ? coverAssetId() : this.coverAssetId,
    folderPath: folderPath != null ? folderPath() : this.folderPath,
    isFavorite: isFavorite ?? this.isFavorite,
    isPinned: isPinned ?? this.isPinned,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    assetCount: assetCount ?? this.assetCount,
  );

  Map<String, Object?> toRow() => <String, Object?>{
    'id': id,
    'parent_id': parentId,
    'name': name,
    'description': description,
    'cover_asset_id': coverAssetId,
    'folder_path': folderPath,
    'is_favorite': isFavorite ? 1 : 0,
    'is_pinned': isPinned ? 1 : 0,
    'is_deleted': isDeleted ? 1 : 0,
    'deleted_at': deletedAt,
    'sort_order': sortOrder,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  static Project fromRow(Map<String, Object?> row, {int assetCount = 0}) => Project(
    id: row['id']! as int,
    parentId: row['parent_id'] as int?,
    name: row['name']! as String,
    description: row['description'] as String?,
    coverAssetId: row['cover_asset_id'] as int?,
    folderPath: row['folder_path'] as String?,
    isFavorite: (row['is_favorite'] as int? ?? 0) != 0,
    isPinned: (row['is_pinned'] as int? ?? 0) != 0,
    isDeleted: (row['is_deleted'] as int? ?? 0) != 0,
    deletedAt: row['deleted_at'] as int?,
    sortOrder: row['sort_order'] as int? ?? 0,
    createdAt: row['created_at']! as int,
    updatedAt: row['updated_at']! as int,
    assetCount: assetCount,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Project &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          parentId == other.parentId &&
          name == other.name &&
          description == other.description &&
          coverAssetId == other.coverAssetId &&
          folderPath == other.folderPath &&
          isFavorite == other.isFavorite &&
          isPinned == other.isPinned &&
          isDeleted == other.isDeleted &&
          deletedAt == other.deletedAt &&
          sortOrder == other.sortOrder &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    parentId,
    name,
    description,
    coverAssetId,
    folderPath,
    isFavorite,
    isPinned,
    isDeleted,
    deletedAt,
    sortOrder,
    createdAt,
    updatedAt,
  );
}

/// 项目树节点（带层级与子节点）。
@immutable
class ProjectNode {
  const ProjectNode({required this.project, required this.depth, required this.children});

  final Project project;
  final int depth;
  final List<ProjectNode> children;

  bool get hasChildren => children.isNotEmpty;
}
