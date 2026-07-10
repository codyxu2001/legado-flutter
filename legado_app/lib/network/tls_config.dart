// D4: TLS 配置模型。
//
// 对齐 Android `SSLHelper`：
// - `unsafeSSLSocketFactory` + `unsafeTrustManager`（信任所有证书）。
// - `unsafeHostnameVerifier`（接受任意主机名）。
// - `ConnectionSpec` 包含 MODERN_TLS / COMPATIBLE_TLS / CLEARTEXT。
//
// Dart 侧通过 `io.HttpClient.badCertificateCallback` 实现"信任所有证书"，
// dio 的 `IOHttpClientAdapter` 暴露 `createHttpClient` 回调用于注入。

/// TLS 验证策略。
enum TlsVerifyMode {
  /// 信任所有证书（对齐 Android `SSLHelper.unsafeTrustManager`）。
  ///
  /// 书源常用自签名证书，Android 端默认信任所有证书以保证书源可用性。
  /// dio 通过 `badCertificateCallback` 返回 true 实现。
  trustAll,

  /// 使用系统默认证书校验。
  ///
  /// 严格 HTTPS 场景使用；书源场景一般不用。
  systemDefault,
}

/// TLS 配置。
///
/// 对齐 Android `SSLHelper` + `ConnectionSpec`：
/// - [verifyMode] 控制证书校验策略。
/// - [allowCleartext] 控制是否允许明文 HTTP（对齐 Android `cleartextTrafficPermitted`）。
/// - [allowArbitraryLoads] 控制 iOS ATS（对齐 `NSAllowsArbitraryLoads`）。
final class TlsConfig {
  /// 证书校验策略。
  final TlsVerifyMode verifyMode;

  /// 是否允许明文 HTTP（Android `cleartextTrafficPermitted` / 桌面无限制）。
  ///
  /// 默认 true（对齐 Android `network_security_config.xml` 全局允许）。
  final bool allowCleartext;

  /// 是否允许 iOS ATS 例外（`NSAllowsArbitraryLoads`）。
  ///
  /// 默认 true（对齐 Android 全局允许 cleartext 的跨平台一致性）。
  /// iOS 需在 Info.plist 配置；本字段仅记录意图，实际 ATS 由 Info.plist 控制。
  final bool allowArbitraryLoads;

  const TlsConfig({
    this.verifyMode = TlsVerifyMode.trustAll,
    this.allowCleartext = true,
    this.allowArbitraryLoads = true,
  });

  /// 默认配置（对齐 Android 书源兼容行为）。
  ///
  /// - 信任所有证书（书源自签名兼容）。
  /// - 允许明文 HTTP（Android `cleartextTrafficPermitted=true`）。
  /// - 允许 iOS ATS 例外。
  static const TlsConfig defaultConfig = TlsConfig();

  /// 严格配置（系统默认证书校验，不允许明文）。
  ///
  /// 供需要严格 HTTPS 的场景使用（非书源主链路）。
  static const TlsConfig strict = TlsConfig(
    verifyMode: TlsVerifyMode.systemDefault,
    allowCleartext: false,
    allowArbitraryLoads: false,
  );

  /// 是否信任所有证书。
  bool get trustAllCertificates => verifyMode == TlsVerifyMode.trustAll;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TlsConfig &&
          runtimeType == other.runtimeType &&
          verifyMode == other.verifyMode &&
          allowCleartext == other.allowCleartext &&
          allowArbitraryLoads == other.allowArbitraryLoads;

  @override
  int get hashCode =>
      Object.hash(verifyMode, allowCleartext, allowArbitraryLoads);

  @override
  String toString() =>
      'TlsConfig(verifyMode: $verifyMode, allowCleartext: $allowCleartext, '
      'allowArbitraryLoads: $allowArbitraryLoads)';
}
