import 'dart:io';

import 'package:path/path.dart' as p;

/// 文件操作（打开 / 定位）。
///
/// 所有操作都是「只读打开」，不会移动、复制或删除用户文件。
class FileOps {
  const FileOps();

  /// 用系统默认程序打开文件。
  Future<bool> openFile(String path) async {
    final file = File(path);
    if (!file.existsSync()) return false;
    try {
      await Process.run('cmd', <String>['/c', 'start', '', path], runInShell: true);
      return true;
    } on Object {
      return false;
    }
  }

  /// 用资源管理器打开目录。
  Future<bool> openDirectory(String path) async {
    final dir = Directory(path);
    if (!dir.existsSync()) return false;
    try {
      await Process.run('explorer', <String>[path]);
      return true;
    } on Object {
      return false;
    }
  }

  /// 在资源管理器中定位并选中文件。
  Future<bool> revealInExplorer(String path) async {
    final file = File(path);
    if (!file.existsSync()) {
      final parent = p.dirname(path);
      return openDirectory(parent);
    }
    try {
      await Process.run('explorer', <String>['/select,', path]);
      return true;
    } on Object {
      return false;
    }
  }
}
