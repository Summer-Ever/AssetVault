import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';

import 'package:assetvault_m4/design/tokens/base_tokens.dart';

/// 监听变化的种类。
enum WatchChange { added, modified, removed }

/// 一条去抖后的监听事件。
class FolderWatchEvent {
  const FolderWatchEvent({required this.change, required this.path});

  final WatchChange change;
  final String path;

  @override
  String toString() => '${change.name} $path';
}

/// 文件夹监听器：把底层 `package:watcher` 的事件去抖、过滤后转成稳定事件流。
abstract class FolderWatcher {
  /// 监听 [directory]（递归）。目录不存在时返回空流。
  Stream<FolderWatchEvent> watch(String directory);

  /// 停止全部监听。
  Future<void> dispose();
}

/// 桌面实现。
class DirectoryFolderWatcher implements FolderWatcher {
  DirectoryFolderWatcher({this.isIgnored});

  /// 路径是否应当忽略（库内管理目录等）。
  final bool Function(String path)? isIgnored;

  final List<_WatchSession> _sessions = <_WatchSession>[];

  @override
  Stream<FolderWatchEvent> watch(String directory) {
    if (!Directory(directory).existsSync()) return const Stream<FolderWatchEvent>.empty();

    final session = _WatchSession(
      watcher: DirectoryWatcher(directory),
      isIgnored: isIgnored,
    );
    _sessions.add(session);
    return session.events;
  }

  @override
  Future<void> dispose() async {
    final sessions = List<_WatchSession>.of(_sessions);
    _sessions.clear();
    for (final session in sessions) {
      await session.dispose();
    }
  }
}

class _WatchSession {
  _WatchSession({required DirectoryWatcher watcher, required this.isIgnored}) {
    _subscription = watcher.events.listen(
      _onEvent,
      onError: (Object _) => _flush(),
      onDone: _flush,
    );
  }

  final bool Function(String path)? isIgnored;
  final StreamController<FolderWatchEvent> _controller = StreamController<FolderWatchEvent>.broadcast();
  final Map<String, WatchChange> _pending = <String, WatchChange>{};

  late final StreamSubscription<WatchEvent> _subscription;
  Timer? _timer;

  Stream<FolderWatchEvent> get events => _controller.stream;

  void _onEvent(WatchEvent event) {
    final path = p.normalize(event.path);
    if (_shouldSkip(path)) return;
    _pending[path] = switch (event.type) {
      ChangeType.ADD => WatchChange.added,
      ChangeType.MODIFY => WatchChange.modified,
      _ => WatchChange.removed,
    };
    _timer?.cancel();
    _timer = Timer(MotionTokens.debounce, _flush);
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;
    if (_pending.isEmpty || _controller.isClosed) return;
    final snapshot = Map<String, WatchChange>.of(_pending);
    _pending.clear();
    for (final entry in snapshot.entries) {
      _controller.add(FolderWatchEvent(change: entry.value, path: entry.key));
    }
  }

  bool _shouldSkip(String path) {
    if (isIgnored?.call(path) ?? false) return true;
    final name = p.basename(path);
    return name.startsWith('~\$') || name.startsWith('.~') || name.startsWith('.\$');
  }

  Future<void> dispose() async {
    _timer?.cancel();
    _timer = null;
    await _subscription.cancel();
    await _controller.close();
  }
}

/// 不会真正监听磁盘的监听器（测试与降级路径）。
class NullFolderWatcher implements FolderWatcher {
  const NullFolderWatcher();

  @override
  Stream<FolderWatchEvent> watch(String directory) => const Stream<FolderWatchEvent>.empty();

  @override
  Future<void> dispose() async {}
}
