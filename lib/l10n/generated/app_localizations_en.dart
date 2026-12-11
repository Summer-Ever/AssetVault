// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Asset Library';

  @override
  String get appName => 'AssetVault';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get titleBarMenu => 'Menu';

  @override
  String get titleBarMinimize => 'Minimize';

  @override
  String get titleBarMaximize => 'Maximize';

  @override
  String get titleBarRestore => 'Restore down';

  @override
  String get titleBarClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'OK';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonRename => 'Rename';

  @override
  String get commonMove => 'Move';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonLocate => 'Show in File Explorer';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonNone => 'None';

  @override
  String get commonUnknown => 'Unknown';

  @override
  String get commonAll => 'All';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonEmpty => 'Nothing here';

  @override
  String commonSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get commonMoreActions => 'More actions';

  @override
  String get commonExpand => 'Expand';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String get trayShow => 'Show';

  @override
  String get trayExit => 'Exit';

  @override
  String get sidebarSmartViews => 'Smart views';

  @override
  String get sidebarProjects => 'Projects';

  @override
  String get sidebarTrash => 'Trash';

  @override
  String get smartViewAll => 'All assets';

  @override
  String get smartViewUncategorized => 'Uncategorized';

  @override
  String get smartViewRecent => 'Recently added';

  @override
  String get smartViewFavorites => 'Favorite projects';

  @override
  String get smartViewTrash => 'Trash';

  @override
  String get sidebarNewProject => 'New project';

  @override
  String get sidebarNewSubProject => 'New subproject';

  @override
  String get sidebarToggleFavorite => 'Favorite';

  @override
  String get sidebarTogglePin => 'Pin';

  @override
  String get sidebarBindFolder => 'Bind folder';

  @override
  String get sidebarUnbindFolder => 'Unbind folder';

  @override
  String get sidebarScanFolder => 'Scan folder';

  @override
  String get sidebarEmptyProjects => 'No projects yet';

  @override
  String get sidebarEmptyProjectsHint => 'Create a project to start organizing';

  @override
  String get projectName => 'Name';

  @override
  String get projectNameHint => 'Enter a project name';

  @override
  String get projectDescription => 'Description';

  @override
  String get projectDescriptionHint => 'Optional description';

  @override
  String get projectFolder => 'Project folder';

  @override
  String get projectFolderNone => 'Not bound';

  @override
  String projectAssetCount(int count) {
    return '$count assets';
  }

  @override
  String get projectNameRequired => 'Name cannot be empty';

  @override
  String projectNameTooLong(int max) {
    return 'Name cannot exceed $max characters';
  }

  @override
  String get projectMoveTitle => 'Move project';

  @override
  String get projectMoveTarget => 'Destination';

  @override
  String get projectMoveRoot => 'Root';

  @override
  String get projectMoveSelfError =>
      'Cannot move into itself or one of its descendants';

  @override
  String get projectDeleteTitle => 'Move to trash';

  @override
  String projectDeleteMessage(String name) {
    return '“$name” and all of its subprojects and assets will be moved to the trash. You can restore them later.';
  }

  @override
  String projectDepthWarning(int depth) {
    return 'Nesting exceeds $depth levels; keeping it within $depth is recommended';
  }

  @override
  String get assetTypeVideo => 'Video';

  @override
  String get assetTypeImage => 'Image';

  @override
  String get assetTypeAudio => 'Audio';

  @override
  String get assetTypeDocument => 'Document';

  @override
  String get assetTypeOther => 'Other';

  @override
  String get assetRoleMaterial => 'Material';

  @override
  String get assetRoleOutput => 'Output';

  @override
  String get assetRoleReference => 'Reference';

  @override
  String get assetRoleUncategorized => 'Uncategorized';

  @override
  String get assetFieldOriginalName => 'Original file name';

  @override
  String get assetFieldAlias => 'Alias';

  @override
  String get assetFieldAliasHint => 'Give this asset a memorable name';

  @override
  String get assetFieldNote => 'Note';

  @override
  String get assetFieldNoteHint => 'Additional notes';

  @override
  String get assetFieldTags => 'Tags';

  @override
  String get assetFieldTagsHint => 'Press Enter or use a comma to add';

  @override
  String tagsRemove(String tag) {
    return 'Remove tag $tag';
  }

  @override
  String get assetFieldSize => 'Size';

  @override
  String get assetFieldDimensions => 'Dimensions';

  @override
  String get assetFieldDuration => 'Duration';

  @override
  String get assetFieldModifiedAt => 'Modified';

  @override
  String get assetFieldAddedAt => 'Added';

  @override
  String get assetFieldPath => 'Path';

  @override
  String get assetFieldProject => 'Project';

  @override
  String get assetFieldRole => 'Role';

  @override
  String get assetFieldType => 'Type';

  @override
  String get assetMissing => 'File missing';

  @override
  String get assetMissingHint =>
      'The file could not be found on disk. It may have been deleted or moved.';

  @override
  String get assetPreviewUnavailable => 'Preview unavailable';

  @override
  String get assetPreviewVideoFirstFrame => 'Video first frame unavailable';

  @override
  String get assetSetAsCover => 'Set as project cover';

  @override
  String get assetMoveToTrash => 'Move to trash';

  @override
  String get assetRestore => 'Restore';

  @override
  String get assetDeleteForever => 'Remove permanently';

  @override
  String assetDeleteForeverMessage(String name) {
    return 'The metadata and thumbnail of “$name” will be permanently removed. The source file is never deleted.';
  }

  @override
  String assetCountLabel(int count) {
    return '$count assets';
  }

  @override
  String get toolbarSearchHint => 'Search names, aliases, notes or tags';

  @override
  String get toolbarFilterType => 'Type';

  @override
  String get toolbarFilterRole => 'Role';

  @override
  String get toolbarSort => 'Sort';

  @override
  String get toolbarViewGrid => 'Grid view';

  @override
  String get toolbarViewList => 'List view';

  @override
  String get toolbarImportFiles => 'Import files';

  @override
  String get toolbarImportFolder => 'Import folder';

  @override
  String get toolbarClearFilters => 'Clear filters';

  @override
  String get sortByName => 'Name';

  @override
  String get sortBySize => 'Size';

  @override
  String get sortByModifiedAt => 'Modified';

  @override
  String get sortByAddedAt => 'Added';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get browserEmptyTitle => 'No assets here yet';

  @override
  String get browserEmptyHint =>
      'Drop files or folders onto the window, or use the import buttons above.';

  @override
  String get browserEmptyAction => 'Import files';

  @override
  String get browserEmptySearchTitle => 'No matching assets';

  @override
  String get browserEmptySearchHint =>
      'Try another keyword, or clear the filters.';

  @override
  String get browserErrorTitle => 'Failed to load';

  @override
  String get browserErrorHint => 'Something went wrong while reading assets.';

  @override
  String get browserDropHint => 'Release to import';

  @override
  String get browserLoadingMore => 'Loading more…';

  @override
  String get inspectorTitle => 'Inspector';

  @override
  String get inspectorEmpty => 'Select an asset to see its details';

  @override
  String inspectorMultiSelect(int count) {
    return '$count selected';
  }

  @override
  String get inspectorBatchRole => 'Change role';

  @override
  String get inspectorBatchProject => 'Change project';

  @override
  String get inspectorBatchTags => 'Add tags';

  @override
  String get inspectorBatchTrash => 'Move to trash';

  @override
  String get statusScanIdle => 'Idle';

  @override
  String statusScanRunning(int count) {
    return 'Scanning $count files';
  }

  @override
  String get statusScanFailed => 'Scan failed';

  @override
  String statusLibraryRoot(String path) {
    return 'Library: $path';
  }

  @override
  String statusWatching(int count) {
    return 'Watching $count folders';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'Follow system';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsDynamicColor => 'Dynamic color';

  @override
  String get settingsDynamicColorHint =>
      'Follow the Windows accent color; the brand theme is used when it cannot be read.';

  @override
  String get settingsUiScale => 'Interface scale';

  @override
  String get settingsFontScale => 'Font scale';

  @override
  String get settingsFollowSystemFontScale => 'Follow system font size';

  @override
  String get settingsFollowSystemFontScaleHint =>
      'When on, the system font size is multiplied in and the total is clamped to 80%–200%.';

  @override
  String get settingsDensity => 'Content density';

  @override
  String get settingsDensityCompact => 'Compact';

  @override
  String get settingsDensityStandard => 'Standard';

  @override
  String get settingsDensityRelaxed => 'Relaxed';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageZh => '简体中文';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsCloseToTray => 'Close to tray';

  @override
  String get settingsCloseToTrayHint =>
      'Hide to the system tray instead of quitting when the close button is pressed.';

  @override
  String get settingsLibrary => 'Library';

  @override
  String get settingsLibraryRoot => 'Library folder';

  @override
  String get settingsLibraryRootHint =>
      'Metadata and thumbnails are stored here. Source files are never moved.';

  @override
  String get settingsChangeLibraryRoot => 'Change…';

  @override
  String get settingsOpenLibraryRoot => 'Open';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String toastImportedCount(int count) {
    return 'Imported $count files';
  }

  @override
  String toastImportedSkipped(int count, int skipped) {
    return 'Imported $count files, skipped $skipped already registered';
  }

  @override
  String get toastImportFailed => 'Import failed';

  @override
  String toastScanCompleted(int count) {
    return 'Scan finished, $count new files';
  }

  @override
  String get toastMovedToTrash => 'Moved to trash';

  @override
  String get toastRestored => 'Restored';

  @override
  String get toastRemovedForever => 'Removed permanently';

  @override
  String get toastUpdated => 'Updated';

  @override
  String get toastCopiedPath => 'Path copied';

  @override
  String get toastFolderBound => 'Folder bound';

  @override
  String get toastFolderUnbound => 'Folder unbound';

  @override
  String get toastNothingToScan => 'No bound folder to scan';

  @override
  String get toastAssignFailed => 'Assignment failed';

  @override
  String get toastNoProjectSelected => 'Select a destination project first';

  @override
  String get importModeTitle => 'Import mode';

  @override
  String get importModeReference => 'Reference in place';

  @override
  String get importModeReferenceHint =>
      'Only the file location is recorded. Files are not copied.';

  @override
  String get importModeCopy => 'Import a copy';

  @override
  String get importModeCopyHint =>
      'Files are copied into the library folder and the copies are referenced.';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmpty => 'The trash is empty';

  @override
  String get trashEmptyHint =>
      'Projects and assets you move to the trash appear here.';

  @override
  String get trashEmptyAction => 'Empty trash';

  @override
  String get trashPurgeTitle => 'Empty trash';

  @override
  String get trashPurgeMessage =>
      'All metadata in the trash will be permanently removed. Source files are never deleted.';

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
    return '$count s';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String dimensionsValue(int width, int height) {
    return '$width × $height';
  }
}
