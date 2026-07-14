import 'package:dio/dio.dart';

import '../network_constants.dart';

/// 基础重试拦截器。
///
/// 对可重试的网络错误（连接超时、发送超时、接收超时、连接错误）自动重试。
/// 对齐 Android `okHttpClient.retryOnConnectionFailure(true)` 行为。
class RetryInterceptor extends Interceptor {
  RetryInterceptor({required this.dio, this.maxRetries = kDefaultMaxRetries});

  final Dio dio;
  final int maxRetries;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final retries = err.requestOptions.extra['retryCount'] as int? ?? 0;
    final requestLimit =
        err.requestOptions.extra['maxRetries'] as int? ?? maxRetries;
    if (retries < requestLimit && _isRetryable(err)) {
      err.requestOptions.extra['retryCount'] = retries + 1;
      dio
          .fetch<dynamic>(err.requestOptions)
          .then(
            handler.resolve,
            onError: (Object e, StackTrace s) {
              if (e is DioException) {
                handler.next(e);
              } else {
                handler.next(
                  DioException(
                    requestOptions: err.requestOptions,
                    type: DioExceptionType.unknown,
                    error: e,
                    stackTrace: s,
                  ),
                );
              }
            },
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
