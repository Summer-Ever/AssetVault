import 'dart:io';
import 'dart:typed_data';

/// 媒体探测结果（尽力而为）。
class MediaProbe {
  const MediaProbe({this.width, this.height, this.durationMs});

  final int? width;
  final int? height;
  final int? durationMs;

  bool get isEmpty => width == null && height == null && durationMs == null;

  static const MediaProbe empty = MediaProbe();
}

/// 纯 Dart 的媒体头信息探测。
///
/// 不引入任何原生依赖；解析失败时静默返回空结果，由 UI 显示「未知」。
abstract final class MediaProber {
  /// 需要读取的文件头字节数。
  static const int headerBytes = 256 * 1024;

  static Future<MediaProbe> probeFile(String path) async {
    final file = File(path);
    if (!file.existsSync()) return MediaProbe.empty;
    try {
      final length = await file.length();
      final toRead = length < headerBytes ? length : headerBytes;
      final handle = await file.open();
      try {
        final bytes = await handle.read(toRead);
        return probeBytes(bytes);
      } finally {
        await handle.close();
      }
    } on Object {
      return MediaProbe.empty;
    }
  }

  /// 从字节头解析尺寸 / 时长。
  static MediaProbe probeBytes(Uint8List bytes) {
    final png = _probePng(bytes);
    if (png != null) return png;
    final gif = _probeGif(bytes);
    if (gif != null) return gif;
    final bmp = _probeBmp(bytes);
    if (bmp != null) return bmp;
    final jpeg = _probeJpeg(bytes);
    if (jpeg != null) return jpeg;
    final webp = _probeWebp(bytes);
    if (webp != null) return webp;
    final mp4 = _probeMp4(bytes);
    if (mp4 != null) return mp4;
    return MediaProbe.empty;
  }

  static MediaProbe? _probePng(Uint8List b) {
    if (b.length < 24) return null;
    if (b[0] != 0x89 || b[1] != 0x50 || b[2] != 0x4E || b[3] != 0x47) return null;
    final width = _readUint32BE(b, 16);
    final height = _readUint32BE(b, 20);
    if (width <= 0 || height <= 0) return null;
    return MediaProbe(width: width, height: height);
  }

  static MediaProbe? _probeGif(Uint8List b) {
    if (b.length < 10) return null;
    if (b[0] != 0x47 || b[1] != 0x49 || b[2] != 0x46) return null;
    final width = b[6] | (b[7] << 8);
    final height = b[8] | (b[9] << 8);
    if (width <= 0 || height <= 0) return null;
    return MediaProbe(width: width, height: height);
  }

  static MediaProbe? _probeBmp(Uint8List b) {
    if (b.length < 26) return null;
    if (b[0] != 0x42 || b[1] != 0x4D) return null;
    final width = _readInt32LE(b, 18);
    final height = _readInt32LE(b, 22).abs();
    if (width <= 0 || height <= 0) return null;
    return MediaProbe(width: width, height: height);
  }

  static MediaProbe? _probeJpeg(Uint8List b) {
    if (b.length < 4 || b[0] != 0xFF || b[1] != 0xD8) return null;
    var i = 2;
    while (i + 9 < b.length) {
      if (b[i] != 0xFF) {
        i++;
        continue;
      }
      final marker = b[i + 1];
      // SOF0–SOF15（排除 DHT/JPG/DAC）
      if (marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC) {
        final height = (b[i + 5] << 8) | b[i + 6];
        final width = (b[i + 7] << 8) | b[i + 8];
        if (width > 0 && height > 0) return MediaProbe(width: width, height: height);
        return null;
      }
      if (i + 3 >= b.length) return null;
      final segmentLength = (b[i + 2] << 8) | b[i + 3];
      if (segmentLength < 2) return null;
      i += 2 + segmentLength;
    }
    return null;
  }

