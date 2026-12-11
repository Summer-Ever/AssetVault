import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/core/models/enums.dart';
import 'package:assetvault_m4/core/services/thumbnail_service.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 资产缩略图：图片走磁盘缓存，其余类型显示 Lucide 占位图标。
class AssetThumbnail extends StatefulWidget {
  const AssetThumbnail({super.key, required this.asset, this.fit = BoxFit.cover});

  final Asset asset;
  final BoxFit fit;

  @override
  State<AssetThumbnail> createState() => _AssetThumbnailState();
}

class _AssetThumbnailState extends State<AssetThumbnail> {
  Future<ThumbnailResult>? _future;
  bool _requested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested) return;
    _requested = true;
    _future = AppScope.of(context).library.thumbnailFor(widget.asset);
  }

  @override
  void didUpdateWidget(AssetThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset.id != widget.asset.id || oldWidget.asset.modifiedAt != widget.asset.modifiedAt) {
      _future = AppScope.of(context).library.thumbnailFor(widget.asset);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return FutureBuilder<ThumbnailResult>(
      future: _future,
      builder: (context, snapshot) {
        final file = snapshot.data?.file;
        if (file != null) {
          return Image.file(
            File(file.path),
            fit: widget.fit,
            gaplessPlayback: true,
            errorBuilder: (context, error, stackTrace) => _placeholder(context, tokens, colors),
          );
        }
        return _placeholder(context, tokens, colors);
      },
    );
  }

  Widget _placeholder(BuildContext context, AppTokens tokens, FColors colors) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Icon(
        AssetTypeIcon(widget.asset.type).icon,
        size: tokens.iconLg,
        color: colors.mutedForeground,
        semanticLabel: l10n.assetPreviewUnavailable,
      ),
    );
  }
}
