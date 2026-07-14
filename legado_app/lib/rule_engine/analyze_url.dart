// 书源 URL 规则解析器。
//
// 对应原 Android `model/analyzeRule/AnalyzeUrl.kt`。
//
// 职责：解析书源配置中的 URL 规则字符串，提取：
// - 实际请求 URL
// - HTTP 方法（GET/POST/HEAD）
// - 请求头
// - 请求体（form / json / raw）
// - charset 编码
// - 重试次数
// - webView 标记
// - 其他选项（type/dnsIp/js/bodyJs 等，仅解析不执行）
//
// 范围 v2 限制：
// - 不执行真实网络请求（仅构造请求参数）
// - 不执行 JS（@js/{{...}} 块仅识别，不 eval；由 F1 + ScriptEngine 处理）
// - 不实现 WebView（仅解析 useWebView 标记）
// - 不实现 cookie/proxy/TLS（D3/D4 范围）
//
// 解析结果可供后续 batch（F1 AnalyzeRule / 书源搜索）构造 dio 请求。

import 'dart:convert';

import 'analyzer/rule_preprocessor.dart';
import 'request_method.dart';
import 'url_utils.dart';

typedef AnalyzeUrlJsEvaluator =
    Future<Object?> Function(String script, Object? result);

/// URL 规则中分隔 URL 与选项 JSON 的正则。
///
/// 对应 Kotlin `AnalyzeUrl.paramPattern = Pattern.compile("\\s*,\\s*(?=\\{)")`。
/// 匹配 `,` 后紧跟 `{` 的位置（允许前后空白）。
final RegExp _paramPattern = RegExp(r'\s*,\s*(?=\{)');

/// 页码占位符正则。
///
/// 对应 Kotlin `pagePattern = Pattern.compile("<(.*?)>")`。
final RegExp _pagePattern = RegExp(r'<(.*?)>');

/// JS 块正则。
///
/// 对应 Kotlin `AppPattern.JS_PATTERN`：
/// - `<js>{{js}}</js>` 或 `<js>{js}</js>`
/// - `@js:{js}`
final RegExp _jsPattern = RegExp(r'<js>([\s\S]*?)</js>|@js:([\s\S]*)');

/// URL 选项（对应 Kotlin `AnalyzeUrl.UrlOption`）。
///
/// 从 URL 规则字符串的 JSON 部分解析。
/// 字段名对齐原 Android（GSON 反序列化）。
class UrlOption {
  UrlOption({
    this.method,
    this.charset,
    this.headers,
    this.body,
    this.origin,
    this.retry,
    this.type,
    this.webView,
    this.webJs,
    this.dnsIp,
    this.js,
    this.bodyJs,
    this.serverID,
    this.webViewDelayTime,
  });

  /// HTTP 方法（GET/POST/HEAD）。
  final String? method;

  /// 字符集编码。
  final String? charset;

  /// 请求头。
  final Map<String, String>? headers;

  /// 请求体。
  final Object? body;

  /// 源 URL。
  final String? origin;

  /// 重试次数。
  final int? retry;

  /// 类型（如 hex/base64，用于二进制响应）。
  final String? type;

  /// 是否使用 WebView。
  final Object? webView;

  /// WebView 中执行的 JS。
  final String? webJs;

  /// 自定义 DNS IP。
  final String? dnsIp;

  /// 解析完 URL 参数时执行的 JS。
  final String? js;

  /// 得到响应后执行的 JS（对结果二次处理）。
  final String? bodyJs;

  /// 服务器 ID。
  final int? serverID;

  /// WebView 等待页面加载的延迟时间（毫秒）。
  final int? webViewDelayTime;

  /// 从 JSON Map 构造（对齐 Kotlin GSON 反序列化）。
  factory UrlOption.fromJson(Map<String, Object?> json) {
    return UrlOption(
      method: json['method'] as String?,
      charset: json['charset'] as String?,
      headers: _parseHeaders(json['headers']),
      body: json['body'],
      origin: json['origin'] as String?,
      retry: _parseInt(json['retry']),
      type: json['type'] as String?,
      webView: json['webView'],
      webJs: json['webJs'] as String?,
      dnsIp: json['dnsIp'] as String?,
      js: json['js'] as String?,
      bodyJs: json['bodyJs'] as String?,
      serverID: _parseInt(json['serverID']),
      webViewDelayTime: _parseInt(json['webViewDelayTime']),
    );
  }

