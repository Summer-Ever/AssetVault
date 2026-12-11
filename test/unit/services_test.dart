import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Color, Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Brightness, ThemeMode;
import 'package:path/path.dart' as p;

import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/query.dart';
import 'package:assetvault_m4/core/repository/asset_repository.dart';
import 'package:assetvault_m4/core/services/file_scanner.dart';
import 'package:assetvault_m4/core/services/folder_watcher.dart';
import 'package:assetvault_m4/core/services/import_service.dart';
import 'package:assetvault_m4/core/services/media_probe.dart';
import 'package:assetvault_m4/core/settings/settings_store.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/theme/app_theme.dart';

Uint8List _atom(String type, List<int> payload) {
  final size = 8 + payload.length;
  return Uint8List.fromList(<int>[
    (size >> 24) & 0xFF,
    (size >> 16) & 0xFF,
    (size >> 8) & 0xFF,
    size & 0xFF,
    ...type.codeUnits,
    ...payload,
  ]);
}

Uint8List _u32(int value) => Uint8List.fromList(<int>[
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
]);

Uint8List _pngBytes(int width, int height) {
  final bytes = Uint8List(24);
  bytes.setAll(0, <int>[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  bytes.setAll(16, _u32(width));
  bytes.setAll(20, _u32(height));
  return bytes;
}

Uint8List _mp4Bytes({required int timescale, required int duration, required int width, required int height}) {
  final mvhd = _atom('mvhd', <int>[
    0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 0,
    ..._u32(timescale),
    ..._u32(duration),
  ]);

  final tkhdPayload = <int>[
    0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 0,
    0, 0, 0, 1,
    0, 0, 0, 0,
    0, 0, 0, 0,
    ...List<int>.filled(8, 0),
    ...List<int>.filled(8, 0),
    ...List<int>.filled(36, 0),
    ..._u32(width << 16),
    ..._u32(height << 16),
  ];
  final tkhd = _atom('tkhd', tkhdPayload);
  final trak = _atom('trak', tkhd);
  final moov = _atom('moov', <int>[...mvhd, ...trak]);
  final ftyp = _atom('ftyp', <int>[...'isom'.codeUnits, 0, 0, 0, 0]);

  return Uint8List.fromList(<int>[...ftyp, ...moov]);
}

void main() {
  group('资产类型判定', () {
    test('按扩展名与路径', () {
      expect(AssetType.fromPath('a/b/clip.MP4'), AssetType.video);
      expect(AssetType.fromPath('shot.png'), AssetType.image);
      expect(AssetType.fromPath('song.flac'), AssetType.audio);
      expect(AssetType.fromPath('spec.pdf'), AssetType.document);
      expect(AssetType.fromPath('archive.zip'), AssetType.other);
      expect(AssetType.fromPath('noext'), AssetType.other);
      expect(AssetType.fromPath('.hidden'), AssetType.other);
      expect(AssetType.fromExtension('  JPEG '), AssetType.image);
      expect(AssetType.fromExtension(''), AssetType.other);
    });

    test('数值往返', () {
      for (final type in AssetType.values) {
        expect(AssetType.fromValue(type.value), type);
      }
      expect(AssetType.fromValue(99), AssetType.other);
      expect(AssetRole.fromValue(99), AssetRole.uncategorized);
    });
  });

  group('媒体探测', () {
    test('PNG / GIF / BMP / JPEG', () {
      expect(MediaProber.probeBytes(_pngBytes(800, 600)).width, 800);
      expect(MediaProber.probeBytes(_pngBytes(800, 600)).height, 600);

      final gif = Uint8List.fromList(<int>[...'GIF89a'.codeUnits, 0x20, 0x00, 0x10, 0x00]);
      final gifProbe = MediaProber.probeBytes(gif);
      expect(gifProbe.width, 32);
      expect(gifProbe.height, 16);

      final bmp = Uint8List(26);
      bmp.setAll(0, <int>[0x42, 0x4D]);
      bmp.setAll(18, <int>[0x40, 0x00, 0x00, 0x00]);
      bmp.setAll(22, <int>[0x30, 0x00, 0x00, 0x00]);
      final bmpProbe = MediaProber.probeBytes(bmp);
      expect(bmpProbe.width, 64);
      expect(bmpProbe.height, 48);

      final jpeg = Uint8List.fromList(<int>[
        0xFF, 0xD8,
        0xFF, 0xC0, 0x00, 0x11, 0x08,
        0x01, 0x2C,
        0x00, 0xC8,
        0x03,
      ]);
      final jpegProbe = MediaProber.probeBytes(jpeg);
      expect(jpegProbe.width, 200);
      expect(jpegProbe.height, 300);
    });

    test('MP4：时长与宽高', () {
      final probe = MediaProber.probeBytes(
        _mp4Bytes(timescale: 1000, duration: 2500, width: 1920, height: 1080),
      );
      expect(probe.durationMs, 2500);
      expect(probe.width, 1920);
      expect(probe.height, 1080);
    });

    test('无法识别时返回空结果', () {
      expect(MediaProber.probeBytes(Uint8List.fromList(<int>[1, 2, 3, 4])).isEmpty, isTrue);
      expect(MediaProber.probeBytes(Uint8List(0)).isEmpty, isTrue);
    });

    test('探测不存在的文件', () async {
      final probe = await MediaProber.probeFile(p.join(Directory.systemTemp.path, 'assetvault-missing.bin'));
      expect(probe.isEmpty, isTrue);
    });
  });

  group('扫描与导入', () {
    late Directory temp;
    late Directory library;
    late LibraryPaths paths;

    setUp(() async {
      temp = await Directory.systemTemp.createTemp('assetvault_scan_');
      library = Directory(p.join(temp.path, 'library'));
      paths = LibraryPaths(library.path);
      await paths.ensureCreated();
    });

    tearDown(() async {
      if (temp.existsSync()) await temp.delete(recursive: true);
    });

    test('递归扫描并跳过库管理目录', () async {
      final source = Directory(p.join(temp.path, 'source'));
      await Directory(p.join(source.path, 'nested')).create(recursive: true);
      await File(p.join(source.path, 'a.png')).writeAsBytes(_pngBytes(10, 10));
      await File(p.join(source.path, 'nested', 'b.mp4')).writeAsBytes(<int>[1, 2, 3]);
      await File(p.join(paths.importsDir, 'managed.png')).writeAsBytes(_pngBytes(4, 4));

      final scanner = FileScanner(skipDirectories: paths.managedDirs);
      final names = <String>[];
      await for (final candidate in scanner.scan(source.path)) {
        names.add(candidate.name);
      }
      expect(names, containsAll(<String>['a.png', 'b.mp4']));
      expect(names, isNot(contains('managed.png')));

      final libraryScan = <String>[];
      await for (final candidate in scanner.scan(library.path)) {
        libraryScan.add(candidate.name);
      }
      expect(libraryScan, isEmpty);
    });

    test('引用模式：只登记元数据，不复制文件', () async {
      final source = Directory(p.join(temp.path, 'ref'));
      await source.create(recursive: true);
      await File(p.join(source.path, 'shot.png')).writeAsBytes(_pngBytes(120, 90));

      final connection = await AppDatabase.open(path: ':memory:', inMemory: true);
      addTearDown(connection.close);
      final repository = AssetRepository(connection);
      final service = ImportService(
        paths: paths,
        scanner: FileScanner(skipDirectories: paths.managedDirs),
      );

      final result = await service.importPaths(
        paths: <String>[source.path],
        now: 1700000000000,
        existingPaths: repository.allPaths,
        insert: repository.insertAll,
      );

      expect(result.isSuccess, isTrue);
      expect(result.imported, 1);
      expect(result.skipped, 0);

      final page = await repository.query(const AssetQuery());
      expect(page.total, 1);
      final asset = page.items.single;
      expect(asset.path, p.normalize(p.join(source.path, 'shot.png')));
      expect(asset.type, AssetType.image);
      expect(asset.width, 120);
      expect(asset.height, 90);
      expect(asset.role, AssetRole.uncategorized);
      expect(Directory(paths.importsDir).listSync(), isEmpty);

      final again = await service.importPaths(
        paths: <String>[source.path],
        now: 1700000001000,
        existingPaths: repository.allPaths,
        insert: repository.insertAll,
      );
      expect(again.imported, 0);
      expect(again.skipped, 1);
    });

    test('复制模式：副本进入库内并处理重名', () async {
      final first = Directory(p.join(temp.path, 'one'));
      final second = Directory(p.join(temp.path, 'two'));
      await first.create(recursive: true);
      await second.create(recursive: true);
      await File(p.join(first.path, 'clip.mp4')).writeAsBytes(<int>[1, 2, 3]);
      await File(p.join(second.path, 'clip.mp4')).writeAsBytes(<int>[4, 5, 6]);

      final connection = await AppDatabase.open(path: ':memory:', inMemory: true);
      addTearDown(connection.close);
      final repository = AssetRepository(connection);
      final service = ImportService(
        paths: paths,
        scanner: FileScanner(skipDirectories: paths.managedDirs),
      );

      final result = await service.importPaths(
        paths: <String>[first.path, second.path],
        now: 1700000000000,
        existingPaths: repository.allPaths,
        insert: repository.insertAll,
        mode: ImportMode.copy,
      );

      expect(result.imported, 2);
      final page = await repository.query(const AssetQuery());
      final names = page.items.map((Asset a) => p.basename(a.path)).toList()..sort();
      expect(names, <String>['clip (1).mp4', 'clip.mp4']);
      expect(page.items.every((Asset a) => p.isWithin(paths.importsDir, a.path)), isTrue);
      expect(page.items.map((Asset a) => a.originalName).toSet(), <String>{'clip.mp4'});
    });

    test('导入失败时返回错误而不抛出', () async {
      final service = ImportService(
        paths: paths,
        scanner: FileScanner(skipDirectories: paths.managedDirs),
      );
      final result = await service.importPaths(
        paths: <String>[p.join(temp.path, 'ghost')],
        now: 1,
        existingPaths: () async => <String>{},
        insert: (_) async => 0,
      );
      expect(result.isSuccess, isTrue);
      expect(result.imported, 0);
    });
  });

  group('文件夹监听', () {
    test('目录不存在时返回空流', () async {
      final watcher = DirectoryFolderWatcher();
      addTearDown(watcher.dispose);
      final events = await watcher
          .watch(p.join(Directory.systemTemp.path, 'assetvault-not-here'))
          .toList();
      expect(events, isEmpty);
    });

    test('空监听器不产生事件', () async {
      const watcher = NullFolderWatcher();
      expect(await watcher.watch(Directory.systemTemp.path).toList(), isEmpty);
      await watcher.dispose();
    });

    test('忽略库管理目录', () {
      final paths = LibraryPaths(p.join(Directory.systemTemp.path, 'assetvault_lib'));
      expect(paths.isManaged(p.join(paths.importsDir, 'a.png')), isTrue);
      expect(paths.isManaged(p.join(paths.thumbnailsDir, 'ab', '1.png')), isTrue);
      expect(paths.isManaged(paths.root), isTrue);
      expect(paths.isManaged(p.join(Directory.systemTemp.path, 'other', 'a.png')), isFalse);
    });
  });

  group('主题与缩放', () {
    test('FThemeData 可相等，避免切换闪烁', () {
      expect(AppTheme.of(Brightness.light), AppTheme.of(Brightness.light));
      expect(AppTheme.of(Brightness.dark), AppTheme.of(Brightness.dark));
      expect(AppTheme.of(Brightness.light) == AppTheme.of(Brightness.dark), isFalse);
    });

    test('动态取色：强调色覆盖 primary 并按颜色缓存', () {
      const Color accent = Color(0xFF2F6FEB);
      final themed = AppTheme.of(Brightness.light, accent: accent);
      expect(themed.colors.primary, accent);
      expect(AppTheme.of(Brightness.light, accent: accent), themed);
      expect(AppTheme.of(Brightness.light).colors.primary, AppTheme.lightColors.primary);
      expect(AppTheme.foregroundOn(const Color(0xFFFFFFFF)), AppTheme.darkColors.primaryForeground);
      expect(AppTheme.foregroundOn(const Color(0xFF000000)), AppTheme.lightColors.primaryForeground);
    });

    test('双族系字体：display 衬线、body 无衬线', () {
      final typography = AppTheme.of(Brightness.light).typography;
      expect(typography.display.md.fontFamily, 'SourceSerif4');
      expect(typography.display.md.fontFamilyFallback, contains('NotoSerifSC'));
      expect(typography.body.md.fontFamily, 'packages/forui/Inter');
      expect(typography.body.md.fontFamilyFallback, contains('NotoSansSC'));
    });

    test('布局 token 随 UI 缩放与密度变化并钳制', () {
      final base = resolveAppTokens(uiScale: 1, density: ContentDensity.standard);
      final large = resolveAppTokens(uiScale: 1.5, density: ContentDensity.standard);
      expect(large.spacing.md, greaterThan(base.spacing.md));
      expect(large.uiScale, 1.5);

      final clamped = resolveAppTokens(uiScale: 9, density: ContentDensity.standard);
      expect(clamped.uiScale, BaseTokens.uiScaleMax);

      final compact = resolveAppTokens(uiScale: 1, density: ContentDensity.compact);
      final relaxed = resolveAppTokens(uiScale: 1, density: ContentDensity.relaxed);
      expect(compact.listRowPaddingV, lessThan(base.listRowPaddingV));
      expect(relaxed.listRowPaddingV, greaterThan(base.listRowPaddingV));
      expect(compact.spacing.md, base.spacing.md);
    });

    test('外观控制器：钳制、持久化、恢复', () async {
      final store = InMemorySettingsStore();
      final controller = AppearanceController(store);
      controller.restore();
      expect(controller.themeMode, ThemeMode.system);
      expect(controller.locale, LocaleCodec.fallback);

      var notified = 0;
      controller.addListener(() => notified++);

      await controller.setUiScale(9);
      expect(controller.uiScale, BaseTokens.uiScaleMax);
      await controller.setFontScale(0.1);
      expect(controller.fontScale, BaseTokens.fontScaleMin);
      await controller.setThemeMode(ThemeMode.dark);
      await controller.setDensity(ContentDensity.compact);
      expect(notified, 4);

      final restored = AppearanceController(store)..restore();
      expect(restored.uiScale, BaseTokens.uiScaleMax);
      expect(restored.fontScale, BaseTokens.fontScaleMin);
      expect(restored.themeMode, ThemeMode.dark);
      expect(restored.density, ContentDensity.compact);

      await controller.setUiScale(BaseTokens.uiScaleMax);
      expect(notified, 4);
    });

    test('编码器往返', () {
      for (final mode in ThemeMode.values) {
        expect(ThemeModeCodec.fromName(ThemeModeCodec.toName(mode)), mode);
      }
      for (final density in ContentDensity.values) {
        expect(DensityCodec.fromName(DensityCodec.toName(density)), density);
      }
      expect(ThemeModeCodec.fromName(null), ThemeMode.system);
      expect(DensityCodec.fromName('unknown'), ContentDensity.standard);
      expect(LocaleCodec.fromName(null), LocaleCodec.fallback);
      expect(LocaleCodec.toName(const Locale('zh')), 'zh');
    });
  });
}
