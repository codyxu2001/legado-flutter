import '../../services/platform_info_service.dart';

/// 测试用 fake PlatformInfoService。
class FakePlatformInfoService implements PlatformInfoService {
  FakePlatformInfoService({
    this.isAndroid = false,
    this.isIOS = false,
    this.isWindows = false,
    this.isMacOS = false,
    this.isLinux = false,
    this.isDebugMode = false,
    this.appNameValue = 'Legado',
    this.packageNameValue = 'io.legado.app',
    this.versionValue = '1.0.0',
    this.buildNumberValue = '1',
    this.osVersionValue = '0',
    this.deviceModelValue = 'tester',
  });

  @override
  final bool isAndroid;
  @override
  final bool isIOS;
  @override
  final bool isWindows;
  @override
  final bool isMacOS;
  @override
  final bool isLinux;
  @override
  final bool isDebugMode;
  final String appNameValue;
  final String packageNameValue;
  final String versionValue;
  final String buildNumberValue;
  final String osVersionValue;
  final String deviceModelValue;

  @override
  bool get isDesktop => isWindows || isMacOS || isLinux;

  @override
  bool get isMobile => isAndroid || isIOS;

  @override
  String get platformName {
    if (isAndroid) return 'Android';
    if (isIOS) return 'iOS';
    if (isWindows) return 'Windows';
    if (isMacOS) return 'macOS';
    if (isLinux) return 'Linux';
    return 'Unknown';
  }

  @override
  Future<String> get appName async => appNameValue;

  @override
  Future<String> get packageName async => packageNameValue;

  @override
  Future<String> get version async => versionValue;

  @override
  Future<String> get buildNumber async => buildNumberValue;

  @override
  Future<String> get osVersion async => osVersionValue;

  @override
  Future<String> get deviceModel async => deviceModelValue;
}
