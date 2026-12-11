import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/formatters.dart';
import 'package:assetvault_m4/app/labels.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/browser/asset_thumbnail.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 紧凑列表行。
class AssetRow extends StatelessWidget {
  const AssetRow({
    super.key,
    required this.asset,
    required this.selected,
    required this.onPress,
    required this.onDoubleTap,
  });

  final Asset asset;
  final bool selected;
  final VoidCallback onPress;
  final VoidCallback onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final rowHeight = scaledRowHeight(tokens, MediaQuery.textScalerOf(context));
    final cellStyle = context.theme.typography.body.xs.copyWith(color: colors.mutedForeground);

    return FTappable(
      selected: selected,
      onPress: onPress,
      onDoubleTap: onDoubleTap,
      semanticsLabel: asset.displayName,
      builder: (context, variants, _) {
        final hovered = variants.contains(FTappableVariant.hovered);
        final pressed = variants.contains(FTappableVariant.pressed);
        final focused = variants.contains(FTappableVariant.focused);

        final background = selected
            ? colors.secondary
            : pressed
                ? colors.muted
                : hovered
                    ? colors.hover(colors.background)
                    : colors.background;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            border: Border(
              bottom: BorderSide(color: colors.border, width: tokens.hairline),
              left: BorderSide(
                color: focused || selected ? colors.primary : colors.border,
                width: tokens.selectionStroke,
              ),
            ),
          ),
          child: SizedBox(
            height: rowHeight,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: tokens.iconLg,
                      height: tokens.iconLg,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(tokens.radiusXs),
                        child: ColoredBox(color: colors.muted, child: AssetThumbnail(asset: asset)),
                      ),
                    ),
                    SizedBox(width: tokens.spacing.sm),
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          if (asset.isMissing) ...<Widget>[
                            Icon(FLucideIcons.alertTriangle, size: tokens.iconSm, color: colors.destructive),
                            SizedBox(width: tokens.spacing.xs),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  asset.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.theme.typography.body.sm.copyWith(color: colors.foreground),
                                ),
                                if (asset.tagList.isNotEmpty)
                                  Text(
                                    asset.tagList.join(', '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: cellStyle,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: tokens.listTypeColumnWidth,
                      child: Text(assetTypeLabel(l10n, asset.type), maxLines: 1, overflow: TextOverflow.ellipsis, style: cellStyle),
                    ),
                    SizedBox(
                      width: tokens.listRoleColumnWidth,
                      child: Text(assetRoleLabel(l10n, asset.role), maxLines: 1, overflow: TextOverflow.ellipsis, style: cellStyle),
                    ),
                    SizedBox(
                      width: tokens.listSizeColumnWidth,
                      child: Text(formatFileSize(l10n, asset.size), maxLines: 1, overflow: TextOverflow.ellipsis, style: cellStyle),
                    ),
                    SizedBox(
                      width: tokens.listTimeColumnWidth,
                      child: Text(formatTimestamp(asset.modifiedAt), maxLines: 1, overflow: TextOverflow.ellipsis, style: cellStyle),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 列表表头。
class AssetListHeader extends StatelessWidget {
  const AssetListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final rowHeight = scaledRowHeight(tokens, MediaQuery.textScalerOf(context));
    final style = context.theme.typography.body.xs.copyWith(color: colors.mutedForeground);

    Widget cell(String label, double width) => SizedBox(
      width: width,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(bottom: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: SizedBox(
        height: rowHeight,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
            child: Row(
              children: <Widget>[
                SizedBox(width: tokens.iconLg + tokens.spacing.sm),
                Expanded(child: Text(l10n.assetFieldOriginalName, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)),
                cell(l10n.assetFieldType, tokens.listTypeColumnWidth),
                cell(l10n.assetFieldRole, tokens.listRoleColumnWidth),
                cell(l10n.assetFieldSize, tokens.listSizeColumnWidth),
                cell(l10n.assetFieldModifiedAt, tokens.listTimeColumnWidth),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
