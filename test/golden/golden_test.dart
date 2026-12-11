import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart' show FLucideIcons;
import 'package:path/path.dart' as p;

import 'package:assetvault_m4/app/app.dart';
import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/repository/asset_repository.dart';
import 'package:assetvault_m4/core/repository/project_repository.dart';
import 'package:assetvault_m4/core/services/folder_watcher.dart';
import 'package:assetvault_m4/core/settings/settings_store.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/state/browser_controller.dart';
import 'package:assetvault_m4/state/library_controller.dart';

import '../support/test_fonts.dart';

/// 固定时间戳，保证 golden 可复现。
const int _fixedTime = 1731369600000;
const Size _surface = Size(1440, 900);
final GlobalKey _boundaryKey = GlobalKey();
LibraryController? _activeLibrary;

void main() {
  setUpAll(loadTestFonts);

  late Directory temp;
  late Directory seededRoot;
  late Directory emptyRoot;
  late File brokenRoot;

  setUp(() async {
    // 固定路径：状态栏会显示库根目录，路径必须可复现。
    temp = Directory(p.join(Directory.systemTemp.path, 'assetvault_golden'));
    if (temp.existsSync()) {
      try {
        await temp.delete(recursive: true);
      } on FileSystemException {
        for (final name in <String>['seeded', 'empty']) {
          final database = File(p.join(temp.path, name, 'assetvault.db'));
          if (database.existsSync()) await database.delete();
        }
      }
    }
    await temp.create(recursive: true);

    seededRoot = Directory(p.join(temp.path, 'seeded'));
    emptyRoot = Directory(p.join(temp.path, 'empty'));
    await emptyRoot.create(recursive: true);
    brokenRoot = File(p.join(temp.path, 'broken'));
    await brokenRoot.writeAsString('not a directory');
  });

  tearDown(() async {
    if (!temp.existsSync()) return;
    try {
      await temp.delete(recursive: true);
    } on FileSystemException {
      // 数据库连接尚未释放时目录可能被占用，交由系统清理临时目录。
    }
  });

  Map<String, Object> settings({
    String theme = 'light',
    double uiScale = 1,
    double fontScale = 1,
    String density = 'standard',
    String viewMode = 'grid',
    String locale = 'zh',
  }) => <String, Object>{
    SettingsKeys.themeMode: theme,
    SettingsKeys.uiScale: uiScale,
    SettingsKeys.fontScale: fontScale,
    SettingsKeys.density: density,
    SettingsKeys.locale: locale,
    SettingsKeys.viewMode: viewMode,
    SettingsKeys.sortField: SortField.addedAt.name,
    SettingsKeys.sortAscending: false,
    SettingsKeys.followSystemFontScale: false,
  };

  Future<LibraryController> openSeeded(SettingsStore store) async {
    await _seed(seededRoot);
    final controller = LibraryController(
      settings: store,
      watcher: const NullFolderWatcher(),
      enableThumbnails: false,
    );
    await controller.open(root: seededRoot.path);
    return controller;
  }

  Future<LibraryController> openEmpty(SettingsStore store) async {
    final controller = LibraryController(
      settings: store,
      watcher: const NullFolderWatcher(),
      enableThumbnails: false,
    );
    await controller.open(root: emptyRoot.path);
    return controller;
  }

  Future<LibraryController> openBroken(SettingsStore store) async {
    final controller = LibraryController(
      settings: store,
      watcher: const NullFolderWatcher(),
      enableThumbnails: false,
    );
    await controller.open(root: brokenRoot.path);
    return controller;
  }

  Future<LibraryController> openIdle(SettingsStore store) async => LibraryController(
    settings: store,
    watcher: const NullFolderWatcher(),
    enableThumbnails: false,
  );

  Future<void> pump(
    WidgetTester tester, {
    required Map<String, Object> store,
    required Future<LibraryController> Function(SettingsStore) open,
    int selection = 0,
    bool openSettings = false,
    bool settle = true,
  }) async {
    tester.view.physicalSize = _surface;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settingsStore = InMemorySettingsStore(store);
    final appearance = AppearanceController(settingsStore)..restore();
    final browser = BrowserController(settingsStore);

    // 打开资产库涉及真实文件 / SQLite I/O，必须在真实异步区执行，
    // 否则 widget 测试的假时钟会让内部定时器永远不触发。
    late final LibraryController library;
    await tester.runAsync(() async {
      library = await open(settingsStore);
    });
    _activeLibrary = library;

    if (selection > 0) {
      final ids = library.items.take(selection).map((Asset asset) => asset.id).toList(growable: false);
      browser.replaceSelection(ids);
    }

    await tester.pumpWidget(
      RepaintBoundary(
        key: _boundaryKey,
        child: AssetVaultApp(appearance: appearance, library: library, browser: browser),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    // 加载态含无限循环的进度动画，不能 pumpAndSettle（会一直等到超时）。
    if (settle) await tester.pumpAndSettle();

    if (openSettings) {
      await tester.tap(find.byIcon(FLucideIcons.settings));
      await tester.pumpAndSettle();
    }
  }

  Future<void> expectGolden(WidgetTester tester, String name) async {
    await expectLater(find.byKey(_boundaryKey), matchesGoldenFile('goldens/$name.png'));
    // 关闭库连接，避免临时目录被数据库文件占用而无法清理。
    final library = _activeLibrary;
    _activeLibrary = null;
    if (library != null) await tester.runAsync(library.close);
  }

  group('主界面关键状态', () {
    testWidgets('空态 · 浅色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(), open: openEmpty);
      await expectGolden(tester, 'shell_empty_light_100');
    });

    testWidgets('空态 · 深色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark'), open: openEmpty);
      await expectGolden(tester, 'shell_empty_dark_100');
    });

    testWidgets('加载态 · 浅色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(), open: openIdle, settle: false);
      await expectGolden(tester, 'shell_loading_light_100');
    });

    testWidgets('加载态 · 深色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark'), open: openIdle, settle: false);
      await expectGolden(tester, 'shell_loading_dark_100');
    });

    testWidgets('错误态 · 浅色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(), open: openBroken);
      await expectGolden(tester, 'shell_error_light_100');
    });

    testWidgets('错误态 · 深色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark'), open: openBroken);
      await expectGolden(tester, 'shell_error_dark_100');
    });
  });

  group('主界面内容态', () {
    testWidgets('卡片 · 浅色 · 100% · 单选', (WidgetTester tester) async {
      await pump(tester, store: settings(), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_light_100');
    });

    testWidgets('卡片 · 深色 · 100% · 单选', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark'), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_dark_100');
    });

    testWidgets('列表 · 浅色 · 100% · 多选', (WidgetTester tester) async {
      await pump(tester, store: settings(viewMode: 'list'), open: openSeeded, selection: 3);
      await expectGolden(tester, 'shell_ready_list_light_100');
    });

    testWidgets('列表 · 深色 · 100% · 多选', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark', viewMode: 'list'), open: openSeeded, selection: 3);
      await expectGolden(tester, 'shell_ready_list_dark_100');
    });

    testWidgets('卡片 · 浅色 · 界面缩放 150%', (WidgetTester tester) async {
      await pump(tester, store: settings(uiScale: 1.5), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_light_ui150');
    });

    testWidgets('卡片 · 深色 · 界面缩放 150%', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark', uiScale: 1.5), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_dark_ui150');
    });

    testWidgets('卡片 · 浅色 · 字体缩放 200%', (WidgetTester tester) async {
      await pump(tester, store: settings(fontScale: 2), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_light_font200');
    });

    testWidgets('卡片 · 浅色 · 紧凑密度', (WidgetTester tester) async {
      await pump(tester, store: settings(density: 'compact'), open: openSeeded, selection: 1);
      await expectGolden(tester, 'shell_ready_grid_light_compact');
    });
  });

  group('设置对话框', () {
    testWidgets('浅色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(), open: openSeeded, openSettings: true);
      await expectGolden(tester, 'settings_light_100');
    });

    testWidgets('深色 · 100%', (WidgetTester tester) async {
      await pump(tester, store: settings(theme: 'dark'), open: openSeeded, openSettings: true);
      await expectGolden(tester, 'settings_dark_100');
    });
  });
}

