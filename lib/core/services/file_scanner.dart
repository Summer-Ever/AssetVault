import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';

/// 扫描结果。
class ScanCandidate {
  const ScanCandidate({required this.path, required this.stat});

  final String path;
  final FileStat stat;

  String get name => p.basename(path);
}

/// 递归文件扫描器。
class FileScanner {
  const FileScanner({this.skipDirectories = const <String>{}});

  /// 需要跳过的目录（库自身的缩略图/导入目录）。
  final Set<String> skipDirectories;

  /// 递归扫描 [root]，产出候选文件。
  Stream<ScanCandidate> scan(String root) async* {
    final normalizedSkip = <String>{for (final dir in skipDirectories) p.normalize(dir).toLowerCase()};
    final rootDir = Directory(root);
    if (!rootDir.existsSync()) return;

    await for (final entity in rootDir.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      final path = entity.path;
      if (_isInsideSkipped(path, normalizedSkip)) continue;
      final stat = await entity.stat();
      if (stat.type != FileSystemEntityType.file) continue;
      yield ScanCandidate(path: path, stat: stat);
    }
  }

  bool _isInsideSkipped(String path, Set<String> skip) {
    if (skip.isEmpty) return false;
    var dir = p.dirname(path);
    while (true) {
      if (skip.contains(p.normalize(dir).toLowerCase())) return true;
      final parent = p.dirname(dir);
      if (parent == dir) return false;
      dir = parent;
    }
  }
}

/// 由扫描候选构造资产。
Asset buildAssetFromCandidate({
  required ScanCandidate candidate,
  required int now,
  int? projectId,
  AssetRole role = AssetRole.uncategorized,
  int? width,
  int? height,
  int? durationMs,
}) {
  final name = candidate.name;
  return Asset(
    id: 0,
    projectId: projectId,
    path: candidate.path,
    originalName: name,
    type: AssetType.fromPath(name),
    role: role,
    size: candidate.stat.size,
    modifiedAt: candidate.stat.modified.toUtc().millisecondsSinceEpoch,
    addedAt: now,
    width: width,
    height: height,
    durationMs: durationMs,
  );
}
