import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/platform_info/fake_platform_info_service.dart';
import 'package:legado_app/core/platform/services/platform_info_service.dart';

void main() {
  group('FakePlatformInfoService', () {
    test('Android 平台判断', () {
      final s = FakePlatformInfoService(isAndroid: true);
      expect(s.isAndroid, isTrue);
      expect(s.isMobile, isTrue);
      expect(s.isDesktop, isFalse);
      expect(s.platformName, 'Android');
    });

    test('Windows 平台判断', () {
      final s = FakePlatformInfoService(isWindows: true);
      expect(s.isWindows, isTrue);
      expect(s.isDesktop, isTrue);
      expect(s.isMobile, isFalse);
      expect(s.platformName, 'Windows');
    });

    test('Linux 平台判断', () {
      final s = FakePlatformInfoService(isLinux: true);
      expect(s.isLinux, isTrue);
      expect(s.isDesktop, isTrue);
      expect(s.platformName, 'Linux');
    });

    test('应用信息字段', () async {
      final s = FakePlatformInfoService();
      expect(await s.appName, 'Legado');
      expect(await s.packageName, 'io.legado.app');
      expect(await s.version, '1.0.0');
      expect(await s.buildNumber, '1');
    });

    test('实现 PlatformInfoService 抽象', () {
      final PlatformInfoService s = FakePlatformInfoService();
      expect(s, isA<PlatformInfoService>());
    });
  });
}
