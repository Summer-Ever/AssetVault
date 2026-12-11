import 'dart:async';

import 'package:flutter/widgets.dart' show Size, ValueNotifier;
import 'package:window_manager/window_manager.dart';

/// 窗口服务：隐藏原生标题栏、设置尺寸、接管关闭请求。
///
/// 真实窗口只在桌面入口构造；离屏测试不创建本服务，自绘标题栏退化为普通组件。
class WindowService {
  WindowService({Window? window}) : window = window ?? WindowManager.instance.getCurrent();

  final Window? window;

  /// 当前是否最大化（自绘标题栏据此切换图标）。
  final ValueNotifier<bool> maximized = ValueNotifier<bool>(false);

  /// 配置自绘标题栏窗口。
  void configure({required String title, required Size size, required Size minimumSize}) {
    final target = window;
    if (target == null) return;
    target.titleBarStyle = TitleBarStyle.hidden;
    target.title = title;
    target.setSize(size.toNative(), false);
    target.minimumSize = minimumSize.toNative();
    target.center();
  }

  /// 窗口最小尺寸随 UI 缩放变化。
  void applyMinimumSize(Size minimumSize) {
    final target = window;
    if (target == null) return;
    target.minimumSize = minimumSize.toNative();
  }

  void show() {
    final target = window;
    if (target == null) return;
    if (target.isMinimized) target.restore();
    target.show();
    target.focus();
  }

  void hide() => window?.hide();

  void minimize() => window?.minimize();

  void toggleMaximize() {
    final target = window;
    if (target == null) return;
    if (target.isMaximized) {
      target.unmaximize();
    } else {
      target.maximize();
    }
  }

  /// 发起关闭请求（会经过 [onCloseRequested] 的拦截）。
  void requestClose() => window?.close();

  /// 关闭请求回调；返回 false 时取消关闭。
  void onCloseRequested(Future<bool> Function() handler) {
    window?.addListener((WindowEvent event) async {
      if (event is! WindowCloseRequestedEvent) return;
      if (!await handler()) event.request.cancel();
    });
  }

  /// 同步最大化状态。
  void listenStateChanges() {
    window?.addListener((WindowEvent event) {
      switch (event) {
        case WindowMaximizedEvent():
          maximized.value = true;
        case WindowRestoredEvent():
          maximized.value = false;
        case _:
          break;
      }
    });
  }

  void dispose() => maximized.dispose();
}
