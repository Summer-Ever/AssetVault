import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import 'package:assetvault_m4/core/database/database.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/project.dart';
import 'package:assetvault_m4/core/models/query.dart';
import 'package:assetvault_m4/core/repository/asset_repository.dart';
import 'package:assetvault_m4/core/repository/project_repository.dart';
import 'package:assetvault_m4/core/services/file_scanner.dart';
import 'package:assetvault_m4/core/services/folder_watcher.dart';
import 'package:assetvault_m4/core/services/import_service.dart';
import 'package:assetvault_m4/core/services/thumbnail_service.dart';
import 'package:assetvault_m4/core/settings/settings_store.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';

/// 资产库控制器：项目树、资产查询、导入扫描、文件夹监听与全部写操作。
class LibraryController extends ChangeNotifier {
  LibraryController({
    required SettingsStore settings,
    FolderWatcher? watcher,
    this.enableThumbnails = true,
  }) : _settings = settings,
       _watcherOverride = watcher {
    final sortName = settings.readString(SettingsKeys.sortField);
    _sortField = SortField.values.firstWhere(
      (SortField field) => field.storageKey == sortName,
      orElse: () => SortField.addedAt,
    );
    _ascending = settings.readBool(SettingsKeys.sortAscending) ?? false;
  }

  final SettingsStore _settings;
  final FolderWatcher? _watcherOverride;

  /// 是否生成缩略图（测试可关闭）。
  final bool enableThumbnails;

  LibraryPaths? _paths;
  DatabaseConnection? _connection;
  ProjectRepository? _projectRepository;
  AssetRepository? _assetRepository;
  ImportService? _importService;
  ThumbnailService? _thumbnailService;
  FolderWatcher? _watcher;
  final List<StreamSubscription<FolderWatchEvent>> _watchSubscriptions = <StreamSubscription<FolderWatchEvent>>[];
  final Map<int, ThumbnailResult> _thumbnailCache = <int, ThumbnailResult>{};

  LoadState _state = LoadState.idle;
  Object? _error;
  List<Project> _projects = const <Project>[];
  List<Project> _trashedProjects = const <Project>[];
  List<int> _favoriteProjectIds = const <int>[];
  List<Asset> _items = const <Asset>[];
  int _total = 0;
  int _uncategorizedCount = 0;
  int _activeCount = 0;
  int _trashCount = 0;

  int? _projectId;
  SmartView? _smartView;
  String _search = '';
  AssetType? _type;
  AssetRole? _role;
  SortField _sortField = SortField.addedAt;
  bool _ascending = false;

  bool _scanning = false;
  int _scanProgress = 0;
  int _requestId = 0;
  Timer? _reloadTimer;

  LoadState get state => _state;
  Object? get error => _error;
  LibraryPaths? get paths => _paths;
  List<Project> get projects => _projects;
  List<Project> get trashedProjects => _trashedProjects;
  List<Asset> get items => _items;
  int get total => _total;
  int get uncategorizedCount => _uncategorizedCount;
  int get activeCount => _activeCount;
  int get trashCount => _trashCount;
  int? get projectId => _projectId;
  SmartView? get smartView => _smartView;
  String get search => _search;
  AssetType? get type => _type;
  AssetRole? get role => _role;
  SortField get sortField => _sortField;
  bool get ascending => _ascending;
  bool get scanning => _scanning;
  int get scanProgress => _scanProgress;
  bool get isReady => _state == LoadState.ready;
  bool get hasMore => _items.length < _total;