  /// 解析 headers 字段（可为 Map 或 JSON 字符串）。
  static Map<String, String>? _parseHeaders(Object? raw) {
    if (raw == null) return null;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v.toString()));
    }
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
        }
      } catch (_) {
        // 非 JSON，尝试 key: value\nkey2: value2 格式
        final result = <String, String>{};
        for (final line in raw.split('\n')) {
          final colon = line.indexOf(':');
          if (colon > 0) {
            result[line.substring(0, colon).trim()] = line
                .substring(colon + 1)
                .trim();
          }
        }
        return result.isEmpty ? null : result;
      }
    }
    return null;
  }

  /// 解析 int（容忍 String/num 输入）。
  static int? _parseInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  /// 判断是否使用 WebView。
  ///
  /// 对应 Kotlin `useWebView()`：接受 Boolean 或非空字符串。
  bool useWebView() {
    if (webView == null) return false;
    if (webView is bool) return webView as bool;
    if (webView is String) {
      final s = webView as String;
      return s.isNotEmpty && s.toLowerCase() != 'false';
    }
    return false;
  }

  Map<String, Object?> toJson() => {
    'method': method,
    'charset': charset,
    'headers': headers,
    'body': body,
    'origin': origin,
    'retry': retry,
    'type': type,
    'webView': webView,
    'webJs': webJs,
    'dnsIp': dnsIp,
    'js': js,
    'bodyJs': bodyJs,
    'serverID': serverID,
    'webViewDelayTime': webViewDelayTime,
  };
}

/// AnalyzeUrl 解析结果。
///
/// 包含解析后的所有请求参数。
/// 不执行真实网络请求，仅作为数据载体供后续 dio 请求构造使用。
class AnalyzeUrlResult {
  AnalyzeUrlResult({
    required this.url,
    required this.urlNoQuery,
    required this.method,
    required this.headerMap,
    this.body,
    this.encodedForm,
    this.encodedQuery,
    this.charset,
    this.retry = 0,
    this.useWebView = false,
    this.webJs,
    this.bodyJs,
    this.dnsIp,
    this.type,
    this.serverID,
    this.webViewDelayTime = 0,
    this.ruleUrl,
    this.baseUrl,
    this.domain,
  });

  /// 最终请求 URL（含 query）。
  final String url;

  /// 去 query 后的 URL。
  final String urlNoQuery;

  /// HTTP 方法。
  final RequestMethod method;

  /// 请求头（有序）。
  final Map<String, String> headerMap;

  /// 请求体（POST 的 JSON/raw body）。
  final String? body;

  /// 编码后的 form body（POST form 模式）。
  final String? encodedForm;

  /// 编码后的 query（GET 模式）。
  final String? encodedQuery;

  /// 字符集编码。
  final String? charset;

  /// 重试次数。
  final int retry;

  /// 是否使用 WebView。
  final bool useWebView;

  /// WebView 中执行的 JS。
  final String? webJs;

  /// 响应后执行的 JS。
  final String? bodyJs;

  /// 自定义 DNS IP。
  final String? dnsIp;

  /// 响应类型（hex/base64 等）。
  final String? type;

  /// 服务器 ID。
  final int? serverID;

  /// WebView 延迟时间（毫秒）。
  final int webViewDelayTime;

  /// 原始规则 URL（JS 替换后）。
  final String? ruleUrl;

  /// 基础 URL。
  final String? baseUrl;

  /// 子域名。
  final String? domain;

  /// 是否为 POST 方法。
  bool get isPost => method == RequestMethod.post;

  /// 是否为 HEAD 方法。
  bool get isHead => method == RequestMethod.head;

  /// Content-Type。
  String? get contentType =>
      headerMap['Content-Type'] ?? headerMap['content-type'];

  /// 请求体是否为 JSON。
  bool get bodyIsJson => body != null && isJson(body!);

  /// 请求体是否为 XML。
  bool get bodyIsXml => body != null && isXml(body!);

  @override
  String toString() =>
      'AnalyzeUrlResult(url: $url, method: $method, '
      'headers: $headerMap, body: $body, charset: $charset, '
      'retry: $retry, useWebView: $useWebView)';
}

/// 书源 URL 规则解析器。
///
/// 对应原 Android `AnalyzeUrl`。
///
/// 用法：
/// ```dart
/// final result = AnalyzeUrl(ruleUrlStr).parse();
/// print(result.url);
/// print(result.method);
/// ```
///
/// 解析流程（对齐 Kotlin `initUrl`）：
/// 1. `analyzeJs` — 异步路径执行 `<js></js>` / `@js:` 块
/// 2. `replaceKeyPageJs` — 异步路径执行 `{{js}}`，并替换 `<page>` 占位
/// 3. `analyzeUrl` — 分割 URL 与选项 JSON，提取 method/header/body 等
/// 4. `analyzeFields` / `analyzeQuery` — 编码 form/query 参数
class AnalyzeUrl {
  AnalyzeUrl(
    this.mUrl, {
    this.key,
    this.page,
    this.baseUrl = '',
    Map<String, String>? headerMapF,
  }) : _headerMapF = headerMapF ?? const {};

