import 'package:flutter/foundation.dart';

import 'package:assetvault_m4/core/models/enums.dart';

/// 资产模型。
@immutable
class Asset {
  const Asset({
    required this.id,
    required this.path,
    required this.originalName,
    required this.type,
    required this.role,
    required this.size,
    required this.modifiedAt,
    required this.addedAt,
    this.projectId,
    this.alias,
    this.note,
    this.tags = '',
    this.width,
    this.height,
    this.durationMs,
    this.thumbPath,
    this.isMissing = false,
    this.isDeleted = false,
    this.deletedAt,
  });

  final int id;
  final int? projectId;
  final String path;
  final String originalName;
  final String? alias;
  final String? note;
  final String tags;
  final AssetType type;
  final AssetRole role;
  final int size;
  final int modifiedAt;
  final int addedAt;
  final int? width;
  final int? height;
  final int? durationMs;
  final String? thumbPath;
  final bool isMissing;
  final bool isDeleted;
  final int? deletedAt;

  /// 展示名：优先别名，回退原文件名。
  String get displayName => (alias != null && alias!.trim().isNotEmpty) ? alias!.trim() : originalName;

  /// 扩展名（不含点，小写）。
  String get extension {
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    if (dot <= slash + 1 || dot == path.length - 1) return '';
    return path.substring(dot + 1).toLowerCase();
  }

  /// 标签列表（去空白、去重）。
  List<String> get tagList => normalizeTagList(tags.split(','));

  bool get hasDimensions => width != null && height != null;

  /// 规范化标签串：去空白、去重、逗号分隔。
  static String normalizeTags(String raw) => normalizeTagList(raw.split(',')).join(',');

  /// 规范化标签列表：去空白、去重、保持先后顺序。
  static List<String> normalizeTagList(Iterable<String> raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final part in raw) {
      final tag = part.trim();
      if (tag.isEmpty) continue;
      if (seen.add(tag)) result.add(tag);
    }
    return List<String>.unmodifiable(result);
  }

  /// 在已有标签后追加新标签（去重）。
  static List<String> mergeTags(Iterable<String> current, Iterable<String> added) =>
      normalizeTagList(<String>[...current, ...added]);

  Asset copyWith({
    int? id,
    int? Function()? projectId,
    String? path,
    String? originalName,
    String? Function()? alias,
    String? Function()? note,
    String? tags,
    AssetType? type,
    AssetRole? role,
    int? size,
    int? modifiedAt,
    int? addedAt,
    int? Function()? width,
    int? Function()? height,
    int? Function()? durationMs,
    String? Function()? thumbPath,
    bool? isMissing,
    bool? isDeleted,
    int? Function()? deletedAt,
  }) => Asset(
    id: id ?? this.id,
    projectId: projectId != null ? projectId() : this.projectId,
    path: path ?? this.path,
    originalName: originalName ?? this.originalName,
    alias: alias != null ? alias() : this.alias,
    note: note != null ? note() : this.note,
    tags: tags ?? this.tags,
    type: type ?? this.type,
    role: role ?? this.role,
    size: size ?? this.size,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    addedAt: addedAt ?? this.addedAt,
    width: width != null ? width() : this.width,
    height: height != null ? height() : this.height,
    durationMs: durationMs != null ? durationMs() : this.durationMs,
    thumbPath: thumbPath != null ? thumbPath() : this.thumbPath,
    isMissing: isMissing ?? this.isMissing,
    isDeleted: isDeleted ?? this.isDeleted,
    deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
  );

  Map<String, Object?> toRow() => <String, Object?>{
    'id': id,
    'project_id': projectId,
    'path': path,
    'original_name': originalName,
    'alias': alias,
    'note': note,
    'tags': tags,
    'type': type.value,
    'role': role.value,
    'size': size,
    'modified_at': modifiedAt,
    'added_at': addedAt,
    'width': width,
    'height': height,
    'duration_ms': durationMs,
    'thumb_path': thumbPath,
    'is_missing': isMissing ? 1 : 0,
    'is_deleted': isDeleted ? 1 : 0,
    'deleted_at': deletedAt,
  };

  static Asset fromRow(Map<String, Object?> row) => Asset(
    id: row['id']! as int,
    projectId: row['project_id'] as int?,
    path: row['path']! as String,
    originalName: row['original_name']! as String,
    alias: row['alias'] as String?,
    note: row['note'] as String?,
    tags: row['tags'] as String? ?? '',
    type: AssetType.fromValue(row['type']! as int),
    role: AssetRole.fromValue(row['role']! as int),
    size: row['size']! as int,
    modifiedAt: row['modified_at']! as int,
    addedAt: row['added_at']! as int,
    width: row['width'] as int?,
    height: row['height'] as int?,
    durationMs: row['duration_ms'] as int?,
    thumbPath: row['thumb_path'] as String?,
    isMissing: (row['is_missing'] as int? ?? 0) != 0,
    isDeleted: (row['is_deleted'] as int? ?? 0) != 0,
    deletedAt: row['deleted_at'] as int?,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Asset &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          projectId == other.projectId &&
          path == other.path &&
          originalName == other.originalName &&
          alias == other.alias &&
          note == other.note &&
          tags == other.tags &&
          type == other.type &&
          role == other.role &&
          size == other.size &&
          modifiedAt == other.modifiedAt &&
          addedAt == other.addedAt &&
          width == other.width &&
          height == other.height &&
          durationMs == other.durationMs &&
          thumbPath == other.thumbPath &&
          isMissing == other.isMissing &&
          isDeleted == other.isDeleted &&
          deletedAt == other.deletedAt;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    path,
    originalName,
    alias,
    note,
    tags,
    type,
    role,
    size,
    modifiedAt,
    addedAt,
    width,
    height,
    durationMs,
    thumbPath,
    isMissing,
    isDeleted,
    deletedAt,
  );
}
