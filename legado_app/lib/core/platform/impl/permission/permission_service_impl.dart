import 'dart:io' show Platform;

import 'package:permission_handler/permission_handler.dart' as perm;

import '../../services/permission_service.dart';

/// PermissionService 默认实现（permission_handler）。
///
/// 桌面端（Windows/macOS/Linux）多数权限返回 notRequired；
/// 移动端经 permission_handler 请求并映射到 [AppPermissionStatus]。
class PermissionServiceImpl implements PermissionService {
  bool get _isDesktop =>
      Platform.isWindows || Platform.isMacOS || Platform.isLinux;

  @override
  Future<AppPermissionStatus> checkStoragePermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.storage.status);
  }

  @override
  Future<AppPermissionStatus> requestStoragePermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.storage.request());
  }

  @override
  Future<AppPermissionStatus> checkNotificationPermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.notification.status);
  }

  @override
  Future<AppPermissionStatus> requestNotificationPermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.notification.request());
  }

  @override
  Future<AppPermissionStatus> checkCameraPermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.camera.status);
  }

  @override
  Future<AppPermissionStatus> requestCameraPermission() async {
    if (_isDesktop) return AppPermissionStatus.notRequired;
    return _map(await perm.Permission.camera.request());
  }

  @override
  Future<void> openAppSettings() => perm.openAppSettings();

  AppPermissionStatus _map(perm.PermissionStatus status) {
    switch (status) {
      case perm.PermissionStatus.granted:
        return AppPermissionStatus.granted;
      case perm.PermissionStatus.denied:
        return AppPermissionStatus.denied;
      case perm.PermissionStatus.permanentlyDenied:
        return AppPermissionStatus.permanentlyDenied;
      case perm.PermissionStatus.restricted:
        return AppPermissionStatus.restricted;
      case perm.PermissionStatus.limited:
        return AppPermissionStatus.denied;
      case perm.PermissionStatus.provisional:
        return AppPermissionStatus.granted;
    }
  }
}
