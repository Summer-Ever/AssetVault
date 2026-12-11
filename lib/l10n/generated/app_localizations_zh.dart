// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '资产库';

  @override
  String get appName => 'AssetVault';

  @override
  String appVersion(String version) {
    return '版本 $version';
  }

  @override
  String get titleBarMenu => '菜单';

  @override
  String get titleBarMinimize => '最小化';

  @override
  String get titleBarMaximize => '最大化';

  @override
  String get titleBarRestore => '向下还原';

  @override
  String get titleBarClose => '关闭';

  @override
  String get commonCancel => '取消';

  @override
  String get commonConfirm => '确定';

  @override
  String get commonSave => '保存';

  @override
  String get commonDelete => '删除';

  @override
  String get commonRemove => '移除';

  @override
  String get commonRename => '重命名';

  @override
  String get commonMove => '移动';

  @override
  String get commonClose => '关闭';

  @override
  String get commonRetry => '重试';

  @override
  String get commonOpen => '打开';

  @override
  String get commonLocate => '在资源管理器中显示';

  @override
  String get commonApply => '应用';

  @override
  String get commonReset => '重置';

  @override
  String get commonNone => '无';

  @override
  String get commonUnknown => '未知';

  @override
  String get commonAll => '全部';

  @override
  String get commonSearch => '搜索';

  @override
  String get commonLoading => '正在加载…';

  @override
  String get commonEmpty => '暂无内容';

  @override
  String commonSelectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get commonMoreActions => '更多操作';

  @override
  String get commonExpand => '展开';

  @override
  String get commonCollapse => '折叠';

  @override
  String get trayShow => '显示';

  @override
  String get trayExit => '退出';

  @override
  String get sidebarSmartViews => '智能视图';

  @override
  String get sidebarProjects => '项目';

  @override
  String get sidebarTrash => '回收站';

  @override
  String get smartViewAll => '全部资产';

  @override
  String get smartViewUncategorized => '未归类';

  @override
  String get smartViewRecent => '最近添加';

  @override
  String get smartViewFavorites => '收藏项目';

  @override
  String get smartViewTrash => '回收站';

  @override
  String get sidebarNewProject => '新建项目';

  @override
  String get sidebarNewSubProject => '新建子项目';

  @override
  String get sidebarToggleFavorite => '收藏';

  @override
  String get sidebarTogglePin => '置顶';

  @override
  String get sidebarBindFolder => '绑定文件夹';

  @override
  String get sidebarUnbindFolder => '解绑文件夹';

  @override
  String get sidebarScanFolder => '扫描文件夹';

  @override
  String get sidebarEmptyProjects => '还没有项目';

  @override
  String get sidebarEmptyProjectsHint => '新建一个项目开始整理素材';

  @override
  String get projectName => '名称';

  @override
  String get projectNameHint => '输入项目名称';

  @override
  String get projectDescription => '描述';

  @override
  String get projectDescriptionHint => '可选的描述';

  @override
  String get projectFolder => '项目文件夹';

  @override
  String get projectFolderNone => '未绑定';

  @override
  String projectAssetCount(int count) {
    return '$count 个资产';
  }

  @override
  String get projectNameRequired => '名称不能为空';

  @override
  String projectNameTooLong(int max) {
    return '名称不能超过 $max 个字符';
  }

  @override
  String get projectMoveTitle => '移动项目';

  @override
  String get projectMoveTarget => '目标位置';

  @override
  String get projectMoveRoot => '根目录';

  @override
  String get projectMoveSelfError => '不能移动到自身或其子项目下';

  @override
  String get projectDeleteTitle => '移入回收站';

  @override
  String projectDeleteMessage(String name) {
    return '「$name」及其子项目与资产将移入回收站，可随时还原。';
  }

  @override
  String projectDepthWarning(int depth) {
    return '项目层级已超过 $depth 层，建议保持在 $depth 层以内';
  }

  @override
  String get assetTypeVideo => '视频';

  @override
  String get assetTypeImage => '图片';

  @override
  String get assetTypeAudio => '音频';

  @override
  String get assetTypeDocument => '文档';

  @override
  String get assetTypeOther => '其他';

  @override
  String get assetRoleMaterial => '素材';

  @override
  String get assetRoleOutput => '产出';

  @override
  String get assetRoleReference => '资料';

  @override
  String get assetRoleUncategorized => '未归类';

  @override
  String get assetFieldOriginalName => '原文件名';

  @override
  String get assetFieldAlias => '别名';

  @override
  String get assetFieldAliasHint => '给这个资产起个好记的名字';

  @override
  String get assetFieldNote => '备注';

  @override
  String get assetFieldNoteHint => '补充说明';

  @override
  String get assetFieldTags => '标签';

  @override
  String get assetFieldTagsHint => '输入后按回车或逗号添加';

  @override
  String tagsRemove(String tag) {
    return '移除标签 $tag';
  }

  @override
  String get assetFieldSize => '大小';

  @override
  String get assetFieldDimensions => '尺寸';

  @override
  String get assetFieldDuration => '时长';

  @override
  String get assetFieldModifiedAt => '修改时间';

  @override
  String get assetFieldAddedAt => '加入时间';

  @override
  String get assetFieldPath => '路径';

  @override
  String get assetFieldProject => '所属项目';

  @override
  String get assetFieldRole => '角色';

  @override
  String get assetFieldType => '类型';

  @override
  String get assetMissing => '文件丢失';

  @override
  String get assetMissingHint => '磁盘上找不到该文件，可能已被删除或移动。';

  @override
  String get assetPreviewUnavailable => '无法预览';

  @override
  String get assetPreviewVideoFirstFrame => '视频首帧不可用';

  @override
  String get assetSetAsCover => '设为项目封面';

  @override
  String get assetMoveToTrash => '移入回收站';

  @override
  String get assetRestore => '还原';

  @override
  String get assetDeleteForever => '彻底移除';

  @override
  String assetDeleteForeverMessage(String name) {
    return '将永久移除「$name」的元数据与缩略图，源文件不会被删除。';
  }

  @override
  String assetCountLabel(int count) {
    return '$count 项资产';
  }

  @override
  String get toolbarSearchHint => '搜索名称、别名、备注或标签';

  @override
  String get toolbarFilterType => '类型';

  @override
  String get toolbarFilterRole => '角色';

  @override
  String get toolbarSort => '排序';

  @override
  String get toolbarViewGrid => '卡片视图';

  @override
  String get toolbarViewList => '列表视图';

  @override
  String get toolbarImportFiles => '导入文件';

  @override
  String get toolbarImportFolder => '导入文件夹';

  @override
  String get toolbarClearFilters => '清除筛选';

  @override
  String get sortByName => '名称';

  @override
  String get sortBySize => '大小';

  @override
  String get sortByModifiedAt => '修改时间';

  @override
  String get sortByAddedAt => '加入时间';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';

  @override
  String get browserEmptyTitle => '这里还没有资产';

  @override
  String get browserEmptyHint => '把文件或文件夹拖进窗口，或使用上方的导入按钮。';

  @override
  String get browserEmptyAction => '导入文件';

  @override
  String get browserEmptySearchTitle => '没有匹配的资产';

  @override
  String get browserEmptySearchHint => '换个关键词，或清除筛选条件。';

  @override
  String get browserErrorTitle => '加载失败';

  @override
  String get browserErrorHint => '读取资产时出现问题。';

  @override
  String get browserDropHint => '松开以导入';

  @override
  String get browserLoadingMore => '正在加载更多…';

  @override
  String get inspectorTitle => '检查器';

  @override
  String get inspectorEmpty => '选择一个资产查看详情';

  @override
  String inspectorMultiSelect(int count) {
    return '已选 $count 项';
  }

  @override
  String get inspectorBatchRole => '批量改角色';

  @override
  String get inspectorBatchProject => '批量改归属';

  @override
  String get inspectorBatchTags => '批量加标签';

  @override
  String get inspectorBatchTrash => '移入回收站';

  @override
  String get statusScanIdle => '空闲';

  @override
  String statusScanRunning(int count) {
    return '扫描中 $count 个文件';
  }

  @override
  String get statusScanFailed => '扫描失败';

  @override
  String statusLibraryRoot(String path) {
    return '库根：$path';
  }

  @override
  String statusWatching(int count) {
    return '监听 $count 个文件夹';
  }

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAppearance => '外观';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsDynamicColor => '动态取色';

  @override
  String get settingsDynamicColorHint => '跟随 Windows 个性化强调色；读取失败时使用品牌主题。';

  @override
  String get settingsUiScale => '界面缩放';

  @override
  String get settingsFontScale => '字体缩放';

  @override
  String get settingsFollowSystemFontScale => '跟随系统字号';

  @override
  String get settingsFollowSystemFontScaleHint => '开启后与系统字号叠加，总倍率限制在 80%–200%。';

  @override
  String get settingsDensity => '内容密度';

  @override
  String get settingsDensityCompact => '紧凑';

  @override
  String get settingsDensityStandard => '标准';

  @override
  String get settingsDensityRelaxed => '宽松';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsGeneral => '通用';

  @override
  String get settingsCloseToTray => '关闭到托盘';

  @override
  String get settingsCloseToTrayHint => '点击关闭按钮时隐藏到系统托盘，而不是退出应用。';

  @override
  String get settingsLibrary => '素材库';

  @override
  String get settingsLibraryRoot => '库根目录';

  @override
  String get settingsLibraryRootHint => '元数据与缩略图保存在此目录，源文件不会被移动。';

  @override
  String get settingsChangeLibraryRoot => '更改…';

  @override
  String get settingsOpenLibraryRoot => '打开';

  @override
  String get settingsAbout => '关于';

  @override
  String settingsScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String toastImportedCount(int count) {
    return '已导入 $count 个文件';
  }

  @override
  String toastImportedSkipped(int count, int skipped) {
    return '已导入 $count 个文件，跳过 $skipped 个已登记文件';
  }

  @override
  String get toastImportFailed => '导入失败';

  @override
  String toastScanCompleted(int count) {
    return '扫描完成，新增 $count 个文件';
  }

  @override
  String get toastMovedToTrash => '已移入回收站';

  @override
  String get toastRestored => '已还原';

  @override
  String get toastRemovedForever => '已彻底移除';

  @override
  String get toastUpdated => '已更新';

  @override
  String get toastCopiedPath => '已复制路径';

  @override
  String get toastFolderBound => '已绑定文件夹';

  @override
  String get toastFolderUnbound => '已解绑文件夹';

  @override
  String get toastNothingToScan => '没有可扫描的绑定文件夹';

  @override
  String get toastAssignFailed => '归类失败';

  @override
  String get toastNoProjectSelected => '请先选择目标项目';

  @override
  String get importModeTitle => '导入方式';

  @override
  String get importModeReference => '就地引用';

  @override
  String get importModeReferenceHint => '只记录文件位置，不复制文件。';

  @override
  String get importModeCopy => '导入副本';

  @override
  String get importModeCopyHint => '把文件复制到素材库目录后引用副本。';

  @override
  String get trashTitle => '回收站';

  @override
  String get trashEmpty => '回收站是空的';

  @override
  String get trashEmptyHint => '被移入回收站的项目和资产会出现在这里。';

  @override
  String get trashEmptyAction => '清空回收站';

  @override
  String get trashPurgeTitle => '清空回收站';

  @override
  String get trashPurgeMessage => '将永久移除回收站中的全部元数据，源文件不会被删除。';

  @override
  String fileSizeBytes(int count) {
    return '$count B';
  }

  @override
  String fileSizeKb(String count) {
    return '$count KB';
  }

  @override
  String fileSizeMb(String count) {
    return '$count MB';
  }

  @override
  String fileSizeGb(String count) {
    return '$count GB';
  }

  @override
  String durationSeconds(int count) {
    return '$count 秒';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes 分 $seconds 秒';
  }

  @override
  String dimensionsValue(int width, int height) {
    return '$width × $height';
  }
}
