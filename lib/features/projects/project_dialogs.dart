import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/models/project.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 项目名称校验。
String? validateProjectName(AppLocalizations l10n, String value, {int maxLength = 64}) {
  if (value.isEmpty) return l10n.projectNameRequired;
  if (value.length > maxLength) return l10n.projectNameTooLong(maxLength);
  return null;
}

/// 移动项目的结果：目标父项目 id 与是否取消。
typedef MoveProjectResult = ({int? parentId, bool cancelled});

/// 选择新的父项目。
Future<MoveProjectResult> showMoveProjectDialog(
  BuildContext context, {
  required Project project,
  required List<Project> projects,
}) async {
  final l10n = AppLocalizations.of(context);
  final excluded = <int>{project.id, ..._descendantIds(projects, project.id)};
  final items = <String, int?>{
    l10n.projectMoveRoot: null,
    for (final candidate in projects)
      if (!excluded.contains(candidate.id)) '${candidate.name} · ${candidate.id}': candidate.id,
  };

  final result = await showFDialog<MoveProjectResult>(
    context: context,
    builder: (context, style, _) {
      final tokens = AppTokens.of(context);
      final colors = context.theme.colors;
      var selected = project.parentId;

      return FDialog(
        style: style,
        builder: (context, _) => StatefulBuilder(
          builder: (context, setState) => Padding(
            padding: EdgeInsets.all(tokens.spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.projectMoveTitle,
                  style: context.theme.typography.display.lg.copyWith(color: colors.foreground),
                ),
                SizedBox(height: tokens.spacing.md),
                FSelect<int?>(
                  items: items,
                  control: .lifted(
                    value: selected,
                    onChange: (int? value) => setState(() => selected = value),
                  ),
                  label: Text(l10n.projectMoveTarget),
                ),
                SizedBox(height: tokens.dialogGap),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    FButton(
                      variant: .outline,
                      mainAxisSize: .min,
                      onPress: () => Navigator.of(context).pop((parentId: null, cancelled: true)),
                      child: Text(l10n.commonCancel),
                    ),
                    SizedBox(width: tokens.spacing.sm),
                    FButton(
                      mainAxisSize: .min,
                      onPress: () => Navigator.of(context).pop((parentId: selected, cancelled: false)),
                      child: Text(l10n.commonMove),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result ?? (parentId: null, cancelled: true);
}

/// 选择导入策略。
Future<ImportMode?> showImportModeDialog(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  return showFDialog<ImportMode>(
    context: context,
    builder: (context, style, _) {
      final tokens = AppTokens.of(context);
      final colors = context.theme.colors;
      return FDialog(
        style: style,
        builder: (context, _) => Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.importModeTitle,
                style: context.theme.typography.display.lg.copyWith(color: colors.foreground),
              ),
              SizedBox(height: tokens.spacing.md),
              FItemGroup(
                children: <FItemMixin>[
                  FItem(
                    title: Text(l10n.importModeReference),
                    subtitle: Text(l10n.importModeReferenceHint),
                    onPress: () => Navigator.of(context).pop(ImportMode.reference),
                  ),
                  FItem(
                    title: Text(l10n.importModeCopy),
                    subtitle: Text(l10n.importModeCopyHint),
                    onPress: () => Navigator.of(context).pop(ImportMode.copy),
                  ),
                ],
              ),
              SizedBox(height: tokens.dialogGap),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  FButton(
                    variant: .outline,
                    mainAxisSize: .min,
                    onPress: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Set<int> _descendantIds(List<Project> projects, int rootId) {
  final result = <int>{};
  var frontier = <int>[rootId];
  while (frontier.isNotEmpty) {
    final next = <int>[];
    for (final project in projects) {
      final parentId = project.parentId;
      if (parentId != null && frontier.contains(parentId) && result.add(project.id)) {
        next.add(project.id);
      }
    }
    frontier = next;
  }
  return result;
}
