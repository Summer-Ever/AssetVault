import 'package:flutter/widgets.dart';

import 'package:assetvault_m4/platform/window_service.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/state/browser_controller.dart';
import 'package:assetvault_m4/state/library_controller.dart';

/// 应用级依赖作用域。
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.appearance,
    required this.library,
    required this.browser,
    this.windowService,
    required super.child,
  });

  final AppearanceController appearance;
  final LibraryController library;
  final BrowserController browser;

  /// 桌面入口提供；离屏测试为 null，自绘标题栏退化为普通组件。
  final WindowService? windowService;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope.of() called with a context that does not contain an AppScope.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      appearance != oldWidget.appearance ||
      library != oldWidget.library ||
      browser != oldWidget.browser ||
      windowService != oldWidget.windowService;
}
