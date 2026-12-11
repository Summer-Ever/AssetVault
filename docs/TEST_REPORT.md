# 测试与构建报告（TEST_REPORT）

日期：2026-12-11
版本：1.1.0+2
工程：AssetVault-M4（Flutter 3.50.2 / Dart 3.14.2，Windows x64，Inno Setup 6）

## 1. 命令原文与结果

| 步骤 | 命令 | 结果 |
| --- | --- | --- |
| 静态检查 | `flutter analyze` | `No issues found! (ran in 4.0s)`，exit 0 |
| 全量测试（串行） | `flutter test -j 1` | `00:42 +55: All tests passed!`，exit 0 |
| Golden 更新 | `flutter test --concurrency=1 --update-goldens test/golden` | 18/18 通过，exit 0（更新后用不带 `--update-goldens` 的全量测试复核通过） |
| Release 构建 | `flutter build windows --release`（在 `subst` 映射盘下执行，无管道） | `√ Built build\windows\x64\runner\Release\AssetVault-M4.exe`，**exit 0**，耗时 260.4 s |
| 安装器编译 | `ISCC.exe windows\installer\assetvault_m4.iss` | `Successful compile (8.422 sec)`，**exit 0**（只编译，未运行） |

## 2. 测试统计

- 总计 **55** 项，全部通过，0 失败、0 跳过。
- 分布：`test/golden/golden_test.dart` 16 项；`test/golden/typography_golden_test.dart` 2 项；`test/unit/repository_test.dart` 6 项；`test/unit/services_test.dart` 19 项；`test/unit/tags_test.dart` 7 项；`test/widget/tags_field_test.dart` 5 项。
- 测试串行执行（`-j 1` / `--concurrency=1`），无并发。
- 测试数据全部落在系统临时目录（固定路径 `Directory.systemTemp/assetvault_golden`），不触碰真实用户库、不写注册表、不改自启项。

覆盖内容：项目树与防环、回收站软删除/还原、资产去重/筛选/排序/分页、批量改角色/归属/标签、丢失标记、类型判定、媒体探测（PNG/GIF/BMP/JPEG/MP4）、递归扫描与库目录跳过、引用模式与复制模式导入、导入失败返回错误、文件夹监听、主题相等性、动态取色覆盖与缓存、双族系字体（display 衬线 / body 无衬线）、布局 token 缩放与钳制、外观控制器持久化与恢复、编码器往返；多标签的规范化/去重/不可变性、批量追加不覆盖、整体替换、按任一标签搜索；多标签输入框的逗号添加、回车添加与清空、重复标签去重、chip 单个删除、空输入回车提交。

## 3. 1.1.0 变更对应的测试与 golden

### 3.1 多标签

- 单元测试 `test/unit/tags_test.dart`（7 项）：`Asset.normalizeTagList` / `normalizeTags` / `mergeTags` 的去空白、去重、保序与不可变性；仓储层写入/读回多标签、`addTags` 追加不覆盖不重复、`updateMetadata` 整体替换、按任一标签搜索命中。
- 组件测试 `test/widget/tags_field_test.dart`（5 项）：`TagsField` 的逗号添加（逗号后文本留在输入框）、回车添加并清空、多个标签逐个添加且去重、点击 chip 的 ✕ 移除单个标签、输入框为空时回车触发提交回调。

### 3.2 衬线字体

- 单元测试（`test/unit/services_test.dart`）：断言 `typography.display.md.fontFamily == 'SourceSerif4'`、回退族系含 `NotoSerifSC`；`typography.body.md.fontFamily == 'packages/forui/Inter'`、回退族系含 `NotoSansSC`。
- 新增 golden `typography_specimen_light.png` / `typography_specimen_dark.png`：同一段中英文分别用 `display.xl/lg/md/sm` 与 `body.md/sm/xs` 渲染，**肉眼可见 display 为衬线、body 为无衬线**。

### 3.3 Golden 清单（`test/golden/goldens/`，共 18 张入库）

