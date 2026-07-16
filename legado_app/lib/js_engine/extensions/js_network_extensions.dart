// JsNetworkExtensions：E5 实现的网络与 Cookie 方法。
//
// 对应 Android `JsExtensions.kt` 中的：
// - fun ajax(url: Any): String?
// - fun ajax(url: Any, callTimeout: Long?): String?
// - fun ajaxAll(urlList: Array<String>): Array<StrResponse>
// - fun ajaxAll(urlList: Array<String>, skipRateLimit: Boolean): Array<StrResponse>
// - fun ajaxTestAll(urlList: Array<String>, timeout: Int): Array<StrResponse>
// - fun ajaxTestAll(urlList: Array<String>, timeout: Int, skipRateLimit: Boolean): Array<StrResponse>
// - fun connect(urlStr: String): StrResponse
// - fun connect(urlStr: String, header: String?): StrResponse
// - fun connect(urlStr: String, header: String?, callTimeout: Long?): StrResponse
// - fun get(urlStr: String, headers: Map<String, String>): Connection.Response
// - fun get(urlStr: String, headers: Map<String, String>, timeout: Int?): Connection.Response
// - fun head(urlStr: String, headers: Map<String, String>): Connection.Response
// - fun head(urlStr: String, headers: Map<String, String>, timeout: Int?): Connection.Response
// - fun post(urlStr: String, body: String, headers: Map<String, String>): Connection.Response
// - fun post(urlStr: String, body: String, headers: Map<String, String>, timeout: Int?): Connection.Response
// - fun getCookie(tag: String): String
// - fun getCookie(tag: String, key: String?): String
//
// @JavascriptInterface 复核（见 E3 catalog）：
// - ajax / ajaxAll / ajaxTestAll / connect: 无 @JavascriptInterface 注解
//   (Rhino 不要求，所有 public 方法都暴露给 JS)
// - get / head / post: 无 @JavascriptInterface 注解
// - getCookie: 有 @JavascriptInterface 注解
// - cacheFile / downloadFile: 有 @JavascriptInterface 注解（E6 范围）
//
// 网络层复用：
// - ajax / connect: 通过 D6 AnalyzeUrl 解析 URL 规则 + dio 执行
// - get / head / post: 直接 dio 请求（对齐 Android Jsoup.connect）
// - getCookie: 通过 D3 CookieStore
//
// 关键差异（见 known_differences.md）：
// - Android ajax/connect 使用 AnalyzeUrl.getStrResponse() (OkHttp)
// - Flutter 使用 AnalyzeUrl.parse() + dio，行为对齐但不完全相同
// - Android get/head/post 使用 Jsoup.connect()，Flutter 使用 dio
// - Jsoup followRedirects(false)，dio 也设 followRedirects=false
// - 返回值必须是 JS 可序列化类型（Map/List/String/num/bool/null）

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../network/cookie/cookie_store.dart';
import '../../network/network_constants.dart';
import '../../rule_engine/analyze_url.dart';
import '../../rule_engine/concurrent_rate_limiter.dart';
import '../../rule_engine/legacy_charset.dart';
import '../script_engine.dart';
import 'js_extension_context.dart';
import 'js_extension_error.dart';

/// JsExtensions 网络与 Cookie 方法实现（E5）。
///
/// 8 个方法（含重载）：
/// - [ajax]：访问网络返回 body String
/// - [ajaxAll]：并发访问网络
/// - [ajaxTestAll]：并发测试网络
/// - [connect]：返回完整 StrResponse
/// - [get]：GET 请求（对齐 Jsoup）
/// - [head]：HEAD 请求（对齐 Jsoup）
/// - [post]：POST 请求（对齐 Jsoup）
/// - [getCookie]：读取 cookie
///
/// 所有网络方法为异步，通过 [ScriptHostBridge.asyncMethodNames]
/// 声明，引擎在 JS 侧包装为 Promise。
///
/// 上下文绑定：
/// - 构造时传入 [JsExtensionContext]
/// - 不同 AnalyzeRule 实例的 JsNetworkExtensions 互不共享状态
/// - 不使用全局单例保存当前规则上下文
class JsNetworkExtensions implements ScriptHostBridge {
  JsNetworkExtensions({
    required JsExtensionContext context,
    Dio? networkClient,
    this.cookieStore,
    this.evaluateJs,
    int maxConcurrency = 32,
  }) : _context = context,
       _dio = networkClient,
       _maxConcurrency = maxConcurrency < 1 ? 1 : maxConcurrency,
       _rateLimiter = ConcurrentRateLimiter(
         key: context.source?.key ?? context.source?.bookSourceUrl,
         concurrentRate: context.source?.concurrentRate,
       );

