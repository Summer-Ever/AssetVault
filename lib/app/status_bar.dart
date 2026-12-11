import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 状态栏：资产数量、选中数量、扫描状态、库根目录。
class StatusBar extends StatelessWidget {
  const StatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final textStyle = context.theme.typography.body.xs.copyWith(color: colors.mutedForeground);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(top: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: SizedBox(
        height: tokens.statusBarHeight,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
          child: ListenableBuilder(
            listenable: Listenable.merge(<Listenable>[scope.library, scope.browser]),
            builder: (context, _) {
              final library = scope.library;
              final selection = scope.browser.selectionCount;
              final root = library.paths?.root ?? l10n.commonUnknown;

              return Row(
                children: <Widget>[
                  Icon(FLucideIcons.boxes, size: tokens.iconSm, color: colors.mutedForeground),
                  SizedBox(width: tokens.spacing.xs),
                  Text(l10n.assetCountLabel(library.total), style: textStyle),
                  if (selection > 0) ...<Widget>[
                    SizedBox(width: tokens.spacing.md),
                    Text(l10n.commonSelectedCount(selection), style: textStyle),
                  ],
                  SizedBox(width: tokens.spacing.lg),
                  Icon(
                    library.scanning ? FLucideIcons.loaderCircle : FLucideIcons.scan,
                    size: tokens.iconSm,
                    color: colors.mutedForeground,
                  ),
                  SizedBox(width: tokens.spacing.xs),
                  Text(
                    library.scanning ? l10n.statusScanRunning(library.scanProgress) : l10n.statusScanIdle,
                    style: textStyle,
                  ),
                  SizedBox(width: tokens.spacing.lg),
                  Icon(FLucideIcons.hardDrive, size: tokens.iconSm, color: colors.mutedForeground),
                  SizedBox(width: tokens.spacing.xs),
                  Expanded(
                    child: Text(
                      root,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
