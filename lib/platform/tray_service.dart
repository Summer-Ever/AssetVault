import 'package:tray_manager/tray_manager.dart';

/// 托盘服务：图标、提示、右键菜单（显示 / 退出）。
///
/// 只在桌面入口创建；离屏测试不触碰系统托盘。
class TrayService {
  TrayService({required this.onShow, required this.onExit});

  final void Function() onShow;
  final void Function() onExit;

  TrayIcon? _icon;
  Menu? _menu;

  bool get isReady => _icon != null;

  /// 建立托盘图标与菜单。
  void initialize({required String tooltip, required String showLabel, required String exitLabel}) {
    final icon = TrayIcon.create();
    if (icon == null) return;

    final menu = Menu.create();
    if (menu == null) return;

    final showItem = MenuItem.createWithLabelAndType(showLabel, MenuItemType.normal);
    final exitItem = MenuItem.createWithLabelAndType(exitLabel, MenuItemType.normal);
    if (showItem == null || exitItem == null) return;

    showItem.addListener((MenuEvent event) {
      if (event is MenuItemClickedEvent) onShow();
    });
    exitItem.addListener((MenuEvent event) {
      if (event is MenuItemClickedEvent) onExit();
    });

    menu.addItem(showItem);
    menu.addSeparator();
    menu.addItem(exitItem);

    icon
      ..icon = ImageAsset.fromAsset('assets/images/tray_icon.png')
      ..setTooltip(tooltip)
      ..setContextMenu(menu)
      ..setContextMenuTrigger(ContextMenuTrigger.rightClicked)
      ..setVisible(true);

    icon.addListener((TrayIconEvent event) {
      if (event is TrayIconClickedEvent || event is TrayIconDoubleClickedEvent) onShow();
    });

    _icon = icon;
    _menu = menu;
  }

  void dispose() {
    _icon?.setVisible(false);
    _icon?.dispose();
    _icon = null;
    _menu?.dispose();
    _menu = null;
  }
}
