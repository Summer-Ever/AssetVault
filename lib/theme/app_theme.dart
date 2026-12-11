import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show Brightness, Color, ThemeData, ThemeExtension, ThemeMode;

import 'package:assetvault_m4/design/tokens/app_tokens.dart';

/// 主题唯一来源。
///
/// 所有 [FThemeData] 由静态函数构造并缓存为 `static final`，保证 `==` 成立，
/// 主题切换时不产生全量重建与闪烁。**禁止**在此使用闭包字面量。
abstract final class AppTheme {
  // ── 字体族系（双族系：body 无衬线 / display 衬线）─────────────
  static const String bodyFontFamily = FTypeface.defaultFontFamily; // packages/forui/Inter
  static const List<String> bodyFontFallback = <String>['NotoSansSC'];
  static const String displayFontFamily = 'SourceSerif4';
  static const List<String> displayFontFallback = <String>['NotoSerifSC'];

  // ── 品牌色（成对语义色，仅覆盖 primary 成对值）────────────────
  static const Color _brandPrimaryLight = Color(0xFF1F4F46);
  static const Color _brandPrimaryForegroundLight = Color(0xFFF7FBF9);
  static const Color _brandPrimaryDark = Color(0xFF7FCFC0);
  static const Color _brandPrimaryForegroundDark = Color(0xFF0B1F1B);

  static final FColors lightColors = FColors.neutralLight.copyWith(
    primary: _brandPrimaryLight,
    primaryForeground: _brandPrimaryForegroundLight,
  );

  static final FColors darkColors = FColors.neutralDark.copyWith(
    primary: _brandPrimaryDark,
    primaryForeground: _brandPrimaryForegroundDark,
  );

  // ── 主题（desktop 变体；本应用仅 Windows 桌面）────────────────
  static final Map<String, FThemeData> _themes = <String, FThemeData>{};

  static FTypography _typography(FColors colors, bool touch) => FTypography(
    body: FTypeface.inherit(
      colors: colors,
      touch: touch,
      fontFamily: bodyFontFamily,
      fontFamilyFallback: bodyFontFallback,
    ),
    display: FTypeface.inherit(
      colors: colors,
      touch: touch,
      fontFamily: displayFontFamily,
      fontFamilyFallback: displayFontFallback,
    ),
  );

  static FThemeData _build({required FColors colors, required bool touch, required String label}) {
    final typography = _typography(colors, touch);
    return FThemeData(
      debugLabel: label,
      touch: touch,
      colors: colors,
      typography: typography,
      style: FStyle.inherit(colors: colors, typography: typography, touch: touch),
    );
  }

  /// 按亮度与系统强调色选择主题。
  ///
  /// 结果按 `亮度 + 强调色` 缓存为同一个实例，保证 `==` 成立，切换时不闪烁。
  static FThemeData of(Brightness brightness, {Color? accent}) => _themes.putIfAbsent(
    '${brightness.name}:${accent?.toARGB32() ?? 0}',
    () => _build(
      colors: colorsOf(brightness, accent),
      touch: false,
      label: 'AssetVault ${brightness.name}${accent == null ? '' : ' accent'}',
    ),
  );

  /// 动态取色：给出系统强调色时覆盖 primary 成对值，否则回退品牌色。
  static FColors colorsOf(Brightness brightness, Color? accent) {
    final base = brightness == Brightness.dark ? darkColors : lightColors;
    if (accent == null) return base;
    return base.copyWith(primary: accent, primaryForeground: foregroundOn(accent));
  }

  /// 按背景亮度选前景色，保证 primary 上的文字对比度。
  static Color foregroundOn(Color primary) =>
      primary.computeLuminance() > 0.5 ? _brandPrimaryForegroundDark : _brandPrimaryForegroundLight;

  /// 应用壳使用的近似 Material 主题（仅用于 MaterialApp 壳层基础设施）。
  static ThemeData materialOf(Brightness brightness, AppTokens tokens, {Color? accent}) {
    final theme = of(brightness, accent: accent).toApproximateMaterialTheme();
    return ThemeData(
      brightness: brightness,
      extensions: <ThemeExtension<dynamic>>[tokens],
      colorScheme: theme.colorScheme,
      textTheme: theme.textTheme,
      iconTheme: theme.iconTheme,
      dividerTheme: theme.dividerTheme,
      listTileTheme: theme.listTileTheme,
    );
  }

  /// 由 [ThemeMode] 与系统亮度解析实际亮度。
  static Brightness resolveBrightness(ThemeMode mode, Brightness platform) => switch (mode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system => platform,
  };
}
