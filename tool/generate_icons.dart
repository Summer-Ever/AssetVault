// 生成应用图标（PNG + ICO）。纯 Dart 实现，不依赖外部图片库。
//
// 已废弃：1.1.0 起图标来自设计稿，不再由本脚本生成；保留仅为说明 1.0.0 的程序化图标逻辑。
// 用法：dart run tool/generate_icons.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const int _brand = 0xFF1F4F46;
const int _glyph = 0xFFF7FBF9;

void main(List<String> args) {
  final outputDir = Directory(args.isEmpty ? 'assets/images' : args.first);
  if (!outputDir.existsSync()) outputDir.createSync(recursive: true);

  final appIcon = _renderIcon(256);
  final trayIcon = _renderIcon(64);

  File('${outputDir.path}/app_icon.png').writeAsBytesSync(_encodePng(appIcon, 256, 256));
  File('${outputDir.path}/tray_icon.png').writeAsBytesSync(_encodePng(trayIcon, 64, 64));
  File('${outputDir.path}/app_icon.ico').writeAsBytesSync(_encodeIco(_encodePng(appIcon, 256, 256), 256));

  stdout.writeln('icons written to ${outputDir.path}');
}

Uint8List _renderIcon(int size) {
  final pixels = Uint8List(size * size * 4);
  final scale = size / 256;

  _fillRoundedRect(
    pixels,
    size,
    Rect(0, 0, size.toDouble(), size.toDouble()),
    56 * scale,
    _brand,
  );

  // 三层「素材堆叠」图形。
  const barHeight = 30.0;
  const gap = 22.0;
  const widths = <double>[148, 116, 84];
  var top = (size - (barHeight * 3 + gap * 2) * scale) / 2;
  for (final width in widths) {
    final w = width * scale;
    _fillRoundedRect(
      pixels,
      size,
      Rect((size - w) / 2, top, w, barHeight * scale),
      10 * scale,
      _glyph,
    );
    top += (barHeight + gap) * scale;
  }

  return pixels;
}

class Rect {
  const Rect(this.left, this.top, this.width, this.height);

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;
}

void _fillRoundedRect(Uint8List pixels, int size, Rect rect, double radius, int color) {
  final r = radius < 0 ? 0.0 : radius;
  final alpha = (color >> 24) & 0xFF;
  final red = (color >> 16) & 0xFF;
  final green = (color >> 8) & 0xFF;
  final blue = color & 0xFF;

  final startX = rect.left.floor().clamp(0, size - 1);
  final endX = rect.right.ceil().clamp(0, size - 1);
  final startY = rect.top.floor().clamp(0, size - 1);
  final endY = rect.bottom.ceil().clamp(0, size - 1);

  const samples = 4;
  for (var y = startY; y <= endY; y++) {
    for (var x = startX; x <= endX; x++) {
      var covered = 0;
      for (var sy = 0; sy < samples; sy++) {
        for (var sx = 0; sx < samples; sx++) {
          final px = x + (sx + 0.5) / samples;
          final py = y + (sy + 0.5) / samples;
          if (_inside(px, py, rect, r)) covered++;
        }
      }
      if (covered == 0) continue;
      final coverage = covered / (samples * samples);
      final index = (y * size + x) * 4;
      final dstAlpha = pixels[index + 3] / 255;
      final outAlpha = coverage + dstAlpha * (1 - coverage);
      if (outAlpha <= 0) continue;
      pixels[index] = ((red * coverage + pixels[index] * dstAlpha * (1 - coverage)) / outAlpha).round();
      pixels[index + 1] = ((green * coverage + pixels[index + 1] * dstAlpha * (1 - coverage)) / outAlpha).round();
      pixels[index + 2] = ((blue * coverage + pixels[index + 2] * dstAlpha * (1 - coverage)) / outAlpha).round();
      pixels[index + 3] = (alpha * outAlpha).round();
    }
  }
}

bool _inside(double x, double y, Rect rect, double radius) {
  if (x < rect.left || x > rect.right || y < rect.top || y > rect.bottom) return false;
  final dx = x < rect.left + radius
      ? rect.left + radius - x
      : x > rect.right - radius
          ? x - (rect.right - radius)
          : 0.0;
  final dy = y < rect.top + radius
      ? rect.top + radius - y
      : y > rect.bottom - radius
          ? y - (rect.bottom - radius)
          : 0.0;
  return dx * dx + dy * dy <= radius * radius;
}

Uint8List _encodePng(Uint8List pixels, int width, int height) {
  final raw = BytesBuilder();
  for (var y = 0; y < height; y++) {
    raw.addByte(0);
    raw.add(pixels.sublist(y * width * 4, (y + 1) * width * 4));
  }
  final compressed = ZLibCodec(level: 9).encode(raw.toBytes());

  final out = BytesBuilder()
    ..add(const <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  out.add(_chunk('IHDR', <int>[
    ..._u32(width),
    ..._u32(height),
    8,
    6,
    0,
    0,
    0,
  ]));
  out.add(_chunk('IDAT', compressed));
  out.add(_chunk('IEND', const <int>[]));
  return out.toBytes();
}

Uint8List _chunk(String type, List<int> data) {
  final typeBytes = utf8.encode(type);
  final payload = <int>[...typeBytes, ...data];
  return Uint8List.fromList(<int>[..._u32(data.length), ...payload, ..._u32(_crc32(payload))]);
}

Uint8List _encodeIco(Uint8List png, int size) {
  final header = <int>[
    0, 0,
    1, 0,
    1, 0,
    size & 0xFF,
    size & 0xFF,
    0, 0,
    1, 0,
    32, 0,
    ..._u32(png.length),
    ..._u32(22),
  ];
  return Uint8List.fromList(<int>[...header, ...png]);
}

List<int> _u32(int value) => <int>[
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

final List<int> _crcTable = List<int>.generate(256, (int n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
}, growable: false);

int _crc32(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc = _crcTable[(crc ^ byte) & 0xFF] ^ (crc >> 8);
  }
  return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}
