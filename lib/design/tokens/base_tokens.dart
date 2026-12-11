import 'package:flutter/widgets.dart';

/// 唯一数值源。所有布局 token 的基准值都在这里定义，业务代码禁止出现魔法数字。
abstract final class BaseTokens {
  // ── 间距（dp）──────────────────────────────────────────────
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 12;
  static const double spacingLg = 16;
  static const double spacingXl = 24;
  static const double spacingXxl = 32;
  static const double spacingXxxl = 48;

  // ── 垂直节奏（dp，密度生效）──────────────────────────────────
  static const double sectionGap = 24;
  static const double listRowPaddingV = 12;
  static const double formGap = 12;
  static const double dialogGap = 16;

  // ── 圆角（dp）──────────────────────────────────────────────
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 28;

  // ── 图标（dp）──────────────────────────────────────────────
  static const double iconXs = 14;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;
  static const double iconMin = 16;
  static const double iconMax = 32;

  // ── 尺寸（dp）──────────────────────────────────────────────
  static const double minTouchTarget = 44;
  static const double buttonHeight = 40;
  static const double fieldHeight = 56;
  static const double listRowHeight = 56;
  static const double listRowHeightLarge = 72;
  static const double titleBarHeight = 40;
  static const double statusBarHeight = 32;
  static const double sidebarWidth = 280;
  static const double sidebarMinWidth = 220;
  static const double inspectorWidth = 340;
  static const double inspectorMinWidth = 280;
  static const double cardWidth = 208;
  static const double cardThumbHeight = 132;
  static const double listNameColumnWidth = 320;
  static const double listTypeColumnWidth = 96;
  static const double listRoleColumnWidth = 96;
  static const double listSizeColumnWidth = 104;
  static const double listTimeColumnWidth = 168;
  static const double inspectorPreviewHeight = 200;
  static const double checkboxSize = 20;

  // ── 缩放与密度范围 ─────────────────────────────────────────
  static const double uiScaleMin = 0.8;
  static const double uiScaleMax = 1.5;
  static const double fontScaleMin = 0.8;
  static const double fontScaleMax = 2.0;
  static const double densityCompact = 0.85;
  static const double densityStandard = 1.0;
  static const double densityRelaxed = 1.15;

  // ── 窗口 ──────────────────────────────────────────────────
  static const double windowWidth = 1280;
  static const double windowHeight = 800;
  static const double windowMinWidth = 1100;
  static const double windowMinHeight = 700;

  // ── 断点（与 ForUI Tailwind 对齐，仅作语义引用）──────────────
  static const double breakpointSm = 640;
  static const double breakpointMd = 768;
  static const double breakpointLg = 1024;
  static const double breakpointXl = 1280;
  static const double breakpointXl2 = 1536;

  // ── 其他 ──────────────────────────────────────────────────
  static const double hairline = 1;
  static const double selectionStroke = 1.5;
  static const int pageSize = 200;
  static const int scanBatchSize = 500;
  static const int thumbnailMaxEdge = 320;
}

/// 应用层动效 token。
abstract final class MotionTokens {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  static const Duration debounce = Duration(milliseconds: 250);
  static const Duration loadingThreshold = Duration(milliseconds: 300);
  static const Duration toastDuration = Duration(seconds: 4);
}

/// 间距分组（一次性取用，减少重复乘算）。
@immutable
class SpacingGroup {
  const SpacingGroup({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  EdgeInsets all(double value) => EdgeInsets.all(value);
  EdgeInsets symmetric({double horizontal = 0, double vertical = 0}) =>
      EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);
  EdgeInsets only({double left = 0, double top = 0, double right = 0, double bottom = 0}) =>
      EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);
}
