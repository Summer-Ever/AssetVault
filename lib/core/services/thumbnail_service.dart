import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:path/path.dart' as p;

import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';

/// 缩略图结果。
class ThumbnailResult {
  const ThumbnailResult({this.file, this.width, this.height});

  final File? file;
  final int? width;
  final int? height;

  bool get hasImage => file != null;
}

/// 缩略图服务：磁盘缓存 + 尺寸上限。
///
/// - 图片：解码后缩放到 [BaseTokens.thumbnailMaxEdge] 以内，写 PNG 缓存。
/// - 视频 / 音频 / 文档 / 其他：无缩略图，由 UI 使用类型占位。
abstract class ThumbnailService {
  /// 读取或生成缩略图。
  Future<ThumbnailResult> resolve({required int assetId, required String path, required AssetType type});

  /// 清除全部缓存。
  Future<void> clear();
}

/// 磁盘实现。
class DiskThumbnailService implements ThumbnailService {
  DiskThumbnailService(this.cacheDir);

  final String cacheDir;

  String _cacheFile(int assetId, int modifiedAt) {
    final bucket = (assetId % 256).toRadixString(16).padLeft(2, '0');
    return p.join(cacheDir, bucket, '${assetId}_$modifiedAt.png');
  }

  @override
  Future<ThumbnailResult> resolve({
    required int assetId,
    required String path,
    required AssetType type,
  }) async {
    if (type != AssetType.image) return const ThumbnailResult();

    final source = File(path);
    if (!source.existsSync()) return const ThumbnailResult();

    final stat = await source.stat();
    final target = File(_cacheFile(assetId, stat.modified.toUtc().millisecondsSinceEpoch));
    if (target.existsSync()) {
      return ThumbnailResult(file: target);
    }

    try {
      final bytes = await source.readAsBytes();
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      final sourceWidth = descriptor.width;
      final sourceHeight = descriptor.height;
      if (sourceWidth <= 0 || sourceHeight <= 0) {
        descriptor.dispose();
        buffer.dispose();
        return const ThumbnailResult();
      }

      final scale = _scaleFor(sourceWidth, sourceHeight);
      final width = (sourceWidth * scale).round();
      final height = (sourceHeight * scale).round();

      final codec = await descriptor.instantiateCodec(targetWidth: width, targetHeight: height);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);

      image.dispose();
      codec.dispose();
      descriptor.dispose();
      buffer.dispose();

      if (data == null) return const ThumbnailResult();
      await target.parent.create(recursive: true);
      await target.writeAsBytes(data.buffer.asUint8List(), flush: true);
      return ThumbnailResult(file: target, width: width, height: height);
    } on Object {
      return const ThumbnailResult();
    }
  }

  double _scaleFor(int width, int height) {
    final longest = width > height ? width : height;
    if (longest <= BaseTokens.thumbnailMaxEdge) return 1;
    return BaseTokens.thumbnailMaxEdge / longest;
  }

  @override
  Future<void> clear() async {
    final dir = Directory(cacheDir);
    if (dir.existsSync()) {
      await dir.delete(recursive: true);
    }
    await dir.create(recursive: true);
  }
}

/// 空的缩略图服务（测试与降级路径）。
class NullThumbnailService implements ThumbnailService {
  const NullThumbnailService();

  @override
  Future<ThumbnailResult> resolve({required int assetId, required String path, required AssetType type}) async =>
      const ThumbnailResult();

  @override
  Future<void> clear() async {}
}

/// 供 UI 使用的缩略图字节读取。
Future<Uint8List?> readThumbnailBytes(File? file) async {
  if (file == null || !file.existsSync()) return null;
  try {
    return await file.readAsBytes();
  } on Object {
    return null;
  }
}