  final JsExtensionContext _context;
  final Dio? _dio;
  final CookieStore? cookieStore;
  final AnalyzeUrlJsEvaluator? evaluateJs;
  final int _maxConcurrency;
  final ConcurrentRateLimiter _rateLimiter;
  final Set<CancelToken> _activeCancelTokens = <CancelToken>{};
  String? _cancelReason;

  /// 请求超时默认值（对齐 Android Jsoup 默认 30000ms）。
  static const int _defaultTimeoutMs = 30000;

  @override
  Set<String> get methodNames => const {
    'ajax',
    'ajaxAll',
    'ajaxTestAll',
    'connect',
    'get',
    'head',
    'post',
    'getCookie',
  };

  @override
  Set<String> get asyncMethodNames => const {
    'ajax',
    'ajaxAll',
    'ajaxTestAll',
    'connect',
    'get',
    'head',
    'post',
    'getCookie',
  };

  @override
  void cancelAsyncInvocations(String reason) {
    _cancelReason ??= reason;
    for (final token in _activeCancelTokens.toList()) {
      if (!token.isCancelled) token.cancel(reason);
    }
  }

  /// 同步调用入口（E5 所有方法为异步，此处抛异常）。
  @override
  Object? invokeForJs(String method, List<Object?> args) {
    throw JsExtensionError(
      JsExtensionErrorKind.invalidArguments,
      '$method is async, use invokeForJsAsync',
      methodName: method,
    );
  }

  /// 异步调用入口（供 JS bridge Promise）。
  @override
  Future<Object?> invokeForJsAsync(String method, List<Object?> args) async {
    switch (method) {
      case 'ajax':
        return _invokeAjax(args);
      case 'ajaxAll':
        return _invokeAjaxAll(args);
      case 'ajaxTestAll':
        return _invokeAjaxTestAll(args);
      case 'connect':
        return _invokeConnect(args);
      case 'get':
        return _invokeGet(args);
      case 'head':
        return _invokeHead(args);
      case 'post':
        return _invokePost(args);
      case 'getCookie':
        return _invokeGetCookie(args);
      default:
        throw JsExtensionError(
          JsExtensionErrorKind.unknownMethod,
          'Method "$method" is not registered in E5 network extensions',
          methodName: method,
        );
    }
  }

  // ---- ajax ----

  /// `ajax(url)` / `ajax(url, callTimeout)`
  ///
  /// 对齐 Android `JsExtensions.ajax`：
  /// 1. url 可为 String 或 List（取第一个）
  /// 2. 使用 AnalyzeUrl 解析 URL 规则
  /// 3. 执行请求返回 body String
  /// 4. 失败返回 error.stackTraceStr（对齐 Android getOrElse）
  Future<String?> ajax(Object? url, [int? callTimeoutMs]) async {
    final urlStr = _extractUrl(url);
    if (urlStr.isEmpty) {
      throw const JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'ajax: url is empty',
        methodName: 'ajax',
      );
    }

