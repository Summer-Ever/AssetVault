
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'package:assetvault_m4/core/settings/settings_store.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';
import 'package:assetvault_m4/platform/accent_color.dart';

/// 外观与通用设置控制器。
///
/// 唯一链路：`AppearanceController` → `resolveAppTokens` → `AppTokens`（ThemeExtension）
/// + `MediaQuery.textScaler` + `FThemeData` 选择。实时生效、持久化、冷启动恢复。
class AppearanceController extends ChangeNotifier {
  AppearanceController(this._store);

  final SettingsStore _store;

  ThemeMode _themeMode = ThemeMode.system;
  bool _useDynamicColor = false;
  double _uiScale = 1;
  double _fontScale = 1;
  bool _followSystemFontScale = true;
  ContentDensity _density = ContentDensity.standard;
  Locale _locale = LocaleCodec.fallback;
  bool _closeToTray = true;
  String? _libraryRoot;
  Color? _accentColor;

  ThemeMode get themeMode => _themeMode;
  bool get useDynamicColor => _useDynamicColor;
  double get uiScale => _uiScale;
  double get fontScale => _fontScale;
  bool get followSystemFontScale => _followSystemFontScale;
  ContentDensity get density => _density;
  Locale get locale => _locale;
  bool get closeToTray => _closeToTray;
  String? get libraryRoot => _libraryRoot;

  /// 系统强调色（动态取色开启且平台可用时非空；不持久化，启动时重新读取）。
  Color? get accentColor => _accentColor;

  /// 动态取色生效时用于主题的强调色。
  Color? get effectiveAccent => _useDynamicColor ? _accentColor : null;

  /// 解析出的布局 token（随 uiScale / density 重建）。
  AppTokens get tokens => resolveAppTokens(uiScale: _uiScale, density: _density);

  /// 字体缩放与系统字号叠加后 clamp 到 [0.8, 2.0]。
  TextScaler textScalerFor(BuildContext context) {
    final system = _followSystemFontScale ? MediaQuery.textScalerOf(context).scale(1) : 1.0;
    final combined = (system * _fontScale).clamp(BaseTokens.fontScaleMin, BaseTokens.fontScaleMax);
    return TextScaler.linear(combined);
  }

  /// 从持久化存储恢复。
  void restore() {
    _themeMode = ThemeModeCodec.fromName(_store.readString(SettingsKeys.themeMode));
    _useDynamicColor = _store.readBool(SettingsKeys.dynamicColor) ?? false;
    _uiScale = (_store.readDouble(SettingsKeys.uiScale) ?? 1).clamp(
      BaseTokens.uiScaleMin,
      BaseTokens.uiScaleMax,
    );
    _fontScale = (_store.readDouble(SettingsKeys.fontScale) ?? 1).clamp(
      BaseTokens.fontScaleMin,
      BaseTokens.fontScaleMax,
    );
    _followSystemFontScale = _store.readBool(SettingsKeys.followSystemFontScale) ?? true;
    _density = DensityCodec.fromName(_store.readString(SettingsKeys.density));
    _locale = LocaleCodec.fromName(_store.readString(SettingsKeys.locale));
    _closeToTray = _store.readBool(SettingsKeys.closeToTray) ?? true;
    _libraryRoot = _store.readString(SettingsKeys.libraryRoot);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _store.writeString(SettingsKeys.themeMode, ThemeModeCodec.toName(mode));
    notifyListeners();
  }

  Future<void> setUseDynamicColor(bool value) async {
    if (_useDynamicColor == value) return;
    _useDynamicColor = value;
    await _store.writeBool(SettingsKeys.dynamicColor, value);
    if (value) await refreshAccentColor();
    notifyListeners();
  }

  /// 读取系统强调色；平台不可用时保持 `null`，主题静默回退品牌色。
  Future<void> refreshAccentColor() async {
    final color = await const AccentColorService().read();
    if (color == null || _accentColor == color) return;
    _accentColor = color;
    notifyListeners();
  }

  Future<void> setUiScale(double value) async {
    final clamped = value.clamp(BaseTokens.uiScaleMin, BaseTokens.uiScaleMax);
    if (_uiScale == clamped) return;
    _uiScale = clamped;
    await _store.writeDouble(SettingsKeys.uiScale, clamped);
    notifyListeners();
  }

  Future<void> setFontScale(double value) async {
    final clamped = value.clamp(BaseTokens.fontScaleMin, BaseTokens.fontScaleMax);
    if (_fontScale == clamped) return;
    _fontScale = clamped;
    await _store.writeDouble(SettingsKeys.fontScale, clamped);
    notifyListeners();
  }

  Future<void> setFollowSystemFontScale(bool value) async {
    if (_followSystemFontScale == value) return;
    _followSystemFontScale = value;
    await _store.writeBool(SettingsKeys.followSystemFontScale, value);
    notifyListeners();
  }

  Future<void> setDensity(ContentDensity value) async {
    if (_density == value) return;
    _density = value;
    await _store.writeString(SettingsKeys.density, DensityCodec.toName(value));
    notifyListeners();
  }

  Future<void> setLocale(Locale value) async {
    if (_locale == value) return;
    _locale = value;
    await _store.writeString(SettingsKeys.locale, LocaleCodec.toName(value));
    notifyListeners();
  }

  Future<void> setCloseToTray(bool value) async {
    if (_closeToTray == value) return;
    _closeToTray = value;
    await _store.writeBool(SettingsKeys.closeToTray, value);
    notifyListeners();
  }

  Future<void> setLibraryRoot(String value) async {
    if (_libraryRoot == value) return;
    _libraryRoot = value;
    await _store.writeString(SettingsKeys.libraryRoot, value);
    notifyListeners();
  }
}
