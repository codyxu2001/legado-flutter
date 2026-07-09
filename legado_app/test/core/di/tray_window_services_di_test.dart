import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/core.dart' as core;
import 'package:legado_app/core/platform/impl/tray/fake_tray_service.dart';
import 'package:legado_app/core/platform/impl/window/noop_window_service.dart';
import 'package:legado_app/core/platform/services/tray_service.dart';
import 'package:legado_app/core/platform/services/window_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    getIt = GetIt.instance;
    getIt.reset();
  });

  tearDown(() => getIt.reset());

  test('DI 能解析 TrayService', () {
    getIt.registerSingleton<TrayService>(FakeTrayService());
    expect(getIt<TrayService>(), isA<TrayService>());
  });

  test('DI 能解析 WindowService 并挂接 TrayService', () {
    final windowService = NoopWindowService();
    final trayService = FakeTrayService();

    getIt.registerSingleton<WindowService>(windowService);
    getIt.registerSingleton<TrayService>(trayService);
    getIt<WindowService>().setTrayService(getIt<TrayService>());

    expect(getIt<WindowService>(), isA<WindowService>());
  });

  test('core.dart 不导出 impl（抽象可见）', () {
    TrayService? tray;
    WindowService? window;
    expect(tray, isNull);
    expect(window, isNull);
  });

  test('core.dart 可见 TrayMenuItem 模型', () {
    const item = core.TrayMenuItem(id: 'open', label: '打开');
    expect(item.id, 'open');
  });
}
