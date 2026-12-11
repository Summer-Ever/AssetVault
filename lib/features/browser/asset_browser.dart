import 'dart:math' as math;

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/gestures.dart' show kPrimaryMouseButton;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/dialogs.dart';
import 'package:assetvault_m4/app/labels.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/services/file_ops.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/browser/asset_card.dart';
import 'package:assetvault_m4/features/browser/asset_row.dart';
import 'package:assetvault_m4/features/browser/browser_toolbar.dart';
import 'package:assetvault_m4/features/projects/project_dialogs.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

const FileOps _fileOps = FileOps();

/// 中间浏览区：工具栏 + 虚拟化网格 / 列表 + 多选 + 拖放导入。
class AssetBrowser extends StatefulWidget {
  const AssetBrowser({super.key});

  @override
  State<AssetBrowser> createState() => _AssetBrowserState();
}

class _AssetBrowserState extends State<AssetBrowser> {
  final ScrollController _scrollController = ScrollController();
  _GridGeometry? _geometry;
  bool _dragging = false;
  Offset? _bandStart;
  Rect? _band;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const BrowserToolbar(),
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge(<Listenable>[scope.library, scope.browser]),
            builder: (context, _) {
              final library = scope.library;
              final Widget content = switch (library.state) {
                LoadState.idle || LoadState.loading => _LoadingState(tokens: tokens),
                LoadState.error => _ErrorState(
                  message: l10n.browserErrorHint,
                  onRetry: library.reload,
                ),
                LoadState.ready => library.items.isEmpty
                    ? _EmptyState(
                      title: library.search.isNotEmpty || library.type != null || library.role != null
                          ? l10n.browserEmptySearchTitle
                          : l10n.browserEmptyTitle,
                      hint: library.search.isNotEmpty || library.type != null || library.role != null
                          ? l10n.browserEmptySearchHint
                          : l10n.browserEmptyHint,
                    )
                    : _content(context),
              };

              return DropTarget(
                onDragEntered: (_) => setState(() => _dragging = true),
                onDragExited: (_) => setState(() => _dragging = false),
                onDragDone: (DropDoneDetails details) => _onDrop(context, details),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(child: content),
                    if (_dragging)
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.secondary,
                            border: Border.all(color: colors.primary, width: tokens.selectionStroke),
                          ),
                          child: Center(
                            child: Text(
                              l10n.browserDropHint,
                              style: context.theme.typography.display.lg.copyWith(color: colors.primary),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context) {
    final scope = AppScope.of(context);
    final library = scope.library;
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return Focus(
      onKeyEvent: _onKey,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: (_) => _endBand(),
        onPointerCancel: (_) => _endBand(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final geometry = _GridGeometry.resolve(
              width: constraints.maxWidth,
              tokens: tokens,
              textScaler: MediaQuery.textScalerOf(context),
              listMode: scope.browser.viewMode == ViewMode.list,
            );
            _geometry = geometry;

            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (ScrollNotification notification) {
                      if (notification.metrics.extentAfter < 400) library.loadMore();
                      return false;
                    },
                    child: scope.browser.viewMode == ViewMode.grid
                        ? _grid(context, geometry)
                        : _list(context, geometry),
                  ),
                ),
                if (_band != null)
                  Positioned.fromRect(
                    rect: _band!,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.secondary,
                          border: Border.all(color: colors.primary, width: tokens.hairline),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, _GridGeometry geometry) {
    final scope = AppScope.of(context);
    final library = scope.library;
    final browser = scope.browser;
    final tokens = AppTokens.of(context);

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(tokens.spacing.md),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: geometry.columns,
        mainAxisExtent: geometry.cellHeight,
        crossAxisSpacing: geometry.gap,
        mainAxisSpacing: geometry.gap,
      ),
      itemCount: library.items.length,
      itemBuilder: (context, index) {
        final asset = library.items[index];
        return FContextMenu(
          key: ValueKey<int>(asset.id),
          secondaryPress: true,
          menu: _assetMenu(context, asset),
          child: AssetCard(
            asset: asset,
            selected: browser.isSelected(asset.id),
            onPress: () => _onPress(asset),
            onDoubleTap: () => _fileOps.openFile(asset.path),
          ),
        );
      },
    );
  }

  Widget _list(BuildContext context, _GridGeometry geometry) {
    final scope = AppScope.of(context);
    final library = scope.library;
    final browser = scope.browser;

    return Column(
      children: <Widget>[
        const AssetListHeader(),
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            itemExtent: geometry.cellHeight,
            itemCount: library.items.length,
            itemBuilder: (context, index) {
              final asset = library.items[index];
              return FContextMenu(
                key: ValueKey<int>(asset.id),
                secondaryPress: true,
                menu: _assetMenu(context, asset),
                child: AssetRow(
                  asset: asset,
                  selected: browser.isSelected(asset.id),
                  onPress: () => _onPress(asset),
                  onDoubleTap: () => _fileOps.openFile(asset.path),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _onPress(Asset asset) {
    final scope = AppScope.of(context);
    final keyboard = HardwareKeyboard.instance;
    final browser = scope.browser;

    if (keyboard.isControlPressed) {
      browser.toggle(asset.id);
    } else if (keyboard.isShiftPressed) {
      browser.selectRange(scope.library.items, asset.id);
    } else {
      browser.selectOnly(asset.id);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final scope = AppScope.of(context);
    final browser = scope.browser;
    final library = scope.library;
    final keyboard = HardwareKeyboard.instance;

    if (event.logicalKey == LogicalKeyboardKey.escape) {
      browser.clear();
      return KeyEventResult.handled;
    }
    if (keyboard.isControlPressed && event.logicalKey == LogicalKeyboardKey.keyA) {
      browser.selectAll(library.items);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.delete && browser.hasSelection) {
      _trashSelection(context);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onPointerDown(PointerDownEvent event) {
    if (event.buttons != kPrimaryMouseButton) return;
    _bandStart = event.localPosition;
  }

  void _onPointerMove(PointerMoveEvent event) {
    final start = _bandStart;
    if (start == null) return;
    final current = event.localPosition;
    if (_band == null && (current - start).distance < 6) return;
    setState(() {
      _band = Rect.fromPoints(start, current);
    });
    _applyBand();
  }

  void _endBand() {
    _bandStart = null;
    if (_band != null) setState(() => _band = null);
  }

  void _applyBand() {
    final band = _band;
    final geometry = _geometry;
    if (band == null || geometry == null) return;
    final scope = AppScope.of(context);
    final items = scope.library.items;
    if (items.isEmpty) return;

    final offset = _scrollController.hasClients ? _scrollController.offset : 0.0;
    final selected = <int>[];

    for (var index = 0; index < items.length; index++) {
      final rect = geometry.cellRect(index, scrollOffset: offset);
      if (rect.overlaps(band)) selected.add(items[index].id);
    }
    scope.browser.replaceSelection(selected);
  }

  List<int> _targetIds(Asset asset) {
    final browser = AppScope.of(context).browser;
    return browser.isSelected(asset.id) ? browser.selectedIds.toList(growable: false) : <int>[asset.id];
  }

  List<FItemGroupMixin> _assetMenu(BuildContext context, Asset asset) {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final library = scope.library;
    final inTrash = library.smartView == SmartView.trash;

    return <FItemGroupMixin>[
      FItemGroup(
        children: <FItemMixin>[
          if (!inTrash) ...<FItemMixin>[
            FItem(
              prefix: const Icon(FLucideIcons.externalLink),
              title: Text(l10n.commonOpen),
              onPress: () => _fileOps.openFile(asset.path),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.folderSearch),
              title: Text(l10n.commonLocate),
              onPress: () => _fileOps.revealInExplorer(asset.path),
            ),
            if (library.projectId != null)
              FItem(
                prefix: const Icon(FLucideIcons.image),
                title: Text(l10n.assetSetAsCover),
                onPress: () => library.setProjectCover(library.projectId!, asset.id),
              ),
          ],
          for (final role in AssetRole.values)
            FItem(
              prefix: const Icon(FLucideIcons.tag),
              title: Text(assetRoleLabel(l10n, role)),
              onPress: () => library.setAssetsRole(_targetIds(asset), role),
            ),
          if (inTrash) ...<FItemMixin>[
            FItem(
              prefix: const Icon(FLucideIcons.undo2),
              title: Text(l10n.assetRestore),
              onPress: () => library.restoreAssets(_targetIds(asset)),
            ),
            FItem(
              prefix: const Icon(FLucideIcons.trash2),
              title: Text(l10n.assetDeleteForever),
              onPress: () => _deleteForever(context, asset),
            ),
          ] else
            FItem(
              prefix: const Icon(FLucideIcons.trash2),
              title: Text(l10n.assetMoveToTrash),
              onPress: () => _trashAssets(_targetIds(asset)),
            ),
        ],
      ),
    ];
  }

  Future<void> _trashAssets(List<int> ids) async {
    if (ids.isEmpty) return;
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    await scope.library.trashAssets(ids);
    scope.browser.clear();
    if (mounted) showFToast(context: context, title: Text(l10n.toastMovedToTrash));
  }

  Future<void> _trashSelection(BuildContext context) async {
    final ids = AppScope.of(context).browser.selectedIds.toList(growable: false);
    await _trashAssets(ids);
  }

  Future<void> _deleteForever(BuildContext context, Asset asset) async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final ids = _targetIds(asset);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.assetDeleteForever,
      message: l10n.assetDeleteForeverMessage(asset.displayName),
      confirmLabel: l10n.commonDelete,
      destructive: true,
    );
    if (!confirmed) return;
    await scope.library.deleteAssetsForever(ids);
    scope.browser.clear();
    if (context.mounted) showFToast(context: context, title: Text(l10n.toastRemovedForever));
  }

  Future<void> _onDrop(BuildContext context, DropDoneDetails details) async {
    setState(() => _dragging = false);
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final paths = details.files.map((DropItem file) => file.path).toList(growable: false);
    if (paths.isEmpty) return;

    final mode = await showImportModeDialog(context);
    if (mode == null || !context.mounted) return;

    final result = await scope.library.importPaths(paths, projectId: scope.library.projectId, mode: mode);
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

/// 网格 / 列表的几何参数（用于框选计算）。
class _GridGeometry {
  const _GridGeometry({
    required this.columns,
    required this.cellWidth,
    required this.cellHeight,
    required this.gap,
    required this.padding,
    required this.headerHeight,
    required this.listMode,
  });

  final int columns;
  final double cellWidth;
  final double cellHeight;
  final double gap;
  final double padding;
  final double headerHeight;
  final bool listMode;

  static _GridGeometry resolve({
    required double width,
    required AppTokens tokens,
    required TextScaler textScaler,
    required bool listMode,
  }) {
    final padding = tokens.spacing.md;
    final gap = tokens.spacing.md;
    final rowHeight = scaledRowHeight(tokens, textScaler);
    if (listMode) {
      return _GridGeometry(
        columns: 1,
        cellWidth: width,
        cellHeight: rowHeight,
        gap: 0,
        padding: 0,
        headerHeight: rowHeight,
        listMode: true,
      );
    }

    final available = width - padding * 2;
    final columns = math.max(1, ((available + gap) / (tokens.cardWidth + gap)).floor());
    final cellWidth = (available - (columns - 1) * gap) / columns;
    return _GridGeometry(
      columns: columns,
      cellWidth: cellWidth,
      cellHeight: tokens.cardThumbHeight + rowHeight,
      gap: gap,
      padding: padding,
      headerHeight: 0,
      listMode: false,
    );
  }

  Rect cellRect(int index, {required double scrollOffset}) {
    if (listMode) {
      final top = headerHeight + index * cellHeight - scrollOffset;
      return Rect.fromLTWH(0, top, cellWidth, cellHeight);
    }
    final row = index ~/ columns;
    final column = index % columns;
    final left = padding + column * (cellWidth + gap);
    final top = padding + row * (cellHeight + gap) - scrollOffset;
    return Rect.fromLTWH(left, top, cellWidth, cellHeight);
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.tokens});

  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const FProgress(),
          SizedBox(height: tokens.spacing.md),
          Text(l10n.commonLoading, style: context.theme.typography.body.sm),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppTokens.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FAlert(title: Text(l10n.browserErrorTitle), subtitle: Text(message), variant: .destructive),
            SizedBox(height: tokens.spacing.md),
            FButton(onPress: onRetry, mainAxisSize: .min, child: Text(l10n.commonRetry)),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(FLucideIcons.inbox, size: tokens.iconLg, color: colors.mutedForeground),
            SizedBox(height: tokens.spacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.theme.typography.display.xl.copyWith(color: colors.foreground),
            ),
            SizedBox(height: tokens.spacing.xs),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.sm.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
