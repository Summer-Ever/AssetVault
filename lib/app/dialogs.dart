import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';

/// 确认对话框。
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await showFDialog<bool>(
    context: context,
    builder: (context, style, _) {
      final tokens = AppTokens.of(context);
      final colors = context.theme.colors;
      return FDialog(
        style: style,
        builder: (context, _) => Padding(
          padding: EdgeInsets.all(tokens.spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: context.theme.typography.display.lg.copyWith(color: colors.foreground)),
              SizedBox(height: tokens.spacing.sm),
              Text(message, style: context.theme.typography.body.sm.copyWith(color: colors.mutedForeground)),
              SizedBox(height: tokens.dialogGap),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  FButton(
                    variant: .outline,
                    mainAxisSize: .min,
                    onPress: () => Navigator.of(context).pop(false),
                    child: Text(l10n.commonCancel),
                  ),
                  SizedBox(width: tokens.spacing.sm),
                  FButton(
                    variant: destructive ? .destructive : .primary,
                    mainAxisSize: .min,
                    onPress: () => Navigator.of(context).pop(true),
                    child: Text(confirmLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return result ?? false;
}

/// 单行文本输入对话框。
Future<String?> showTextInputDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String hint,
  String initial = '',
  int maxLength = 64,
  String? Function(String value)? validator,
}) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController(text: initial);

  final result = await showFDialog<String>(
    context: context,
    builder: (context, style, _) {
      final tokens = AppTokens.of(context);
      final colors = context.theme.colors;
      return _TextInputDialog(
        style: style,
        title: title,
        label: label,
        hint: hint,
        controller: controller,
        maxLength: maxLength,
        validator: validator,
        cancelLabel: l10n.commonCancel,
        confirmLabel: l10n.commonConfirm,
        tokens: tokens,
        foreground: colors.foreground,
      );
    },
  );
  controller.dispose();
  return result;
}

class _TextInputDialog extends StatefulWidget {
  const _TextInputDialog({
    required this.style,
    required this.title,
    required this.label,
    required this.hint,
    required this.controller,
    required this.maxLength,
    required this.validator,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.tokens,
    required this.foreground,
  });

  final FDialogStyle style;
  final String title;
  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLength;
  final String? Function(String value)? validator;
  final String cancelLabel;
  final String confirmLabel;
  final AppTokens tokens;
  final Color foreground;

  @override
  State<_TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<_TextInputDialog> {
  String? _error;

  void _submit() {
    final value = widget.controller.text.trim();
    final error = widget.validator?.call(value);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = widget.tokens;
    return FDialog(
      style: widget.style,
      builder: (context, _) => Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.title,
              style: context.theme.typography.display.lg.copyWith(color: widget.foreground),
            ),
            SizedBox(height: tokens.spacing.md),
            FTextField(
              control: .managed(controller: widget.controller),
              label: Text(widget.label),
              hint: widget.hint,
              error: _error == null ? null : Text(_error!),
              maxLength: widget.maxLength,
              autofocus: true,
              onSubmit: (_) => _submit(),
            ),
            SizedBox(height: tokens.dialogGap),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                FButton(
                  variant: .outline,
                  mainAxisSize: .min,
                  onPress: () => Navigator.of(context).pop(),
                  child: Text(widget.cancelLabel),
                ),
                SizedBox(width: tokens.spacing.sm),
                FButton(mainAxisSize: .min, onPress: _submit, child: Text(widget.confirmLabel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
