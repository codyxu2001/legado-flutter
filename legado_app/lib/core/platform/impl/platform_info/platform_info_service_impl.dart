import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../services/platform_info_service.dart';

/// PlatformInfoService 默认实现（device_info_plus + package_info_plus + dart:io）。
class PlatformInfoServiceImpl implements PlatformInfoService {
  PlatformInfoServiceImpl();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  PackageInfo? _packageInfo;

  Future<PackageInfo> get _pkg async =>
      _packageInfo ??= await PackageInfo.fromPlatform();

  @override
  bool get isAndroid => Platform.isAndroid;

  @override
  bool get isIOS => Platform.isIOS;

  @override
  bool get isWindows => Platform.isWindows;

  @override
  bool get isMacOS => Platform.isMacOS;

  @override
  bool get isLinux => Platform.isLinux;

  @override
  bool get isDesktop => isWindows || isMacOS || isLinux;

  @override
  bool get isMobile => isAndroid || isIOS;

  @override
  bool get isDebugMode => kDebugMode;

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
  Future<String> get appName async => (await _pkg).appName;

  @override
  Future<String> get packageName async => (await _pkg).packageName;

  @override
  Future<String> get version async => (await _pkg).version;

  @override
  Future<String> get buildNumber async => (await _pkg).buildNumber;

  @override
  Future<String> get osVersion async {
    if (isAndroid) {
      return (await _deviceInfo.androidInfo).version.release;
    }
    if (isIOS) {
      return (await _deviceInfo.iosInfo).systemVersion;
    }
    if (isWindows) {
      final w = await _deviceInfo.windowsInfo;
      return '${w.majorVersion}.${w.minorVersion}.${w.buildNumber}';
    }
    if (isMacOS) {
      final m = await _deviceInfo.macOsInfo;
      return '${m.majorVersion}.${m.minorVersion}.${m.patchVersion}';
    }
    if (isLinux) {
      final l = await _deviceInfo.linuxInfo;
      return l.version ?? 'Unknown';
    }
    return 'Unknown';
  }

  @override
  Future<String> get deviceModel async {
    if (isAndroid) {
      return (await _deviceInfo.androidInfo).model;
    }
    if (isIOS) {
      return (await _deviceInfo.iosInfo).model;
    }
    if (isWindows) {
      return (await _deviceInfo.windowsInfo).computerName;
    }
    if (isMacOS) {
      return (await _deviceInfo.macOsInfo).model;
    }
    if (isLinux) {
      final l = await _deviceInfo.linuxInfo;
      return l.name;
    }
    return 'Unknown';
  }
}