    try {
      final result = await _executeAnalyzeUrl(urlStr, callTimeoutMs);
      return result['body'] as String?;
    } on JsExtensionError catch (error) {
      if (error.kind == JsExtensionErrorKind.runtimeUnavailable) rethrow;
      return error.toString();
    } catch (error) {
      return _sanitizedFailure(error);
    }
  }

  Future<Object?> _invokeAjax(List<Object?> args) async {
    if (args.isEmpty || args.length > 2) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'ajax expects 1 or 2 args, got ${args.length}',
        methodName: 'ajax',
      );
    }
    final callTimeout = args.length == 2 ? _coerceTimeout(args[1]) : null;
    return ajax(args[0], callTimeout);
  }

  // ---- ajaxAll ----

  /// `ajaxAll(urlList)` / `ajaxAll(urlList, skipRateLimit)`
  ///
  /// 对齐 Android `JsExtensions.ajaxAll`：
  /// 1. 并发执行所有 URL
  /// 2. 返回 StrResponse 数组
  /// 3. 任一请求失败时传播异常并取消同批剩余请求
  Future<List<Map<String, Object?>>> ajaxAll(
    List<String> urlList, [
    bool skipRateLimit = false,
  ]) async {
    final cancellationGroup = _RequestCancellationGroup();
    return _mapConcurrentOrdered(
      urlList,
      (url) => _executeAnalyzeUrl(
        url,
        null,
        skipRateLimit: skipRateLimit,
        cancellationGroup: cancellationGroup,
      ),
      cancelOnError: cancellationGroup,
    );
  }

  Future<Object?> _invokeAjaxAll(List<Object?> args) async {
    if (args.isEmpty || args.length > 2) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'ajaxAll expects 1 or 2 args, got ${args.length}',
        methodName: 'ajaxAll',
      );
    }
    final urlList = _coerceStringList(args[0], 'ajaxAll');
    final skipRateLimit = args.length == 2 ? _coerceBool(args[1]) : false;
    return ajaxAll(urlList, skipRateLimit);
  }

  // ---- ajaxTestAll ----

  /// `ajaxTestAll(urlList, timeout)` / `ajaxTestAll(urlList, timeout, skipRateLimit)`
  ///
  /// 对齐 Android `JsExtensions.ajaxTestAll`：
  /// 1. 并发执行，每个请求使用指定超时
  /// 2. isTest=true（不写入缓存等副作用）
  Future<List<Map<String, Object?>>> ajaxTestAll(
    List<String> urlList,
    int timeoutMs, [
    bool skipRateLimit = false,
  ]) async {
    return _mapConcurrentOrdered(urlList, (url) async {
      try {
        return await _executeAnalyzeUrl(
          url,
          timeoutMs,
          skipRateLimit: skipRateLimit,
        );
      } catch (error) {
        if (_isLifecycleCancellation(error)) rethrow;
        return _errorStrResponse(url, error);
      }
    });
  }

  Future<Object?> _invokeAjaxTestAll(List<Object?> args) async {
    if (args.length < 2 || args.length > 3) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'ajaxTestAll expects 2 or 3 args, got ${args.length}',
        methodName: 'ajaxTestAll',
      );
    }
    final urlList = _coerceStringList(args[0], 'ajaxTestAll');
    final timeout = _coerceTimeout(args[1]);
    if (timeout == null) {
      throw const JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'ajaxTestAll: timeout must not be null',
        methodName: 'ajaxTestAll',
      );
    }
    final skipRateLimit = args.length == 3 ? _coerceBool(args[2]) : false;
    return ajaxTestAll(urlList, timeout, skipRateLimit);
  }

  // ---- connect ----

  /// `connect(urlStr)` / `connect(urlStr, header)` / `connect(urlStr, header, callTimeout)`
  ///
  /// 对齐 Android `JsExtensions.connect`：
  /// 1. 使用 AnalyzeUrl 解析 URL 规则
  /// 2. header 为 JSON 字符串，解析为 headerMap
  /// 3. 返回完整 StrResponse（url/body/code/message/headers）
  Future<Map<String, Object?>> connect(
    String urlStr, [
    String? headerJson,
    int? callTimeoutMs,
  ]) async {
    try {
      return await _executeAnalyzeUrl(
        urlStr,
        callTimeoutMs,
        headerJson: headerJson,
      );
    } on JsExtensionError catch (error) {
      if (error.kind == JsExtensionErrorKind.runtimeUnavailable) rethrow;
      return _errorStrResponse(urlStr, error);
    } catch (error) {
      return _errorStrResponse(urlStr, error);
    }
  }

  Future<Object?> _invokeConnect(List<Object?> args) async {
    if (args.isEmpty || args.length > 3) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'connect expects 1-3 args, got ${args.length}',
        methodName: 'connect',
      );
    }
    final urlStr = _coerceNonNullableString(args[0], 'connect');
    final header = args.length >= 2 ? _coerceNullableString(args[1]) : null;
    final callTimeout = args.length == 3 ? _coerceTimeout(args[2]) : null;
    return connect(urlStr, header, callTimeout);
  }

  // ---- get ----

  /// `get(urlStr, headers)` / `get(urlStr, headers, timeout)`
  ///
  /// 对齐 Android `JsExtensions.get`（Jsoup.connect GET）：
  /// - followRedirects=false
  /// - 信任所有 SSL
  /// - timeout 默认 30000
  /// - enabledCookieJar 时注入 cookie
  Future<Map<String, Object?>> get(
    String urlStr,
    Map<String, String> headers, [
    int? timeoutMs,
  ]) async {
    return _executeDirect(
      urlStr,
      headers,
      null,
      timeoutMs ?? _defaultTimeoutMs,
      'GET',
    );
  }

  Future<Object?> _invokeGet(List<Object?> args) async {
    if (args.length < 2 || args.length > 3) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'get expects 2-3 args, got ${args.length}',
        methodName: 'get',
      );
    }
    final urlStr = _coerceNonNullableString(args[0], 'get');
    final headers = _coerceHeaderMap(args[1], 'get');
    final timeout = args.length == 3 ? _coerceTimeout(args[2]) : null;
    return get(urlStr, headers, timeout);
  }

  // ---- head ----

  /// `head(urlStr, headers)` / `head(urlStr, headers, timeout)`
  ///
  /// 对齐 Android `JsExtensions.head`（Jsoup.connect HEAD）。
  Future<Map<String, Object?>> head(
    String urlStr,
    Map<String, String> headers, [
    int? timeoutMs,
  ]) async {
    return _executeDirect(
      urlStr,
      headers,
      null,
      timeoutMs ?? _defaultTimeoutMs,
      'HEAD',
    );
  }

  Future<Object?> _invokeHead(List<Object?> args) async {
    if (args.length < 2 || args.length > 3) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'head expects 2-3 args, got ${args.length}',
        methodName: 'head',
      );
    }
    final urlStr = _coerceNonNullableString(args[0], 'head');
    final headers = _coerceHeaderMap(args[1], 'head');
    final timeout = args.length == 3 ? _coerceTimeout(args[2]) : null;
    return head(urlStr, headers, timeout);
  }

  // ---- post ----

  /// `post(urlStr, body, headers)` / `post(urlStr, body, headers, timeout)`
  ///
  /// 对齐 Android `JsExtensions.post`（Jsoup.connect POST）。
  Future<Map<String, Object?>> post(
    String urlStr,
    Object? body,
    Map<String, String> headers, [
    int? timeoutMs,
  ]) async {
    return _executeDirect(
      urlStr,
      headers,
      body,
      timeoutMs ?? _defaultTimeoutMs,
      'POST',
    );
  }

  Future<Object?> _invokePost(List<Object?> args) async {
    if (args.length < 3 || args.length > 4) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'post expects 3-4 args, got ${args.length}',
        methodName: 'post',
      );
    }
    final urlStr = _coerceNonNullableString(args[0], 'post');
    final body = args[1];
    final headers = _coerceHeaderMap(args[2], 'post');
    final timeout = args.length == 4 ? _coerceTimeout(args[3]) : null;
    return post(urlStr, body, headers, timeout);
  }

  // ---- getCookie ----

  /// `getCookie(tag)` / `getCookie(tag, key)`
  ///
  /// 对齐 Android `JsExtensions.getCookie`：
  /// - key 为 null：返回 tag 对应 URL 的全部 cookie
  /// - key 非空：返回指定 cookie 值
  Future<String> getCookie(String tag, [String? key]) async {
    final store = cookieStore;
    if (store == null) {
      throw const JsExtensionError(
        JsExtensionErrorKind.cookieError,
        'CookieStore not available',
        methodName: 'getCookie',
      );
    }
    try {
      if (key != null) {
        return store.getKey(tag, key);
      }
      return store.getCookie(tag);
    } catch (e) {
      throw JsExtensionError(
        JsExtensionErrorKind.cookieError,
        'getCookie failed',
        methodName: 'getCookie',
        cause: e,
      );
    }
  }

  Future<Object?> _invokeGetCookie(List<Object?> args) async {
    if (args.isEmpty || args.length > 2) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        'getCookie expects 1-2 args, got ${args.length}',
        methodName: 'getCookie',
      );
    }
    final tag = _coerceNonNullableString(args[0], 'getCookie');
    final key = args.length == 2 ? _coerceNullableString(args[1]) : null;
    return getCookie(tag, key);
  }

  // ---- 内部：AnalyzeUrl 请求执行 ----

  /// 通过 AnalyzeUrl 解析 URL 规则并执行请求。
  ///
  /// 对齐 Android `AnalyzeUrl.getStrResponseAwait`。
  /// 返回 StrResponse-like Map。
  Future<Map<String, Object?>> _executeAnalyzeUrl(
    String urlStr,
    int? callTimeoutMs, {
    String? headerJson,
    bool skipRateLimit = false,
    _RequestCancellationGroup? cancellationGroup,
  }) async {
    final sourceHeaders = _context.source?.headerMap;
    final explicitHeaders = _parseHeaderJson(headerJson);
    final analyzeUrl = AnalyzeUrl(
      urlStr,
      baseUrl: _context.baseUrl ?? _context.source?.bookSourceUrl ?? '',
      headerMapF: explicitHeaders ?? sourceHeaders,
    );
    final result = await analyzeUrl.parseAsync(
      evaluateJs: _evaluateAnalyzeUrlJs,
    );

    Future<Map<String, Object?>> request() async {
      final stopwatch = Stopwatch()..start();
      final dio = _requireDio('ajax/connect');
      final timeout = callTimeoutMs == null
          ? null
          : Duration(milliseconds: callTimeoutMs);
      final headers = <String, Object?>{...result.headerMap};
      final data = result.encodedForm ?? result.body;
      final cancelToken = _newCancelToken('ajax/connect');
      cancellationGroup?.add(cancelToken);
      if (result.encodedForm != null && !_hasContentType(headers)) {
        headers['Content-Type'] = 'application/x-www-form-urlencoded';
      } else if (result.body != null &&
          result.bodyIsJson &&
          !_hasContentType(headers)) {
        headers['Content-Type'] = 'application/json; charset=utf-8';
      }
      try {
        final request = dio.fetch<List<int>>(
          RequestOptions(
            path: result.url,
            method: result.method.name.toUpperCase(),
            headers: headers,
            data: data,
            responseType: ResponseType.bytes,
            followRedirects: true,
            validateStatus: (_) => true,
            connectTimeout: timeout ?? kDefaultConnectTimeout,
            receiveTimeout: timeout ?? kDefaultReceiveTimeout,
            sendTimeout: timeout ?? kDefaultSendTimeout,
            cancelToken: cancelToken,
            extra: <String, Object?>{
              'legadoCookieInject': true,
              'legadoCookiePersist': _context.enabledCookieJar,
              'maxRetries': result.retry,
            },
          ),
        );
        final response = timeout == null
            ? await request
            : await request.timeout(
                timeout,
                onTimeout: () {
                  cancelToken.cancel('ajax/connect call timeout');
                  throw TimeoutException('ajax/connect call timeout', timeout);
                },
              );
        var body = result.type == null
            ? _decodeResponse(response, result.charset)
            : _hexEncode(response.data);
        if (result.type == null &&
            result.bodyJs != null &&
            result.bodyJs!.trim().isNotEmpty) {
          body = _jsValue(await _evaluateAnalyzeUrlJs(result.bodyJs!, body));
        }
        return _responseToStrResponseMap(
          response,
          body,
          callTime: stopwatch.elapsedMilliseconds,
        );
      } on TimeoutException catch (error) {
        throw JsExtensionError(
          JsExtensionErrorKind.timeout,
          'ajax/connect failed (call timeout)',
          methodName: 'ajax/connect',
          cause: error,
        );
      } on DioException catch (error) {
        throw _classifyDioException(error, 'ajax/connect');
      } finally {
        cancellationGroup?.remove(cancelToken);
        _activeCancelTokens.remove(cancelToken);
      }
    }

    return skipRateLimit ? request() : _rateLimiter.withLimit(request);
  }

  // ---- 内部：直接请求执行（get/post/head） ----

  /// 直接执行 dio 请求（对齐 Android Jsoup.connect）。
  ///
  /// [method] GET / POST / HEAD
  /// [body] POST body（可为 null）
  Future<Map<String, Object?>> _executeDirect(
    String urlStr,
    Map<String, String> headers,
    Object? body,
    int timeoutMs,
    String method,
  ) async {
    final requestHeaders = <String, String>{...headers};
    final requestBody = _serializePostBody(body);
    if ((body is Map || body is List) && !_hasContentType(requestHeaders)) {
      requestHeaders['Content-Type'] = 'application/json; charset=utf-8';
    }

    // 对齐 Android：enabledCookieJar 时添加 CookieJar 标记
    // CookieInterceptor 会自动注入 cookie，并移除 CookieJar header
    if (_context.enabledCookieJar) {
      requestHeaders['CookieJar'] = '1';
    }

    final dio = _requireDio(method.toLowerCase());
    final cancelToken = _newCancelToken(method.toLowerCase());

    try {
      final response = await _rateLimiter.withLimit(
        () => dio.fetch<List<int>>(
          RequestOptions(
            path: urlStr,
            method: method,
            headers: requestHeaders,
            data: requestBody,
            responseType: ResponseType.bytes,
            followRedirects: false,
            validateStatus: (status) => status == null || status < 400,
            connectTimeout: Duration(milliseconds: timeoutMs),
            receiveTimeout: Duration(milliseconds: timeoutMs),
            sendTimeout: Duration(milliseconds: timeoutMs),
            cancelToken: cancelToken,
            extra: <String, Object?>{
              'legadoCookieInject': _context.enabledCookieJar,
              'legadoCookiePersist': _context.enabledCookieJar,
            },
          ),
        ),
      );

      return _responseToConnectionResponseMap(
        response,
        method == 'HEAD' ? '' : _decodeResponse(response, null),
      );
    } on DioException catch (error) {
      throw _classifyDioException(error, method.toLowerCase());
    } finally {
      _activeCancelTokens.remove(cancelToken);
    }
  }

  Dio _requireDio(String method) {
    final dio = _dio;
    if (dio != null) return dio;
    throw JsExtensionError(
      JsExtensionErrorKind.missingContext,
      '$method failed (network client unavailable)',
      methodName: method,
    );
  }

  // ---- 内部：响应转换 ----

  /// 将 dio Response 转为 StrResponse-like Map。
  ///
  /// 字段：url / body / code / message / headers
  Map<String, Object?> _responseToStrResponseMap(
    Response<dynamic> response,
    String body, {
    required int callTime,
  }) {
    final code = response.statusCode ?? 0;
    final isSuccessful = code >= 200 && code < 300;
    final raw = <String, Object?>{
      'url': response.realUri.toString(),
      'code': code,
      'message': response.statusMessage ?? '',
      'headers': _headersToMap(response.headers),
      'isSuccessful': isSuccessful,
    };
    return <String, Object?>{
      ...raw,
      'raw': raw,
      'body': body,
      // Android newCallStrResponse(raw, raw.body.text()) uses the body
      // constructor for every HTTP status. errorBody therefore stays null.
      'errorBody': null,
      'callTime': callTime,
    };
  }

  /// 将 dio Response 转为 Connection.Response-like Map。
  ///
  /// 字段：body / headers / statusCode / statusMessage / url
  /// 对齐 Android Jsoup `Connection.Response`。
  Map<String, Object?> _responseToConnectionResponseMap(
    Response<dynamic> response,
    String body,
  ) {
    return <String, Object?>{
      'body': body,
      'headers': _headersToMap(response.headers),
      'statusCode': response.statusCode ?? 0,
      'statusMessage': response.statusMessage ?? '',
      'url': response.realUri.toString(),
    };
  }

  /// From dio Response extract body string.
  ///
  /// 即使设置了 `ResponseType.plain`，部分 dio 配置可能在
  /// Content-Type: application/json 时自动解析为 Map/List。
  /// 此处统一转回 String 以对齐 Android `body()` 行为。
  String _decodeResponse(Response<dynamic> response, String? configured) {
    final data = response.data;
    if (data == null) return '';
    if (data is String) return data;
    final bytes = data is List<int> ? data : utf8.encode(data.toString());
    final charset = configured ?? _responseCharset(response.headers);
    try {
      if (charset != null && charset.trim().isNotEmpty) {
        return decodeLegacyCharset(bytes, charset);
      }
      return decodeLegacyCharset(bytes, detectLegacyCharset(bytes));
    } on FormatException catch (error) {
      throw JsExtensionError(
        JsExtensionErrorKind.conversionError,
        'response charset decoding failed',
        methodName: 'network',
        cause: error,
      );
    }
  }

  String _hexEncode(Object? data) {
    final bytes = data is List<int> ? data : const <int>[];
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  String? _responseCharset(Headers headers) {
    final contentType = headers.value('content-type');
    if (contentType == null) return null;
    return RegExp(
      r'charset\s*=\s*"?([^;\s"]+)',
      caseSensitive: false,
    ).firstMatch(contentType)?.group(1);
  }

  /// dio Headers 转为 JS-serializable Map。
  Map<String, List<String>> _headersToMap(Headers headers) {
    final map = <String, List<String>>{};
    headers.map.forEach((key, values) {
      map[key] = values;
    });
    return map;
  }

  Future<Object?> _evaluateAnalyzeUrlJs(String script, Object? result) {
    final evaluate = evaluateJs;
    if (evaluate == null) {
      throw const JsExtensionError(
        JsExtensionErrorKind.runtimeUnavailable,
        'AnalyzeUrl JavaScript runtime unavailable',
        methodName: 'AnalyzeUrl',
      );
    }
    return evaluate(script, result);
  }

  Future<List<Map<String, Object?>>> _mapConcurrentOrdered(
    List<String> values,
    Future<Map<String, Object?>> Function(String value) action, {
    _RequestCancellationGroup? cancelOnError,
  }) async {
    if (values.isEmpty) return <Map<String, Object?>>[];
    final results = List<Map<String, Object?>?>.filled(values.length, null);
    Object? firstError;
    StackTrace? firstStackTrace;
    var next = 0;
    Future<void> worker() async {
      while (cancelOnError?.isCancelled != true) {
        final index = next++;
        if (index >= values.length) return;
        try {
          results[index] = await action(values[index]);
        } catch (error, stackTrace) {
          firstError ??= error;
          firstStackTrace ??= stackTrace;
          cancelOnError?.cancel('ajaxAll cancelled after a request failed');
          return;
        }
      }
    }

    final workers = values.length < _maxConcurrency
        ? values.length
        : _maxConcurrency;
    await Future.wait(List<Future<void>>.generate(workers, (_) => worker()));
    if (firstError case final error?) {
      Error.throwWithStackTrace(error, firstStackTrace!);
    }
    return results.cast<Map<String, Object?>>();
  }

  Map<String, Object?> _errorStrResponse(String url, Object error) {
    final headers = <String, List<String>>{};
    final raw = <String, Object?>{
      'url': url,
      'code': 200,
      'message': 'OK',
      'headers': headers,
      'isSuccessful': true,
    };
    return <String, Object?>{
      ...raw,
      'raw': raw,
      'body': _sanitizedFailure(error),
      'errorBody': null,
      'callTime': _errorCallTime(error),
    };
  }

  int _errorCallTime(Object error) {
    final cause = error is JsExtensionError ? error.cause : error;
    if (cause is TimeoutException) return -1;
    if (error is JsExtensionError &&
        error.kind == JsExtensionErrorKind.timeout) {
      return -2;
    }
    final description = cause.toString().toLowerCase();
    if (description.contains('failed host lookup') ||
        description.contains('unknown host')) {
      return -3;
    }
    if (description.contains('connection refused')) return -4;
    if (description.contains('connection reset')) return -5;
    if (description.contains('certificate') ||
        description.contains('handshake')) {
      return -6;
    }
    return -7;
  }

  String _sanitizedFailure(Object error) => error is JsExtensionError
      ? error.toString()
      : 'network request failed (${error.runtimeType})';

  String _jsValue(Object? value) => value?.toString() ?? '';

  bool _hasContentType(Map<Object?, Object?> headers) =>
      headers.keys.any((key) => key.toString().toLowerCase() == 'content-type');

  CancelToken _newCancelToken(String method) {
    final reason = _cancelReason;
    if (reason != null) {
      throw JsExtensionError(
        JsExtensionErrorKind.runtimeUnavailable,
        '$method cancelled because its JS invocation ended',
        methodName: method,
      );
    }
    final token = CancelToken();
    _activeCancelTokens.add(token);
    return token;
  }

  bool _isLifecycleCancellation(Object error) {
    if (error is JsExtensionError &&
        error.kind == JsExtensionErrorKind.runtimeUnavailable) {
      return true;
    }
    final cause = error is JsExtensionError ? error.cause : error;
    return cause is DioException &&
        cause.type == DioExceptionType.cancel &&
        _cancelReason != null;
  }

  Object? _serializePostBody(Object? value) {
    if (value == null || value is String) return value;
    if (value is Map || value is List) return jsonEncode(value);
    return value.toString();
  }

  // ---- 内部：参数校验与转换 ----

  String _extractUrl(Object? url) {
    if (url == null) return '';
    if (url is String) return url;
    if (url is List) {
      return url.isEmpty ? '' : url.first.toString();
    }
    return url.toString();
  }

  String _coerceNonNullableString(Object? v, String method) {
    if (v == null) {
      throw JsExtensionError(
        JsExtensionErrorKind.invalidArguments,
        '$method: argument must not be null',
        methodName: method,
      );
    }
    if (v is String) return v;
    return v.toString();
  }

  String? _coerceNullableString(Object? v) {
    if (v == null) return null;
    if (v is String) return v;
    return v.toString();
  }

  int? _coerceTimeout(Object? v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  bool _coerceBool(Object? v) {
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    return false;
  }

  List<String> _coerceStringList(Object? v, String method) {
    if (v is List) {
      return v.map((e) => e?.toString() ?? '').toList();
    }
    if (v is String) {
      // 对齐 Android Array<String> 参数：JSON 数组或单 URL
      try {
        final decoded = jsonDecode(v);
        if (decoded is List) {
          return decoded.map((e) => e?.toString() ?? '').toList();
        }
      } catch (_) {}
      return [v];
    }
    throw JsExtensionError(
      JsExtensionErrorKind.invalidArguments,
      '$method: expected Array<String>',
      methodName: method,
    );
  }

  Map<String, String> _coerceHeaderMap(Object? v, String method) {
    if (v == null) return <String, String>{};
    if (v is Map) {
      return v.map((k, val) => MapEntry(k.toString(), val.toString()));
    }
    if (v is String) {
      // JSON 字符串解析
      try {
        final decoded = jsonDecode(v);
        if (decoded is Map) {
          return decoded.map(
            (k, val) => MapEntry(k.toString(), val.toString()),
          );
        }
      } catch (_) {}
      // key: value\nkey2: value2 格式
      final result = <String, String>{};
      for (final line in v.split('\n')) {
        final colon = line.indexOf(':');
        if (colon > 0) {
          result[line.substring(0, colon).trim()] = line
              .substring(colon + 1)
              .trim();
        }
      }
      return result;
    }
    throw JsExtensionError(
      JsExtensionErrorKind.invalidArguments,
      '$method: headers must be Map or JSON string',
      methodName: method,
    );
  }

  Map<String, String>? _parseHeaderJson(String? headerJson) {
    if (headerJson == null || headerJson.isEmpty) return null;
    try {
      final decoded = jsonDecode(headerJson);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return null;
  }

  // ---- 内部：异常分类 ----

  JsExtensionError _classifyDioException(DioException e, String method) {
    // 错误消息不暴露 Cookie/密码/Authorization/正文
    if (e.type == DioExceptionType.cancel && _cancelReason != null) {
      return JsExtensionError(
        JsExtensionErrorKind.runtimeUnavailable,
        '$method cancelled because its JS invocation ended',
        methodName: method,
        cause: e,
      );
    }
    final kind = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => JsExtensionErrorKind.timeout,
      DioExceptionType.connectionError => JsExtensionErrorKind.networkError,
      DioExceptionType.badResponse => JsExtensionErrorKind.httpError,
      _ => JsExtensionErrorKind.networkError,
    };
    return JsExtensionError(
      kind,
      '$method failed (${e.type.name})',
      methodName: method,
      cause: e,
    );
  }
}

final class _RequestCancellationGroup {
  final Set<CancelToken> _tokens = <CancelToken>{};
  String? _reason;

  bool get isCancelled => _reason != null;

  void add(CancelToken token) {
    final reason = _reason;
    if (reason != null) {
      token.cancel(reason);
      return;
    }
    _tokens.add(token);
  }

  void remove(CancelToken token) => _tokens.remove(token);

  void cancel(String reason) {
    _reason ??= reason;
    for (final token in _tokens.toList()) {
      if (!token.isCancelled) token.cancel(reason);
    }
    _tokens.clear();
  }
}
