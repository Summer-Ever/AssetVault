# 开发日志（DEV_LOG）

环境：Flutter 3.50.2 / Dart 3.14.2，Windows 桌面，无头开发（不启动 exe、不弹窗、不外部截图）。
耗时为开发过程中的估算值，用于说明各阶段投入比例，不作为精确计时。

## P0 调研与文档（估算 0.5 h）

- 确认 ForUI 0.28.1 / forui_lucide 0.28.0、window_manager 0.7.2、tray_manager 0.9.2、desktop_drop 0.8.4、sqflite_common_ffi、watcher 的可用版本与 API。
- 关键结论写入 `docs/RESEARCH.md`：`forui.dart` 已 re-export `forui_lucide`（单独 import 会触发 `unnecessary_import`）；`FDialog` 不自带内容内边距；`showFDialog` builder 为 3 参数；`FSelect` 的 `value` 必须是 `items` 的键。
- 产出 `docs/PRD.md`（功能范围、导入策略、回收站语义）、`docs/ARCHITECTURE.md`（分层、数据流、缩放链路）。
- `SESSION_RULES.md` 固化硬约束，作为后续每次改动的自检清单。

## P1 壳层（估算 1.0 h）

- `main.dart`：单实例互斥 → 窗口服务（自绘标题栏、`TitleBarStyle.hidden`）→ 托盘 → 关闭到托盘 → 启动库。
- `AppTheme`：亮/暗两套 `FThemeData` 由静态函数构造并缓存，保证 `==` 成立，切换不闪烁；双族系字体（Inter + Noto Sans SC / Source Serif 4 + Noto Serif SC）。
- `AppearanceController` + `AppTokens`：UI 缩放 80–150%（布局 token 乘数）、字体缩放 80–200%（`MediaQuery.textScaler`，与系统字号相乘后钳制）、内容密度三档；全部实时生效并持久化。
- `AppShell`：标题栏 + 左栏 + 浏览区 + 检查器 + 状态栏；`MaterialApp` 只做路由/Overlay/本地化外壳。

## P2 数据层（估算 1.5 h）

- SQLite（sqflite_common_ffi）：`projects` / `assets` 两表，软删除、收藏、置顶、缺失标记、标签 JSON。
- 导入服务：原地引用（默认）与复制入库两种模式；递归扫描项目绑定文件夹；未归类文件进入智能视图。
- 文件监听：`watcher` + 去抖，删除/移动标记缺失，新增文件增量入库。
- 缩略图：图片原生解码并缓存到库目录；其他类型用 Lucide 占位图标。
- 单元测试覆盖仓储、扫描、导入、监听、设置与主题缩放。

## P3 主界面（估算 1.5 h）

- 工具栏：搜索（去抖）、类型/角色筛选、排序、升降序、网格/列表切换、清除筛选、导入文件夹/文件。
- 浏览区：虚拟化 `GridView.builder` / `ListView.builder`；Ctrl/Shift 多选、框选、拖放导入、右键菜单、Esc 清空、Ctrl+A 全选、Delete 移入回收站。
- 框选几何 `_GridGeometry` 与真实布局保持一致（列数、间距、行高随字体缩放）。

## P4 检查器与批量（估算 1.0 h）

- 单选：预览、缺失提示、别名/备注/标签内联编辑、角色与所属项目下拉、元数据、打开/定位/设为封面/重试。
- 多选：数量标题、批量改角色、批量改所属项目、批量加标签、批量移入回收站。

## P5 设置与打磨（估算 1.0 h）

- 设置对话框：主题、动态取色、UI 缩放、字体缩放、跟随系统字号、内容密度、语言、关闭到托盘、库根目录、版本。
- 动态取色落到实现：Windows runner 注册 `assetvault_m4/accent` 通道，只读 `HKCU\Software\Microsoft\Windows\Dwm\AccentColor`（失败回退 `GetSysColor(COLOR_HIGHLIGHT)`），Dart 侧覆盖主题 `primary` 成对色并按颜色缓存主题；平台不可用时静默回退品牌色。

## P6 质量与交付（估算 1.0 h）

