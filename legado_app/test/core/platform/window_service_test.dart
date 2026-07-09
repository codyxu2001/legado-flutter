import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/tray/fake_tray_service.dart';
import 'package:legado_app/core/platform/impl/window/noop_window_service.dart';
import 'package:legado_app/core/platform/services/window_service.dart';

void main() {
  group('NoopWindowService', () {
    final WindowService service = NoopWindowService();

    test('initialize 可调用', () async {
      await service.initialize();
      expect(true, isTrue);
    });

    test('isFullScreen 返回 false', () async {
      expect(await service.isFullScreen(), isFalse);
    });

    test('isAlwaysOnTop 返回 false', () async {
      expect(await service.isAlwaysOnTop(), isFalse);
    });

    test('setCloseHandler 不抛', () {
      service.setCloseHandler(() async => true);
      expect(true, isTrue);
    });

    test('关闭到托盘相关方法可调用', () async {
      service.setTrayService(FakeTrayService());
      await service.setCloseToTrayEnabled(true);
      await service.minimizeToTray();
      await service.restoreFromTray();

      expect(await service.isCloseToTrayEnabled(), isFalse);
    });

    test('saveState/restoreState 不抛', () async {
      await service.saveState();
      await service.restoreState();
      expect(true, isTrue);
    });
  });
}
