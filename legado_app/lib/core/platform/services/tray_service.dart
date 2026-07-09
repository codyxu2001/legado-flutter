import 'dart:async';

import '../impl/tray/noop_tray_service.dart'
    if (dart.library.io) '../impl/tray/tray_service_impl.dart';

/// 系统托盘菜单项类型。
enum TrayMenuItemType { normal, checkbox, separator, submenu }

/// 系统托盘菜单项模型。
///
/// 仅描述平台能力层菜单结构，不绑定页面路由或业务行为。
class TrayMenuItem {
  const TrayMenuItem({
    required this.id,
    required this.label,
    this.type = TrayMenuItemType.normal,
    this.disabled = false,
    this.checked,
    this.children = const <TrayMenuItem>[],
  });

  const TrayMenuItem.separator({required this.id})
    : label = '',
      type = TrayMenuItemType.separator,
      disabled = true,
      checked = null,
      children = const <TrayMenuItem>[];

  final String id;
  final String label;
  final TrayMenuItemType type;
  final bool disabled;
  final bool? checked;
  final List<TrayMenuItem> children;

  bool get isSeparator => type == TrayMenuItemType.separator;
}

/// 桌面系统托盘服务抽象。
///
/// Windows/macOS/Linux 由 tray_manager 实现；Android/iOS 为 no-op。
abstract class TrayService {
  /// 是否支持系统托盘。
  Future<bool> isSupported();

  /// 初始化托盘能力。
  ///
  /// 不传图标/菜单时只建立事件监听，不创建业务菜单。
  Future<void> initializeTray({
    String? iconPath,
    String? toolTip,
    List<TrayMenuItem> menuItems = const <TrayMenuItem>[],
  });

  /// 释放监听资源。
  Future<void> disposeTray();

  /// 设置托盘图标。
  Future<void> setIcon(String iconPath);

  /// 设置托盘提示文本。
  Future<void> setToolTip(String toolTip);

  /// 设置托盘菜单。
  Future<void> setMenu(List<TrayMenuItem> items);

  /// 显示托盘菜单。
  Future<void> showMenu();

  /// 销毁托盘图标。
  Future<void> destroyTray();

  /// 左键点击托盘图标。
  Stream<void> get onTrayIconClicked;

  /// 右键点击托盘图标。
  Stream<void> get onTrayIconRightClicked;

  /// 点击托盘菜单项，事件值为 [TrayMenuItem.id]。
  Stream<String> get onTrayMenuItemClicked;
}

/// 工厂：按平台选择实现（conditional import）。
TrayService createTrayService() => createTrayServiceImpl();