- 离屏 golden：`test/golden/golden_test.dart` 16 张（空/载/错 × 亮暗、网格/列表 × 亮暗、UI 150% × 亮暗、字体 200%、紧凑密度、设置对话框 × 亮暗），真实字体通过 `FontLoader` 注入。
- 自审发现并修复：
  - 卡片页脚在字体放大后溢出 → 行高随字体缩放（`scaledRowHeight`）。
  - UI 150% 工具栏单行溢出 → `LayoutBuilder` + 断点改两行。
  - 字体 200% 筛选框文字被裁 → 筛选框宽度随字体缩放；断点阈值同样随字体缩放。
  - 侧栏 `FTile` 默认带边框，观感接近卡片堆叠 → 改用无边框 `FItem` / `FItem.raw` 列表。
  - golden 不稳定（状态栏显示随机临时路径）→ 固定临时目录并清理旧库文件。
  - 测试假异步下真实 IO 挂起 → 数据库与文件操作放进 `tester.runAsync`；加载态改用固定 `pump`（`FProgress` 无限动画会让 `pumpAndSettle` 永不结束）。
- 交付：Windows release 构建、Inno Setup 用户级安装器、便携 zip、`docs/TEST_REPORT.md`。

## 补充：P6 构建阶段的问题与修复

- 首次 `flutter build windows --release` 失败：`Runner.rc(55): error RC2176: old DIB in resources\app_icon.ico`——此前手工生成的 `.ico` 不是合法的 DIB/PNG 结构。改用 PIL 从 `assets/images/app_icon.png` 重新生成 7 档尺寸的 PNG-in-ICO，并同步 `windows/runner/resources/app_icon.ico`，重建后通过（exit 0）。
- 安装器脚本从 `installer/AssetVault-M4.iss` 迁到 `windows/installer/assetvault_m4.iss`（唯一来源），`OutputDir` 相应改为 `..\..\dist`。
- 构建时用 `subst` 建一个临时盘符映射到工程所在目录（仅创建/删除自己的盘符），在映射盘下执行 `flutter build windows --release`，避免中文长路径问题。
- 遵守「只编译不运行」：安装器与 exe 均未启动。

## 1.1.0：图标、验收缺陷修复与发布

- **图标**：以设计稿（1024×1024，深色底三张卡片叠加）替换 `assets/images/app_icon.png`；用 PIL 重新生成合法 PNG-in-ICO（7 档尺寸）替换 `windows/runner/resources/app_icon.ico`，`RC2176` 未复现。`tool/generate_icons.dart`（1.0.0 的程序化图标脚本）已标注废弃。
- **多标签**：新增 `lib/app/tags_field.dart`（输入框 + chip 列表，逗号/回车添加、chip 上 ✕ 单个删除、空输入回车提交表单），模型侧新增 `Asset.normalizeTagList` / `normalizeTags` / `mergeTags`；单选检查器改为 chip 编辑并随保存落库，批量检查器改为「待追加标签」集合后统一 `addTagsToAssets`；列表行在名称下方显示标签第二行（曾尝试独立「标签」列，挤压名称列后撤回）。
- **衬线落地**：主题层双族系本就正确，缺口在用法——把标题栏应用名（`display.md`）、对话框标题（`display.lg`）、空态大标题（`display.xl`）、分区标题（`display.sm`/`display.xs`）、检查器标题纳入 display 字阶；body 保持 Inter + Noto Sans SC。
- 设置对话框改衬线后「关闭到托盘」行被裁 → 分区标题降到 `display.xs`、对话框最大高度系数 0.8 → 0.88，复核整行可见。
- 测试：新增 `test/unit/tags_test.dart`（7 项）、`test/widget/tags_field_test.dart`（5 项）、`test/golden/typography_golden_test.dart`（2 张字体样张 golden）；`services_test.dart` 增加双族系字体断言与动态取色缓存断言。全量 55 项串行通过。
- 版本 `1.1.0+2`；安装器产物 `dist/AssetVault-M4-Setup-1.1.0.exe`；便携 zip 同步更新。
- 发布：仓库公开，Release `v1.1.0` 附安装包与便携 zip。