  Project? get selectedProject {
    final id = _projectId;
    if (id == null) return null;
    for (final project in _projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  /// 打开（或切换）资产库。
  Future<void> open({required String root, bool inMemory = false}) async {
    _state = LoadState.loading;
    _error = null;
    notifyListeners();
    try {
      await _disposeResources();
      final paths = LibraryPaths(p.normalize(root));
      if (!inMemory) await paths.ensureCreated();
      final connection = await AppDatabase.open(path: paths.databaseFile, inMemory: inMemory);

      _paths = paths;
      _connection = connection;
      _projectRepository = ProjectRepository(connection);
      _assetRepository = AssetRepository(connection);
      _importService = ImportService(
        paths: paths,
        scanner: FileScanner(skipDirectories: paths.managedDirs),
      );
      _thumbnailService = enableThumbnails ? DiskThumbnailService(paths.thumbnailsDir) : NullThumbnailService();
      _watcher = _watcherOverride ?? DirectoryFolderWatcher(isIgnored: paths.isManaged);
      _thumbnailCache.clear();

      if (!inMemory) await _settings.writeString(SettingsKeys.libraryRoot, paths.root);
      await reload();
      await _startWatching();
      _state = LoadState.ready;
      notifyListeners();
    } on Object catch (error) {
      _error = error;
      _state = LoadState.error;
      notifyListeners();
    }
  }

  /// 重新查询项目树与当前资产页。
  Future<void> reload() async {
    final projects = _projectRepository;
    final assets = _assetRepository;
    if (projects == null || assets == null) return;

    final requestId = ++_requestId;
    try {
      final active = await projects.listActive();
      final trashed = await projects.listTrashed();
      final favorites = await projects.listFavorites();
      final projectId = _projectId;
      final descendants = projectId == null ? const <int>[] : await projects.descendantIds(projectId);

      _favoriteProjectIds = favorites.map((Project project) => project.id).toList(growable: false);
      final page = await assets.query(_buildQuery(), descendantIds: descendants);
      final uncategorized = await assets.countUncategorized();
      final activeCount = await assets.countActive();
      final trashCount = await assets.countTrashed();

      if (requestId != _requestId) return;
      _projects = active;
      _trashedProjects = trashed;
      _items = page.items;
      _total = page.total;
      _uncategorizedCount = uncategorized;
      _activeCount = activeCount;
      _trashCount = trashCount;
      _error = null;
      if (_state == LoadState.error) _state = LoadState.ready;
      notifyListeners();
    } on Object catch (error) {
      if (requestId != _requestId) return;
      _error = error;
      notifyListeners();
    }
  }

  /// 追加下一页。
  Future<void> loadMore() async {
    final assets = _assetRepository;
    final projects = _projectRepository;
    if (assets == null || projects == null || !hasMore) return;
    final projectId = _projectId;
    final descendants = projectId == null ? const <int>[] : await projects.descendantIds(projectId);
    final page = await assets.query(
      _buildQuery(offset: _items.length),
      descendantIds: descendants,
    );
    _items = <Asset>[..._items, ...page.items];
    _total = page.total;
    notifyListeners();
  }

  AssetQuery _buildQuery({int offset = 0}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return AssetQuery(
      projectId: _smartView == null ? _projectId : null,
      smartView: _smartView,
      projectIds: _smartView == SmartView.favorites ? _favoriteProjectIds : null,
      addedAfter: _smartView == SmartView.recent ? now - _recentWindowMs : null,
      search: _search,
      type: _type,
      role: _role,
      sortField: _sortField,
      ascending: _ascending,
      trashOnly: _smartView == SmartView.trash,
      offset: offset,
      limit: BaseTokens.pageSize,
    );
  }

  static const int _recentWindowMs = 30 * 24 * 60 * 60 * 1000;

  // ---------------------------------------------------------------- 选择与筛选

  Future<void> selectProject(int? id) async {
    if (_projectId == id && _smartView == null) return;
    _projectId = id;
    _smartView = null;
    await reload();
  }

  Future<void> selectSmartView(SmartView view) async {
    if (_smartView == view && _projectId == null) return;
    _smartView = view;
    _projectId = null;
    await reload();
  }

  Future<void> setSearch(String value) async {
    if (_search == value) return;
    _search = value;
    await reload();
  }

  Future<void> setType(AssetType? value) async {
    if (_type == value) return;
    _type = value;
    await reload();
  }

  Future<void> setRole(AssetRole? value) async {
    if (_role == value) return;
    _role = value;
    await reload();
  }

  Future<void> setSort(SortField field, {bool? ascending}) async {
    final nextAscending = ascending ?? (field == _sortField ? !_ascending : false);
    if (_sortField == field && _ascending == nextAscending) return;
    _sortField = field;
    _ascending = nextAscending;
    await _settings.writeString(SettingsKeys.sortField, field.storageKey);
    await _settings.writeBool(SettingsKeys.sortAscending, nextAscending);
    await reload();
  }

  // ---------------------------------------------------------------- 项目操作

  Future<int?> createProject({
    required String name,
    int? parentId,
    String? description,
    String? folderPath,
  }) async {
    final repository = _projectRepository;
    if (repository == null) return null;
    final now = _now();
    final id = await repository.create(
      name: name,
      parentId: parentId,
      description: description,
      folderPath: folderPath,
      now: now,
    );
    await reload();
    return id;
  }

  Future<void> renameProject(int id, String name) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.rename(id: id, name: name, now: _now());
    await reload();
  }

  Future<void> updateProjectDescription(int id, String? description) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.updateDescription(id: id, description: description, now: _now());
    await reload();
  }