  /// 原始 URL 规则字符串。
  final String mUrl;

  /// 搜索关键字（用于 `{{key}}` 替换）。
  final String? key;

  /// 页码（用于 `<page,page,...>` 替换）。
  final int? page;

  /// 基础 URL（书源 URL）。
  final String baseUrl;

  /// 外部传入的请求头。
  final Map<String, String> _headerMapF;

  /// 解析 URL 规则。
  ///
  /// 返回 [AnalyzeUrlResult] 包含所有请求参数。
  /// 不执行真实网络请求、不执行 JS。
  AnalyzeUrlResult parse() {
    if (_containsExecutableJs(mUrl)) {
      throw StateError(
        'AnalyzeUrl contains JavaScript; use parseAsync with a real evaluator',
      );
    }
    // Execute non-JavaScript URL processing synchronously.
    var ruleUrl = _analyzeJs(mUrl);

    // 2. 替换 {{js}} 块和 <page> 占位
    ruleUrl = _replaceKeyPageJs(ruleUrl);

    // 3. 解析 URL 与选项
    return _analyzeUrl(ruleUrl);
  }

  Future<AnalyzeUrlResult> parseAsync({
    required AnalyzeUrlJsEvaluator evaluateJs,
  }) async {
    var ruleUrl = await _analyzeJsAsync(mUrl, evaluateJs);
    ruleUrl = await replaceInlineJsBlocks(ruleUrl, (expression) async {
      return _jsValueToString(await evaluateJs(expression, null));
    });
    final initial = _analyzeUrl(ruleUrl);
    final optionJs = _urlOption(ruleUrl)?.js;
    if (optionJs == null || optionJs.trim().isEmpty) return initial;
    final evaluated = await evaluateJs(optionJs, initial.url);
    return _analyzeUrl(ruleUrl, evaluatedUrl: _jsValueToString(evaluated));
  }

  bool _containsExecutableJs(String value) =>
      _jsPattern.hasMatch(value) ||
      value.contains('{{') ||
      _urlOption(value)?.js != null;

  Future<String> _analyzeJsAsync(
    String ruleUrl,
    AnalyzeUrlJsEvaluator evaluateJs,
  ) async {
    final matches = _jsPattern.allMatches(ruleUrl).toList();
    if (matches.isEmpty) return ruleUrl;
    Object? result = ruleUrl;
    var start = 0;
    for (final match in matches) {
      if (match.start > start) {
        final prefix = ruleUrl.substring(start, match.start).trim();
        if (prefix.isNotEmpty) {
          result = prefix.replaceAll('@result', _jsValueToString(result));
        }
      }
      result = await evaluateJs(match.group(2) ?? match.group(1) ?? '', result);
      start = match.end;
    }
    if (start < ruleUrl.length) {
      final suffix = ruleUrl.substring(start).trim();
      if (suffix.isNotEmpty) {
        result = suffix.replaceAll('@result', _jsValueToString(result));
      }
    }
    return _jsValueToString(result);
  }

  /// 同步路径已预先拒绝 JS，因此这里只处理无 JS 的规则。
  String _analyzeJs(String ruleUrl) {
    return ruleUrl;
  }

  /// 替换 `{{js}}` 块和 `<page>` 占位。
  ///
  /// 同步路径已预先拒绝 `{{js}}`，这里只替换 page 占位。
  String _replaceKeyPageJs(String ruleUrl) {
    var result = ruleUrl;

    // <page,page,...> 替换
    if (page != null) {
      final matcher = _pagePattern.allMatches(result);
      for (final match in matcher.toList().reversed) {
        final pages = match.group(1)!.split(',');
        final replacement = page! < pages.length
            ? pages[page! - 1].trim()
            : pages.last.trim();
        result = result.replaceRange(match.start, match.end, replacement);
      }
    }

    return result;
  }

