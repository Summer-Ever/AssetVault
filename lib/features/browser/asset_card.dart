import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/labels.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/browser/asset_thumbnail.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 网格卡片。
class AssetCard extends StatelessWidget {
  const AssetCard({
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
    final footerHeight = scaledRowHeight(tokens, MediaQuery.textScalerOf(context));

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
                    ? colors.hover(colors.card)
                    : colors.card;

        return DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(tokens.radiusMd),
            border: Border.all(
              color: focused || selected ? colors.primary : colors.border,
              width: selected || focused ? tokens.selectionStroke : tokens.hairline,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                height: tokens.cardThumbHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(tokens.radiusMd)),
                  child: ColoredBox(
                    color: colors.muted,
                    child: AssetThumbnail(asset: asset),
                  ),
                ),
              ),
              SizedBox(
                height: footerHeight,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.spacing.sm,
                    vertical: tokens.spacing.xs,
                  ),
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
                      SizedBox(height: tokens.spacing.xs),
                      Row(
                        children: <Widget>[
                          Icon(AssetTypeIcon(asset.type).icon, size: tokens.iconSm, color: colors.mutedForeground),
                          SizedBox(width: tokens.spacing.xs),
                          Expanded(
                            child: Text(
                              assetRoleLabel(l10n, asset.role),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
                            ),
                          ),
                          if (asset.isMissing)
                            Icon(FLucideIcons.alertTriangle, size: tokens.iconSm, color: colors.destructive),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
