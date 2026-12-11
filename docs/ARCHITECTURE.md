# ARCHITECTURE.md — AssetVault-M4 架构设计

## 1. 总体分层

```
┌──────────────────────────────────────────────────────────────┐
│ UI 层（ForUI 唯一）                                            │
│  app/  features/  ui/  design/tokens/  theme/  l10n/          │
├──────────────────────────────────────────────────────────────┤
│ 状态层（ChangeNotifier + provider）                            │
│  controllers/: Appearance / Library / ProjectTree / AssetList │
│                Selection / Scan / Inspector                   │
├──────────────────────────────────────────────────────────────┤
│ 服务层（纯 Dart，无 UI 依赖）                                   │
│  core/: database / repository / scanner / watcher / thumbnail │
│         file_ops / settings / platform                        │
├──────────────────────────────────────────────────────────────┤
│ 平台层                                                        │
│  window_manager(nativeapi) / tray_manager / desktop_drop /    │
│  file_selector / sqflite_common_ffi / path_provider           │
└──────────────────────────────────────────────────────────────┘
```

## 2. 目录结构

```text
lib/
  main.dart                      # 入口：单实例、窗口初始化、DB、Provider
  app/
    app.dart                     # MaterialApp 壳 + FTheme + FToaster + FTooltipGroup
    app_shell.dart               # FScaffold：标题栏 + 三栏 + 状态栏
  design/
    tokens/
      base_tokens.dart           # 唯一数值源
      app_tokens.dart            # ThemeExtension 布局层
      motion_tokens.dart         # 应用层动效
  theme/
    app_theme.dart               # FThemeData 静态缓存构造（light/dark × desktop）
    color_schemes.dart           # 动态取色映射与静默回退
  core/
    database/
      database.dart              # SQLite 打开/迁移/关闭
      schema.dart                # 建表与索引
    models/
      project.dart  asset.dart  enums.dart  query.dart
    repository/
      project_repository.dart  asset_repository.dart
    services/
      file_scanner.dart          # 递归扫描
      folder_watcher.dart        # 增量监听
      thumbnail_service.dart     # 缩略图缓存
      media_probe.dart           # 尺寸/时长尽力解析
      file_ops.dart              # 打开/定位
      import_service.dart        # 就地引用 / 导入副本
    settings/
      settings_store.dart        # shared_preferences 封装
    platform/
      window_service.dart  tray_service.dart  single_instance.dart
  state/
    appearance_controller.dart
    library_controller.dart
    project_tree_controller.dart
    asset_list_controller.dart
    selection_controller.dart
    scan_controller.dart
  features/
    titlebar/  sidebar/  browser/  inspector/  statusbar/  settings/
  ui/
    empty_state.dart  error_state.dart  loading_state.dart
    asset_thumbnail.dart  role_badge.dart  ...
  l10n/
    app_zh.arb  app_en.arb  (生成代码)
test/
  unit/  widget/  golden/
```

## 3. 关键技术决策

### 3.1 UI 体系

- `MaterialApp` 仅提供路由 / Overlay / 本地化委托 / 平台通道。`MaterialApp.builder` 内挂 `FTheme` → `FToaster` → `FTooltipGroup`。
- 页面骨架统一 `FScaffold`；三栏用 `FResizable`（左栏 / 中央 / 检查器）实现可拖拽分栏。
- 全部视觉值来自 `context.theme`（颜色 / 字体 / 圆角 / 断点）与 `AppTokens`（间距 / 尺寸 / 图标 / 密度）。

### 3.2 主题

- `FThemeData` 由 `AppTheme.lightDesktop` / `AppTheme.darkDesktop` 静态构造并**缓存为 static final**，保证 `==` 成立，主题切换不闪烁。
- 颜色：以 `FColors.neutralLight` / `FColors.neutralDark` 为基线，品牌主色只通过 `FColors.copyWith` 覆盖 primary 成对色。
- 字体：body = `FTypeface.inherit(colors:, touch: false, fontFamily: 'packages/forui/Inter', fontFamilyFallback: ['NotoSansSC'])`；display = `fontFamily: 'SourceSerif4'`，fallback `['NotoSerifSC']`。
- 图标：`FIcons` 默认 Lucide（ForUI 内置 `FIcons.lucide()`），不自定义，天然满足相等性。
- 动态取色：Windows 无系统动态色 API → 开关开启时静默回退品牌主题（无报错、无闪烁），实现放在 `theme/color_schemes.dart`。

### 3.3 三维缩放

```
AppearanceController (ChangeNotifier, shared_preferences)
  ├─ themeMode      → FThemeData 选择（light/dark × 跟随系统）
  ├─ uiScale        → resolveAppTokens(uiScale, density) → AppTokens
  ├─ fontScale      → MediaQuery.textScaler（× 系统字号后 clamp [0.8,2.0]）
  ├─ density        → AppTokens 垂直节奏 × densityFactor
  ├─ followSystemFontScale → 是否叠加系统 textScaler
  ├─ locale         → MaterialApp.locale
  ├─ closeToTray    → 窗口关闭行为
  └─ libraryRoot    → 库根目录
```

`AppTokens` 通过 `ThemeData.extensions` 与 `FThemeData.extensions` 双挂（ForUI 组件内部读 FThemeData，业务组件读 `AppTokens.of(context)`）。

- UI 缩放：`spacing = base × uiScale`；`radius = base × uiScale`；`icon = clamp(base × uiScale, 16, 32)`；窗口最小尺寸 = base × uiScale。
- 字体缩放：只走 `MediaQuery.textScaler`，**不使用** `FTypography.scale`。
- 密度：只作用于 `sectionGap / listRowPaddingV / formGap / dialogGap`。

### 3.4 数据层

