
import 'package:flutter/services.dart';

/// 读取 Windows 个性化强调色（只读注册表 `HKCU\Software\Microsoft\Windows\Dwm\AccentColor`）。
///
/// 平台通道由 `windows/runner/flutter_window.cpp` 注册；不可用时返回 `null`，调用方静默回退品牌色。
class AccentColorService {
  const AccentColorService();

  static const MethodChannel _channel = MethodChannel('assetvault_m4/accent');

  Future<Color?> read() async {
    try {
      final int? argb = await _channel.invokeMethod<int>('getAccentColor');
      return argb == null ? null : Color(argb);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
