import '../../../../network/proxy_config.dart';
import '../../../../network/tls_config.dart';
import '../../services/platform_network_config.dart';

/// 平台网络配置测试 fake。
///
/// 用于单元测试，可注入任意代理/TLS/cleartext 值。
class FakePlatformNetworkConfig implements PlatformNetworkConfig {
  FakePlatformNetworkConfig({
    this._systemProxy,
    this._resolvedSystemProxy,
    this._allowCleartext = true,
    this._requiresAtsException = false,
    TlsConfig? tlsConfig,
  }) : _tlsConfig = tlsConfig ?? TlsConfig.defaultConfig;

  final String? _systemProxy;
  final ProxyConfig? _resolvedSystemProxy;
  final bool _allowCleartext;
  final bool _requiresAtsException;
  final TlsConfig _tlsConfig;

  @override
  String? get systemProxy => _systemProxy;

  @override
  ProxyConfig? get resolvedSystemProxy =>
      _resolvedSystemProxy ?? ProxyConfig.tryParse(_systemProxy);

  @override
  bool get allowCleartext => _allowCleartext;

  @override
  bool get requiresAtsException => _requiresAtsException;

  @override
  TlsConfig get tlsConfig => _tlsConfig;
}
