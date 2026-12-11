import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/formatters.dart';
import 'package:assetvault_m4/core/services/file_ops.dart';
import 'package:assetvault_m4/design/tokens/app_tokens.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/state/library_controller.dart';

const FileOps _fileOps = FileOps();
const String _appVersion = '1.1.0';
const double _dialogMaxHeightFactor = 0.88;
const double _scaleStep = 0.05;

/// 打开设置对话框（标题栏设置按钮入口）。
Future<void> showSettingsDialog(BuildContext context) async {
  final scope = AppScope.of(context);
  await showFDialog<void>(
    context: context,
    builder: (context, style, _) => FDialog(
      style: style,
      builder: (context, _) => ListenableBuilder(
        listenable: scope.appearance,
        builder: (context, _) => _SettingsBody(
          appearance: scope.appearance,
          library: scope.library,
        ),
      ),
    ),
  );
}

class _SettingsBody extends StatelessWidget {
  const _SettingsBody({required this.appearance, required this.library});

  final AppearanceController appearance;
  final LibraryController library;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final root = library.paths?.root ?? appearance.libraryRoot ?? l10n.commonUnknown;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _dialogMaxHeightFactor,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              l10n.settingsTitle,
              style: context.theme.typography.display.lg.copyWith(color: colors.foreground),
            ),
            SizedBox(height: tokens.spacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _SectionTitle(label: l10n.settingsAppearance),
                    FSelect<ThemeMode>(
                      items: <String, ThemeMode>{
                        l10n.settingsThemeSystem: ThemeMode.system,
                        l10n.settingsThemeLight: ThemeMode.light,
                        l10n.settingsThemeDark: ThemeMode.dark,
                      },
                      control: .lifted(
                        value: appearance.themeMode,
                        onChange: (ThemeMode? mode) {
                          if (mode != null) appearance.setThemeMode(mode);
                        },
                      ),
                      size: .sm,
                      label: Text(l10n.settingsTheme),
                    ),
                    SizedBox(height: tokens.formGap),
                    FSwitch(
                      value: appearance.useDynamicColor,
                      onChange: appearance.setUseDynamicColor,
                      label: Text(l10n.settingsDynamicColor),
                      description: Text(l10n.settingsDynamicColorHint),
                    ),
                    SizedBox(height: tokens.formGap),
                    _ScaleField(
                      label: l10n.settingsUiScale,
                      value: appearance.uiScale,
                      min: BaseTokens.uiScaleMin,
                      max: BaseTokens.uiScaleMax,
                      onChange: appearance.setUiScale,
                    ),
                    SizedBox(height: tokens.formGap),
                    _ScaleField(
                      label: l10n.settingsFontScale,
                      value: appearance.fontScale,
                      min: BaseTokens.fontScaleMin,
                      max: BaseTokens.fontScaleMax,
                      onChange: appearance.setFontScale,
                    ),
                    SizedBox(height: tokens.formGap),
                    FSwitch(
                      value: appearance.followSystemFontScale,
                      onChange: appearance.setFollowSystemFontScale,
                      label: Text(l10n.settingsFollowSystemFontScale),
                      description: Text(l10n.settingsFollowSystemFontScaleHint),
                    ),
                    SizedBox(height: tokens.formGap),
                    FSelect<ContentDensity>(
                      items: <String, ContentDensity>{
                        l10n.settingsDensityCompact: ContentDensity.compact,
                        l10n.settingsDensityStandard: ContentDensity.standard,
                        l10n.settingsDensityRelaxed: ContentDensity.relaxed,
                      },
                      control: .lifted(
                        value: appearance.density,
                        onChange: (ContentDensity? density) {
                          if (density != null) appearance.setDensity(density);
                        },
                      ),
                      size: .sm,
                      label: Text(l10n.settingsDensity),
                    ),
                    SizedBox(height: tokens.sectionGap),
                    FDivider(axis: .horizontal),
                    SizedBox(height: tokens.sectionGap),
                    _SectionTitle(label: l10n.settingsGeneral),
                    FSelect<Locale>(
                      items: <String, Locale>{
                        l10n.settingsLanguageZh: const Locale('zh'),
                        l10n.settingsLanguageEn: const Locale('en'),
                      },
                      control: .lifted(
                        value: appearance.locale,
                        onChange: (Locale? locale) {
                          if (locale != null) appearance.setLocale(locale);
                        },
                      ),
                      size: .sm,
                      label: Text(l10n.settingsLanguage),
                    ),
                    SizedBox(height: tokens.formGap),
                    FSwitch(
                      value: appearance.closeToTray,
                      onChange: appearance.setCloseToTray,
                      label: Text(l10n.settingsCloseToTray),
                      description: Text(l10n.settingsCloseToTrayHint),
                    ),
                    SizedBox(height: tokens.sectionGap),
                    FDivider(axis: .horizontal),
                    SizedBox(height: tokens.sectionGap),
                    _SectionTitle(label: l10n.settingsLibrary),
                    Text(
                      l10n.settingsLibraryRootHint,
                      style: context.theme.typography.body.xs.copyWith(color: colors.mutedForeground),
                    ),
                    SizedBox(height: tokens.spacing.xs),
                    Text(
                      root,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.theme.typography.body.sm.copyWith(color: colors.foreground),
                    ),
                    SizedBox(height: tokens.formGap),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: tokens.spacing.sm,
                        runSpacing: tokens.spacing.sm,
                        children: <Widget>[
                          FButton(
                            variant: .outline,
                            size: .sm,
                            mainAxisSize: .min,
                            onPress: () => _changeLibraryRoot(context),
                            child: Text(l10n.settingsChangeLibraryRoot),
                          ),
                          FButton(
                            variant: .outline,
                            size: .sm,
                            mainAxisSize: .min,
                            onPress: () => _fileOps.openDirectory(root),
                            child: Text(l10n.settingsOpenLibraryRoot),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: tokens.sectionGap),
                    FDivider(axis: .horizontal),
                    SizedBox(height: tokens.sectionGap),
                    _SectionTitle(label: l10n.settingsAbout),
                    Text(
                      l10n.appVersion(_appVersion),
                      style: context.theme.typography.body.sm.copyWith(color: colors.mutedForeground),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.dialogGap),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FButton(
                variant: .outline,
                mainAxisSize: .min,
                onPress: () => Navigator.of(context).pop(),
                child: Text(l10n.commonClose),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeLibraryRoot(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final directory = await getDirectoryPath();
    if (directory == null) return;
    await appearance.setLibraryRoot(directory);
    await library.open(root: directory);
    if (context.mounted) showFToast(context: context, title: Text(l10n.toastUpdated));
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTokens.of(context);
    final colors = context.theme.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: tokens.spacing.sm),
      child: Text(
        label,
        style: context.theme.typography.display.xs.copyWith(color: colors.mutedForeground),
      ),
    );
  }
}

class _ScaleField extends StatelessWidget {
  const _ScaleField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChange,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChange;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final l10n = AppLocalizations.of(context);
    final percent = ((value - min) / (max - min)).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.theme.typography.body.sm.copyWith(color: colors.foreground),
              ),
            ),
            Text(
              formatScale(l10n, value),
              style: context.theme.typography.body.sm.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
        FSlider(
          control: .liftedContinuous(
            value: FSliderValue(max: percent),
            onChange: (FSliderValue next) => onChange(_snap(min + next.max * (max - min))),
          ),
        ),
      ],
    );
  }
}

/// 把连续值吸附到 [_scaleStep] 的整数倍，避免出现 113% 之类的取值。
double _snap(double value) => (value / _scaleStep).roundToDouble() * _scaleStep;
