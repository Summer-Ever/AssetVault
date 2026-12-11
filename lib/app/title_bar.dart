import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:window_manager/window_manager.dart' show DragToMoveArea, MaximizeButtonArea;

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/features/settings/settings_dialog.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 自绘标题栏：拖拽移动、双击最大化、最小化 / 最大化 / 关闭、Win11 Snap Layouts。
class AppTitleBar extends StatelessWidget {
  const AppTitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final scope = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final service = scope.windowService;
    final window = service?.window;

    Widget dragArea = Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.md),
      child: Row(
        children: <Widget>[
          Icon(FLucideIcons.boxes, size: tokens.iconSm, color: colors.primary),
          SizedBox(width: tokens.spacing.sm),
          Flexible(
            child: Text(
              l10n.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.theme.typography.display.md.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
    if (window != null) {
      dragArea = DragToMoveArea(window: window, child: dragArea);
    }

    final maximizedListenable = service?.maximized;
    Widget maximizeButton = maximizedListenable == null
        ? _CaptionButton(
            icon: FLucideIcons.maximize,
            tooltip: l10n.titleBarMaximize,
            onPress: service?.toggleMaximize,
          )
        : ValueListenableBuilder<bool>(
            valueListenable: maximizedListenable,
            builder: (context, maximized, _) => _CaptionButton(
              icon: maximized ? FLucideIcons.minimize : FLucideIcons.maximize,
              tooltip: maximized ? l10n.titleBarRestore : l10n.titleBarMaximize,
              onPress: service?.toggleMaximize,
            ),
          );
    if (window != null) {
      maximizeButton = MaximizeButtonArea(window: window, child: maximizeButton);
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.border, width: tokens.hairline)),
      ),
      child: SizedBox(
        height: tokens.titleBarHeight,
        child: Row(
          children: <Widget>[
            Expanded(child: dragArea),
            _CaptionButton(
              icon: FLucideIcons.settings,
              tooltip: l10n.settingsTitle,
              onPress: () => showSettingsDialog(context),
            ),
            _CaptionButton(
              icon: FLucideIcons.minus,
              tooltip: l10n.titleBarMinimize,
              onPress: service?.minimize,
            ),
            maximizeButton,
            _CaptionButton(
              icon: FLucideIcons.x,
              tooltip: l10n.titleBarClose,
              onPress: service?.requestClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _CaptionButton extends StatelessWidget {
  const _CaptionButton({required this.icon, required this.tooltip, this.onPress});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPress;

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
