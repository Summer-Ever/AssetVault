import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/core/models/asset.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 多标签输入。
///
/// 已添加的标签以 chip 展示，可单个删除；输入框里按回车或输入逗号即把当前文本添加为标签。
/// 组件本身不持有标签状态，由调用方通过 [tags] / [onChanged] 驱动，便于与表单一起保存。
class TagsField extends StatefulWidget {
  const TagsField({
    super.key,
    required this.tags,
    required this.onChanged,
    this.label,
    this.hint,
    this.onSubmit,
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String? label;
  final String? hint;

  /// 输入框为空时按回车触发（用于提交表单）。
  final VoidCallback? onSubmit;

  @override
  State<TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends State<TagsField> {
  final TextEditingController _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(Iterable<String> tokens) {
    final merged = Asset.mergeTags(widget.tags, tokens);
    if (merged.length == widget.tags.length) return;
    widget.onChanged(merged);
  }

  void _onInputChanged(String value) {
    if (!value.contains(',')) return;
    final parts = value.split(',');
    final trailing = parts.removeLast();
    _add(parts);
    _input.value = TextEditingValue(
      text: trailing,
      selection: TextSelection.collapsed(offset: trailing.length),
    );
  }

  void _onSubmit(String value) {
    final token = value.trim();
    if (token.isEmpty) {
      widget.onSubmit?.call();
      return;
    }
    _add(<String>[token]);
    _input.clear();
  }

  void _remove(String tag) {
    widget.onChanged(List<String>.unmodifiable(widget.tags.where((String value) => value != tag)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FTextField(
          control: .managed(
            controller: _input,
            onChange: (TextEditingValue value) => _onInputChanged(value.text),
          ),
          label: widget.label == null ? null : Text(widget.label!),
          hint: widget.hint,
          size: .sm,
          onSubmit: _onSubmit,
        ),
        if (widget.tags.isNotEmpty) ...<Widget>[
          SizedBox(height: tokens.spacing.xs),
          Wrap(
            spacing: tokens.spacing.xs,
            runSpacing: tokens.spacing.xs,
            children: <Widget>[
              for (final tag in widget.tags)
                FBadge(
                  variant: .secondary,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(child: Text(tag, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      SizedBox(width: tokens.spacing.xs),
                      FTappable(
                        onPress: () => _remove(tag),
                        semanticsLabel: l10n.tagsRemove(tag),
                        child: Icon(FLucideIcons.x, size: tokens.iconXs),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
