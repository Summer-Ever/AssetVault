import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/dialogs.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/project.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/projects/project_dialogs.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 项目层级上限（根为 0，实用 4 层）。
const int _maxProjectDepth = 4;

/// 左侧栏：智能视图 + 项目树。
class ProjectSidebar extends StatefulWidget {
  const ProjectSidebar({super.key});

  @override
  State<ProjectSidebar> createState() => _ProjectSidebarState();
}

class _ProjectSidebarState extends State<ProjectSidebar> {
  final Set<int> _expanded = <int>{};

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(right: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: ListenableBuilder(
        listenable: scope.library,
        builder: (context, _) {
          final library = scope.library;
          final rows = _flatten(library.projects);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  tokens.spacing.md,
                  tokens.spacing.md,
                  tokens.spacing.sm,
                  tokens.spacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.sidebarProjects,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.theme.typography.display.sm.copyWith(color: colors.mutedForeground),
                      ),
                    ),
                    FTooltip(
                      tipBuilder: (context, _) => Text(l10n.sidebarNewProject),
                      child: FButton.icon(
                        onPress: () => _createProject(context, null),
                        variant: .ghost,
                        size: .sm,
                        semanticsLabel: l10n.sidebarNewProject,
                        child: Icon(FLucideIcons.plus, size: tokens.iconSm),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FSidebar.raw(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: tokens.spacing.xs),
                    children: <Widget>[
                      _smartViewTile(context, SmartView.all, l10n.smartViewAll, FLucideIcons.layers, library.activeCount),
                      _smartViewTile(
                        context,
                        SmartView.uncategorized,
                        l10n.smartViewUncategorized,
                        FLucideIcons.inbox,
                        library.uncategorizedCount,
                      ),
                      _smartViewTile(context, SmartView.recent, l10n.smartViewRecent, FLucideIcons.clock, null),
                      _smartViewTile(context, SmartView.favorites, l10n.smartViewFavorites, FLucideIcons.star, null),
                      _smartViewTile(context, SmartView.trash, l10n.smartViewTrash, FLucideIcons.trash2, library.trashCount),
                      FDivider(axis: .horizontal),
                      if (rows.isEmpty)
                        Padding(
                          padding: EdgeInsets.all(tokens.spacing.md),
                          child: Text(
                            l10n.sidebarEmptyProjectsHint,
                            style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
                          ),
                        ),
                      for (final row in rows) _projectTile(context, row),
                      if (library.trashedProjects.isNotEmpty) ...<Widget>[
                        FDivider(axis: .horizontal),
                        _trashSection(context),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _smartViewTile(
    BuildContext context,
    SmartView view,
    String label,
    IconData icon,
    int? count,
  ) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final library = scope.library;

    return FItem(
      selected: library.smartView == view && library.projectId == null,
      onPress: () => library.selectSmartView(view),
      prefix: Icon(icon, size: tokens.iconSm),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      suffix: count == null
          ? null
          : Text(
              '$count',
              style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
            ),
    );
  }

  Widget _projectTile(BuildContext context, _ProjectRow row) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final library = scope.library;
    final project = row.project;

    final tile = FItem.raw(
      selected: library.projectId == project.id,
      onPress: () => library.selectProject(project.id),
      prefix: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(width: row.depth * tokens.spacing.md),
          if (row.hasChildren)
            FButton.icon(
              onPress: () => _toggleExpanded(project.id),
              variant: .ghost,
              size: .sm,
              semanticsLabel: row.expanded ? l10n.commonCollapse : l10n.commonExpand,
              child: Icon(
                row.expanded ? FLucideIcons.chevronDown : FLucideIcons.chevronRight,
                size: tokens.iconSm,
              ),
            )
          else
            SizedBox(width: tokens.iconSm + tokens.spacing.sm),
          Icon(
            row.expanded ? FLucideIcons.folderOpen : FLucideIcons.folder,
            size: tokens.iconSm,
            color: project.folderPath == null ? colors.mutedForeground : colors.primary,
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          if (project.isPinned) ...<Widget>[
            Icon(FLucideIcons.pin, size: tokens.iconSm, color: colors.mutedForeground),
            SizedBox(width: tokens.spacing.xs),
          ],
          if (project.isFavorite) ...<Widget>[
            Icon(FLucideIcons.star, size: tokens.iconSm, color: colors.primary),
            SizedBox(width: tokens.spacing.xs),
          ],
          Expanded(
            child: Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          SizedBox(width: tokens.spacing.xs),
          Text(
            '${project.assetCount}',
            style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
          ),
        ],
      ),
    );

    return FContextMenu(
      secondaryPress: true,
      menu: <FItemGroupMixin>[
        FItemGroup(
          children: <FItemMixin>[
            FItem(
              prefix: const Icon(FLucideIcons.folderPlus),
              title: Text(l10n.sidebarNewSubProject),
              onPress: () => _createProject(context, project.id),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.pencil),
              title: Text(l10n.commonRename),
              onPress: () => _renameProject(context, project),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.move),
              title: Text(l10n.commonMove),
              onPress: () => _moveProject(context, project),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.folderSearch),
              title: Text(project.folderPath == null ? l10n.sidebarBindFolder : l10n.sidebarUnbindFolder),
              onPress: () => _bindFolder(context, project),
            ),
            if (project.folderPath != null)
              FItem(
                prefix: const Icon(FLucideIcons.refreshCw),
                title: Text(l10n.sidebarScanFolder),
                onPress: () => _scanFolder(context, project),
              ),
            FItem(
              prefix: const Icon(FLucideIcons.star),
              title: Text(l10n.sidebarToggleFavorite),
              onPress: () => library.setProjectFavorite(project.id, !project.isFavorite),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.pin),
              title: Text(l10n.sidebarTogglePin),
              onPress: () => library.setProjectPinned(project.id, !project.isPinned),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.trash2),
              title: Text(l10n.assetMoveToTrash),
              onPress: () => _trashProject(context, project),
            ),
          ],
        ),
      ],
      child: tile,
    );
  }

  Widget _trashSection(BuildContext context) {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.sm, vertical: tokens.spacing.xs),
          child: Text(
            l10n.sidebarTrash,
            style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
          ),
        ),
        for (final project in scope.library.trashedProjects)
          FItem.raw(
            prefix: Icon(FLucideIcons.folderX, size: tokens.iconSm, color: colors.mutedForeground),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(project.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                FButton.icon(
                  onPress: () => scope.library.restoreProject(project.id),
                  variant: .ghost,
                  size: .sm,
                  semanticsLabel: l10n.assetRestore,
                  child: Icon(FLucideIcons.undo2, size: tokens.iconSm),
                ),
                FButton.icon(
                  onPress: () => _deleteForever(context, project),
                  variant: .ghost,
                  size: .sm,
                  semanticsLabel: l10n.assetDeleteForever,
                  child: Icon(FLucideIcons.x, size: tokens.iconSm),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _toggleExpanded(int id) {
    setState(() {
      if (!_expanded.remove(id)) _expanded.add(id);
    });
  }

  List<_ProjectRow> _flatten(List<Project> projects) {
    final byParent = <int?, List<Project>>{};
    for (final project in projects) {
      byParent.putIfAbsent(project.parentId, () => <Project>[]).add(project);
    }
    final rows = <_ProjectRow>[];

    void walk(int? parentId, int depth) {
      final children = byParent[parentId];
      if (children == null) return;
      for (final project in children) {
        final hasChildren = byParent.containsKey(project.id);
        final expanded = _expanded.contains(project.id);
        rows.add(_ProjectRow(project: project, depth: depth, hasChildren: hasChildren, expanded: expanded));
        if (hasChildren && expanded) walk(project.id, depth + 1);
      }
    }

    walk(null, 0);
    return rows;
  }

  Future<void> _createProject(BuildContext context, int? parentId) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    if (parentId != null && await scope.library.projectDepth(parentId) >= _maxProjectDepth - 1) {
      if (!context.mounted) return;
      showFToast(context: context, title: Text(l10n.projectDepthWarning(_maxProjectDepth)));
      return;
    }
    if (!context.mounted) return;
    final name = await showTextInputDialog(
      context,
      title: parentId == null ? l10n.sidebarNewProject : l10n.sidebarNewSubProject,
      label: l10n.projectName,
      hint: l10n.projectNameHint,
      validator: (String value) => validateProjectName(l10n, value),
    );
    if (name == null) return;
    await scope.library.createProject(name: name, parentId: parentId);
    if (parentId != null && mounted) setState(() => _expanded.add(parentId));
  }

  Future<void> _renameProject(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final name = await showTextInputDialog(
      context,
      title: l10n.commonRename,
      label: l10n.projectName,
      hint: l10n.projectNameHint,
      initial: project.name,
      validator: (String value) => validateProjectName(l10n, value),
    );
    if (name == null) return;
    await scope.library.renameProject(project.id, name);
  }

  Future<void> _moveProject(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await showMoveProjectDialog(
      context,
      project: project,
      projects: scope.library.projects,
    );
    if (result.cancelled) return;
    final moved = await scope.library.moveProject(project.id, result.parentId);
    if (!moved && context.mounted) {
      showFToast(context: context, title: Text(l10n.projectMoveSelfError));
    }
  }

  Future<void> _bindFolder(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    if (project.folderPath != null) {
      await scope.library.bindProjectFolder(project.id, null);
      if (context.mounted) showFToast(context: context, title: Text(l10n.toastFolderUnbound));
      return;
    }
    final directory = await getDirectoryPath();
    if (directory == null) return;
    await scope.library.bindProjectFolder(project.id, directory);
    if (context.mounted) showFToast(context: context, title: Text(l10n.toastFolderBound));
  }

  Future<void> _scanFolder(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final result = await scope.library.scanProjectFolder(project.id);
    if (!context.mounted) return;
    showFToast(context: context, title: Text(l10n.toastScanCompleted(result.imported)));
  }

  Future<void> _trashProject(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.projectDeleteTitle,
      message: l10n.projectDeleteMessage(project.name),
      confirmLabel: l10n.assetMoveToTrash,
      destructive: true,
    );
    if (!confirmed) return;
    await scope.library.trashProject(project.id);
    if (context.mounted) showFToast(context: context, title: Text(l10n.toastMovedToTrash));
  }

  Future<void> _deleteForever(BuildContext context, Project project) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.assetDeleteForever,
      message: l10n.assetDeleteForeverMessage(project.name),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed) return;
    await scope.library.deleteProjectForever(project.id);
    if (context.mounted) showFToast(context: context, title: Text(l10n.toastRemovedForever));
  }
}

class _ProjectRow {
  const _ProjectRow({
    required this.project,
    required this.depth,
    required this.hasChildren,
    required this.expanded,
  });

  final Project project;
  final int depth;
  final bool hasChildren;
  final bool expanded;
}