  /// 项目所处层级（根为 0）。
  Future<int> projectDepth(int id) async => await _projectRepository?.depthOf(id) ?? 0;

  Future<void> bindProjectFolder(int id, String? folderPath) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.setFolder(id: id, folderPath: folderPath, now: _now());
    await _restartWatching();
    await reload();
    if (folderPath != null) await scanProjectFolder(id);
  }

  Future<void> setProjectFavorite(int id, bool value) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.setFavorite(id: id, value: value, now: _now());
    await reload();
  }

  Future<void> setProjectPinned(int id, bool value) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.setPinned(id: id, value: value, now: _now());
    await reload();
  }

  /// 移动项目；目标为自身或后代时忽略。
  Future<bool> moveProject(int id, int? newParentId) async {
    final repository = _projectRepository;
    if (repository == null) return false;
    if (newParentId != null && await repository.isSelfOrDescendant(ancestorId: id, candidateId: newParentId)) {
      return false;
    }
    await repository.move(id: id, newParentId: newParentId, now: _now());
    await reload();
    return true;
  }

  Future<void> trashProject(int id) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.moveToTrash(id: id, now: _now());
    if (_projectId == id) _projectId = null;
    await reload();
  }

  Future<void> restoreProject(int id) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.restore(id: id, now: _now());
    await reload();
  }

  Future<void> deleteProjectForever(int id) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.deleteForever(id);
    await reload();
  }

  Future<void> purgeTrash() async {
    final projects = _projectRepository;
    final assets = _assetRepository;
    if (projects == null || assets == null) return;
    await assets.purgeTrash();
    await projects.purgeTrash();
    await reload();
  }

  // ---------------------------------------------------------------- 资产操作

  Future<void> updateAssetMetadata({
    required int id,
    String? alias,
    String? note,
    String? tags,
  }) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.updateMetadata(id: id, alias: alias, note: note, tags: tags);
    await reload();
  }

  Future<void> setAssetsRole(List<int> ids, AssetRole role) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.setRole(ids: ids, role: role);
    await reload();
  }

  Future<void> setAssetsProject(List<int> ids, int? projectId) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.setProject(ids: ids, projectId: projectId);
    await reload();
  }

  Future<void> addTagsToAssets(List<int> ids, String tags) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.addTags(ids: ids, tags: tags);
    await reload();
  }

  Future<void> trashAssets(List<int> ids) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.moveToTrash(ids: ids, now: _now());
    await reload();
  }

  Future<void> restoreAssets(List<int> ids) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.restore(ids: ids);
    await reload();
  }

  Future<void> deleteAssetsForever(List<int> ids) async {
    final repository = _assetRepository;
    if (repository == null) return;
    await repository.deleteForever(ids: ids);
    await reload();
  }

  Future<void> setProjectCover(int projectId, int? assetId) async {
    final repository = _projectRepository;
    if (repository == null) return;
    await repository.setCover(id: projectId, assetId: assetId, now: _now());
    await reload();
  }

  /// 重新探测并更新单个资产的文件状态。
  Future<void> refreshAssetFile(int id) async {
    final repository = _assetRepository;
    if (repository == null) return;
    final asset = await repository.findById(id);
    if (asset == null) return;
    final file = File(asset.path);
    if (!file.existsSync()) {
      await repository.setMissing(ids: <int>[id], missing: true);
    } else {
      final stat = await file.stat();
      await repository.updateFileState(
        id: id,
        size: stat.size,
        modifiedAt: stat.modified.toUtc().millisecondsSinceEpoch,
        isMissing: false,
      );
      _thumbnailCache.remove(id);
    }
    await reload();
  }

  /// 读取或生成缩略图（带内存缓存）。
  Future<ThumbnailResult> thumbnailFor(Asset asset) async {
    final cached = _thumbnailCache[asset.id];
    if (cached != null) return cached;
    final service = _thumbnailService;
    if (service == null) return const ThumbnailResult();
    final result = await service.resolve(assetId: asset.id, path: asset.path, type: asset.type);
    _thumbnailCache[asset.id] = result;
    final file = result.file;
    if (file != null && asset.thumbPath != file.path) {
      await _assetRepository?.setThumbnail(id: asset.id, thumbPath: file.path);
    }
    return result;
  }

  // ---------------------------------------------------------------- 导入与扫描

  /// 导入一批路径（文件或目录）。
  Future<ImportResult> importPaths(
    List<String> paths, {
    int? projectId,
    AssetRole role = AssetRole.uncategorized,
    ImportMode mode = ImportMode.reference,
  }) async {
    final service = _importService;
    final assets = _assetRepository;
    if (service == null || assets == null) {
      return const ImportResult(imported: 0, skipped: 0);
    }

    _scanning = true;
    _scanProgress = 0;
    notifyListeners();
    try {
      final result = await service.importPaths(
        paths: paths,
        now: _now(),
        existingPaths: assets.allPaths,
        insert: assets.insertAll,
        projectId: projectId,
        role: role,
        mode: mode,
        onProgress: (int count) {
          _scanProgress = count;
          notifyListeners();
        },
      );
      return result;
    } finally {
      _scanning = false;
      await reload();
    }
  }

  /// 扫描项目绑定目录，增量登记新文件。
  Future<ImportResult> scanProjectFolder(int projectId) async {
    final repository = _projectRepository;
    if (repository == null) return const ImportResult(imported: 0, skipped: 0);
    final project = await repository.findById(projectId);
    final folder = project?.folderPath;
    if (folder == null) return const ImportResult(imported: 0, skipped: 0);
    return importPaths(<String>[folder], projectId: projectId);
  }

  // ---------------------------------------------------------------- 监听

  Future<void> _startWatching() async {
    final repository = _projectRepository;
    final watcher = _watcher;
    if (repository == null || watcher == null) return;
    final bound = await repository.listBound();
    for (final project in bound) {
      final folder = project.folderPath;
      if (folder == null) continue;
      final projectId = project.id;
      _watchSubscriptions.add(
        watcher.watch(folder).listen((FolderWatchEvent event) => _handleWatchEvent(projectId, event)),
      );
    }
  }

  Future<void> _restartWatching() async {
    for (final subscription in _watchSubscriptions) {
      await subscription.cancel();
    }
    _watchSubscriptions.clear();
    await _watcher?.dispose();
    final paths = _paths;
    _watcher = _watcherOverride ?? (paths == null ? null : DirectoryFolderWatcher(isIgnored: paths.isManaged));
    await _startWatching();
  }

  Future<void> _handleWatchEvent(int projectId, FolderWatchEvent event) async {
    final assets = _assetRepository;
    final service = _importService;
    if (assets == null || service == null) return;

    switch (event.change) {
      case WatchChange.added:
        final type = FileSystemEntity.typeSync(event.path);
        if (type == FileSystemEntityType.directory || type == FileSystemEntityType.file) {
          await service.importPaths(
            paths: <String>[event.path],
            now: _now(),
            existingPaths: assets.allPaths,
            insert: assets.insertAll,
            projectId: projectId,
          );
        }
      case WatchChange.modified:
        final asset = await assets.findByPath(event.path);
        final file = File(event.path);
        if (asset != null && file.existsSync()) {
          final stat = await file.stat();
          await assets.updateFileState(
            id: asset.id,
            size: stat.size,
            modifiedAt: stat.modified.toUtc().millisecondsSinceEpoch,
          );
          _thumbnailCache.remove(asset.id);
        }
      case WatchChange.removed:
        await assets.markMissingUnderPath(event.path);
        for (final asset in _items) {
          if (p.isWithin(event.path, asset.path)) _thumbnailCache.remove(asset.id);
        }
    }
    _scheduleReload();
  }

  void _scheduleReload() {
    _reloadTimer?.cancel();
    _reloadTimer = Timer(MotionTokens.debounce, reload);
  }

  // ---------------------------------------------------------------- 生命周期

  Future<void> _disposeResources() async {
    _reloadTimer?.cancel();
    _reloadTimer = null;
    for (final subscription in _watchSubscriptions) {
      await subscription.cancel();
    }
    _watchSubscriptions.clear();
    await _watcher?.dispose();
    _watcher = null;
    await _connection?.close();
    _connection = null;
  }

  /// 关闭数据库连接与文件夹监听（退出或切换库前调用）。
  Future<void> close() async {
    await _disposeResources();
    _state = LoadState.idle;
    _paths = null;
    _projectRepository = null;
    _assetRepository = null;
    _importService = null;
    _thumbnailService = null;
    _items = const <Asset>[];
    _total = 0;
  }

  @override
  void dispose() {
    _reloadTimer?.cancel();
    for (final subscription in _watchSubscriptions) {
      unawaited(subscription.cancel());
    }
    _watchSubscriptions.clear();
    unawaited(_watcher?.dispose());
    unawaited(_connection?.close());
    super.dispose();
  }

  int _now() => DateTime.now().millisecondsSinceEpoch;
}
