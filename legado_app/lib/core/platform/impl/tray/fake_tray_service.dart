import 'dart:async';

import '../../services/tray_service.dart';

/// 测试用托盘 fake，不依赖真实系统托盘。
class FakeTrayService implements TrayService {
  FakeTrayService({this.supported = true});

  final bool supported;
  final StreamController<void> _iconClickedController =
      StreamController<void>.broadcast();
  final StreamController<void> _iconRightClickedController =
      StreamController<void>.broadcast();
  final StreamController<String> _menuItemClickedController =
      StreamController<String>.broadcast();

  bool initialized = false;
  bool disposed = false;
  bool destroyed = false;
  bool menuShown = false;
  String? iconPath;
  String? toolTip;
  List<TrayMenuItem> menuItems = const <TrayMenuItem>[];

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<void> initializeTray({
    String? iconPath,
    String? toolTip,
    List<TrayMenuItem> menuItems = const <TrayMenuItem>[],
  }) async {
    initialized = true;
    this.iconPath = iconPath;
    this.toolTip = toolTip;
    this.menuItems = List<TrayMenuItem>.unmodifiable(menuItems);
  }

  @override
  Future<void> disposeTray() async {
    disposed = true;
  }

  @override
  Future<void> setIcon(String iconPath) async {
    this.iconPath = iconPath;
  }

  @override
  Future<void> setToolTip(String toolTip) async {
    this.toolTip = toolTip;
  }

  @override
  Future<void> setMenu(List<TrayMenuItem> items) async {
    menuItems = List<TrayMenuItem>.unmodifiable(items);
  }

  @override
  Future<void> showMenu() async {
    menuShown = true;
  }

  @override
  Future<void> destroyTray() async {
    destroyed = true;
  }

  void emitIconClicked() => _iconClickedController.add(null);

  void emitIconRightClicked() => _iconRightClickedController.add(null);

  void emitMenuItemClicked(String id) => _menuItemClickedController.add(id);

  @override
  Stream<void> get onTrayIconClicked => _iconClickedController.stream;

  @override
  Stream<void> get onTrayIconRightClicked => _iconRightClickedController.stream;

  @override
  Stream<String> get onTrayMenuItemClicked => _menuItemClickedController.stream;
}
