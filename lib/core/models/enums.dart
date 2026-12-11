import 'package:flutter/widgets.dart';
import 'package:forui_lucide/forui_lucide.dart';

/// 资产类型。
enum AssetType {
  video(0),
  image(1),
  audio(2),
  document(3),
  other(4);

  const AssetType(this.value);

  final int value;

  static AssetType fromValue(int value) =>
      AssetType.values.firstWhere((e) => e.value == value, orElse: () => AssetType.other);

  static const Map<String, AssetType> _extensionMap = <String, AssetType>{
    // 视频
    'mp4': AssetType.video,
    'mov': AssetType.video,
    'mkv': AssetType.video,
    'avi': AssetType.video,
    'wmv': AssetType.video,
    'flv': AssetType.video,
    'webm': AssetType.video,
    'm4v': AssetType.video,
    'mpg': AssetType.video,
    'mpeg': AssetType.video,
    // 图片
    'png': AssetType.image,
    'jpg': AssetType.image,
    'jpeg': AssetType.image,
    'gif': AssetType.image,
    'bmp': AssetType.image,
    'webp': AssetType.image,
    'tif': AssetType.image,
    'tiff': AssetType.image,
    'svg': AssetType.image,
    'ico': AssetType.image,
    'heic': AssetType.image,
    'avif': AssetType.image,
    // 音频
    'mp3': AssetType.audio,
    'wav': AssetType.audio,
    'flac': AssetType.audio,
    'aac': AssetType.audio,
    'ogg': AssetType.audio,
    'm4a': AssetType.audio,
    'wma': AssetType.audio,
    'opus': AssetType.audio,
    // 文档
    'pdf': AssetType.document,
    'doc': AssetType.document,
    'docx': AssetType.document,
    'xls': AssetType.document,
    'xlsx': AssetType.document,
    'ppt': AssetType.document,
    'pptx': AssetType.document,
    'txt': AssetType.document,
    'md': AssetType.document,
    'rtf': AssetType.document,
    'csv': AssetType.document,
    'json': AssetType.document,
    'xml': AssetType.document,
    'yaml': AssetType.document,
    'yml': AssetType.document,
    'epub': AssetType.document,
  };

  /// 按扩展名（不含点，大小写不敏感）判定类型；无扩展名 → [AssetType.other]。
  static AssetType fromExtension(String extension) {
    final normalized = extension.trim().toLowerCase();
    if (normalized.isEmpty) return AssetType.other;
    return _extensionMap[normalized] ?? AssetType.other;
  }

  /// 由完整路径判定类型。
  static AssetType fromPath(String path) {
    final dot = path.lastIndexOf('.');
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    if (dot <= slash + 1 || dot == path.length - 1) return AssetType.other;
    return fromExtension(path.substring(dot + 1));
  }
}

/// 资产角色。
enum AssetRole {
  material(0),
  output(1),
  reference(2),
  uncategorized(3);

  const AssetRole(this.value);

  final int value;

  static AssetRole fromValue(int value) =>
      AssetRole.values.firstWhere((e) => e.value == value, orElse: () => AssetRole.uncategorized);
}

/// 智能视图（不属于任何项目的固定筛选）。
enum SmartView {
  all,
  uncategorized,
  recent,
  favorites,
  trash;

  String get storageKey => name;
}

/// 排序字段。
enum SortField {
  fileName,
  size,
  modifiedAt,
  addedAt;

  String get storageKey => name;
}

/// 视图模式。
enum ViewMode {
  grid,
  list;

  static ViewMode fromName(String? name) => name == ViewMode.list.name ? ViewMode.list : ViewMode.grid;

  String get storageKey => name;
}

/// 导入策略。
enum ImportMode {
  /// 默认：就地引用，目录只存元数据。
  reference,

  /// 可选：复制文件到库内再引用副本。
  copy,
}

/// 列表加载状态（三态）。
enum LoadState { idle, loading, ready, error }

/// 图标映射：按资产类型给出 Lucide 图标。
@immutable
class AssetTypeIcon {
  const AssetTypeIcon(this.type);

  final AssetType type;

  IconData get icon => switch (type) {
    AssetType.video => FLucideIcons.film,
    AssetType.image => FLucideIcons.image,
    AssetType.audio => FLucideIcons.music,
    AssetType.document => FLucideIcons.fileText,
    AssetType.other => FLucideIcons.file,
  };
}