/// 写入确定性的项目与资产数据（固定时间戳、固定字节长度）。
Future<void> _seed(Directory root) async {
  final paths = LibraryPaths(root.path);
  await paths.ensureCreated();

  final database = File(paths.databaseFile);
  if (database.existsSync()) await database.delete();

  final connection = await AppDatabase.open(path: paths.databaseFile);
  final projects = ProjectRepository(connection);
  final assets = AssetRepository(connection);

  final main = await projects.create(name: '品牌主视觉', description: '2026 春季战役主视觉', now: _fixedTime);
  final child = await projects.create(name: '春季战役', parentId: main, now: _fixedTime);
  await projects.setFavorite(id: main, value: true, now: _fixedTime);
  await projects.setPinned(id: main, value: true, now: _fixedTime);

  final source = Directory(p.join(root.path, 'source'));
  await source.create(recursive: true);

  Future<String> write(String name, int size) async {
    final file = File(p.join(source.path, name));
    await file.writeAsBytes(List<int>.filled(size, 0x20), flush: true);
    await file.setLastModified(DateTime.fromMillisecondsSinceEpoch(_fixedTime, isUtc: true));
    return file.path;
  }

  final rows = <Asset>[
    Asset(
      id: 0,
      projectId: main,
      path: await write('hero_banner.png', 2458291),
      originalName: 'hero_banner.png',
      alias: '主视觉横版',
      tags: '主视觉,横版',
      type: AssetType.image,
      role: AssetRole.material,
      size: 2458291,
      modifiedAt: _fixedTime,
      addedAt: _fixedTime,
      width: 1920,
      height: 1080,
    ),
    Asset(
      id: 0,
      projectId: main,
      path: await write('product_shot_01.png', 1835008),
      originalName: 'product_shot_01.png',
      type: AssetType.image,
      role: AssetRole.material,
      size: 1835008,
      modifiedAt: _fixedTime - 3600000,
      addedAt: _fixedTime - 3600000,
      width: 1600,
      height: 1200,
    ),
    Asset(
      id: 0,
      projectId: main,
      path: await write('launch_teaser.mp4', 104857600),
      originalName: 'launch_teaser.mp4',
      note: '成片已定稿',
      type: AssetType.video,
      role: AssetRole.output,
      size: 104857600,
      modifiedAt: _fixedTime - 7200000,
      addedAt: _fixedTime - 7200000,
      width: 1920,
      height: 1080,
      durationMs: 125000,
    ),
    Asset(
      id: 0,
      projectId: child,
      path: await write('bts_reel.mov', 52428800),
      originalName: 'bts_reel.mov',
      type: AssetType.video,
      role: AssetRole.material,
      size: 52428800,
      modifiedAt: _fixedTime - 10800000,
      addedAt: _fixedTime - 10800000,
      isMissing: true,
    ),
    Asset(
      id: 0,
      projectId: child,
      path: await write('voiceover_cn.wav', 15728640),
      originalName: 'voiceover_cn.wav',
      type: AssetType.audio,
      role: AssetRole.reference,
      size: 15728640,
      modifiedAt: _fixedTime - 14400000,
      addedAt: _fixedTime - 14400000,
      durationMs: 45000,
    ),
    Asset(
      id: 0,
      projectId: child,
      path: await write('brand_brief_v2.pdf', 524288),
      originalName: 'brand_brief_v2.pdf',
      note: '客户确认版',
      tags: '简报,确认',
      type: AssetType.document,
      role: AssetRole.reference,
      size: 524288,
      modifiedAt: _fixedTime - 18000000,
      addedAt: _fixedTime - 18000000,
    ),
    Asset(
      id: 0,
      projectId: child,
      path: await write('storyboard_03.jpg', 921600),
      originalName: 'storyboard_03.jpg',
      type: AssetType.image,
      role: AssetRole.output,
      size: 921600,
      modifiedAt: _fixedTime - 21600000,
      addedAt: _fixedTime - 21600000,
      width: 1080,
      height: 1920,
    ),
    Asset(
      id: 0,
      path: await write('raw_capture_07.bin', 3145728),
      originalName: 'raw_capture_07.bin',
      type: AssetType.other,
      role: AssetRole.uncategorized,
      size: 3145728,
      modifiedAt: _fixedTime - 25200000,
      addedAt: _fixedTime - 25200000,
    ),
  ];

  await assets.insertAll(rows);
  await connection.close();
}
