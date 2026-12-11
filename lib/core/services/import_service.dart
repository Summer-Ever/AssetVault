import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/services/file_scanner.dart';
import 'package:assetvault_m4/core/services/media_probe.dart';

/// 导入结果。
class ImportResult {
  const ImportResult({required this.imported, required this.skipped, this.error});

  final int imported;
  final int skipped;
  final Object? error;

  bool get isSuccess => error == null;
}

/// 导入服务：把磁盘文件登记为资产。
class ImportService {
  ImportService({required this.paths, required this.scanner});

  final LibraryPaths paths;
  final FileScanner scanner;

  /// 导入一批路径（文件或目录）。
  Future<ImportResult> importPaths({
    required List<String> paths,
    required int now,
    required Future<Set<String>> Function() existingPaths,
    required Future<int> Function(List<Asset> assets) insert,
    int? projectId,
    AssetRole role = AssetRole.uncategorized,
    ImportMode mode = ImportMode.reference,
    void Function(int count)? onProgress,
  }) async {
    try {
      final known = await existingPaths();
      final batch = <Asset>[];
      var skipped = 0;
      var seen = 0;

      for (final raw in paths) {
        final path = p.normalize(raw);
        final dir = Directory(path);
        final isDirectory = dir.existsSync();

        if (isDirectory) {
          await for (final candidate in scanner.scan(path)) {
            seen++;
            final target = await _applyMode(candidate.path, mode);
            if (known.contains(target)) {
              skipped++;
              continue;
            }
            known.add(target);
            batch.add(await _build(candidate, target, now, projectId, role));
            onProgress?.call(seen);
          }
        } else {
          final file = File(path);
          if (!file.existsSync()) continue;
          seen++;
          final target = await _applyMode(path, mode);
          if (known.contains(target)) {
            skipped++;
            continue;
          }
          known.add(target);
          final stat = await File(target).stat();
          batch.add(
            await _build(ScanCandidate(path: path, stat: stat), target, now, projectId, role),
          );
          onProgress?.call(seen);
        }
      }

      final imported = batch.isEmpty ? 0 : await insert(batch);
      return ImportResult(imported: imported, skipped: skipped);
    } on Object catch (error) {
      return ImportResult(imported: 0, skipped: 0, error: error);
    }
  }

  Future<String> _applyMode(String path, ImportMode mode) async {
    if (mode == ImportMode.reference) return p.normalize(path);
    final name = p.basename(path);
    final importsDir = Directory(paths.importsDir);
    if (!importsDir.existsSync()) await importsDir.create(recursive: true);

    var target = p.join(paths.importsDir, name);
    var counter = 1;
    while (File(target).existsSync()) {
      final base = p.basenameWithoutExtension(name);
      final ext = p.extension(name);
      target = p.join(paths.importsDir, '$base ($counter)$ext');
      counter++;
    }
    await File(path).copy(target);
    return p.normalize(target);
  }

  Future<Asset> _build(
    ScanCandidate candidate,
    String targetPath,
    int now,
    int? projectId,
    AssetRole role,
  ) async {
    final probe = await MediaProber.probeFile(targetPath);
    return buildAssetFromCandidate(
      candidate: candidate,
      now: now,
      projectId: projectId,
      role: role,
      width: probe.width,
      height: probe.height,
      durationMs: probe.durationMs,
    ).copyWith(path: targetPath);
  }
}
