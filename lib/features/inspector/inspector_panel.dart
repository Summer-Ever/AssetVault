import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/formatters.dart';
import 'package:assetvault_m4/app/labels.dart';
import 'package:assetvault_m4/app/tags_field.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/project.dart';
import 'package:assetvault_m4/core/services/file_ops.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/browser/asset_thumbnail.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

const FileOps _fileOps = FileOps();

/// 右侧检查器：预览、别名 / 备注 / 标签内联编辑、角色与归属、元数据、打开与定位。
///
/// 单选展示详情；多选展示批量操作；未选展示空态。
class InspectorPanel extends StatelessWidget {
  const InspectorPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(left: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[scope.library, scope.browser]),
        builder: (context, _) {
          final browser = scope.browser;
          final selected = <Asset>[
            for (final asset in scope.library.items)
              if (browser.isSelected(asset.id)) asset,
          ];

          if (selected.isEmpty) return const _InspectorEmpty();
          if (selected.length == 1) return _SingleAssetInspector(asset: selected.first);
          return _BatchInspector(assets: selected);
        },
      ),
    );
  }
}

class _InspectorEmpty extends StatelessWidget {
  const _InspectorEmpty();

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(FLucideIcons.info, size: tokens.iconLg, color: colors.mutedForeground),
            SizedBox(height: tokens.spacing.sm),
            Text(
              l10n.inspectorEmpty,
              textAlign: TextAlign.center,
              style: context.theme.typography.body.sm.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}

class _SingleAssetInspector extends StatefulWidget {
  const _SingleAssetInspector({required this.asset});

  final Asset asset;

  @override
  State<_SingleAssetInspector> createState() => _SingleAssetInspectorState();
}

class _SingleAssetInspectorState extends State<_SingleAssetInspector> {
  late final TextEditingController _alias;
  late final TextEditingController _note;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _alias = TextEditingController(text: widget.asset.alias ?? '');
    _note = TextEditingController(text: widget.asset.note ?? '');
    _tags = widget.asset.tagList;
  }

