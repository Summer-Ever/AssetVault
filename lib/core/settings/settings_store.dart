import 'package:flutter/widgets.dart' show Locale;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:assetvault_m4/design/tokens/app_tokens.dart';

/// 设置项键。集中定义，避免散落字符串。
abstract final class SettingsKeys {
  static const String themeMode = 'appearance.themeMode';
  static const String dynamicColor = 'appearance.dynamicColor';
  static const String uiScale = 'appearance.uiScale';
  static const String fontScale = 'appearance.fontScale';
  static const String followSystemFontScale = 'appearance.followSystemFontScale';
  static const String density = 'appearance.density';
  static const String locale = 'general.locale';
  static const String closeToTray = 'general.closeToTray';
  static const String libraryRoot = 'library.root';
  static const String viewMode = 'browser.viewMode';
  static const String sortField = 'browser.sortField';
  static const String sortAscending = 'browser.sortAscending';
}

/// 设置存储：shared_preferences 的薄封装，测试可用内存实现替换。
abstract interface class SettingsStore {
  String? readString(String key);
  bool? readBool(String key);
  double? readDouble(String key);
  Future<void> writeString(String key, String value);
  Future<void> writeBool(String key, bool value);
  Future<void> writeDouble(String key, double value);
  Future<void> remove(String key);
}

/// 基于 shared_preferences 的实现。
class PreferencesSettingsStore implements SettingsStore {
  PreferencesSettingsStore(this._prefs);

  final SharedPreferences _prefs;

  static Future<PreferencesSettingsStore> open() async =>
      PreferencesSettingsStore(await SharedPreferences.getInstance());

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  bool? readBool(String key) => _prefs.getBool(key);

  @override
  double? readDouble(String key) => _prefs.getDouble(key);

  @override
  Future<void> writeString(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> writeBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> writeDouble(String key, double value) => _prefs.setDouble(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// 内存实现，供测试使用。
class InMemorySettingsStore implements SettingsStore {
  InMemorySettingsStore([Map<String, Object>? seed]) : _values = {...?seed};

  final Map<String, Object> _values;

  @override
  String? readString(String key) => _values[key] as String?;

  @override
  bool? readBool(String key) => _values[key] as bool?;

  @override
  double? readDouble(String key) => _values[key] as double?;

  @override
  Future<void> writeString(String key, String value) async => _values[key] = value;

  @override
  Future<void> writeBool(String key, bool value) async => _values[key] = value;

  @override
  Future<void> writeDouble(String key, double value) async => _values[key] = value;

  @override
  Future<void> remove(String key) async => _values.remove(key);
}

/// 主题模式解析与序列化。
abstract final class ThemeModeCodec {
  static ThemeMode fromName(String? name) => switch (name) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static String toName(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'light',
    ThemeMode.dark => 'dark',
    ThemeMode.system => 'system',
  };
}

/// 密度解析与序列化。
abstract final class DensityCodec {
  static ContentDensity fromName(String? name) => switch (name) {
    'compact' => ContentDensity.compact,
    'relaxed' => ContentDensity.relaxed,
    _ => ContentDensity.standard,
  };

  static String toName(ContentDensity density) => switch (density) {
    ContentDensity.compact => 'compact',
    ContentDensity.relaxed => 'relaxed',
    ContentDensity.standard => 'standard',
  };
}

/// 语言解析与序列化。默认中文。
abstract final class LocaleCodec {
  static const Locale fallback = Locale('zh');

  static Locale fromName(String? name) => name == 'en' ? const Locale('en') : fallback;

  static String toName(Locale locale) => locale.languageCode == 'en' ? 'en' : 'zh';
}
