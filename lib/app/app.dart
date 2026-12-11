import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

import 'package:assetvault_m4/app/app_scope.dart';
import 'package:assetvault_m4/app/app_shell.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';
import 'package:assetvault_m4/platform/window_service.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/state/browser_controller.dart';
import 'package:assetvault_m4/state/library_controller.dart';
import 'package:assetvault_m4/theme/app_theme.dart';

/// 应用外壳。
///
/// `MaterialApp` 只承担路由 / Overlay / 本地化基础设施；可视界面全部来自 ForUI。
class AssetVaultApp extends StatelessWidget {
  const AssetVaultApp({
    super.key,
    required this.appearance,
    required this.library,
    required this.browser,
    this.windowService,
    this.home,
  });

  final AppearanceController appearance;
  final LibraryController library;
  final BrowserController browser;
  final WindowService? windowService;

  /// 覆盖首页（离屏测试用）。
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appearance,
      builder: (context, _) {
        final platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
        final brightness = AppTheme.resolveBrightness(appearance.themeMode, platformBrightness);
        final tokens = appearance.tokens;
        final accent = appearance.effectiveAccent;

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: lookupAppLocalizations(appearance.locale).appTitle,
          locale: appearance.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...FLocalizations.localizationsDelegates,
          ],
          theme: AppTheme.materialOf(Brightness.light, tokens, accent: accent),
          darkTheme: AppTheme.materialOf(Brightness.dark, tokens, accent: accent),
          themeMode: appearance.themeMode,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: appearance.textScalerFor(context)),
            child: FTheme(
              data: AppTheme.of(brightness, accent: accent),
              child: FToaster(
                child: FTooltipGroup(
                  child: AppScope(
                    appearance: appearance,
                    library: library,
                    browser: browser,
                    windowService: windowService,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          home: home ?? const AppShell(),
        );
      },
    );
  }
}
