import 'package:dio/dio.dart';

/// 默认连接超时。
const Duration kDefaultConnectTimeout = Duration(seconds: 15);

/// 默认发送超时。
const Duration kDefaultSendTimeout = Duration(seconds: 15);

/// 默认接收超时。
const Duration kDefaultReceiveTimeout = Duration(seconds: 60);

/// 默认 User-Agent（对齐 Android AppConfig.getPrefUserAgent）。
const String kDefaultUserAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
    '(KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

/// 默认最大重试次数。
const int kDefaultMaxRetries = 1;

/// 创建预配置的 [Dio] 实例。
///
/// 超时、UA 等默认值对齐 Android 端 OkHttp 配置（HttpHelper.kt）。
/// 重试由 [RetryInterceptor] 处理；后续 batch D2 扩展拦截器链。
Dio createDio({
  String? userAgent,
  int maxRetries = kDefaultMaxRetries,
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
    RetryInterceptor(dio: dio, maxRetries: maxRetries),
  ]);

  return dio;
}

/// 基础重试拦截器。
///
/// 对可重试的网络错误（连接超时、发送超时、接收超时）自动重试。
/// 后续 batch D2 替换为完整拦截器链。
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio, this.maxRetries = kDefaultMaxRetries});

  final Dio dio;
  final int maxRetries;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final retries = err.requestOptions.extra['retryCount'] as int? ?? 0;
    if (retries < maxRetries && _isRetryable(err)) {
      err.requestOptions.extra['retryCount'] = retries + 1;
      dio.fetch<dynamic>(err.requestOptions).then(
        handler.resolve,
        onError: handler.next,
      );
    } else {
      handler.next(err);
    }
  }

  bool _isRetryable(DioException err) {
    return isRetryable(err.type);
  }

  /// Whether the given [DioExceptionType] is retryable.
  static bool isRetryable(DioExceptionType type) {
    return switch (type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => true,
      _ => false,
    };
  }
}
