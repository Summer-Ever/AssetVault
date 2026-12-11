import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'资产库'**
  String get appTitle;

  /// No description provided for @appName.
  ///
  /// In zh, this message translates to:
  /// **'AssetVault'**
  String get appName;

  /// No description provided for @appVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本 {version}'**
  String appVersion(String version);

  /// No description provided for @titleBarMenu.
  ///
  /// In zh, this message translates to:
  /// **'菜单'**
  String get titleBarMenu;

  /// No description provided for @titleBarMinimize.
  ///
  /// In zh, this message translates to:
  /// **'最小化'**
  String get titleBarMinimize;

  /// No description provided for @titleBarMaximize.
  ///
  /// In zh, this message translates to:
  /// **'最大化'**
  String get titleBarMaximize;

  /// No description provided for @titleBarRestore.
  ///
  /// In zh, this message translates to:
  /// **'向下还原'**
  String get titleBarRestore;

  /// No description provided for @titleBarClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get titleBarClose;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get commonDelete;

  /// No description provided for @commonRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get commonRemove;

  /// No description provided for @commonRename.
  ///
  /// In zh, this message translates to:
  /// **'重命名'**
  String get commonRename;

  /// No description provided for @commonMove.
  ///
  /// In zh, this message translates to:
  /// **'移动'**
  String get commonMove;

  /// No description provided for @commonClose.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get commonRetry;

  /// No description provided for @commonOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get commonOpen;

  /// No description provided for @commonLocate.
  ///
  /// In zh, this message translates to:
  /// **'在资源管理器中显示'**
  String get commonLocate;

  /// No description provided for @commonApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get commonApply;

  /// No description provided for @commonReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get commonReset;

  /// No description provided for @commonNone.
  ///
  /// In zh, this message translates to:
  /// **'无'**
  String get commonNone;

  /// No description provided for @commonUnknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get commonUnknown;

  /// No description provided for @commonAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get commonAll;

  /// No description provided for @commonSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get commonSearch;

  /// No description provided for @commonLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在加载…'**
  String get commonLoading;

  /// No description provided for @commonEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无内容'**
  String get commonEmpty;

  /// No description provided for @commonSelectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 项'**
  String commonSelectedCount(int count);

  /// No description provided for @commonMoreActions.
  ///
  /// In zh, this message translates to:
  /// **'更多操作'**
  String get commonMoreActions;

  /// No description provided for @commonExpand.
  ///
  /// In zh, this message translates to:
  /// **'展开'**
  String get commonExpand;

  /// No description provided for @commonCollapse.
  ///
  /// In zh, this message translates to:
  /// **'折叠'**
  String get commonCollapse;

  /// No description provided for @trayShow.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get trayShow;

  /// No description provided for @trayExit.
  ///
  /// In zh, this message translates to:
  /// **'退出'**
  String get trayExit;

  /// No description provided for @sidebarSmartViews.
  ///
  /// In zh, this message translates to:
  /// **'智能视图'**
  String get sidebarSmartViews;

  /// No description provided for @sidebarProjects.
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get sidebarProjects;

  /// No description provided for @sidebarTrash.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get sidebarTrash;

  /// No description provided for @smartViewAll.
  ///
  /// In zh, this message translates to:
  /// **'全部资产'**
  String get smartViewAll;

  /// No description provided for @smartViewUncategorized.
  ///
  /// In zh, this message translates to:
  /// **'未归类'**
  String get smartViewUncategorized;

  /// No description provided for @smartViewRecent.
  ///
  /// In zh, this message translates to:
  /// **'最近添加'**
  String get smartViewRecent;

  /// No description provided for @smartViewFavorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏项目'**
  String get smartViewFavorites;

  /// No description provided for @smartViewTrash.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get smartViewTrash;

  /// No description provided for @sidebarNewProject.
  ///
  /// In zh, this message translates to:
  /// **'新建项目'**
  String get sidebarNewProject;

  /// No description provided for @sidebarNewSubProject.
  ///
  /// In zh, this message translates to:
  /// **'新建子项目'**
  String get sidebarNewSubProject;

  /// No description provided for @sidebarToggleFavorite.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get sidebarToggleFavorite;

  /// No description provided for @sidebarTogglePin.
  ///
  /// In zh, this message translates to:
  /// **'置顶'**
  String get sidebarTogglePin;

  /// No description provided for @sidebarBindFolder.
  ///
  /// In zh, this message translates to:
  /// **'绑定文件夹'**
  String get sidebarBindFolder;

  /// No description provided for @sidebarUnbindFolder.
  ///
  /// In zh, this message translates to:
  /// **'解绑文件夹'**
  String get sidebarUnbindFolder;

  /// No description provided for @sidebarScanFolder.
  ///
  /// In zh, this message translates to:
  /// **'扫描文件夹'**
  String get sidebarScanFolder;

  /// No description provided for @sidebarEmptyProjects.
  ///
  /// In zh, this message translates to:
  /// **'还没有项目'**
  String get sidebarEmptyProjects;

  /// No description provided for @sidebarEmptyProjectsHint.
  ///
  /// In zh, this message translates to:
  /// **'新建一个项目开始整理素材'**
  String get sidebarEmptyProjectsHint;

  /// No description provided for @projectName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get projectName;

  /// No description provided for @projectNameHint.
  ///
  /// In zh, this message translates to:
  /// **'输入项目名称'**
  String get projectNameHint;

  /// No description provided for @projectDescription.
  ///
  /// In zh, this message translates to:
  /// **'描述'**
  String get projectDescription;

  /// No description provided for @projectDescriptionHint.
  ///
  /// In zh, this message translates to:
  /// **'可选的描述'**
  String get projectDescriptionHint;

  /// No description provided for @projectFolder.
  ///
  /// In zh, this message translates to:
  /// **'项目文件夹'**
  String get projectFolder;

  /// No description provided for @projectFolderNone.
  ///
  /// In zh, this message translates to:
  /// **'未绑定'**
  String get projectFolderNone;

  /// No description provided for @projectAssetCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个资产'**
  String projectAssetCount(int count);

  /// No description provided for @projectNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'名称不能为空'**
  String get projectNameRequired;

  /// No description provided for @projectNameTooLong.
  ///
  /// In zh, this message translates to:
  /// **'名称不能超过 {max} 个字符'**
  String projectNameTooLong(int max);

  /// No description provided for @projectMoveTitle.
  ///
  /// In zh, this message translates to:
  /// **'移动项目'**
  String get projectMoveTitle;

  /// No description provided for @projectMoveTarget.
  ///
  /// In zh, this message translates to:
  /// **'目标位置'**
  String get projectMoveTarget;

  /// No description provided for @projectMoveRoot.
  ///
  /// In zh, this message translates to:
  /// **'根目录'**
  String get projectMoveRoot;

  /// No description provided for @projectMoveSelfError.
  ///
  /// In zh, this message translates to:
  /// **'不能移动到自身或其子项目下'**
  String get projectMoveSelfError;

  /// No description provided for @projectDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'移入回收站'**
  String get projectDeleteTitle;

  /// No description provided for @projectDeleteMessage.
  ///
  /// In zh, this message translates to:
  /// **'「{name}」及其子项目与资产将移入回收站，可随时还原。'**
  String projectDeleteMessage(String name);

  /// No description provided for @projectDepthWarning.
  ///
  /// In zh, this message translates to:
  /// **'项目层级已超过 {depth} 层，建议保持在 {depth} 层以内'**
  String projectDepthWarning(int depth);

  /// No description provided for @assetTypeVideo.
  ///
  /// In zh, this message translates to:
  /// **'视频'**
  String get assetTypeVideo;

  /// No description provided for @assetTypeImage.
  ///
  /// In zh, this message translates to:
  /// **'图片'**
  String get assetTypeImage;

  /// No description provided for @assetTypeAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get assetTypeAudio;

  /// No description provided for @assetTypeDocument.
  ///
  /// In zh, this message translates to:
  /// **'文档'**
  String get assetTypeDocument;

  /// No description provided for @assetTypeOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get assetTypeOther;

  /// No description provided for @assetRoleMaterial.
  ///
  /// In zh, this message translates to:
  /// **'素材'**
  String get assetRoleMaterial;

  /// No description provided for @assetRoleOutput.
  ///
  /// In zh, this message translates to:
  /// **'产出'**
  String get assetRoleOutput;

  /// No description provided for @assetRoleReference.
  ///
  /// In zh, this message translates to:
  /// **'资料'**
  String get assetRoleReference;

  /// No description provided for @assetRoleUncategorized.
  ///
  /// In zh, this message translates to:
  /// **'未归类'**
  String get assetRoleUncategorized;

  /// No description provided for @assetFieldOriginalName.
  ///
  /// In zh, this message translates to:
  /// **'原文件名'**
  String get assetFieldOriginalName;

  /// No description provided for @assetFieldAlias.
  ///
  /// In zh, this message translates to:
  /// **'别名'**
  String get assetFieldAlias;

  /// No description provided for @assetFieldAliasHint.
  ///
  /// In zh, this message translates to:
  /// **'给这个资产起个好记的名字'**
  String get assetFieldAliasHint;

  /// No description provided for @assetFieldNote.
  ///
  /// In zh, this message translates to:
  /// **'备注'**
  String get assetFieldNote;

  /// No description provided for @assetFieldNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'补充说明'**
  String get assetFieldNoteHint;

  /// No description provided for @assetFieldTags.
  ///
  /// In zh, this message translates to:
  /// **'标签'**
  String get assetFieldTags;

  /// No description provided for @assetFieldTagsHint.
  ///
  /// In zh, this message translates to:
  /// **'输入后按回车或逗号添加'**
  String get assetFieldTagsHint;

  /// No description provided for @tagsRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除标签 {tag}'**
  String tagsRemove(String tag);

  /// No description provided for @assetFieldSize.
  ///
  /// In zh, this message translates to:
  /// **'大小'**
  String get assetFieldSize;

  /// No description provided for @assetFieldDimensions.
  ///
  /// In zh, this message translates to:
  /// **'尺寸'**
  String get assetFieldDimensions;

  /// No description provided for @assetFieldDuration.
  ///
  /// In zh, this message translates to:
  /// **'时长'**
  String get assetFieldDuration;

  /// No description provided for @assetFieldModifiedAt.
  ///
  /// In zh, this message translates to:
  /// **'修改时间'**
  String get assetFieldModifiedAt;

  /// No description provided for @assetFieldAddedAt.
  ///
  /// In zh, this message translates to:
  /// **'加入时间'**
  String get assetFieldAddedAt;

  /// No description provided for @assetFieldPath.
  ///
  /// In zh, this message translates to:
  /// **'路径'**
  String get assetFieldPath;

  /// No description provided for @assetFieldProject.
  ///
  /// In zh, this message translates to:
  /// **'所属项目'**
  String get assetFieldProject;

  /// No description provided for @assetFieldRole.
  ///
  /// In zh, this message translates to:
  /// **'角色'**
  String get assetFieldRole;

  /// No description provided for @assetFieldType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get assetFieldType;

  /// No description provided for @assetMissing.
  ///
  /// In zh, this message translates to:
  /// **'文件丢失'**
  String get assetMissing;

  /// No description provided for @assetMissingHint.
  ///
  /// In zh, this message translates to:
  /// **'磁盘上找不到该文件，可能已被删除或移动。'**
  String get assetMissingHint;

  /// No description provided for @assetPreviewUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'无法预览'**
  String get assetPreviewUnavailable;

  /// No description provided for @assetPreviewVideoFirstFrame.
  ///
  /// In zh, this message translates to:
  /// **'视频首帧不可用'**
  String get assetPreviewVideoFirstFrame;

  /// No description provided for @assetSetAsCover.
  ///
  /// In zh, this message translates to:
  /// **'设为项目封面'**
  String get assetSetAsCover;

  /// No description provided for @assetMoveToTrash.
  ///
  /// In zh, this message translates to:
  /// **'移入回收站'**
  String get assetMoveToTrash;

  /// No description provided for @assetRestore.
  ///
  /// In zh, this message translates to:
  /// **'还原'**
  String get assetRestore;

  /// No description provided for @assetDeleteForever.
  ///
  /// In zh, this message translates to:
  /// **'彻底移除'**
  String get assetDeleteForever;

  /// No description provided for @assetDeleteForeverMessage.
  ///
  /// In zh, this message translates to:
  /// **'将永久移除「{name}」的元数据与缩略图，源文件不会被删除。'**
  String assetDeleteForeverMessage(String name);

  /// No description provided for @assetCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'{count} 项资产'**
  String assetCountLabel(int count);

  /// No description provided for @toolbarSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索名称、别名、备注或标签'**
  String get toolbarSearchHint;

  /// No description provided for @toolbarFilterType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get toolbarFilterType;

  /// No description provided for @toolbarFilterRole.
  ///
  /// In zh, this message translates to:
  /// **'角色'**
  String get toolbarFilterRole;

  /// No description provided for @toolbarSort.
  ///
  /// In zh, this message translates to:
  /// **'排序'**
  String get toolbarSort;

  /// No description provided for @toolbarViewGrid.
  ///
  /// In zh, this message translates to:
  /// **'卡片视图'**
  String get toolbarViewGrid;

  /// No description provided for @toolbarViewList.
  ///
  /// In zh, this message translates to:
  /// **'列表视图'**
  String get toolbarViewList;

  /// No description provided for @toolbarImportFiles.
  ///
  /// In zh, this message translates to:
  /// **'导入文件'**
  String get toolbarImportFiles;

  /// No description provided for @toolbarImportFolder.
  ///
  /// In zh, this message translates to:
  /// **'导入文件夹'**
  String get toolbarImportFolder;

  /// No description provided for @toolbarClearFilters.
  ///
  /// In zh, this message translates to:
  /// **'清除筛选'**
  String get toolbarClearFilters;

  /// No description provided for @sortByName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get sortByName;

  /// No description provided for @sortBySize.
  ///
  /// In zh, this message translates to:
  /// **'大小'**
  String get sortBySize;

  /// No description provided for @sortByModifiedAt.
  ///
  /// In zh, this message translates to:
  /// **'修改时间'**
  String get sortByModifiedAt;

  /// No description provided for @sortByAddedAt.
  ///
  /// In zh, this message translates to:
  /// **'加入时间'**
  String get sortByAddedAt;

  /// No description provided for @sortAscending.
  ///
  /// In zh, this message translates to:
  /// **'升序'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In zh, this message translates to:
  /// **'降序'**
  String get sortDescending;

  /// No description provided for @browserEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'这里还没有资产'**
  String get browserEmptyTitle;

  /// No description provided for @browserEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'把文件或文件夹拖进窗口，或使用上方的导入按钮。'**
  String get browserEmptyHint;

  /// No description provided for @browserEmptyAction.
  ///
  /// In zh, this message translates to:
  /// **'导入文件'**
  String get browserEmptyAction;

  /// No description provided for @browserEmptySearchTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的资产'**
  String get browserEmptySearchTitle;

  /// No description provided for @browserEmptySearchHint.
  ///
  /// In zh, this message translates to:
  /// **'换个关键词，或清除筛选条件。'**
  String get browserEmptySearchHint;

  /// No description provided for @browserErrorTitle.
  ///
  /// In zh, this message translates to:
  /// **'加载失败'**
  String get browserErrorTitle;

  /// No description provided for @browserErrorHint.
  ///
  /// In zh, this message translates to:
  /// **'读取资产时出现问题。'**
  String get browserErrorHint;

  /// No description provided for @browserDropHint.
  ///
  /// In zh, this message translates to:
  /// **'松开以导入'**
  String get browserDropHint;

  /// No description provided for @browserLoadingMore.
  ///
  /// In zh, this message translates to:
  /// **'正在加载更多…'**
  String get browserLoadingMore;

  /// No description provided for @inspectorTitle.
  ///
  /// In zh, this message translates to:
  /// **'检查器'**
  String get inspectorTitle;

  /// No description provided for @inspectorEmpty.
  ///
  /// In zh, this message translates to:
  /// **'选择一个资产查看详情'**
  String get inspectorEmpty;

  /// No description provided for @inspectorMultiSelect.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 项'**
  String inspectorMultiSelect(int count);

  /// No description provided for @inspectorBatchRole.
  ///
  /// In zh, this message translates to:
  /// **'批量改角色'**
  String get inspectorBatchRole;

  /// No description provided for @inspectorBatchProject.
  ///
  /// In zh, this message translates to:
  /// **'批量改归属'**
  String get inspectorBatchProject;

  /// No description provided for @inspectorBatchTags.
  ///
  /// In zh, this message translates to:
  /// **'批量加标签'**
  String get inspectorBatchTags;

  /// No description provided for @inspectorBatchTrash.
  ///
  /// In zh, this message translates to:
  /// **'移入回收站'**
  String get inspectorBatchTrash;

  /// No description provided for @statusScanIdle.
  ///
  /// In zh, this message translates to:
  /// **'空闲'**
  String get statusScanIdle;

  /// No description provided for @statusScanRunning.
  ///
  /// In zh, this message translates to:
  /// **'扫描中 {count} 个文件'**
  String statusScanRunning(int count);

  /// No description provided for @statusScanFailed.
  ///
  /// In zh, this message translates to:
  /// **'扫描失败'**
  String get statusScanFailed;

  /// No description provided for @statusLibraryRoot.
  ///
  /// In zh, this message translates to:
  /// **'库根：{path}'**
  String statusLibraryRoot(String path);

  /// No description provided for @statusWatching.
  ///
  /// In zh, this message translates to:
  /// **'监听 {count} 个文件夹'**
  String statusWatching(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get settingsThemeDark;

  /// No description provided for @settingsDynamicColor.
  ///
  /// In zh, this message translates to:
  /// **'动态取色'**
  String get settingsDynamicColor;

  /// No description provided for @settingsDynamicColorHint.
  ///
  /// In zh, this message translates to:
  /// **'跟随 Windows 个性化强调色；读取失败时使用品牌主题。'**
  String get settingsDynamicColorHint;

  /// No description provided for @settingsUiScale.
  ///
  /// In zh, this message translates to:
  /// **'界面缩放'**
  String get settingsUiScale;

  /// No description provided for @settingsFontScale.
  ///
  /// In zh, this message translates to:
  /// **'字体缩放'**
  String get settingsFontScale;

  /// No description provided for @settingsFollowSystemFontScale.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统字号'**
  String get settingsFollowSystemFontScale;

  /// No description provided for @settingsFollowSystemFontScaleHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后与系统字号叠加，总倍率限制在 80%–200%。'**
  String get settingsFollowSystemFontScaleHint;

  /// No description provided for @settingsDensity.
  ///
  /// In zh, this message translates to:
  /// **'内容密度'**
  String get settingsDensity;

  /// No description provided for @settingsDensityCompact.
  ///
  /// In zh, this message translates to:
  /// **'紧凑'**
  String get settingsDensityCompact;

  /// No description provided for @settingsDensityStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get settingsDensityStandard;

  /// No description provided for @settingsDensityRelaxed.
  ///
  /// In zh, this message translates to:
  /// **'宽松'**
  String get settingsDensityRelaxed;

  /// No description provided for @settingsLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get settingsLanguageZh;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsGeneral.
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get settingsGeneral;

  /// No description provided for @settingsCloseToTray.
  ///
  /// In zh, this message translates to:
  /// **'关闭到托盘'**
  String get settingsCloseToTray;

  /// No description provided for @settingsCloseToTrayHint.
  ///
  /// In zh, this message translates to:
  /// **'点击关闭按钮时隐藏到系统托盘，而不是退出应用。'**
  String get settingsCloseToTrayHint;

  /// No description provided for @settingsLibrary.
  ///
  /// In zh, this message translates to:
  /// **'素材库'**
  String get settingsLibrary;

  /// No description provided for @settingsLibraryRoot.
  ///
  /// In zh, this message translates to:
  /// **'库根目录'**
  String get settingsLibraryRoot;

  /// No description provided for @settingsLibraryRootHint.
  ///
  /// In zh, this message translates to:
  /// **'元数据与缩略图保存在此目录，源文件不会被移动。'**
  String get settingsLibraryRootHint;

  /// No description provided for @settingsChangeLibraryRoot.
  ///
  /// In zh, this message translates to:
  /// **'更改…'**
  String get settingsChangeLibraryRoot;

  /// No description provided for @settingsOpenLibraryRoot.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get settingsOpenLibraryRoot;

  /// No description provided for @settingsAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get settingsAbout;

  /// No description provided for @settingsScaleValue.
  ///
  /// In zh, this message translates to:
  /// **'{percent}%'**
  String settingsScaleValue(int percent);

  /// No description provided for @toastImportedCount.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {count} 个文件'**
  String toastImportedCount(int count);

  /// No description provided for @toastImportedSkipped.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {count} 个文件，跳过 {skipped} 个已登记文件'**
  String toastImportedSkipped(int count, int skipped);

  /// No description provided for @toastImportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入失败'**
  String get toastImportFailed;

  /// No description provided for @toastScanCompleted.
  ///
  /// In zh, this message translates to:
  /// **'扫描完成，新增 {count} 个文件'**
  String toastScanCompleted(int count);

  /// No description provided for @toastMovedToTrash.
  ///
  /// In zh, this message translates to:
  /// **'已移入回收站'**
  String get toastMovedToTrash;

  /// No description provided for @toastRestored.
  ///
  /// In zh, this message translates to:
  /// **'已还原'**
  String get toastRestored;

  /// No description provided for @toastRemovedForever.
  ///
  /// In zh, this message translates to:
  /// **'已彻底移除'**
  String get toastRemovedForever;

  /// No description provided for @toastUpdated.
  ///
  /// In zh, this message translates to:
  /// **'已更新'**
  String get toastUpdated;

  /// No description provided for @toastCopiedPath.
  ///
  /// In zh, this message translates to:
  /// **'已复制路径'**
  String get toastCopiedPath;

  /// No description provided for @toastFolderBound.
  ///
  /// In zh, this message translates to:
  /// **'已绑定文件夹'**
  String get toastFolderBound;

  /// No description provided for @toastFolderUnbound.
  ///
  /// In zh, this message translates to:
  /// **'已解绑文件夹'**
  String get toastFolderUnbound;

  /// No description provided for @toastNothingToScan.
  ///
  /// In zh, this message translates to:
  /// **'没有可扫描的绑定文件夹'**
  String get toastNothingToScan;

  /// No description provided for @toastAssignFailed.
  ///
  /// In zh, this message translates to:
  /// **'归类失败'**
  String get toastAssignFailed;

  /// No description provided for @toastNoProjectSelected.
  ///
  /// In zh, this message translates to:
  /// **'请先选择目标项目'**
  String get toastNoProjectSelected;

  /// No description provided for @importModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入方式'**
  String get importModeTitle;

  /// No description provided for @importModeReference.
  ///
  /// In zh, this message translates to:
  /// **'就地引用'**
  String get importModeReference;

  /// No description provided for @importModeReferenceHint.
  ///
  /// In zh, this message translates to:
  /// **'只记录文件位置，不复制文件。'**
  String get importModeReferenceHint;

  /// No description provided for @importModeCopy.
  ///
  /// In zh, this message translates to:
  /// **'导入副本'**
  String get importModeCopy;

  /// No description provided for @importModeCopyHint.
  ///
  /// In zh, this message translates to:
  /// **'把文件复制到素材库目录后引用副本。'**
  String get importModeCopyHint;

  /// No description provided for @trashTitle.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get trashTitle;

  /// No description provided for @trashEmpty.
  ///
  /// In zh, this message translates to:
  /// **'回收站是空的'**
  String get trashEmpty;

  /// No description provided for @trashEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'被移入回收站的项目和资产会出现在这里。'**
  String get trashEmptyHint;

  /// No description provided for @trashEmptyAction.
  ///
  /// In zh, this message translates to:
  /// **'清空回收站'**
  String get trashEmptyAction;

  /// No description provided for @trashPurgeTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空回收站'**
  String get trashPurgeTitle;

  /// No description provided for @trashPurgeMessage.
  ///
  /// In zh, this message translates to:
  /// **'将永久移除回收站中的全部元数据，源文件不会被删除。'**
  String get trashPurgeMessage;

  /// No description provided for @fileSizeBytes.
  ///
  /// In zh, this message translates to:
  /// **'{count} B'**
  String fileSizeBytes(int count);

  /// No description provided for @fileSizeKb.
  ///
  /// In zh, this message translates to:
  /// **'{count} KB'**
  String fileSizeKb(String count);

  /// No description provided for @fileSizeMb.
  ///
  /// In zh, this message translates to:
  /// **'{count} MB'**
  String fileSizeMb(String count);

  /// No description provided for @fileSizeGb.
  ///
  /// In zh, this message translates to:
  /// **'{count} GB'**
  String fileSizeGb(String count);

  /// No description provided for @durationSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{count} 秒'**
  String durationSeconds(int count);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In zh, this message translates to:
  /// **'{minutes} 分 {seconds} 秒'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @dimensionsValue.
  ///
  /// In zh, this message translates to:
  /// **'{width} × {height}'**
  String dimensionsValue(int width, int height);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
