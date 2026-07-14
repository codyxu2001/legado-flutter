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
import '../../network/dio_client.dart';
import '../../network/interceptors/interceptors.dart';
import '../../network/network_constants.dart';
import '../../network/proxy_config.dart';
import '../../network/tls_config.dart';
import '../../rule_engine/analyze_url.dart';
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
    required this._context,
    this._cookieStore,
    this._proxyConfig,
    this._logger,
    this._maxRetries = 0,
  });

  final JsExtensionContext _context;
  final CookieStore? _cookieStore;
  final ProxyConfig? _proxyConfig;
  final NetworkLogger? _logger;
  final int _maxRetries;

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
    } catch (e) {
      if (e is JsExtensionError) rethrow;
      // 对齐 Android getOrElse { it.stackTraceStr }
      return e.toString();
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
  /// 3. 部分失败不影响其他请求
  Future<List<Map<String, Object?>>> ajaxAll(
    List<String> urlList, [
    bool skipRateLimit = false,
  ]) async {
    // E5 简化：并发度由 Future.wait 控制（对齐 Android threadCount）
    final results = await Future.wait(
      urlList.map(
        (url) => _executeAnalyzeUrl(url, null).catchError((Object e) {
          return <String, Object?>{
            'url': url,
            'body': e.toString(),
            'code': 0,
            'message': 'error',
            'headers': <String, List<String>>{},
          };
        }),
      ),
    );
    return results.toList();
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
    final results = await Future.wait(
      urlList.map(
        (url) => _executeAnalyzeUrl(url, timeoutMs).catchError((Object e) {
          return <String, Object?>{
            'url': url,
            'body': e.toString(),
            'code': 0,
            'message': 'error',
            'headers': <String, List<String>>{},
          };
        }),
      ),
    );
    return results.toList();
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
      return await _executeAnalyzeUrl(urlStr, callTimeoutMs, headerJson);
    } catch (e) {
      if (e is JsExtensionError) rethrow;
      // 对齐 Android getOrElse { StrResponse(url, it.stackTraceStr) }
      return <String, Object?>{
        'url': urlStr,
        'body': e.toString(),
        'code': 0,
        'message': 'error',
        'headers': <String, List<String>>{},
      };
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
    String body,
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
    final body = _coerceNonNullableString(args[1], 'post');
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
    if (_cookieStore == null) {
      throw const JsExtensionError(
        JsExtensionErrorKind.cookieError,
        'CookieStore not available',
        methodName: 'getCookie',
      );
    }
    try {
      if (key != null) {
        return _cookieStore.getKey(tag, key);
      }
      return _cookieStore.getCookie(tag);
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
    int? callTimeoutMs, [
    String? headerJson,
  ]) async {
    final headerMapF = _parseHeaderJson(headerJson);

    final analyzeUrl = AnalyzeUrl(
      urlStr,
      baseUrl: _context.source?.bookSourceUrl ?? '',
      headerMapF: headerMapF,
    );
    final result = analyzeUrl.parse();

    final dio = _createDioForContext(
      callTimeoutMs: callTimeoutMs,
      enableCookieJar: _context.enabledCookieJar,
    );

    try {
      final response = await dio.fetch<void>(
        RequestOptions(
          path: result.url,
          method: result.method.name.toUpperCase(),
          headers: result.headerMap,
          data: result.body ?? result.encodedForm,
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (_) => true,
          receiveTimeout: callTimeoutMs != null
              ? Duration(milliseconds: callTimeoutMs)
              : kDefaultReceiveTimeout,
          sendTimeout: callTimeoutMs != null
              ? Duration(milliseconds: callTimeoutMs)
              : kDefaultSendTimeout,
        ),
      );

      return _responseToStrResponseMap(response);
    } on DioException catch (e) {
      throw _classifyDioException(e, 'ajax/connect');
    } finally {
      dio.close();
    }
  }

  // ---- 内部：直接请求执行（get/post/head） ----

  /// 直接执行 dio 请求（对齐 Android Jsoup.connect）。
  ///
  /// [method] GET / POST / HEAD
  /// [body] POST body（可为 null）
  Future<Map<String, Object?>> _executeDirect(
    String urlStr,
    Map<String, String> headers,
    String? body,
    int timeoutMs,
    String method,
  ) async {
    final requestHeaders = <String, String>{...headers};

    // 对齐 Android：enabledCookieJar 时添加 CookieJar 标记
    // CookieInterceptor 会自动注入 cookie，并移除 CookieJar header
    if (_context.enabledCookieJar) {
      requestHeaders['CookieJar'] = '1';
    }

    final dio = _createDioForContext(
      callTimeoutMs: timeoutMs,
      enableCookieJar: _context.enabledCookieJar,
    );

    try {
      final response = await dio.fetch<void>(
        RequestOptions(
          path: urlStr,
          method: method,
          headers: requestHeaders,
          data: body,
          responseType: ResponseType.plain,
          followRedirects: false,
          validateStatus: (_) => true,
          receiveTimeout: Duration(milliseconds: timeoutMs),
          sendTimeout: Duration(milliseconds: timeoutMs),
        ),
      );

      return _responseToConnectionResponseMap(response);
    } on DioException catch (e) {
      throw _classifyDioException(e, method.toLowerCase());
    } finally {
      dio.close();
    }
  }

  // ---- 内部：Dio 创建 ----

  /// 为当前上下文创建 Dio 实例。
  ///
  /// - 信任所有证书（对齐 SSLHelper.unsafeSSLSocketFactory）
  /// - 代理配置（对齐 HttpHelper.getProxyClient）
  /// - CookieStore（当 enableCookieJar 为 true 时）
  Dio _createDioForContext({int? callTimeoutMs, bool enableCookieJar = false}) {
    return createDio(
      maxRetries: _maxRetries,
      logger: _logger,
      proxyConfig: _proxyConfig,
      tlsConfig: TlsConfig.defaultConfig,
      cookieStore: enableCookieJar ? _cookieStore : null,
    );
  }

  // ---- 内部：响应转换 ----

  /// 将 dio Response 转为 StrResponse-like Map。
  ///
  /// 字段：url / body / code / message / headers
  Map<String, Object?> _responseToStrResponseMap(Response<dynamic> response) {
    return <String, Object?>{
      'url': response.requestOptions.uri.toString(),
      'body': _extractResponseBody(response),
      'code': response.statusCode ?? 0,
      'message': response.statusMessage ?? '',
      'headers': _headersToMap(response.headers),
    };
  }

  /// 将 dio Response 转为 Connection.Response-like Map。
  ///
  /// 字段：body / headers / statusCode / statusMessage / url
  /// 对齐 Android Jsoup `Connection.Response`。
  Map<String, Object?> _responseToConnectionResponseMap(
    Response<dynamic> response,
  ) {
    return <String, Object?>{
      'body': _extractResponseBody(response),
      'headers': _headersToMap(response.headers),
      'statusCode': response.statusCode ?? 0,
      'statusMessage': response.statusMessage ?? '',
      'url': response.requestOptions.uri.toString(),
    };
  }

  /// 从 dio Response 提取 body 字符串。
  ///
  /// 即使设置了 `ResponseType.plain`，部分 dio 配置可能在
  /// Content-Type: application/json 时自动解析为 Map/List。
  /// 此处统一转回 String 以对齐 Android `body()` 行为。
  String _extractResponseBody(Response<dynamic> response) {
    final data = response.data;
    if (data == null) return '';
    if (data is String) return data;
    if (data is Map || data is List) return jsonEncode(data);
    return data.toString();
  }

  /// dio Headers 转为 JS-serializable Map。
  Map<String, List<String>> _headersToMap(Headers headers) {
    final map = <String, List<String>>{};
    headers.map.forEach((key, values) {
      map[key] = values;
    });
    return map;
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
