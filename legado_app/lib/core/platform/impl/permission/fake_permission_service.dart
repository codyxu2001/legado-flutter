import '../../services/permission_service.dart';

/// 测试用 fake PermissionService。
class FakePermissionService implements PermissionService {
  FakePermissionService({
    this.storage = AppPermissionStatus.notRequired,
    this.notification = AppPermissionStatus.notRequired,
    this.camera = AppPermissionStatus.notRequired,
  });

  AppPermissionStatus storage;
  AppPermissionStatus notification;
  AppPermissionStatus camera;
  bool openSettingsCalled = false;

  @override
  Future<AppPermissionStatus> checkStoragePermission() async => storage;

  @override
  Future<AppPermissionStatus> requestStoragePermission() async => storage;

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async =>
      notification;

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async =>
      notification;

  @override
  Future<AppPermissionStatus> checkCameraPermission() async => camera;

  @override
  Future<AppPermissionStatus> requestCameraPermission() async => camera;

  @override
  Future<void> openAppSettings() async {
    openSettingsCalled = true;
  }
}