- SQLite（`sqflite_common_ffi`，sqlite3 3.x 通过 native assets 自带原生库）。
- 库目录结构：
  ```text
  <libraryRoot>/
    assetvault.db          # 元数据库
    thumbnails/            # 缩略图缓存（按 id 前缀分目录）
    imports/               # 「导入副本」策略下的文件副本
  ```
- 表：`projects`、`assets`、`meta`（schema 版本）。索引：`assets(projectId, isDeleted)`、`assets(path)` UNIQUE、`assets(type, role)`、`assets(addedAt)`、`assets(modifiedAt)`、`projects(parentId, isDeleted)`。
- 查询分页：`LIMIT/OFFSET` + 总数缓存；虚拟化列表按需取页。
- **软删除**：`isDeleted` + `deletedAt`；彻底移除只删元数据行与缩略图，**永不触碰用户源文件**。

### 3.5 扫描与监听

- `FileScanner`：递归遍历（`Directory.list(recursive: true)`），跳过库自身目录；已登记路径（内存 Set + DB 唯一索引）跳过；批量写入。
- `FolderWatcher`：`watcher` 的 `DirectoryWatcher` 监听项目绑定文件夹；事件去抖（250ms）后增量：
  - 新增文件 → 登记（未绑定项目归属时进「未归类」）
  - 删除 / 移走 → 标 `isMissing = true`
  - 修改 → 更新 size / modifiedAt
- 未归类：资产 `projectId == null` 且未删除。

### 3.6 缩略图

- 图片：纯 Dart 解码头信息取尺寸；缩略图用 Flutter `decodeImageFromList` 缩放后写 PNG 缓存。
- 视频：尽力取首帧（纯 Dart 无法解码 H.264，**降级为类型占位图**；PRD Q-06 已声明尽力）。
- 音频 / 文档 / 其他：类型占位（Lucide 图标 + 扩展名）。
- 缓存键：`<assetId>_<mtime>.png`；列表只读缓存，不加载原图。

### 3.7 窗口 / 托盘 / 单实例

- `window_manager` 0.7.2（nativeapi 0.6.3）：`WindowManager.instance.getCurrent()` → `titleBarStyle = TitleBarStyle.hidden`、`minimumSize`、`setSize`、`center()`、`show()`。
- 自绘标题栏：`DragToMoveArea`（拖拽 + 双击最大化由 nativeapi 处理）+ `MaximizeButtonArea`（Win11 Snap Layouts）+ Lucide 图标按钮（最小化 / 最大化还原 / 关闭）。
- 关闭拦截：`WindowCloseRequestedEvent` → 若开启「关闭到托盘」则 `event.request.cancel()` + `window.hide()`；否则放行。
- 托盘：`TrayManager.instance.setIcon(assets/tray.ico)` + `setContextMenu(Menu([显示, 退出]))`；监听 `TrayIconDoubleClickedEvent` / `MenuItemClickedEvent`。
- 单实例：`Application.instance.requestSingleInstanceLock('com.assetvault.m4', args)`；抢锁失败则退出自身（首个实例负责 `show()`）。

### 3.8 状态管理

- `provider` 的 `MultiProvider` + `ChangeNotifierProvider`。
- 避免整树重建：`AppearanceController` 只被 `app.dart` 监听；列表 / 树 / 检查器各自独立 notifier；选中项变化只重建相关区域（`Selector` / `ListenableBuilder`）。

### 3.9 测试策略

- 单元：模型、仓储（临时目录 SQLite）、扫描器、缩略图键、导入策略、回收站语义、环检测。
- Widget：空 / 载 / 错三态、选择逻辑、筛选排序、设置实时生效。
- Golden：每页关键状态 × 亮暗 × 100%/150% × 字体 2.0；真实字体加载（`FontLoader` + `assets/fonts`）；存 `test/golden/goldens/` 作门禁。
- 串行：`flutter test --concurrency=1`。

## 4. 依赖与理由

| 包 | 用途 | 说明 |
| --- | --- | --- |
| forui 0.28.1 | 唯一 UI | 必需 |
| forui_lucide 0.28.0 | Lucide 图标 | ForUI 官方图标包 |
| window_manager 0.7.2 | 窗口 / 自绘标题栏 / Snap Layouts | 规范指定 0.7.x |
| tray_manager 0.9.2 | 托盘 | 与 nativeapi 同源 |
| desktop_drop 0.8.4 | 拖拽导入 | 0.9.x 与 file_selector 的 cross_file 冲突，锁 0.8.x |
| file_selector 1.1.0 | 文件/文件夹对话框 | 官方 |
| path_provider 2.1.6 | 默认库根 | 官方 |
| shared_preferences 2.5.6 | 设置持久化 | 官方 |
| sqflite_common_ffi 2.4.7 | SQLite | 桌面端 FFI |
| watcher 1.2.1 | 文件监听 | 官方推荐 |
| collection / path / intl | 工具 | 无 UI 依赖 |

> 未引入视频解码 / 图像处理第三方库：视频首帧与音视频时长采用「尽力 + 降级占位」，避免引入 FFmpeg 级别体积（PRD Q-06）。

## 5. 风险与缓解

| 风险 | 缓解 |
| --- | --- |
| golden 字体渲染不稳定 | 固定测试窗口尺寸 + 显式加载字体 + 关闭动画泵差异 |
| 万级数据卡顿 | 分页 SQL + 虚拟化 `GridView.builder` / `ListView.builder` + `RepaintBoundary` |
| 监听事件风暴 | 去抖 + 批量事务 |
| 路径大小写 / 长路径 | 统一 `p.normalize` + Windows 长路径前缀处理 |
| 删除误伤 | 只软删；彻底移除仅删元数据与缩略图 |
