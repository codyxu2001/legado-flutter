import 'package:dio/dio.dart';

/// 异常规范化拦截器。
///
/// 对齐 Android `OkHttpExceptionInterceptor.kt`：
/// 原实现把非 `IOException` 的 `Throwable` 包装为 `IOException`，确保
/// OkHttp 调度线程不会抛出未声明的受检异常。
///
/// 在 dio 中，[onError] 接收的已是 [DioException]。本拦截器负责：
/// - 将未知类型错误包装为 [DioException]（unknown 类型），保留原始栈与信息。
/// - 为错误补充请求上下文（uri / method），便于上层定位。
class ExceptionInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final wrapped = err.type == DioExceptionType.unknown
        ? _wrapUnknown(err)
        : _withContext(err);
    handler.next(wrapped);
  }

  DioException _wrapUnknown(DioException err) {
    return DioException(
      requestOptions: err.requestOptions,
      type: DioExceptionType.unknown,
      error: err.error,
      stackTrace: err.stackTrace,
      message: err.message ?? err.error?.toString(),
    );
  }

  DioException _withContext(DioException err) {
    final uri = err.requestOptions.uri;
    final method = err.requestOptions.method;
    final context = '$method $uri';
    final message = err.message == null
        ? context
        : '$context -> ${err.message}';
    return DioException(
      requestOptions: err.requestOptions,
      type: err.type,
      response: err.response,
      error: err.error,
      stackTrace: err.stackTrace,
      message: message,
    );
  }
}
