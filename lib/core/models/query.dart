import 'package:flutter/foundation.dart';

import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';

/// 资产查询条件。
@immutable
class AssetQuery {
  const AssetQuery({
    this.projectId,
    this.includeDescendants = true,
    this.projectIds,
    this.addedAfter,
    this.smartView,
    this.search = '',
    this.type,
    this.role,
    this.sortField = SortField.addedAt,
    this.ascending = false,
    this.trashOnly = false,
    this.offset = 0,
    this.limit = 200,
  });

  /// 目标项目；为 null 且未指定 [smartView] 时表示「全部」。
  final int? projectId;

  /// 是否包含子项目资产。
  final bool includeDescendants;

  /// 显式项目集合（收藏视图等）；与 [projectId] 互斥。
  final List<int>? projectIds;

  /// 只返回该时间点之后添加的资产（毫秒）。
  final int? addedAfter;

  /// 智能视图；与 [projectId] 互斥。
  final SmartView? smartView;

  final String search;
  final AssetType? type;
  final AssetRole? role;
  final SortField sortField;
  final bool ascending;
  final bool trashOnly;
  final int offset;
  final int limit;

  AssetQuery copyWith({
    int? Function()? projectId,
    bool? includeDescendants,
    List<int>? Function()? projectIds,
    int? Function()? addedAfter,
    SmartView? Function()? smartView,
    String? search,
    AssetType? Function()? type,
    AssetRole? Function()? role,
    SortField? sortField,
    bool? ascending,
    bool? trashOnly,
    int? offset,
    int? limit,
  }) => AssetQuery(
    projectId: projectId != null ? projectId() : this.projectId,
    includeDescendants: includeDescendants ?? this.includeDescendants,
    projectIds: projectIds != null ? projectIds() : this.projectIds,
    addedAfter: addedAfter != null ? addedAfter() : this.addedAfter,
    smartView: smartView != null ? smartView() : this.smartView,
    search: search ?? this.search,
    type: type != null ? type() : this.type,
    role: role != null ? role() : this.role,
    sortField: sortField ?? this.sortField,
    ascending: ascending ?? this.ascending,
    trashOnly: trashOnly ?? this.trashOnly,
    offset: offset ?? this.offset,
    limit: limit ?? this.limit,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AssetQuery &&
          runtimeType == other.runtimeType &&
          projectId == other.projectId &&
          includeDescendants == other.includeDescendants &&
          _listEquals(projectIds, other.projectIds) &&
          addedAfter == other.addedAfter &&
          smartView == other.smartView &&
          search == other.search &&
          type == other.type &&
          role == other.role &&
          sortField == other.sortField &&
          ascending == other.ascending &&
          trashOnly == other.trashOnly &&
          offset == other.offset &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(
    projectId,
    includeDescendants,
    projectIds == null ? null : Object.hashAll(projectIds!),
    addedAfter,
    smartView,
    search,
    type,
    role,
    sortField,
    ascending,
    trashOnly,
    offset,
    limit,
  );
}

bool _listEquals(List<int>? a, List<int>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// 一页查询结果。
@immutable
class AssetPage {
  const AssetPage({required this.items, required this.total});

  final List<Asset> items;
  final int total;

  bool get isEmpty => items.isEmpty;
  bool get hasMore => items.length < total;
}
