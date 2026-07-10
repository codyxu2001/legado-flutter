// D4: proxy 配置模型。
//
// 对齐 Android `HttpHelper.getProxyClient` 的代理字符串格式：
//   (http|socks4|socks5)://(host):(port)(@user@pass)?
//
// dio 的 HttpClientAdapter 通过 io.HttpClient 配置代理，
// 统一用 [ProxyType] 区分 http / socks。

/// 代理类型。
enum ProxyType {
  /// HTTP 代理（含 HTTPS CONNECT）。
  http,

  /// SOCKS 代理（SOCKS4 / SOCKS5 统一为 socks；dio 经 io.HttpClient 支持）。
  socks;

  /// 从字符串解析代理类型。
  ///
  /// 接受 `http` / `socks4` / `socks5`（对齐 Android 正则分组）。
  /// `socks4` / `socks5` 统一归为 [ProxyType.socks]。
  static ProxyType fromScheme(String scheme) {
    switch (scheme.toLowerCase()) {
      case 'http':
        return ProxyType.http;
      case 'socks4':
      case 'socks5':
      case 'socks':
        return ProxyType.socks;
      default:
        throw ArgumentError.value(
          scheme,
          'scheme',
          'Unsupported proxy scheme (expected http/socks4/socks5)',
        );
    }
  }
}

/// 代理配置。
///
/// 对齐 Android `HttpHelper.getProxyClient`：
/// - 解析 `(http|socks4|socks5)://(host):(port)(@user@pass)?`。
/// - 用户名/密码可选；空字符串表示无认证。
/// - dio 通过 `io.HttpAdapter` 的 `findProxyFromEnvironment` 或
///   `io.HttpClient.setProxy` 应用。
final class ProxyConfig {
  /// 代理类型。
  final ProxyType type;

  /// 代理主机。
  final String host;

  /// 代理端口。
  final int port;

  /// 代理认证用户名（空字符串表示无认证）。
  final String username;

  /// 代理认证密码（空字符串表示无认证）。
  final String password;

  const ProxyConfig({
    required this.type,
    required this.host,
    required this.port,
    this.username = '',
    this.password = '',
  });

  /// 是否需要代理认证。
  bool get hasAuth => username.isNotEmpty && password.isNotEmpty;

  /// PROXY 连接字符串（用于 io.HttpClient.findProxy / PAC）。
  ///
  /// 格式：`PROXY host:port; DIRECT`（io.HttpClient 标准格式）。
  String get proxyString => 'PROXY $host:$port; DIRECT';

  /// 代理 URL（含 scheme 与可选认证信息）。
  ///
  /// 格式：`<scheme>://[user:pass@]host:port`。
  String get url {
    final scheme = switch (type) {
      ProxyType.http => 'http',
      ProxyType.socks => 'socks5',
    };
    if (hasAuth) {
      return '$scheme://$username:$password@$host:$port';
    }
    return '$scheme://$host:$port';
  }

  /// 从 Android 风格代理字符串解析。
  ///
  /// 格式：`(http|socks4|socks5)://(host):(port)(@user@pass)?`
  ///
  /// 返回 null 表示字符串为空或格式不匹配（对齐 Android `getProxyClient`
  /// 在 proxy 为空时返回默认 client 的行为）。
  ///
  /// 示例：
  /// - `http://127.0.0.1:8080`
  /// - `socks5://127.0.0.1:1080@user@pass`
  static ProxyConfig? tryParse(String? proxy) {
    if (proxy == null || proxy.trim().isEmpty) {
      return null;
    }
    // 对齐 Android 正则：`(http|socks4|socks5)://(.*):(\d{2,5})(@.*@.*)?`
    final regex = RegExp(r'^(http|socks4|socks5)://(.+):(\d{2,5})(@.+@.+)?$');
    final match = regex.firstMatch(proxy.trim());
    if (match == null) {
      return null;
    }
    final scheme = match.group(1)!;
    final host = match.group(2)!;
    final port = int.parse(match.group(3)!);
    final authPart = match.group(4);

    var username = '';
    var password = '';
    if (authPart != null && authPart.isNotEmpty) {
      // 对齐 Android：`@user@pass` → split('@') 取 [1] 和 [2]。
      final parts = authPart.split('@');
      if (parts.length >= 3) {
        username = parts[1];
        password = parts[2];
      }
    }

    return ProxyConfig(
      type: ProxyType.fromScheme(scheme),
      host: host,
      port: port,
      username: username,
      password: password,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProxyConfig &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          host == other.host &&
          port == other.port &&
          username == other.username &&
          password == other.password;

  @override
  int get hashCode => Object.hash(type, host, port, username, password);

  @override
  String toString() =>
      'ProxyConfig(type: $type, host: $host, port: $port, '
      'hasAuth: $hasAuth)';
}
