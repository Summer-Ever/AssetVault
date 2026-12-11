import 'package:nativeapi/nativeapi.dart';

/// 单实例守卫。
///
/// 首个进程取得锁；后续进程取得锁失败并立即退出，首个进程收到
/// [ApplicationSecondInstanceEvent] 后把窗口唤到前台。
class SingleInstanceGuard {
  const SingleInstanceGuard(this.identifier);

  final String identifier;

  /// 尝试取得单实例锁。
  bool acquire(List<String> arguments) =>
      Application.instance.requestSingleInstanceLock(identifier, arguments);

  /// 第二个实例启动时回调。
  void onSecondInstance(void Function() handler) {
    Application.instance.addListener((ApplicationEvent event) {
      if (event is ApplicationSecondInstanceEvent) handler();
    });
  }

  /// 退出当前进程。
  void quit([int exitCode = 0]) => Application.instance.quit(exitCode);
}
