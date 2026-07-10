import 'package:dio/dio.dart';

import '../network_constants.dart';

/// 默认 header 注入拦截器。
///
/// 对齐 Android `HttpHelper.kt` 中的 UA/Header 拦截器：
/// - 若请求未带 `User-Agent`，使用默认 UA；
///   若值为字符串 `"null"`，则移除该头（对齐 Android `UA_NAME == "null"` 分支）。
/// - 补充 `Keep-Alive` / `Connection` / `Cache-Control`（仅当请求未自定义时）。
///
/// 默认 UA 与基础头由 [createDio] 的 [BaseOptions] 提供，本拦截器负责
/// 请求级别的动态覆盖与边界处理。
class HeaderInterceptor extends Interceptor {
  HeaderInterceptor({this.userAgent = kDefaultUserAgent});

  /// 默认 User-Agent。
  final String userAgent;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final ua = options.headers['User-Agent'] ?? options.headers['user-agent'];
    if (ua == null) {
      options.headers['User-Agent'] = userAgent;
    } else if (ua == 'null') {
      options.headers.remove('User-Agent');
      options.headers.remove('user-agent');
    }

    options.headers.putIfAbsent('Keep-Alive', () => '300');
    options.headers.putIfAbsent('Connection', () => 'Keep-Alive');
    options.headers.putIfAbsent('Cache-Control', () => 'no-cache');

    handler.next(options);
  }
}
