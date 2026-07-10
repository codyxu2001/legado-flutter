import '../../../network/proxy_config.dart';
import '../../../network/tls_config.dart';

/// 平台网络配置服务抽象。
///
/// 提供跨平台的代理、TLS、cleartext、ATS 配置能力。
/// 业务层只依赖本抽象，不直接 import impl。
///
/// 对齐：
/// - Android `network_security_config.xml`（cleartext）。
/// - iOS Info.plist `NSAppTransportSecurity`（ATS）。
/// - 桌面 `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY` 环境变量（D18）。
/// - Android `HttpHelper.getProxyClient`（proxy 解析）。
///
/// D4 范围：只提供配置读取与解析，不实现真实书源搜索/规则解析/JS/WebView。
abstract class PlatformNetworkConfig {
  /// 系统级代理配置（从环境变量或系统设置读取）。
  ///
  /// 桌面端读取 `HTTP_PROXY` / `HTTPS_PROXY` / `ALL_PROXY` 环境变量（D18）。
  /// 移动端返回 null（移动端一般不依赖系统代理环境变量）。
  ///
  /// 返回 Android 风格的代理字符串：
  /// `(http|socks4|socks5)://(host):(port)(@user@pass)?`
  /// 或 null（无代理）。
  String? get systemProxy;

  /// 解析后的系统代理配置。
  ///
  /// 等价于 `ProxyConfig.tryParse(systemProxy)`。
  /// 返回 null 表示无系统代理或解析失败。
  ProxyConfig? get resolvedSystemProxy;

  /// 是否允许明文 HTTP（cleartext）。
  ///
  /// Android：对齐 `network_security_config.xml` 全局 `cleartextTrafficPermitted`。
  /// iOS：对齐 `NSAllowsArbitraryLoads`（实际由 Info.plist 控制，此处仅语义）。
  /// 桌面：无限制，始终 true。
  bool get allowCleartext;

  /// 是否需要 iOS ATS 例外。
  ///
  /// 仅 iOS 平台有意义；其他平台返回 false。
  /// 实际 ATS 行为由 Info.plist 配置控制，此处仅记录意图。
  bool get requiresAtsException;

  /// TLS 配置。
  ///
  /// 默认 `TlsConfig.defaultConfig`（信任所有证书，对齐书源兼容行为）。
  TlsConfig get tlsConfig;
}
