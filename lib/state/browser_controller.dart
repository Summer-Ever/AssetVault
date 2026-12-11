import 'package:flutter/foundation.dart';

import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/settings/settings_store.dart';

/// 浏览控制器：视图模式与多选状态。
class BrowserController extends ChangeNotifier {
  BrowserController(this._settings) : _viewMode = ViewMode.fromName(_settings.readString(SettingsKeys.viewMode));

  final SettingsStore _settings;

  ViewMode _viewMode;
  final Set<int> _selected = <int>{};
  int? _anchorId;

  ViewMode get viewMode => _viewMode;
  Set<int> get selectedIds => Set<int>.unmodifiable(_selected);
  int? get anchorId => _anchorId;
  bool get hasSelection => _selected.isNotEmpty;
  int get selectionCount => _selected.length;

  bool isSelected(int id) => _selected.contains(id);

  Future<void> setViewMode(ViewMode mode) async {
    if (_viewMode == mode) return;
    _viewMode = mode;
    await _settings.writeString(SettingsKeys.viewMode, mode.storageKey);
    notifyListeners();
  }

  /// 单击：只选中一个。
  void selectOnly(int id) {
    _selected
      ..clear()
      ..add(id);
    _anchorId = id;
    notifyListeners();
  }

  /// Ctrl + 单击：切换单个。
  void toggle(int id) {
    if (!_selected.remove(id)) _selected.add(id);
    _anchorId = id;
    notifyListeners();
  }

  /// Shift + 单击：选中锚点到目标之间的连续区间。
  void selectRange(List<Asset> ordered, int id) {
    final anchor = _anchorId;
    if (anchor == null || !_selected.contains(anchor)) {
      selectOnly(id);
      return;
    }
    final start = ordered.indexWhere((Asset asset) => asset.id == anchor);
    final end = ordered.indexWhere((Asset asset) => asset.id == id);
    if (start < 0 || end < 0) {
      selectOnly(id);
      return;
    }
    final from = start < end ? start : end;
    final to = start < end ? end : start;
    _selected
      ..clear()
      ..addAll(ordered.sublist(from, to + 1).map((Asset asset) => asset.id));
    notifyListeners();
  }

  /// 框选：替换为给定集合。
  void replaceSelection(Iterable<int> ids) {
    _selected
      ..clear()
      ..addAll(ids);
    notifyListeners();
  }

  void selectAll(List<Asset> ordered) {
    _selected
      ..clear()
      ..addAll(ordered.map((Asset asset) => asset.id));
    notifyListeners();
  }

  void clear() {
    if (_selected.isEmpty && _anchorId == null) return;
    _selected.clear();
    _anchorId = null;
    notifyListeners();
  }

  /// 列表刷新后剔除已不存在的选中项。
  void prune(Set<int> existing) {
    final before = _selected.length;
    _selected.removeWhere((int id) => !existing.contains(id));
    if (_anchorId != null && !existing.contains(_anchorId)) _anchorId = null;
    if (_selected.length != before) notifyListeners();
  }
}
