import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/tray/fake_tray_service.dart';
import 'package:legado_app/core/platform/impl/tray/noop_tray_service.dart';
import 'package:legado_app/core/platform/services/tray_service.dart';

void main() {
  group('TrayMenuItem', () {
    test('支持普通菜单项', () {
      const item = TrayMenuItem(id: 'open', label: '打开');

      expect(item.id, 'open');
      expect(item.label, '打开');
      expect(item.type, TrayMenuItemType.normal);
      expect(item.isSeparator, isFalse);
    });

    test('支持分隔线和子菜单', () {
      const separator = TrayMenuItem.separator(id: 'sep');
      const submenu = TrayMenuItem(
        id: 'tools',
        label: '工具',
        type: TrayMenuItemType.submenu,
        children: <TrayMenuItem>[TrayMenuItem(id: 'settings', label: '设置')],
      );

      expect(separator.isSeparator, isTrue);
      expect(separator.disabled, isTrue);
      expect(submenu.children.single.id, 'settings');
    });

    test('支持 checkbox 菜单项', () {
      const item = TrayMenuItem(
        id: 'close_to_tray',
        label: '关闭到托盘',
        type: TrayMenuItemType.checkbox,
        checked: true,
      );

      expect(item.checked, isTrue);
    });
  });

  group('FakeTrayService', () {
    late FakeTrayService service;

    setUp(() => service = FakeTrayService());

    test('实现 TrayService 抽象', () {
      expect(service, isA<TrayService>());
    });

    test('initializeTray 记录基础状态', () async {
      const items = <TrayMenuItem>[TrayMenuItem(id: 'open', label: '打开')];

      await service.initializeTray(
        iconPath: 'assets/icons/app_icon.png',
        toolTip: 'Legado',
        menuItems: items,
      );

      expect(service.initialized, isTrue);
      expect(service.iconPath, 'assets/icons/app_icon.png');
      expect(service.toolTip, 'Legado');
      expect(service.menuItems.single.id, 'open');
    });

    test('setIcon/setToolTip/setMenu/showMenu/destroyTray 可调用', () async {
      await service.setIcon('assets/icons/tray.png');
      await service.setToolTip('Legado');
      await service.setMenu(const <TrayMenuItem>[
        TrayMenuItem(id: 'quit', label: '退出'),
      ]);
      await service.showMenu();
      await service.destroyTray();

      expect(service.iconPath, 'assets/icons/tray.png');
      expect(service.toolTip, 'Legado');
      expect(service.menuItems.single.id, 'quit');
      expect(service.menuShown, isTrue);
      expect(service.destroyed, isTrue);
    });

    test('托盘事件 stream 可接收', () async {
      final iconClicked = expectLater(service.onTrayIconClicked, emits(null));
      final iconRightClicked = expectLater(
        service.onTrayIconRightClicked,
        emits(null),
      );
      final menuItemClicked = expectLater(
        service.onTrayMenuItemClicked,
        emits('open'),
      );

      service.emitIconClicked();
      service.emitIconRightClicked();
      service.emitMenuItemClicked('open');

      await iconClicked;
      await iconRightClicked;
      await menuItemClicked;
    });
  });

  group('NoopTrayService', () {
    final TrayService service = NoopTrayService();

    test('isSupported 返回 false', () async {
      expect(await service.isSupported(), isFalse);
    });

    test('所有方法可调用', () async {
      await service.initializeTray();
      await service.setIcon('assets/icons/tray.png');
      await service.setToolTip('Legado');
      await service.setMenu(const <TrayMenuItem>[
        TrayMenuItem(id: 'open', label: '打开'),
      ]);
      await service.showMenu();
      await service.destroyTray();
      await service.disposeTray();

      expect(true, isTrue);
    });
  });
}
