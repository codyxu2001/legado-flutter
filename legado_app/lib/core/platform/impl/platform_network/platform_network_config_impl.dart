import 'dart:io' show Platform;

import '../../../../network/proxy_config.dart';
import '../../../../network/tls_config.dart';
import '../../services/platform_network_config.dart';

/// 平台网络配置真实实现。
///
/// 代理：桌面读取 `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY` 环境变量（D18）；
/// 移动端返回 null（对齐 Android 不读环境变量）。
///
/// cleartext / ATS：对齐 Android `network_security_config.xml` 全局允许；
/// iOS 由 Info.plist 配置，此处返回语义值。
///
/// TLS：默认信任所有证书（书源兼容）。
class PlatformNetworkConfigImpl implements PlatformNetworkConfig {
  PlatformNetworkConfigImpl({TlsConfig? tlsConfig})
    : _tlsConfig = tlsConfig ?? TlsConfig.defaultConfig;

  final TlsConfig _tlsConfig;

  /// 是否为移动端（Android / iOS）。
  bool get _isMobile => Platform.isAndroid || Platform.isIOS;

  @override
  String? get systemProxy {
    // 移动端不读系统代理环境变量（对齐 Android 行为）。
    if (_isMobile) {
      return null;
    }
    // 桌面端读取代理环境变量（D18）。
    // 优先级：HTTPS_PROXY > HTTP_PROXY > ALL_PROXY
    // 对齐 curl / wget 等工具的环境变量约定。
    final httpsProxy =
        Platform.environment['HTTPS_PROXY'] ??
        Platform.environment['https_proxy'];
    if (httpsProxy != null && httpsProxy.isNotEmpty) {
      return httpsProxy;
    }
    final httpProxy =
        Platform.environment['HTTP_PROXY'] ??
        Platform.environment['http_proxy'];
    if (httpProxy != null && httpProxy.isNotEmpty) {
      return httpProxy;
    }
    final allProxy =
        Platform.environment['ALL_PROXY'] ?? Platform.environment['all_proxy'];
    if (allProxy != null && allProxy.isNotEmpty) {
      return allProxy;
    }
    return null;
  }

  @override
  ProxyConfig? get resolvedSystemProxy => ProxyConfig.tryParse(systemProxy);

  @override
  bool get allowCleartext {
    // 对齐 Android network_security_config.xml: cleartextTrafficPermitted=true
    // 桌面端无限制；移动端由原生配置控制，此处返回语义值。
    return _tlsConfig.allowCleartext;
  }

  @override
  bool get requiresAtsException {
    // 仅 iOS 平台需要 ATS 例外配置。
    // 实际由 Info.plist NSAllowsArbitraryLoads 控制。
    return Platform.isIOS && _tlsConfig.allowArbitraryLoads;
  }

  @override
  TlsConfig get tlsConfig => _tlsConfig;
}
