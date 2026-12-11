import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:assetvault_m4/app/app.dart';
import 'package:assetvault_m4/core/settings/settings_store.dart';
import 'package:assetvault_m4/design/tokens/base_tokens.dart';
import 'package:assetvault_m4/l10n/generated/app_localizations.dart';
import 'package:assetvault_m4/platform/single_instance.dart';
import 'package:assetvault_m4/platform/tray_service.dart';
import 'package:assetvault_m4/platform/window_service.dart';
import 'package:assetvault_m4/state/appearance_controller.dart';
import 'package:assetvault_m4/state/browser_controller.dart';
import 'package:assetvault_m4/state/library_controller.dart';

const String _singleInstanceId = 'com.assetvault.m4';
const String _libraryFolderName = 'AssetVault-M4';

Future<void> main(List<String> arguments) async {
  final guard = const SingleInstanceGuard(_singleInstanceId);
  if (!guard.acquire(arguments)) {
    guard.quit();
    exit(0);
  }

  WidgetsFlutterBinding.ensureInitialized();

  final store = await PreferencesSettingsStore.open();
  final appearance = AppearanceController(store)..restore();
  if (appearance.useDynamicColor) await appearance.refreshAccentColor();
  final library = LibraryController(settings: store);
  final browser = BrowserController(store);

  final l10n = lookupAppLocalizations(appearance.locale);
  final windowService = WindowService();
  windowService.configure(
    title: l10n.appTitle,
    size: const Size(BaseTokens.windowWidth, BaseTokens.windowHeight),
    minimumSize: Size(appearance.tokens.windowMinWidth, appearance.tokens.windowMinHeight),
  );
  windowService.listenStateChanges();

  final tray = TrayService(onShow: windowService.show, onExit: guard.quit);
  tray.initialize(tooltip: l10n.appName, showLabel: l10n.trayShow, exitLabel: l10n.trayExit);

  guard.onSecondInstance(windowService.show);

  windowService.onCloseRequested(() async {
    if (appearance.closeToTray && tray.isReady) {
      windowService.hide();
      return false;
    }
    return true;
  });

  appearance.addListener(() {
    final tokens = appearance.tokens;
    windowService.applyMinimumSize(Size(tokens.windowMinWidth, tokens.windowMinHeight));
  });

  final root = appearance.libraryRoot ??
      p.join((await getApplicationSupportDirectory()).path, _libraryFolderName);
  unawaited(library.open(root: root));

  runApp(
    AssetVaultApp(
      appearance: appearance,
      library: library,
      browser: browser,
      windowService: windowService,
    ),
  );
  windowService.show();
}
