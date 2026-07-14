import 'package:dio/dio.dart';

/// 网络日志输出函数类型。
typedef NetworkLogger = void Function(String message);

/// 默认日志输出：使用 `print`（可通过构造参数注入自定义实现）。
void _defaultLogger(String message) {
  // ignore: avoid_print
  print(message);
}

/// 网络日志拦截器。
///
/// 对齐 Android `OkhttpUncaughtExceptionHandler` 的日志职责（记录 OkHttp
/// 调度线程异常）并扩展为请求/响应/错误全链路日志：
/// - 请求：`--> METHOD URI`
/// - 响应：`<-- statusCode METHOD URI (elapsedMs)`
/// - 错误：`<-- ERROR METHOD URI: message`
///
/// 默认不记录请求/响应 body，避免日志过大；可通过 [logBody] 开启。
/// 日志输出函数可注入，便于测试与接入 AppLog（对齐 Android `AppLog.put`）。
///
/// 命名为 [NetworkLogInterceptor] 以避免与 dio 内置 `LogInterceptor` 冲突。
class NetworkLogInterceptor extends Interceptor {
  NetworkLogInterceptor({
    NetworkLogger? logger,
    this.logBody = false,
    this.enabled = true,
  }) : logger = logger ?? _defaultLogger;

  final NetworkLogger logger;
  final bool logBody;
  final bool enabled;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['_logStartMs'] = DateTime.now().millisecondsSinceEpoch;
    if (enabled) {
      final uri = _safeUri(options.uri);
      final method = options.method;
      logger('--> $method $uri');
      if (logBody && options.data != null) {
        logger('--> body: ${_safeBody(options.data)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (enabled) {
      final options = response.requestOptions;
      final uri = _safeUri(options.uri);
      final method = options.method;
      final statusCode = response.statusCode ?? 0;
      final elapsed = _elapsedMs(options);
      logger('<-- $statusCode $method $uri (${elapsed}ms)');
      if (logBody && response.data != null) {
        logger('<-- body: ${_safeBody(response.data)}');
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (enabled) {
      final options = err.requestOptions;
      final uri = _safeUri(options.uri);
      final method = options.method;
      final elapsed = _elapsedMs(options);
      logger('<-- ERROR $method $uri (${elapsed}ms): ${err.type.name}');
    }
    handler.next(err);
  }

  int _elapsedMs(RequestOptions options) {
    final start = options.extra['_logStartMs'] as int?;
    if (start == null) {
      return 0;
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    return now - start;
  }

  Uri _safeUri(Uri uri) {
    final safeQuery = <String, dynamic>{};
    uri.queryParametersAll.forEach((key, values) {
      safeQuery[key] = _isSensitiveName(key) ? const ['<redacted>'] : values;
    });
    return uri.replace(
      userInfo: uri.userInfo.isEmpty ? null : '<redacted>',
      queryParameters: safeQuery.isEmpty ? null : safeQuery,
    );
  }

  Object _safeBody(Object? body) {
    if (body == null) return '<empty>';
    if (body is Map) {
      return body.map(
        (key, value) => MapEntry(
          key,
          _isSensitiveName(key.toString()) ? '<redacted>' : value,
        ),
      );
    }
    if (body is List<int>) return '<${body.length} bytes>';
    return '<redacted ${body.toString().length} chars>';
  }

  bool _isSensitiveName(String name) {
    final normalized = name.toLowerCase().replaceAll(RegExp(r'[-_]'), '');
    return normalized.contains('authorization') ||
        normalized.contains('cookie') ||
        normalized.contains('password') ||
        normalized.contains('passwd') ||
        normalized == 'pwd' ||
        normalized.contains('token') ||
        normalized.contains('secret') ||
        normalized.contains('apikey') ||
        normalized.contains('credential');
  }
}
