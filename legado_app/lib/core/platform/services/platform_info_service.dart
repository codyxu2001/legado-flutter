/// 平台信息服务抽象。
///
/// 提供应用版本/包名/平台/系统/设备信息与平台判断。
/// 实现位于 impl/（device_info_plus + package_info_plus + dart:io）。
/// 业务层只依赖本抽象，不直接 import impl。
abstract class PlatformInfoService {
  // ---- 平台判断（同步）----
  bool get isAndroid;
  bool get isIOS;
  bool get isWindows;
  bool get isMacOS;
  bool get isLinux;
  bool get isDesktop;
  bool get isMobile;
  bool get isDebugMode;

  /// 平台名（Android/iOS/Windows/macOS/Linux）。
  String get platformName;

  // ---- 应用信息（异步）----
  Future<String> get appName;
  Future<String> get packageName;
  Future<String> get version;
  Future<String> get buildNumber;

  // ---- 系统/设备信息（异步）----
  Future<String> get osVersion;
  Future<String> get deviceModel;
}
