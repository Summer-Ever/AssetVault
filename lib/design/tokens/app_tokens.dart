import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeExtension;

import 'package:assetvault_m4/design/tokens/base_tokens.dart';

/// 内容密度档位。
enum ContentDensity {
  compact(BaseTokens.densityCompact),
  standard(BaseTokens.densityStandard),
  relaxed(BaseTokens.densityRelaxed);

  const ContentDensity(this.factor);

  final double factor;
}

/// 应用层布局 token（ThemeExtension）。
///
/// 职责：只管「页面怎么排」——间距、圆角、图标尺寸、容器尺寸、垂直节奏。
/// 组件长什么样由 `FThemeData` 负责，两者不重叠。
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.uiScale,
    required this.densityFactor,
    required this.spacing,
    required this.sectionGap,
    required this.listRowPaddingV,
    required this.formGap,
    required this.dialogGap,
    required this.radiusXs,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusXl,
    required this.iconXs,
    required this.iconSm,
    required this.iconMd,
    required this.iconLg,
    required this.minTouchTarget,
    required this.buttonHeight,
    required this.fieldHeight,
    required this.listRowHeight,
    required this.listRowHeightLarge,
    required this.titleBarHeight,
    required this.statusBarHeight,
    required this.sidebarWidth,
    required this.sidebarMinWidth,
    required this.inspectorWidth,
    required this.inspectorMinWidth,
    required this.cardWidth,
    required this.cardThumbHeight,
    required this.listNameColumnWidth,
    required this.listTypeColumnWidth,
    required this.listRoleColumnWidth,
    required this.listSizeColumnWidth,
    required this.listTimeColumnWidth,
    required this.inspectorPreviewHeight,
    required this.checkboxSize,
    required this.hairline,
    required this.selectionStroke,
    required this.windowMinWidth,
    required this.windowMinHeight,
  });

  final double uiScale;
  final double densityFactor;

  final SpacingGroup spacing;

  // 垂直节奏（受密度影响）
  final double sectionGap;
  final double listRowPaddingV;
  final double formGap;
  final double dialogGap;

  // 圆角
  final double radiusXs;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;

  // 图标
  final double iconXs;
  final double iconSm;
  final double iconMd;
  final double iconLg;

  // 尺寸
  final double minTouchTarget;
  final double buttonHeight;
  final double fieldHeight;
  final double listRowHeight;
  final double listRowHeightLarge;
  final double titleBarHeight;
  final double statusBarHeight;
  final double sidebarWidth;
  final double sidebarMinWidth;
  final double inspectorWidth;
  final double inspectorMinWidth;
  final double cardWidth;
  final double cardThumbHeight;
  final double listNameColumnWidth;
  final double listTypeColumnWidth;
  final double listRoleColumnWidth;
  final double listSizeColumnWidth;
  final double listTimeColumnWidth;
  final double inspectorPreviewHeight;
  final double checkboxSize;
  final double hairline;
  final double selectionStroke;
  final double windowMinWidth;
  final double windowMinHeight;

  static AppTokens of(BuildContext context) =>
      Theme.of(context).extension<AppTokens>() ?? resolveAppTokens(uiScale: 1, density: ContentDensity.standard);

  @override
  AppTokens copyWith({
    double? uiScale,
    double? densityFactor,
    SpacingGroup? spacing,
    double? sectionGap,
    double? listRowPaddingV,
    double? formGap,
    double? dialogGap,
    double? radiusXs,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    double? iconXs,
    double? iconSm,
    double? iconMd,
    double? iconLg,
    double? minTouchTarget,
    double? buttonHeight,
    double? fieldHeight,
    double? listRowHeight,
    double? listRowHeightLarge,
    double? titleBarHeight,
    double? statusBarHeight,
    double? sidebarWidth,
    double? sidebarMinWidth,
    double? inspectorWidth,
    double? inspectorMinWidth,
    double? cardWidth,
    double? cardThumbHeight,
    double? listNameColumnWidth,
    double? listTypeColumnWidth,
    double? listRoleColumnWidth,
    double? listSizeColumnWidth,
    double? listTimeColumnWidth,
    double? inspectorPreviewHeight,
    double? checkboxSize,
    double? hairline,
    double? selectionStroke,
    double? windowMinWidth,
    double? windowMinHeight,
  }) => AppTokens(
    uiScale: uiScale ?? this.uiScale,
    densityFactor: densityFactor ?? this.densityFactor,
    spacing: spacing ?? this.spacing,
    sectionGap: sectionGap ?? this.sectionGap,
    listRowPaddingV: listRowPaddingV ?? this.listRowPaddingV,
    formGap: formGap ?? this.formGap,
    dialogGap: dialogGap ?? this.dialogGap,
    radiusXs: radiusXs ?? this.radiusXs,
    radiusSm: radiusSm ?? this.radiusSm,
    radiusMd: radiusMd ?? this.radiusMd,
    radiusLg: radiusLg ?? this.radiusLg,
    radiusXl: radiusXl ?? this.radiusXl,
    iconXs: iconXs ?? this.iconXs,
    iconSm: iconSm ?? this.iconSm,
    iconMd: iconMd ?? this.iconMd,
    iconLg: iconLg ?? this.iconLg,
    minTouchTarget: minTouchTarget ?? this.minTouchTarget,
    buttonHeight: buttonHeight ?? this.buttonHeight,
    fieldHeight: fieldHeight ?? this.fieldHeight,
    listRowHeight: listRowHeight ?? this.listRowHeight,
    listRowHeightLarge: listRowHeightLarge ?? this.listRowHeightLarge,
    titleBarHeight: titleBarHeight ?? this.titleBarHeight,
    statusBarHeight: statusBarHeight ?? this.statusBarHeight,
    sidebarWidth: sidebarWidth ?? this.sidebarWidth,
    sidebarMinWidth: sidebarMinWidth ?? this.sidebarMinWidth,
    inspectorWidth: inspectorWidth ?? this.inspectorWidth,
    inspectorMinWidth: inspectorMinWidth ?? this.inspectorMinWidth,
    cardWidth: cardWidth ?? this.cardWidth,
    cardThumbHeight: cardThumbHeight ?? this.cardThumbHeight,
    listNameColumnWidth: listNameColumnWidth ?? this.listNameColumnWidth,
    listTypeColumnWidth: listTypeColumnWidth ?? this.listTypeColumnWidth,
    listRoleColumnWidth: listRoleColumnWidth ?? this.listRoleColumnWidth,
    listSizeColumnWidth: listSizeColumnWidth ?? this.listSizeColumnWidth,
    listTimeColumnWidth: listTimeColumnWidth ?? this.listTimeColumnWidth,
    inspectorPreviewHeight: inspectorPreviewHeight ?? this.inspectorPreviewHeight,
    checkboxSize: checkboxSize ?? this.checkboxSize,
    hairline: hairline ?? this.hairline,
    selectionStroke: selectionStroke ?? this.selectionStroke,
    windowMinWidth: windowMinWidth ?? this.windowMinWidth,
    windowMinHeight: windowMinHeight ?? this.windowMinHeight,
  );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      uiScale: lerpDouble(uiScale, other.uiScale, t),
      densityFactor: lerpDouble(densityFactor, other.densityFactor, t),
      spacing: SpacingGroup(
        xs: lerpDouble(spacing.xs, other.spacing.xs, t),
        sm: lerpDouble(spacing.sm, other.spacing.sm, t),
        md: lerpDouble(spacing.md, other.spacing.md, t),
        lg: lerpDouble(spacing.lg, other.spacing.lg, t),
        xl: lerpDouble(spacing.xl, other.spacing.xl, t),
        xxl: lerpDouble(spacing.xxl, other.spacing.xxl, t),
        xxxl: lerpDouble(spacing.xxxl, other.spacing.xxxl, t),
      ),
      sectionGap: lerpDouble(sectionGap, other.sectionGap, t),
      listRowPaddingV: lerpDouble(listRowPaddingV, other.listRowPaddingV, t),
      formGap: lerpDouble(formGap, other.formGap, t),
      dialogGap: lerpDouble(dialogGap, other.dialogGap, t),
      radiusXs: lerpDouble(radiusXs, other.radiusXs, t),
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t),
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t),
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t),
      radiusXl: lerpDouble(radiusXl, other.radiusXl, t),
      iconXs: lerpDouble(iconXs, other.iconXs, t),
      iconSm: lerpDouble(iconSm, other.iconSm, t),
      iconMd: lerpDouble(iconMd, other.iconMd, t),
      iconLg: lerpDouble(iconLg, other.iconLg, t),
      minTouchTarget: lerpDouble(minTouchTarget, other.minTouchTarget, t),
      buttonHeight: lerpDouble(buttonHeight, other.buttonHeight, t),
      fieldHeight: lerpDouble(fieldHeight, other.fieldHeight, t),
      listRowHeight: lerpDouble(listRowHeight, other.listRowHeight, t),
      listRowHeightLarge: lerpDouble(listRowHeightLarge, other.listRowHeightLarge, t),
      titleBarHeight: lerpDouble(titleBarHeight, other.titleBarHeight, t),
      statusBarHeight: lerpDouble(statusBarHeight, other.statusBarHeight, t),
      sidebarWidth: lerpDouble(sidebarWidth, other.sidebarWidth, t),
      sidebarMinWidth: lerpDouble(sidebarMinWidth, other.sidebarMinWidth, t),
      inspectorWidth: lerpDouble(inspectorWidth, other.inspectorWidth, t),
      inspectorMinWidth: lerpDouble(inspectorMinWidth, other.inspectorMinWidth, t),
      cardWidth: lerpDouble(cardWidth, other.cardWidth, t),
      cardThumbHeight: lerpDouble(cardThumbHeight, other.cardThumbHeight, t),
      listNameColumnWidth: lerpDouble(listNameColumnWidth, other.listNameColumnWidth, t),
      listTypeColumnWidth: lerpDouble(listTypeColumnWidth, other.listTypeColumnWidth, t),
      listRoleColumnWidth: lerpDouble(listRoleColumnWidth, other.listRoleColumnWidth, t),
      listSizeColumnWidth: lerpDouble(listSizeColumnWidth, other.listSizeColumnWidth, t),
      listTimeColumnWidth: lerpDouble(listTimeColumnWidth, other.listTimeColumnWidth, t),
      inspectorPreviewHeight: lerpDouble(inspectorPreviewHeight, other.inspectorPreviewHeight, t),
      checkboxSize: lerpDouble(checkboxSize, other.checkboxSize, t),
      hairline: lerpDouble(hairline, other.hairline, t),
      selectionStroke: lerpDouble(selectionStroke, other.selectionStroke, t),
      windowMinWidth: lerpDouble(windowMinWidth, other.windowMinWidth, t),
      windowMinHeight: lerpDouble(windowMinHeight, other.windowMinHeight, t),
    );
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppTokens &&
          runtimeType == other.runtimeType &&
          uiScale == other.uiScale &&
          densityFactor == other.densityFactor &&
          sectionGap == other.sectionGap &&
          listRowPaddingV == other.listRowPaddingV &&
          formGap == other.formGap &&
          dialogGap == other.dialogGap &&
          radiusSm == other.radiusSm &&
          radiusMd == other.radiusMd &&
          iconXs == other.iconXs &&
          iconSm == other.iconSm &&
          iconMd == other.iconMd &&
          sidebarWidth == other.sidebarWidth &&
          inspectorWidth == other.inspectorWidth &&
          cardWidth == other.cardWidth;

  @override
  int get hashCode => Object.hash(
    uiScale,
    densityFactor,
    sectionGap,
    listRowPaddingV,
    formGap,
    dialogGap,
    radiusSm,
    radiusMd,
    iconXs,
    iconSm,
    iconMd,
    sidebarWidth,
    inspectorWidth,
    cardWidth,
  );
}

