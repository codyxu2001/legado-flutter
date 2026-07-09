/// 应用权限状态。
enum AppPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  notRequired,
  unknown,
}

/// 权限服务抽象。
///
/// storage（Android 本地文件/旧库导入/备份恢复）、notification（下载/Web 通知）、
/// camera（扫码导入预留）。实现位于 impl/（permission_handler）。
/// 桌面端多数权限返回 notRequired。不实现悬浮窗/后台保活/音视频/TTS 权限。
abstract class PermissionService {
  Future<AppPermissionStatus> checkStoragePermission();
  Future<AppPermissionStatus> requestStoragePermission();
  Future<AppPermissionStatus> checkNotificationPermission();
  Future<AppPermissionStatus> requestNotificationPermission();
  Future<AppPermissionStatus> checkCameraPermission();
  Future<AppPermissionStatus> requestCameraPermission();
  Future<void> openAppSettings();
}
