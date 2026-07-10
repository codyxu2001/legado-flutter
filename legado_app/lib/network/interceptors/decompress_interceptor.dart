import 'package:dio/dio.dart';

/// 透明解压拦截器。
///
/// 对齐 Android `DecompressInterceptor.kt`：
/// - 请求阶段：若请求未声明 `Accept-Encoding` 且非 `Range` 请求，
///   自动添加 `Accept-Encoding: gzip, deflate`，让服务器返回压缩内容。
/// - 响应阶段：若本次为透明解压，移除响应中的 `Content-Encoding` 与
///   `Content-Length` 头，避免上层误判未解压。
///
/// 实际字节解压由底层 `dart:io` HttpClient（`autoUncompress = true`）完成，
/// 这与 OkHttp 依赖 `GZIPInputStream`/`InflaterInputStream` 的能力等价。
/// 五平台均启用 `autoUncompress`（不启用 web，见 A1）。
class DecompressInterceptor extends Interceptor {
  /// 请求 extra 中标记是否为透明解压的 key。
  static const String _transparentKey = '_decompressTransparent';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final keys = options.headers.keys.map((k) => k.toLowerCase()).toSet();
    final hasAcceptEncoding = keys.contains('accept-encoding');
    final hasRange = keys.contains('range');

    if (!hasAcceptEncoding && !hasRange) {
      options.headers['Accept-Encoding'] = 'gzip, deflate';
      options.extra[_transparentKey] = true;
    } else {
      options.extra[_transparentKey] = false;
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final transparent = response.requestOptions.extra[_transparentKey] == true;
    if (transparent) {
      // dio Headers 大小写不敏感，removeAll 移除整个 header。
      response.headers.removeAll('Content-Encoding');
      response.headers.removeAll('Content-Length');
    }
    handler.next(response);
  }
}
