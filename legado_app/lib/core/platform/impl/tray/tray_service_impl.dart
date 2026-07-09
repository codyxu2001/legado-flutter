import 'dart:async';
import 'dart:io' show Platform;

import 'package:tray_manager/tray_manager.dart' as tray;

import '../../services/tray_service.dart';

/// 桌面托盘服务实现（tray_manager）。
///
/// 非桌面平台保持 no-op，保证移动端初始化安全。
class TrayServiceImpl with tray.TrayListener implements TrayService {
  final StreamController<void> _iconClickedController =
      StreamController<void>.broadcast();
  final StreamController<void> _iconRightClickedController =
      StreamController<void>.broadcast();
  final StreamController<String> _menuItemClickedController =
      StreamController<String>.broadcast();

  bool _listening = false;

  bool get _isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  Future<bool> isSupported() async => _isDesktop;

  @override
  Future<void> initializeTray({
    String? iconPath,
    String? toolTip,
    List<TrayMenuItem> menuItems = const <TrayMenuItem>[],
  }) async {
    if (!_isDesktop) return;
    _ensureListening();
    if (iconPath != null) {
      await setIcon(iconPath);
    }
    if (toolTip != null) {
      await setToolTip(toolTip);
    }
    if (menuItems.isNotEmpty) {
      await setMenu(menuItems);
    }
  }

  @override
  Future<void> disposeTray() async {
    if (!_isDesktop || !_listening) return;
    tray.trayManager.removeListener(this);
    _listening = false;
  }

  @override
  Future<void> setIcon(String iconPath) async {
    if (!_isDesktop) return;
    _ensureListening();
    await tray.trayManager.setIcon(iconPath);
  }

  @override
  Future<void> setToolTip(String toolTip) async {
    if (!_isDesktop) return;
    _ensureListening();
    await tray.trayManager.setToolTip(toolTip);
  }

  @override
  Future<void> setMenu(List<TrayMenuItem> items) async {
    if (!_isDesktop) return;
    _ensureListening();
    await tray.trayManager.setContextMenu(
      tray.Menu(items: items.map(_toPlatformMenuItem).toList()),
    );
  }

  @override
  Future<void> showMenu() async {
    if (!_isDesktop) return;
    _ensureListening();
    await tray.trayManager.popUpContextMenu();
  }

  @override
  Future<void> destroyTray() async {
    if (!_isDesktop) return;
    await tray.trayManager.destroy();
  }

  @override
  Stream<void> get onTrayIconClicked => _iconClickedController.stream;

  @override
  Stream<void> get onTrayIconRightClicked => _iconRightClickedController.stream;

  @override
  Stream<String> get onTrayMenuItemClicked => _menuItemClickedController.stream;

  @override
  void onTrayIconMouseUp() {
    _iconClickedController.add(null);
  }

  @override
  void onTrayIconRightMouseUp() {
    _iconRightClickedController.add(null);
  }

  @override
  void onTrayMenuItemClick(tray.MenuItem menuItem) {
    final key = menuItem.key;
    if (key == null || key.isEmpty) return;
    _menuItemClickedController.add(key);
  }

  void _ensureListening() {
    if (_listening) return;
    tray.trayManager.addListener(this);
    _listening = true;
  }

  tray.MenuItem _toPlatformMenuItem(TrayMenuItem item) {
    switch (item.type) {
      case TrayMenuItemType.separator:
        return tray.MenuItem.separator();
      case TrayMenuItemType.checkbox:
        return tray.MenuItem.checkbox(
          key: item.id,
          label: item.label,
          checked: item.checked ?? false,
          disabled: item.disabled,
        );
      case TrayMenuItemType.submenu:
        return tray.MenuItem.submenu(
          key: item.id,
          label: item.label,
          disabled: item.disabled,
          submenu: tray.Menu(
            items: item.children.map(_toPlatformMenuItem).toList(),
          ),
        );
      case TrayMenuItemType.normal:
        return tray.MenuItem(
          key: item.id,
          label: item.label,
          disabled: item.disabled,
        );
    }
  }
}

/// conditional import 工厂（dart:io 环境）。
TrayService createTrayServiceImpl() => TrayServiceImpl();
