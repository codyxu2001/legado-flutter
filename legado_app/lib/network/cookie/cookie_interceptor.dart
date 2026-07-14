import 'package:dio/dio.dart';

import 'cookie_store.dart';

/// dio cookie 拦截器，对齐 Android `CookieManager`。
///
/// - 请求阶段：注入 `Cookie` 头（合并二级域名持久/会话 cookie 与请求已有 Cookie）。
/// - 响应阶段：解析 `Set-Cookie`，区分持久（含 Expires/Max-Age）与会话 cookie，
///   分别写入 [CookieStore]。
///
/// cookie 失败不阻塞请求/响应（对齐 Android `runCatching`）。
class CookieInterceptor extends Interceptor {
  CookieInterceptor(this.cookieStore);

  final CookieStore cookieStore;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final inject = options.extra['legadoCookieInject'] as bool? ?? true;
      if (!inject) {
        options.headers.remove('CookieJar');
        handler.next(options);
        return;
      }
      options.headers.remove('CookieJar');
      final url = options.uri.toString();
      final stored = await cookieStore.getCookie(url);
      final existing =
          options.headers['Cookie'] as String? ??
          options.headers['cookie'] as String?;
      final merged = CookieStore.mergeCookies(existing, stored);
      if (merged.isNotEmpty) {
        options.headers['Cookie'] = merged;
      }
    } catch (_) {
      // cookie 失败不阻塞请求
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    try {
      final persist =
          response.requestOptions.extra['legadoCookiePersist'] as bool? ?? true;
      if (persist) await _saveCookiesFromResponse(response);
    } catch (_) {
      // 忽略 cookie 保存失败
    }
    handler.next(response);
  }

  /// 从响应头 `Set-Cookie` 解析并存储 cookie。
  ///
  /// 对齐 Android `CookieManager.saveCookiesFromHeaders`：
  /// 含 `Expires`/`Max-Age` 视为持久，否则为会话。
  Future<void> _saveCookiesFromResponse(Response<dynamic> response) async {
    final setCookies = response.headers.map['set-cookie'];
    if (setCookies == null || setCookies.isEmpty) return;

    final url = response.requestOptions.uri.toString();
    final persistentMap = <String, String>{};
    final sessionMap = <String, String>{};

    for (final raw in setCookies) {
      final parsed = _parseSetCookie(raw);
      if (parsed == null) continue;
      if (parsed.persistent) {
        persistentMap[parsed.name] = parsed.value;
      } else {
        sessionMap[parsed.name] = parsed.value;
      }
    }

    if (sessionMap.isNotEmpty) {
      final sessionStr = CookieStore.mapToCookie(sessionMap) ?? '';
      final existing = cookieStore.getSessionCookie(url) ?? '';
      cookieStore.updateSessionCookie(
        url,
        CookieStore.mergeCookies(existing, sessionStr),
      );
    }
    if (persistentMap.isNotEmpty) {
      final persistentStr = CookieStore.mapToCookie(persistentMap) ?? '';
      await cookieStore.replaceCookie(url, persistentStr);
    }
  }

  /// 解析单个 `Set-Cookie` 头，返回 name/value 与是否持久。
  _ParsedCookie? _parseSetCookie(String raw) {
    if (raw.trim().isEmpty) return null;
    final segments = raw.split(';');
    if (segments.isEmpty) return null;
    final first = segments.first;
    final eq = first.indexOf('=');
    if (eq <= 0) return null;
    final name = first.substring(0, eq).trim();
    final value = first.substring(eq + 1).trim();
    if (name.isEmpty) return null;

    var persistent = false;
    for (var i = 1; i < segments.length; i++) {
      final seg = segments[i].trim().toLowerCase();
      if (seg.startsWith('expires=') || seg.startsWith('max-age=')) {
        persistent = true;
        break;
      }
    }
    return _ParsedCookie(name, value, persistent);
  }
}

class _ParsedCookie {
  _ParsedCookie(this.name, this.value, this.persistent);

  final String name;
  final String value;
  final bool persistent;
}
