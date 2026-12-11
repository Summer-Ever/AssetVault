import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/labels.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';
import 'package:assetvault_m4/features/projects/project_dialogs.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 顶部工具栏：搜索、类型 / 角色筛选、排序、视图切换、导入。
class BrowserToolbar extends StatefulWidget {
  const BrowserToolbar({super.key});

  @override
  State<BrowserToolbar> createState() => _BrowserToolbarState();
}

class _BrowserToolbarState extends State<BrowserToolbar> {
  late final TextEditingController _searchController;
  bool _searchInitialized = false;
  Timer? _searchDebounce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_searchInitialized) return;
    _searchInitialized = true;
    _searchController = TextEditingController(text: AppScope.of(context).library.search);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(MotionTokens.debounce, () {
      if (!mounted) return;
      AppScope.of(context).library.setSearch(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md, vertical: tokens.spacing.sm),
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[scope.library, scope.browser]),
          builder: (context, _) {
            final library = scope.library;
            final browser = scope.browser;
            final hasFilters = library.type != null || library.role != null || library.search.isNotEmpty;
            // 字体缩放放大时同步放宽筛选框宽度，避免选项文字被裁掉。
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final selectWidth = tokens.listTypeColumnWidth * (textScale > 1 ? textScale : 1);

            final Widget search = FTextField(
              control: .managed(
                controller: _searchController,
                onChange: (TextEditingValue value) => _onSearchChanged(value.text),
              ),
              hint: l10n.toolbarSearchHint,
              size: .sm,
              clearable: (TextEditingValue value) => value.text.isNotEmpty,
              prefixBuilder: (context, style, variants) => Icon(
                FLucideIcons.search,
                size: tokens.iconSm,
                color: colors.mutedForeground,
              ),
            );

            final List<Widget> controls = <Widget>[
              SizedBox(
                width: selectWidth,
                child: FSelect<AssetType?>(
                  items: <String, AssetType?>{
                    l10n.commonAll: null,
                    for (final type in AssetType.values) assetTypeLabel(l10n, type): type,
                  },
                  control: .lifted(value: library.type, onChange: library.setType),
                  size: .sm,
                  hint: l10n.commonAll,
                  label: Text(l10n.toolbarFilterType),
                ),
              ),
              SizedBox(
                width: selectWidth,
                child: FSelect<AssetRole?>(
                  items: <String, AssetRole?>{
                    l10n.commonAll: null,
                    for (final role in AssetRole.values) assetRoleLabel(l10n, role): role,
                  },
                  control: .lifted(value: library.role, onChange: library.setRole),
                  size: .sm,
                  hint: l10n.commonAll,
                  label: Text(l10n.toolbarFilterRole),
                ),
              ),
              SizedBox(
                width: selectWidth,
                child: FSelect<SortField>(
                  items: <String, SortField>{
                    for (final field in SortField.values) sortFieldLabel(l10n, field): field,
                  },
                  control: .lifted(value: library.sortField, onChange: (SortField? field) {
                    if (field != null) library.setSort(field, ascending: library.ascending);
                  }),
                  size: .sm,
                  label: Text(l10n.toolbarSort),
                ),
              ),
              _ToolbarIconButton(
                icon: library.ascending ? FLucideIcons.arrowUp : FLucideIcons.arrowDown,
                tooltip: library.ascending ? l10n.sortAscending : l10n.sortDescending,
                onPress: () => library.setSort(library.sortField),
              ),
              _ToolbarIconButton(
                icon: browser.viewMode == ViewMode.grid ? FLucideIcons.layoutGrid : FLucideIcons.list,
                tooltip: browser.viewMode == ViewMode.grid ? l10n.toolbarViewGrid : l10n.toolbarViewList,
                onPress: () => browser.setViewMode(
                  browser.viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid,
                ),
              ),
              if (hasFilters)
                _ToolbarIconButton(
                  icon: FLucideIcons.listFilter,
                  tooltip: l10n.toolbarClearFilters,
                  onPress: () {
                    _searchController.clear();
                    library.setSearch('');
                    library.setType(null);
                    library.setRole(null);
                  },
                ),
              _ToolbarIconButton(
                icon: FLucideIcons.folderPlus,
                tooltip: l10n.toolbarImportFolder,
                onPress: () => _import(context, directory: true),
              ),
              _ToolbarIconButton(
                icon: FLucideIcons.plus,
                tooltip: l10n.toolbarImportFiles,
                onPress: () => _import(context, directory: false),
              ),
            ];

            return LayoutBuilder(
              builder: (context, constraints) {
                // 窄宽度（界面缩放放大或窗口收窄）下改为两行，避免工具栏溢出。
                // 断点随字体缩放放大：文本变大后单行同样放不下。
                final twoRowWidth = context.theme.breakpoints.md * (textScale > 1 ? textScale : 1);
                if (constraints.maxWidth < twoRowWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      search,
                      SizedBox(height: tokens.spacing.sm),
                      Wrap(
                        spacing: tokens.spacing.sm,
                        runSpacing: tokens.spacing.sm,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: controls,
                      ),
                    ],
                  );
                }

                return Row(
                  children: <Widget>[
                    Expanded(child: search),
                    for (final control in controls) ...<Widget>[
                      SizedBox(width: tokens.spacing.sm),
                      control,
                    ],
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _import(BuildContext context, {required bool directory}) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);

    final mode = await showImportModeDialog(context);
    if (mode == null || !context.mounted) return;

    final List<String> paths;
    if (directory) {
      final selected = await getDirectoryPath();
      if (selected == null) return;
      paths = <String>[selected];
    } else {
      final files = await openFiles();
      if (files.isEmpty) return;
      paths = files.map((XFile file) => file.path).toList(growable: false);
    }

    final result = await scope.library.importPaths(
      paths,
      projectId: scope.library.projectId,
      mode: mode,
    );
    if (!context.mounted) return;

    if (!result.isSuccess) {
      showFToast(context: context, title: Text(l10n.toastImportFailed));
      return;
    }
    showFToast(
      context: context,
      title: Text(
        result.skipped > 0
            ? l10n.toastImportedSkipped(result.imported, result.skipped)
            : l10n.toastImportedCount(result.imported),
      ),
    );
  }
}

class _ToolbarIconButton extends StatelessWidget {
  const _ToolbarIconButton({required this.icon, required this.tooltip, required this.onPress});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    return FTooltip(
      tipBuilder: (context, _) => Text(tooltip),
      child: FButton.icon(
        onPress: onPress,
        variant: .ghost,
        size: .sm,
        semanticsLabel: tooltip,
        child: Icon(icon, size: tokens.iconSm),
      ),
    );
  }
}
