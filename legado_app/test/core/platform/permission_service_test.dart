import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/permission/fake_permission_service.dart';
import 'package:legado_app/core/platform/services/permission_service.dart';

void main() {
  group('FakePermissionService', () {
    test('默认 notRequired（桌面语义）', () async {
      final s = FakePermissionService();
      expect(await s.checkStoragePermission(), AppPermissionStatus.notRequired);
      expect(
        await s.checkNotificationPermission(),
        AppPermissionStatus.notRequired,
      );
      expect(await s.checkCameraPermission(), AppPermissionStatus.notRequired);
    });

    test('granted 语义', () async {
      final s = FakePermissionService(storage: AppPermissionStatus.granted);
      expect(await s.requestStoragePermission(), AppPermissionStatus.granted);
    });

    test('denied 语义', () async {
      final s = FakePermissionService(storage: AppPermissionStatus.denied);
      expect(await s.checkStoragePermission(), AppPermissionStatus.denied);
    });

    test('openAppSettings 可调用', () async {
      final s = FakePermissionService();
      await s.openAppSettings();
      expect(s.openSettingsCalled, isTrue);
    });

    test('实现 PermissionService 抽象', () {
      expect(FakePermissionService(), isA<PermissionService>());
    });
  });
}
