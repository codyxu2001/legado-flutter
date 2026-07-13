// JsURL：对应 Android `utils/JsURL.kt`。
//
// Android `JsExtensions.toURL(url, baseUrl)` 返回 `JsURL` 对象，包含
// host / origin / pathname / searchParams 四个字段。JS 可通过 `result.host`
// 等属性访问。
//
// E4 实现：
// - URL 绝对化复用 D6 的 `getAbsoluteURL`（rule_engine/url_utils.dart）
// - 用 Dart `Uri` 解析绝对 URL 后提取 host/origin/pathname/searchParams
// - searchParams 为 null 当 query 为空（与 Android 一致）
// - 不执行网络请求，纯字符串解析
//
// E4-fix：统一使用 D6 URL 工具，避免维护第二套相对 URL 合并规则。
// 详见 known_differences.md D105（已修复/缩小差异）。
//
// 差异（剩余）：
// - Android JsURL 不暴露 href / protocol / port 单独字段；E4 也不暴露
// - Android 使用 `java.net.URL`，E4 使用 Dart `Uri`
//   - java.net.URL 对相对路径抛 MalformedURLException；Dart Uri.parse 不抛
//   - 两端对非法 URL 的处理可能不同，差异记录在 known_differences.md

import 'dart:convert';

import '../../rule_engine/url_utils.dart';

/// 对应 Android `JsURL`，由 `toURL` 返回。
///
/// 字段：
/// - [host]：URL 的 host
/// - [origin]：`scheme://host[:port]`
/// - [pathname]：URL 的 path（含前导 `/`）
/// - [searchParams]：query 参数 map（query 为空时为 null）
class JsUrl {
  /// 从 URL 字符串构造，可选 baseUrl 用于解析相对 URL。
  ///
  /// 对应 Android `JsURL(url, baseUrl)`。
  ///
  /// E4-fix：URL 绝对化复用 D6 `getAbsoluteURL(baseUrl, url)`，
  /// 与 AnalyzeUrl / BookList 等使用同一套 URL 解析规则。
  ///
  /// 抛 [FormatException] 当 baseUrl 非法导致无法解析时。
  factory JsUrl(String url, [String? baseUrl]) {
    // E4-fix：优先使用 D6 的 getAbsoluteURL 统一 URL 解析
    final absoluteUrl = getAbsoluteURL(baseUrl, url);
    final resolved = Uri.parse(absoluteUrl);

    final host = resolved.host;
    final origin = _buildOrigin(resolved);
    final pathname = resolved.path;

    Map<String, String>? searchParams;
    final query = resolved.query;
    if (query.isNotEmpty) {
      final map = <String, String>{};
      // 对齐 Android：query.split("&")，每段 split("=", limit = 2)
      for (final part in query.split('&')) {
        final eq = part.indexOf('=');
        String k;
        String v;
        if (eq == -1) {
          k = part;
          v = '';
        } else {
          k = part.substring(0, eq);
          v = part.substring(eq + 1);
        }
        // Android：仅当 x.size == 2（即有 =）才放入 map
        if (eq != -1) {
          map[Uri.decodeQueryComponent(k)] = Uri.decodeQueryComponent(v);
        }
      }
      searchParams = map;
    }

    return JsUrl._(
      host: host,
      origin: origin,
      pathname: pathname,
      searchParams: searchParams,
    );
  }

  const JsUrl._({
    required this.host,
    required this.origin,
    required this.pathname,
    required this.searchParams,
  });

  final String host;
  final String origin;
  final String pathname;
  final Map<String, String>? searchParams;

  /// 序列化为 map（供 JS bridge 转换为 JS 对象）。
  ///
  /// 不包含 query 原文，只包含 searchParams。
  Map<String, Object?> toMap() => <String, Object?>{
    'host': host,
    'origin': origin,
    'pathname': pathname,
    'searchParams': searchParams,
  };

  @override
  String toString() => jsonEncode(toMap());

  static String _buildOrigin(Uri uri) {
    // 对齐 Android JsURL：port > 0 时才附加端口
    // Dart Uri 对 https:// 默认端口 443 会返回 port=443
    // 需排除 scheme 默认端口（http=80, https=443）
    final isDefaultPort =
        (uri.scheme == 'http' && uri.port == 80) ||
        (uri.scheme == 'https' && uri.port == 443);
    if (uri.port > 0 && !isDefaultPort) {
      return '${uri.scheme}://${uri.host}:${uri.port}';
    }
    return '${uri.scheme}://${uri.host}';
  }
}