| 文件 | 状态 |
| --- | --- |
| `shell_empty_light_100.png` | 空态 · 浅色 · 100%（空态大标题改衬线） |
| `shell_empty_dark_100.png` | 空态 · 深色 · 100%（同上） |
| `shell_loading_light_100.png` | 加载态 · 浅色 · 100% |
| `shell_loading_dark_100.png` | 加载态 · 深色 · 100% |
| `shell_error_light_100.png` | 错误态 · 浅色 · 100% |
| `shell_error_dark_100.png` | 错误态 · 深色 · 100% |
| `shell_ready_grid_light_100.png` | 卡片网格 · 浅色 · 100% · 单选 |
| `shell_ready_grid_dark_100.png` | 卡片网格 · 深色 · 100% · 单选 |
| `shell_ready_list_light_100.png` | 紧凑列表 · 浅色 · 100% · 多选 3 项（名称下方新增标签行） |
| `shell_ready_list_dark_100.png` | 紧凑列表 · 深色 · 100% · 多选 3 项（同上） |
| `shell_ready_grid_light_ui150.png` | 卡片网格 · 浅色 · 界面缩放 150% |
| `shell_ready_grid_dark_ui150.png` | 卡片网格 · 深色 · 界面缩放 150% |
| `shell_ready_grid_light_font200.png` | 卡片网格 · 浅色 · 字体缩放 200% |
| `shell_ready_grid_light_compact.png` | 卡片网格 · 浅色 · 紧凑密度 |
| `settings_light_100.png` | 设置对话框 · 浅色 · 100%（标题与分区标题改衬线） |
| `settings_dark_100.png` | 设置对话框 · 深色 · 100%（同上） |
| `typography_specimen_light.png` | 字体样张 · 浅色（**新增**） |
| `typography_specimen_dark.png` | 字体样张 · 深色（**新增**） |

出图方式：`flutter test` 离屏 golden（`matchesGoldenFile`），真实字体经 `FontLoader` 注入（Inter / Noto Sans SC / Source Serif 4 / Noto Serif SC / Lucide）。**未启动 exe、未弹窗、未做外部截图。**

自审（逐张查看 `shell_ready_grid_light_100`、`shell_ready_list_light_100`、`shell_ready_grid_light_font200`、`shell_empty_dark_100`、`settings_light_100`、`settings_dark_100`、`typography_specimen_light`）：衬线标题清晰可见、标签 chip 位于输入框下方且无溢出、亮暗配色正确、设置对话框「关闭到托盘」整行可见、字体 200% 下工具栏自动两行。

## 4. 产物（1.1.0）

| 产物 | 路径（相对工程根） | 大小 | 时间戳 | SHA-256 |
| --- | --- | --- | --- | --- |
| 安装器 | `dist/AssetVault-M4-Setup-1.1.0.exe` | 49,375,341 B | 2026-12-11 12:19 | `15396ea4a638e9c3df2b510a4366289f25fd99d19042e70f639302e0810f782a` |
| 便携 zip | `dist/AssetVault-M4-1.1.0-windows-portable.zip` | 51,790,357 B | 2026-12-11 12:19 | `4c26bb5dcd5591f724060a05fe8b8245bc71fe3b256f5bed976a97a136ead052` |
| 可执行文件 | `build/windows/x64/runner/Release/AssetVault-M4.exe` | 164,352 B | 2026-12-11 12:19 | — |

两份产物已拷贝到本地交付目录（同名文件），并作为 GitHub Release `v1.1.0` 的 assets 上传。

安装器要点：`PrivilegesRequired=lowest`，默认目录 `{localappdata}\Programs\AssetVault-M4`，`ArchitecturesAllowed=x64`；**卸载不删除用户库数据**（脚本中没有任何删除库根目录的指令）；无注册表自启项。

## 5. 图标

- `assets/images/app_icon.png` 替换为 1024×1024 的新图标（深色底三张卡片叠加）。
- `windows/runner/resources/app_icon.ico` 由 PIL 重新生成为**合法 PNG-in-ICO**，含 7 档尺寸（16/24/32/48/64/128/256），71,770 B。1.0.0 首次构建曾因旧 DIB 结构报 `RC2176`，本次构建 exit 0，未复现。

## 6. 未完成项与风险

- **未运行过 exe**（按硬约束禁止启动）。运行时行为（窗口自绘标题栏、托盘、单实例、文件监听、动态取色读取注册表、多标签交互的真实手感、安装器安装/卸载流程）**均未实机验证**，属于待用户确认项；本报告的结论仅覆盖静态检查、自动化测试、离屏 golden 与构建产物。
- 动态取色的 C++ 通道（`assetvault_m4/accent`）已随 release 构建编译通过，但未运行验证返回值。
- 视频/音频缩略图使用 Lucide 占位图标，未接入 FFmpeg 等外部解码器；时长与尺寸为尽力而为，读取失败显示「未知」。
- 内容密度只影响垂直节奏 token，卡片与行的基础高度不随密度变化。
- 库根目录在设置中修改后需重启应用生效，当前会话不会迁移既有库数据。
- 安装器界面为英文（Inno Setup 6 未提供简体中文语言包）；应用本体默认中文。
- 大数据量（1 万文件）性能未做实测，仅通过虚拟化列表/网格 + 分页加载保证结构上不卡顿。
- `tool/generate_icons.dart` 为 1.0.0 的程序化图标生成脚本，1.1.0 的图标改由设计稿（`tool/icon_source/`，未入库）经 PIL 生成，该脚本已标注废弃。
