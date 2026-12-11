import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 字节数 → 本地化大小文本。
String formatFileSize(AppLocalizations l10n, int bytes) {
  if (bytes < 1024) return l10n.fileSizeBytes(bytes);
  if (bytes < 1024 * 1024) return l10n.fileSizeKb((bytes / 1024).toStringAsFixed(1));
  if (bytes < 1024 * 1024 * 1024) return l10n.fileSizeMb((bytes / (1024 * 1024)).toStringAsFixed(1));
  return l10n.fileSizeGb((bytes / (1024 * 1024 * 1024)).toStringAsFixed(2));
}

/// 毫秒时长 → 本地化文本。
String formatDuration(AppLocalizations l10n, int? milliseconds) {
  if (milliseconds == null || milliseconds <= 0) return l10n.commonUnknown;
  final totalSeconds = (milliseconds / 1000).round();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  if (minutes == 0) return l10n.durationSeconds(seconds);
  return l10n.durationMinutesSeconds(minutes, seconds);
}

/// 宽高 → 本地化文本。
String formatDimensions(AppLocalizations l10n, int? width, int? height) {
  if (width == null || height == null || width <= 0 || height <= 0) return l10n.commonUnknown;
  return l10n.dimensionsValue(width, height);
}

/// 毫秒时间戳 → `YYYY-MM-DD HH:mm`。
String formatTimestamp(int milliseconds) {
  final date = DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true).toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} ${two(date.hour)}:${two(date.minute)}';
}

/// 缩放比例 → 百分比文本。
String formatScale(AppLocalizations l10n, double scale) => l10n.settingsScaleValue((scale * 100).round());
