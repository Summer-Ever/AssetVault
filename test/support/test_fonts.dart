import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// 载入真实字体（Inter / Noto Sans SC / Source Serif 4 / Noto Serif SC / Lucide 图标字体）。
///
/// `flutter test` 不会自动注册 pubspec 里的字体，离屏 golden 必须显式加载，
/// 否则文本会退化成占位方块，图标也会丢失。
Future<void> loadTestFonts() async {
  await loadFont('packages/forui/Inter', <String>[
    'packages/forui/assets/fonts/inter/Inter.ttf',
    'packages/forui/assets/fonts/inter/Inter-Italic.ttf',
  ]);
  await loadFont('packages/forui_lucide/ForuiLucideIcons', <String>[
    'packages/forui_lucide/assets/lucide.ttf',
  ]);
  await loadFont('NotoSansSC', <String>[
    'assets/fonts/NotoSansSC-Regular.otf',
    'assets/fonts/NotoSansSC-Bold.otf',
  ]);
  await loadFont('NotoSerifSC', <String>[
    'assets/fonts/NotoSerifSC-Regular.otf',
    'assets/fonts/NotoSerifSC-Bold.otf',
  ]);
  await loadFont('SourceSerif4', <String>[
    'assets/fonts/SourceSerif4-Regular.ttf',
    'assets/fonts/SourceSerif4-Bold.ttf',
  ]);
}

/// 以 [family] 为族名注册一组字体文件。
Future<void> loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  for (final asset in assets) {
    loader.addFont(_loadAsset(asset));
  }
  await loader.load();
}

Future<ByteData> _loadAsset(String key) async {
  try {
    return await rootBundle.load(key);
  } on Object {
    final file = _resolveFromPackageConfig(key);
    if (file == null) rethrow;
    return ByteData.sublistView(Uint8List.fromList(await file.readAsBytes()));
  }
}

/// 从 `.dart_tool/package_config.json` 解析 `packages/<name>/...` 资源在磁盘上的位置。
File? _resolveFromPackageConfig(String key) {
  const prefix = 'packages/';
  if (!key.startsWith(prefix)) {
    final local = File(p.join(Directory.current.path, key));
    return local.existsSync() ? local : null;
  }

  final rest = key.substring(prefix.length);
  final slash = rest.indexOf('/');
  if (slash < 0) return null;
  final packageName = rest.substring(0, slash);
  final relative = rest.substring(slash + 1);

  final configFile = File(p.join(Directory.current.path, '.dart_tool', 'package_config.json'));
  if (!configFile.existsSync()) return null;

  final config = jsonDecode(configFile.readAsStringSync()) as Map<String, Object?>;
  final packages = (config['packages'] as List<Object?>? ?? const <Object?>[])
      .whereType<Map<String, Object?>>()
      .toList(growable: false);

  for (final entry in packages) {
    if (entry['name'] != packageName) continue;
    final rootUri = Uri.parse(entry['rootUri']! as String);
    final base = rootUri.isAbsolute ? rootUri.toFilePath() : p.join(Directory.current.path, rootUri.path);
    final file = File(p.join(base, relative));
    return file.existsSync() ? file : null;
  }
  return null;
}
