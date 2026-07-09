import 'dart:async';

import '../../services/tray_service.dart';

/// 移动端 / 无 dart:io 环境的 no-op 托盘实现。
class NoopTrayService implements TrayService {
  final StreamController<void> _iconClickedController =
      StreamController<void>.broadcast();
  final StreamController<void> _iconRightClickedController =
      StreamController<void>.broadcast();
  final StreamController<String> _menuItemClickedController =
      StreamController<String>.broadcast();

  @override
  Future<bool> isSupported() async => false;

  @override
  Future<void> initializeTray({
    String? iconPath,
    String? toolTip,
    List<TrayMenuItem> menuItems = const <TrayMenuItem>[],
  }) async {}

  @override
  Future<void> disposeTray() async {}

  @override
  Future<void> setIcon(String iconPath) async {}

  @override
  Future<void> setToolTip(String toolTip) async {}

  @override
  Future<void> setMenu(List<TrayMenuItem> items) async {}

  @override
  Future<void> showMenu() async {}

  @override
  Future<void> destroyTray() async {}

  @override
  Stream<void> get onTrayIconClicked => _iconClickedController.stream;

  @override
  Stream<void> get onTrayIconRightClicked => _iconRightClickedController.stream;

  @override
  Stream<String> get onTrayMenuItemClicked => _menuItemClickedController.stream;
}

/// conditional import 工厂（fallback）。
TrayService createTrayServiceImpl() => NoopTrayService();