  static MediaProbe? _probeWebp(Uint8List b) {
    if (b.length < 30) return null;
    if (b[0] != 0x52 || b[1] != 0x49 || b[2] != 0x46 || b[3] != 0x46) return null;
    if (b[8] != 0x57 || b[9] != 0x45 || b[10] != 0x42 || b[11] != 0x50) return null;
    final chunk = String.fromCharCodes(b.sublist(12, 16));
    switch (chunk) {
      case 'VP8 ':
        final width = ((b[26] | (b[27] << 8)) & 0x3FFF);
        final height = ((b[28] | (b[29] << 8)) & 0x3FFF);
        if (width > 0 && height > 0) return MediaProbe(width: width, height: height);
      case 'VP8L':
        final bits = b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24);
        final width = (bits & 0x3FFF) + 1;
        final height = ((bits >> 14) & 0x3FFF) + 1;
        if (width > 0 && height > 0) return MediaProbe(width: width, height: height);
      case 'VP8X':
        final width = 1 + (b[24] | (b[25] << 8) | (b[26] << 16));
        final height = 1 + (b[27] | (b[28] << 8) | (b[29] << 16));
        if (width > 0 && height > 0) return MediaProbe(width: width, height: height);
    }
    return null;
  }

  /// MP4/MOV：解析 `mvhd` 拿到时长；`tkhd` 拿到宽高。
  static MediaProbe? _probeMp4(Uint8List b) {
    if (b.length < 16) return null;
    if (b[4] != 0x66 || b[5] != 0x74 || b[6] != 0x79 || b[7] != 0x70) return null;

    final mvhd = _findAtom(b, 'mvhd', 0, b.length);
    if (mvhd == null) return null;
    final offset = mvhd.$1;
    if (offset + 4 > b.length) return null;

    final version = b[offset];
    int timescale;
    int duration;
    if (version == 0) {
      if (offset + 20 > b.length) return null;
      timescale = _readUint32BE(b, offset + 12);
      duration = _readUint32BE(b, offset + 16);
    } else {
      if (offset + 32 > b.length) return null;
      timescale = _readUint32BE(b, offset + 20);
      duration = _readUint64BE(b, offset + 24);
    }
    if (timescale <= 0 || duration <= 0) return null;

    int? width;
    int? height;
    final tkhd = _findAtom(b, 'tkhd', 0, b.length);
    if (tkhd != null && tkhd.$1 + 4 <= b.length) {
      final tOffset = tkhd.$1;
      final dimensionOffset = b[tOffset] == 0 ? tOffset + 76 : tOffset + 88;
      if (dimensionOffset + 8 <= b.length) {
        width = _readUint32BE(b, dimensionOffset) >> 16;
        height = _readUint32BE(b, dimensionOffset + 4) >> 16;
        if (width <= 0 || height <= 0) {
          width = null;
          height = null;
        }
      }
    }

    return MediaProbe(
      width: width,
      height: height,
      durationMs: (duration * 1000) ~/ timescale,
    );
  }

  /// 可以继续下钻的容器原子。
  static const Set<String> _containers = <String>{
    'moov',
    'trak',
    'mdia',
    'minf',
    'stbl',
    'edts',
    'udta',
  };

  /// 在 [start, end) 区间内定位原子，返回 (payload 起始偏移, payload 长度)。
  static (int, int)? _findAtom(Uint8List b, String type, int start, int end) {
    var offset = start;
    while (offset + 8 <= end) {
      var size = _readUint32BE(b, offset);
      final atomType = String.fromCharCodes(b.sublist(offset + 4, offset + 8));
      var headerSize = 8;
      if (size == 1) {
        if (offset + 16 > end) return null;
        size = _readUint64BE(b, offset + 8);
        headerSize = 16;
      } else if (size == 0) {
        size = end - offset;
      }
      if (size < headerSize) return null;
      final atomEnd = offset + size > end ? end : offset + size;
      if (atomType == type) return (offset + headerSize, atomEnd - offset - headerSize);
      if (_containers.contains(atomType)) {
        final nested = _findAtom(b, type, offset + headerSize, atomEnd);
        if (nested != null) return nested;
      }
      offset += size;
    }
    return null;
  }

  static int _readUint32BE(Uint8List b, int offset) =>
      (b[offset] << 24) | (b[offset + 1] << 16) | (b[offset + 2] << 8) | b[offset + 3];

  static int _readUint64BE(Uint8List b, int offset) =>
      (_readUint32BE(b, offset) << 32) | _readUint32BE(b, offset + 4);

  static int _readInt32LE(Uint8List b, int offset) =>
      b[offset] | (b[offset + 1] << 8) | (b[offset + 2] << 16) | (b[offset + 3] << 24);
}