  /// 解析 URL 与选项 JSON。
  AnalyzeUrlResult _analyzeUrl(String ruleUrl, {String? evaluatedUrl}) {
    // 分割 URL 与选项 JSON
    final urlMatcher = _paramPattern.firstMatch(ruleUrl);
    final urlNoOption = urlMatcher == null
        ? ruleUrl
        : ruleUrl.substring(0, urlMatcher.start);

    // 构造绝对 URL
    var url = getAbsoluteURL(baseUrl, urlNoOption);
    if (evaluatedUrl != null && evaluatedUrl.isNotEmpty) {
      url = getAbsoluteURL(baseUrl, evaluatedUrl);
    }
    var effectiveBaseUrl = baseUrl;
    final newBase = getBaseUrl(url);
    if (newBase != null) {
      effectiveBaseUrl = newBase;
    }

    // 请求头
    final headerMap = <String, String>{};
    if (_headerMapF.isNotEmpty) {
      headerMap.addAll(_headerMapF);
      // proxy 字段特殊处理（D6 仅解析不应用）
      if (_headerMapF.containsKey('proxy')) {
        headerMap.remove('proxy');
      }
    }

    // 默认值
    var method = RequestMethod.get;
    String? body;
    String? charset;
    var retry = 0;
    var useWebView = false;
    String? webJs;
    String? bodyJs;
    String? dnsIp;
    String? type;
    int? serverID;
    var webViewDelayTime = 0;

    // 解析选项 JSON
    if (urlMatcher != null && urlMatcher.end < ruleUrl.length) {
      final urlOptionStr = ruleUrl.substring(urlMatcher.end);
      final urlOption = _parseUrlOption(urlOptionStr);
      if (urlOption != null) {
        method = RequestMethod.fromString(urlOption.method);

        if (urlOption.headers != null) {
          headerMap.addAll(urlOption.headers!);
        }

        final optionBody = urlOption.body;
        body = optionBody is Map || optionBody is List
            ? jsonEncode(optionBody)
            : optionBody?.toString();
        type = urlOption.type;
        charset = urlOption.charset;
        retry = urlOption.retry ?? 0;
        useWebView = urlOption.useWebView();
        webJs = urlOption.webJs;
        bodyJs = urlOption.bodyJs;
        dnsIp = urlOption.dnsIp;
        serverID = urlOption.serverID;
        webViewDelayTime = urlOption.webViewDelayTime ?? 0;
      }
    }

    var urlNoQuery = url;

    String? encodedForm;
    String? encodedQuery;

    // POST body 处理
    if (method == RequestMethod.post && body != null) {
      if (!isJson(body) &&
          !isXml(body) &&
          (headerMap['Content-Type'] == null ||
              headerMap['content-type'] == null)) {
        encodedForm = encodeForm(body, charset);
      }
    } else {
      // GET/HEAD query 处理
      final pos = url.indexOf('?');
      if (pos != -1) {
        final queryStr = url.substring(pos + 1);
        encodedQuery = _encodeQuery(queryStr, charset);
        urlNoQuery = url.substring(0, pos);
        if (encodedQuery != queryStr) {
          url = '${url.substring(0, pos)}?$encodedQuery';
        }
        encodedQuery = null; // 已拼回 url
      }
    }

    final domain = getSubDomain(url);

    return AnalyzeUrlResult(
      url: url,
      urlNoQuery: urlNoQuery,
      method: method,
      headerMap: headerMap,
      body: body,
      encodedForm: encodedForm,
      encodedQuery: encodedQuery,
      charset: charset,
      retry: retry,
      useWebView: useWebView,
      webJs: webJs,
      bodyJs: bodyJs,
      dnsIp: dnsIp,
      type: type,
      serverID: serverID,
      webViewDelayTime: webViewDelayTime,
      ruleUrl: ruleUrl,
      baseUrl: effectiveBaseUrl,
      domain: domain,
    );
  }

  /// 解析 URL 选项 JSON。
  ///
  /// 对应 Kotlin `GSONStrict.fromJsonObject<UrlOption>(urlOptionStr)`。
  UrlOption? _parseUrlOption(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, Object?>) {
        return UrlOption.fromJson(decoded);
      }
    } catch (_) {
      // JSON 解析失败，返回 null
      // 对应 Kotlin `GSONStrict.fromJsonObject` 返回 null
    }
    return null;
  }

  UrlOption? _urlOption(String ruleUrl) {
    final match = _paramPattern.firstMatch(ruleUrl);
    if (match == null || match.end >= ruleUrl.length) return null;
    return _parseUrlOption(ruleUrl.substring(match.end));
  }

  /// 编码 query 字符串。
  String? _encodeQuery(String query, String? charset) {
    if (charset == null || charset.isEmpty) {
      // 无 charset：若已编码则原样返回
      if (encodedQuery(query)) return query;
      return Uri.encodeQueryComponent(query);
    }
    return encodeQuery(query, charset);
  }
}

String _jsValueToString(Object? value) {
  if (value == null) return '';
  if (value is double && value.isFinite && value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toString();
}
