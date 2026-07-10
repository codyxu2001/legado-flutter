import 'package:dio/dio.dart';

import 'cookie/cookie.dart';
import 'interceptors/interceptors.dart';
import 'network_constants.dart';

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
/// proxy/TLS/cleartext（D4）不在本批范围。
Dio createDio({
  String? userAgent,
  int maxRetries = kDefaultMaxRetries,
  NetworkLogger? logger,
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
