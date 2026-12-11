# 资产库 AssetVault

本地优先的项目素材 / 产出资产管理器（Flutter + ForUI，Windows 桌面）。

AssetVault 用「项目」做骨架重新组织散落在磁盘各处的文件：默认**就地引用**，库目录只存元数据与缩略图，不搬动、不复制、更不删除你的原文件。

- 平台：Windows x64（Flutter 3.50 / Dart 3.14）
- UI：ForUI（唯一设计系统，shadcn/ui 风格），自绘标题栏
- 当前版本：1.1.0

## 功能

- **项目树**：无限层级（实用 4 层）、新建 / 重命名 / 移动（防环）/ 收藏 / 置顶 / 回收站软删除与还原。
- **智能视图**：全部 / 未归类 / 最近 / 收藏。
- **资产登记**：拖拽导入、对话框导入、文件夹递归扫描（已登记路径跳过）；导入策略可选「就地引用」或「复制进库」。
- **元数据**：别名、备注、多标签（逗号或回车添加，chip 可单个删除）、角色（素材 / 产出 / 资料 / 未归类）、归属项目、大小 / 尺寸 / 时长 / 时间。
- **检索**：按名称 / 别名 / 备注 / 任意标签搜索，类型与角色筛选，四种排序 × 升降序。
- **视图**：虚拟化卡片网格与紧凑列表，Ctrl / Shift 多选、框选、Ctrl+A、Esc，右键菜单。
- **检查器**：预览、即时编辑、定位到资源管理器、系统默认程序打开、设为项目封面。
- **文件监听**：绑定文件夹下新增 / 修改 / 删除 / 移动增量更新；文件消失标「丢失」而非静默消失。
- **外观**：跟随系统 / 浅色 / 深色主题，可选跟随 Windows 强调色；界面缩放 80–150%、字体缩放 80–200%、内容密度三档；中英双语。
- **系统整合**：单实例、关闭到托盘、托盘菜单、自绘标题栏（保留 Win11 Snap Layouts）。

## 界面结构

```
┌─────────────────────────────────────────────────────────────┐
│ 自绘标题栏（应用名 · 窗口控制 · Snap Layouts）                 │
├───────────┬─────────────────────────────────┬───────────────┤
│ 智能视图   │ 搜索 / 类型 / 角色 / 排序 / 视图切换 │ 检查器         │
│ 项目树     │ 虚拟化卡片网格 / 紧凑列表          │ 预览 · 编辑    │
├───────────┴─────────────────────────────────┴───────────────┤
│ 状态栏：计数 · 扫描状态 · 库根                                  │
└─────────────────────────────────────────────────────────────┘
```

## 安装

- **安装包**：`AssetVault-M4-Setup-1.1.0.exe`（Inno Setup，用户级安装，无需管理员权限，默认装到 `%LOCALAPPDATA%\Programs\AssetVault-M4`；卸载只移除程序文件，**不删除**用户库数据）。
- **便携版**：`AssetVault-M4-1.1.0-windows-portable.zip`（解压即用）。

## 从源码构建

需要 Flutter 3.50+、Visual Studio 桌面开发工作负载、Inno Setup 6（仅安装包需要）。

```bash
flutter pub get
flutter analyze                 # 静态检查，零问题
flutter test -j 1               # 串行全量测试（含 golden）
flutter build windows --release
# ISCC.exe 位于 Inno Setup 6 安装目录（常见为 %LOCALAPPDATA%\Programs\Inno Setup 6 或 C:\Program Files (x86)\Inno Setup 6）
ISCC.exe windows\installer\assetvault_m4.iss
```

中文长路径下构建失败时，可先用 `subst` 建一个临时盘符映射到工程目录再构建。

## 目录结构

```
lib/
  app/          应用壳、标题栏、对话框、多标签输入组件
  core/         模型、SQLite 数据库、仓储、扫描与媒体探测服务
  design/       布局 token（ThemeExtension）
  features/     侧栏、浏览器（网格/列表）、检查器、设置
  l10n/         ARB 与生成的本地化代码
  platform/     Windows 平台通道（强调色读取等）
  state/        外观、库、选择等控制器
  theme/        ForUI 主题与双族系字体
test/
  golden/       离屏 golden（界面状态 + 字体样张）
  unit/         模型 / 仓储 / 服务测试
  widget/       组件测试
windows/        原生 runner 与 Inno Setup 脚本
docs/           PRD、架构、研究笔记、假设、开发日志、测试报告
```

## 数据安全

- 元数据（SQLite）与源文件分离；任何路径都**不物理删除**用户的源文件。
- 不写注册表、不写开机自启。
- 回收站为软删除，可还原。

## 文档

- [docs/PRD.md](docs/PRD.md) — 产品需求与验收口径
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 架构与分层
- [docs/RESEARCH.md](docs/RESEARCH.md) — 调研笔记
- [docs/ASSUMPTIONS.md](docs/ASSUMPTIONS.md) — 假设与取舍
- [docs/DEV_LOG.md](docs/DEV_LOG.md) — 开发日志
- [docs/TEST_REPORT.md](docs/TEST_REPORT.md) — 测试与构建报告

## 许可

字体随应用分发，各自保留原许可：Inter（`packages/forui` 内）、Noto Sans SC / Noto Serif SC（`assets/fonts/NotoCJK-LICENSE.txt`）、Source Serif 4（`assets/fonts/SourceSerif4-LICENSE.md`）。