/// 行高随字体缩放放大，避免可缩放文本在固定高度容器里溢出。
///
/// 界面缩放只放大布局 token，字体缩放只放大文本；两者叠加时行高必须覆盖文本。
double scaledRowHeight(AppTokens tokens, TextScaler scaler) {
  final scale = scaler.scale(1);
  return tokens.listRowHeight * (scale > 1 ? scale : 1);
}

/// 由 UI 缩放与密度解析出全部布局 token（唯一链路入口）。
///
/// - 间距 / 圆角 / 尺寸：`base × uiScale`
/// - 垂直节奏：`base × densityFactor × uiScale`
/// - 图标：`clamp(base × uiScale, 16, 32)`
AppTokens resolveAppTokens({required double uiScale, required ContentDensity density}) {
  final s = uiScale.clamp(BaseTokens.uiScaleMin, BaseTokens.uiScaleMax);
  final d = density.factor;
  double sp(double base) => base * s;
  double rhythm(double base) => base * d * s;
  double icon(double base) => (base * s).clamp(BaseTokens.iconMin, BaseTokens.iconMax);

  return AppTokens(
    uiScale: s,
    densityFactor: d,
    spacing: SpacingGroup(
      xs: sp(BaseTokens.spacingXs),
      sm: sp(BaseTokens.spacingSm),
      md: sp(BaseTokens.spacingMd),
      lg: sp(BaseTokens.spacingLg),
      xl: sp(BaseTokens.spacingXl),
      xxl: sp(BaseTokens.spacingXxl),
      xxxl: sp(BaseTokens.spacingXxxl),
    ),
    sectionGap: rhythm(BaseTokens.sectionGap),
    listRowPaddingV: rhythm(BaseTokens.listRowPaddingV),
    formGap: rhythm(BaseTokens.formGap),
    dialogGap: rhythm(BaseTokens.dialogGap),
    radiusXs: sp(BaseTokens.radiusXs),
    radiusSm: sp(BaseTokens.radiusSm),
    radiusMd: sp(BaseTokens.radiusMd),
    radiusLg: sp(BaseTokens.radiusLg),
    radiusXl: sp(BaseTokens.radiusXl),
    iconXs: sp(BaseTokens.iconXs),
    iconSm: icon(BaseTokens.iconSm),
    iconMd: icon(BaseTokens.iconMd),
    iconLg: icon(BaseTokens.iconLg),
    minTouchTarget: sp(BaseTokens.minTouchTarget),
    buttonHeight: sp(BaseTokens.buttonHeight),
    fieldHeight: sp(BaseTokens.fieldHeight),
    listRowHeight: sp(BaseTokens.listRowHeight),
    listRowHeightLarge: sp(BaseTokens.listRowHeightLarge),
    titleBarHeight: sp(BaseTokens.titleBarHeight),
    statusBarHeight: sp(BaseTokens.statusBarHeight),
    sidebarWidth: sp(BaseTokens.sidebarWidth),
    sidebarMinWidth: sp(BaseTokens.sidebarMinWidth),
    inspectorWidth: sp(BaseTokens.inspectorWidth),
    inspectorMinWidth: sp(BaseTokens.inspectorMinWidth),
    cardWidth: sp(BaseTokens.cardWidth),
    cardThumbHeight: sp(BaseTokens.cardThumbHeight),
    listNameColumnWidth: sp(BaseTokens.listNameColumnWidth),
    listTypeColumnWidth: sp(BaseTokens.listTypeColumnWidth),
    listRoleColumnWidth: sp(BaseTokens.listRoleColumnWidth),
    listSizeColumnWidth: sp(BaseTokens.listSizeColumnWidth),
    listTimeColumnWidth: sp(BaseTokens.listTimeColumnWidth),
    inspectorPreviewHeight: sp(BaseTokens.inspectorPreviewHeight),
    checkboxSize: sp(BaseTokens.checkboxSize),
    hairline: BaseTokens.hairline,
    selectionStroke: BaseTokens.selectionStroke,
    windowMinWidth: sp(BaseTokens.windowMinWidth),
    windowMinHeight: sp(BaseTokens.windowMinHeight),
  );
}