  @override
  void didUpdateWidget(_SingleAssetInspector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset.id != widget.asset.id) {
      _alias.text = widget.asset.alias ?? '';
      _note.text = widget.asset.note ?? '';
      _tags = widget.asset.tagList;
    }
  }

  @override
  void dispose() {
    _alias.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final library = AppScope.of(context).library;
    final l10n = AppLocalizations.of(context);
    final alias = _alias.text.trim();
    final note = _note.text.trim();
    await library.updateAssetMetadata(
      id: widget.asset.id,
      alias: alias.isEmpty ? null : alias,
      note: note.isEmpty ? null : note,
      tags: _tags.join(','),
    );
    if (mounted) showFToast(context: context, title: Text(l10n.toastUpdated));
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final asset = widget.asset;
    final library = scope.library;
    final coverProjectId = asset.projectId ?? library.projectId;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(AssetTypeIcon(asset.type).icon, size: tokens.iconSm, color: colors.mutedForeground),
              SizedBox(width: tokens.spacing.xs),
              Expanded(
                child: Text(
                  asset.displayName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.theme.typography.display.sm.copyWith(color: colors.foreground),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spacing.sm),
          SizedBox(
            height: tokens.inspectorPreviewHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(tokens.radiusMd),
              child: ColoredBox(
                color: colors.muted,
                child: AssetThumbnail(asset: asset, fit: BoxFit.contain),
              ),
            ),
          ),
          if (asset.isMissing) ...<Widget>[
            SizedBox(height: tokens.spacing.sm),
            FAlert(
              title: Text(l10n.assetMissing),
              subtitle: Text(l10n.assetMissingHint),
              variant: .destructive,
            ),
          ],
          SizedBox(height: tokens.sectionGap),
          FTextField(
            control: .managed(controller: _alias),
            label: Text(l10n.assetFieldAlias),
            hint: l10n.assetFieldAliasHint,
            size: .sm,
            onSubmit: (_) => _save(),
          ),
          SizedBox(height: tokens.formGap),
          FTextField(
            control: .managed(controller: _note),
            label: Text(l10n.assetFieldNote),
            hint: l10n.assetFieldNoteHint,
            size: .sm,
            maxLines: 3,
          ),
          SizedBox(height: tokens.formGap),
          TagsField(
            tags: _tags,
            onChanged: (List<String> next) => setState(() => _tags = next),
            label: l10n.assetFieldTags,
            hint: l10n.assetFieldTagsHint,
            onSubmit: _save,
          ),
          SizedBox(height: tokens.formGap),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FButton(mainAxisSize: .min, size: .sm, onPress: _save, child: Text(l10n.commonSave)),
          ),
          SizedBox(height: tokens.sectionGap),
          FDivider(axis: .horizontal),
          SizedBox(height: tokens.formGap),
          FSelect<AssetRole>(
            items: <String, AssetRole>{
              for (final role in AssetRole.values) assetRoleLabel(l10n, role): role,
            },
            control: .lifted(
              value: asset.role,
              onChange: (AssetRole? role) {
                if (role != null) library.setAssetsRole(<int>[asset.id], role);
              },
            ),
            size: .sm,
            label: Text(l10n.assetFieldRole),
          ),
          SizedBox(height: tokens.formGap),
          FSelect<int?>(
            items: _projectItems(l10n, library.projects),
            control: .lifted(
              value: asset.projectId,
              onChange: (int? projectId) => library.setAssetsProject(<int>[asset.id], projectId),
            ),
            size: .sm,
            label: Text(l10n.assetFieldProject),
          ),
          SizedBox(height: tokens.sectionGap),
          FDivider(axis: .horizontal),
          SizedBox(height: tokens.formGap),
          _MetaRow(label: l10n.assetFieldOriginalName, value: asset.originalName),
          _MetaRow(label: l10n.assetFieldType, value: assetTypeLabel(l10n, asset.type)),
          _MetaRow(label: l10n.assetFieldSize, value: formatFileSize(l10n, asset.size)),
          _MetaRow(label: l10n.assetFieldDimensions, value: formatDimensions(l10n, asset.width, asset.height)),
          _MetaRow(label: l10n.assetFieldDuration, value: formatDuration(l10n, asset.durationMs)),
          _MetaRow(label: l10n.assetFieldModifiedAt, value: formatTimestamp(asset.modifiedAt)),
          _MetaRow(label: l10n.assetFieldAddedAt, value: formatTimestamp(asset.addedAt)),
          _MetaRow(label: l10n.assetFieldPath, value: asset.path),
          SizedBox(height: tokens.sectionGap),
          FDivider(axis: .horizontal),
          SizedBox(height: tokens.formGap),
          Wrap(
            spacing: tokens.spacing.sm,
            runSpacing: tokens.spacing.sm,
            children: <Widget>[
              FButton(
                variant: .outline,
                size: .sm,
                mainAxisSize: .min,
                onPress: () => _fileOps.openFile(asset.path),
                child: Text(l10n.commonOpen),
              ),
              FButton(
                variant: .outline,
                size: .sm,
                mainAxisSize: .min,
                onPress: () => _fileOps.revealInExplorer(asset.path),
                child: Text(l10n.commonLocate),
              ),
              if (coverProjectId != null)
                FButton(
                  variant: .outline,
                  size: .sm,
                  mainAxisSize: .min,
                  onPress: () => library.setProjectCover(coverProjectId, asset.id),
                  child: Text(l10n.assetSetAsCover),
                ),
              if (asset.isMissing)
                FButton(
                  variant: .outline,
                  size: .sm,
                  mainAxisSize: .min,
                  onPress: () => library.refreshAssetFile(asset.id),
                  child: Text(l10n.commonRetry),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BatchInspector extends StatefulWidget {
  const _BatchInspector({required this.assets});

  final List<Asset> assets;

  @override
  State<_BatchInspector> createState() => _BatchInspectorState();
}

class _BatchInspectorState extends State<_BatchInspector> {
  List<String> _pendingTags = const <String>[];

  List<int> get _ids => <int>[for (final asset in widget.assets) asset.id];

  Future<void> _applyTags() async {
    final library = AppScope.of(context).library;
    final l10n = AppLocalizations.of(context);
    if (_pendingTags.isEmpty) return;
    await library.addTagsToAssets(_ids, _pendingTags.join(','));
    if (!mounted) return;
    setState(() => _pendingTags = const <String>[]);
    showFToast(context: context, title: Text(l10n.toastUpdated));
  }

  Future<void> _trash() async {
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    await scope.library.trashAssets(_ids);
    scope.browser.clear();
    if (mounted) showFToast(context: context, title: Text(l10n.toastMovedToTrash));
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final library = scope.library;

    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.inspectorMultiSelect(widget.assets.length),
            style: context.theme.typography.display.md.copyWith(color: colors.foreground),
          ),
          SizedBox(height: tokens.sectionGap),
          Text(
            l10n.inspectorBatchRole,
            style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
          ),
          SizedBox(height: tokens.spacing.xs),
          FItemGroup(
            children: <FItemMixin>[
              for (final role in AssetRole.values)
                FItem(
                  prefix: const Icon(FLucideIcons.tag),
                  title: Text(assetRoleLabel(l10n, role)),
                  onPress: () => library.setAssetsRole(_ids, role),
                ),
            ],
          ),
          SizedBox(height: tokens.formGap),
          FSelect<int?>(
            items: _projectItems(l10n, library.projects),
            control: .lifted(
              value: null,
              onChange: (int? projectId) => library.setAssetsProject(_ids, projectId),
            ),
            size: .sm,
            label: Text(l10n.inspectorBatchProject),
          ),
          SizedBox(height: tokens.formGap),
          TagsField(
            tags: _pendingTags,
            onChanged: (List<String> next) => setState(() => _pendingTags = next),
            label: l10n.inspectorBatchTags,
            hint: l10n.assetFieldTagsHint,
            onSubmit: _applyTags,
          ),
          SizedBox(height: tokens.formGap),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FButton(
              mainAxisSize: .min,
              size: .sm,
              onPress: _applyTags,
              child: Text(l10n.commonApply),
            ),
          ),
          SizedBox(height: tokens.sectionGap),
          FDivider(axis: .horizontal),
          SizedBox(height: tokens.formGap),
          FButton(
            variant: .destructive,
            size: .sm,
            mainAxisSize: .min,
            onPress: _trash,
            child: Text(l10n.inspectorBatchTrash),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: tokens.listRoleColumnWidth,
            child: Text(
              label,
              style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
            ),
          ),
          SizedBox(width: tokens.spacing.sm),
          Expanded(
            child: Text(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.theme.typography.body.sm.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// 项目下拉项：同名项目追加 id 以保证键与值一一对应。
Map<String, int?> _projectItems(AppLocalizations l10n, List<Project> projects) {
  final nameCount = <String, int>{};
  for (final project in projects) {
    nameCount[project.name] = (nameCount[project.name] ?? 0) + 1;
  }

  return <String, int?>{
    l10n.commonNone: null,
    for (final project in projects)
      (nameCount[project.name]! > 1 ? '${project.name} #${project.id}' : project.name): project.id,
  };
}
