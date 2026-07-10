import 'dart:io' show HttpClient, HttpClientBasicCredentials;

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import 'cookie/cookie.dart';
import 'interceptors/interceptors.dart';
import 'network_constants.dart';
import 'proxy_config.dart';
import 'tls_config.dart';

/// 创建预配置的 [Dio] 实例。
///
/// 超时、UA 等默认值对齐 Android 端 OkHttp 配置（HttpHelper.kt）。
/// 拦截器链顺序（对齐 HttpHelper.kt 的 addInterceptor 顺序）：
/// 1. [NetworkLogInterceptor] — 全链路日志（最外层）
/// 2. [ExceptionInterceptor]  — 异常规范化（对齐 OkHttpExceptionInterceptor）
/// 3. [RetryInterceptor]      — 可重试网络错误重试
/// 4. [HeaderInterceptor]     — 默认 UA / Keep-Alive / Cache-Control
/// 5. [DecompressInterceptor] — 透明 gzip/deflate（对齐 DecompressInterceptor）
/// 6. [CookieInterceptor]     — cookie 持久化注入/保存（D3，仅当 [cookieStore] 非空）
///
/// D4：proxy / TLS / cleartext / ATS 配置。
/// - [proxyConfig]：代理配置（对齐 Android `getProxyClient`）。
/// - [tlsConfig]：TLS 配置（对齐 Android `SSLHelper`）。
/// - 信任所有证书（书源兼容，对齐 `unsafeSSLSocketFactory`）。
/// - 代理通过 `io.HttpClient` 注入（对齐 `Proxy(Proxy.Type.HTTP/SOCKS, ...)`）。
///
/// D3：cookie 持久化（[CookieInterceptor]，仅当 [cookieStore] 非空）。
Dio createDio({
  String? userAgent,
  int maxRetries = kDefaultMaxRetries,
  NetworkLogger? logger,
  ProxyConfig? proxyConfig,
  TlsConfig tlsConfig = TlsConfig.defaultConfig,
  CookieStore? cookieStore,
}) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: kDefaultConnectTimeout,
      sendTimeout: kDefaultSendTimeout,
      receiveTimeout: kDefaultReceiveTimeout,
      headers: {
        'User-Agent': userAgent ?? kDefaultUserAgent,
        'Keep-Alive': '300',
        'Connection': 'Keep-Alive',
        'Cache-Control': 'no-cache',
      },
      followRedirects: true,
      maxRedirects: 5,
    ),
  );

  // D4: 配置 IOHttpClientAdapter，注入 proxy + TLS。
  dio.httpClientAdapter = _createAdapter(
    proxyConfig: proxyConfig,
    tlsConfig: tlsConfig,
  );

  dio.interceptors.addAll([
    NetworkLogInterceptor(logger: logger),
    ExceptionInterceptor(),
    RetryInterceptor(dio: dio, maxRetries: maxRetries),
    HeaderInterceptor(userAgent: userAgent ?? kDefaultUserAgent),
    DecompressInterceptor(),
  ]);

  if (cookieStore != null) {
    dio.interceptors.add(CookieInterceptor(cookieStore));
  }

  return dio;
}

/// 创建配置了 proxy + TLS 的 [IOHttpClientAdapter]。
///
/// 对齐 Android `SSLHelper.unsafeSSLSocketFactory`（信任所有证书）+
/// `HttpHelper.getProxyClient`（proxy 注入）。
IOHttpClientAdapter _createAdapter({
  ProxyConfig? proxyConfig,
  required TlsConfig tlsConfig,
}) {
  return IOHttpClientAdapter(
    createHttpClient: () {
      final client = HttpClient();

      // D4: TLS — 信任所有证书（对齐 SSLHelper.unsafeTrustManager）。
      // 书源常用自签名证书，Android 端默认信任所有以保证书源可用。
      if (tlsConfig.trustAllCertificates) {
        client.badCertificateCallback = (_, _, _) => true;
      }

      // D4: proxy — 注入代理配置（对齐 HttpHelper.getProxyClient）。
      if (proxyConfig != null) {
        _applyProxy(client, proxyConfig);
      }

      return client;
    },
  );
}

/// 将 [ProxyConfig] 应用到 [HttpClient]。
///
/// 对齐 Android `HttpHelper.getProxyClient`：
/// - HTTP 代理：`Proxy(Proxy.Type.HTTP, InetSocketAddress(host, port))`。
/// - SOCKS 代理：`Proxy(Proxy.Type.SOCKS, InetSocketAddress(host, port))`。
/// - 代理认证：`Proxy-Authorization` header（对齐 `Credentials.basic`）。
///
/// Dart 的 `HttpClient` 通过 `findProxy` + PAC 字符串配置代理。
/// 认证通过 `authenticateProxy` 回调注入，回调内调用 `addProxyCredentials`
/// 注册 `HttpClientBasicCredentials`，否则 407 重试仍无凭据。
void _applyProxy(HttpClient client, ProxyConfig proxy) {
  // io.HttpClient 使用 findProxy + PAC 格式字符串。
  // 对齐 io.HttpClient 的 PROXY 指令格式。
  client.findProxy = (uri) => proxy.proxyString;

  // 代理认证（对齐 Android proxyAuthenticator + Credentials.basic）。
  if (proxy.hasAuth) {
    client.authenticateProxy = (host, port, scheme, realm) {
      client.addProxyCredentials(
        host,
        port,
        realm ?? '',
        HttpClientBasicCredentials(proxy.username, proxy.password),
      );
      return Future.value(true);
    };
  }
}
