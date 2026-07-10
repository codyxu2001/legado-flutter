import 'package:drift/drift.dart';

import '../../data/database/app_database.dart';
import 'domain_utils.dart';

/// Cookie 持久化存储，对齐 Android `CookieStore` + `CookieManager`。
///
/// 存储模型对齐 Android：按二级域名（eTLD+1）存储合并的 cookie 字符串
/// （`name=value; name2=value2`），而非按单个 Cookie 拆行存储。
/// 持久 cookie 写入 drift [CookieDao]；会话 cookie 仅存内存（重启失效）。
///
/// 不实现 WebView 登录、不执行 JS、不修改数据库 schema（复用 C4 `cookies` 表）。
class CookieStore {
  CookieStore(this._dao);

  final CookieDao _dao;

  /// 会话 cookie：domain -> cookie string（内存，重启失效）。
  final Map<String, String> _sessionCookies = {};

  /// 持久 cookie 内存缓存：domain -> cookie string。
  final Map<String, String> _persistentCache = {};

  /// 获取 url 所属二级域名的 cookie（合并持久 + 会话）。
  ///
  /// 对齐 Android `CookieStore.getCookie(url)`，超过 4096 字符时移除条目。
  Future<String> getCookie(String url) async {
    final domain = getSubDomain(url);
    final persistent = await _getPersistent(domain);
    final session = _sessionCookies[domain] ?? '';
    var cookie = mergeCookies(persistent, session);

    while (cookie.length > 4096) {
      final map = cookieToMap(cookie);
      if (map.isEmpty) {
        cookie = '';
        break;
      }
      final removeKey = map.keys.first;
      map.remove(removeKey);
      await removeCookieKey(url, removeKey);
      cookie = mapToCookie(map) ?? '';
    }
    return cookie;
  }

  /// 仅获取持久 cookie（不含会话），对齐 Android `getCookieNoSession`。
  Future<String> getCookieNoSession(String url) async {
    return _getPersistent(getSubDomain(url));
  }

  Future<String> _getPersistent(String domain) async {
    final cached = _persistentCache[domain];
    if (cached != null) return cached;
    final row = await _dao.get(domain);
    final cookie = row?.cookie ?? '';
    _persistentCache[domain] = cookie;
    return cookie;
  }

  /// 保存持久 cookie 到数据库（按二级域名）。
  ///
  /// 对齐 Android `CookieStore.setCookie(url, cookie)`。
  Future<void> setCookie(String url, String? cookie) async {
    final domain = getSubDomain(url);
    final value = cookie ?? '';
    _persistentCache[domain] = value;
    await _dao.upsert(
      CookiesCompanion.insert(url: domain, cookie: Value(value)),
    );
  }

  /// 合并新 cookie 到已有持久 cookie，对齐 Android `replaceCookie`。
  Future<void> replaceCookie(String url, String cookie) async {
    if (url.isEmpty || cookie.isEmpty) return;
    final old = await getCookieNoSession(url);
    if (old.isEmpty) {
      await setCookie(url, cookie);
    } else {
      final map = cookieToMap(old)..addAll(cookieToMap(cookie));
      await setCookie(url, mapToCookie(map) ?? '');
    }
  }

  /// 更新会话 cookie（合并），对齐 Android `updateSessionCookie`。
  void updateSessionCookie(String url, String cookies) {
    final domain = getSubDomain(url);
    final existing = _sessionCookies[domain];
    if (existing == null || existing.isEmpty) {
      _sessionCookies[domain] = cookies;
    } else {
      _sessionCookies[domain] = mergeCookies(existing, cookies);
    }
  }

  /// 获取会话 cookie，对齐 Android `CookieManager.getSessionCookie`。
  String? getSessionCookie(String url) {
    return _sessionCookies[getSubDomain(url)];
  }

  /// 按 url 删除全部 cookie（持久 + 会话），对齐 Android `removeCookie`。
  Future<void> removeCookie(String url) async {
    final domain = getSubDomain(url);
    await _dao.deleteByUrl(domain);
    _persistentCache.remove(domain);
    _sessionCookies.remove(domain);
  }

  /// 删除单个 cookie key，对齐 Android `CookieManager.removeCookie(url, key)`。
  Future<void> removeCookieKey(String url, String key) async {
    final domain = getSubDomain(url);
    final session = _sessionCookies[domain];
    if (session != null && session.isNotEmpty) {
      final map = cookieToMap(session)..remove(key);
      final merged = mapToCookie(map);
      if (merged == null) {
        _sessionCookies.remove(domain);
      } else {
        _sessionCookies[domain] = merged;
      }
    }
    final persistent = await _getPersistent(domain);
    if (persistent.isNotEmpty) {
      final map = cookieToMap(persistent)..remove(key);
      await setCookie(url, mapToCookie(map) ?? '');
    }
  }

  /// 按 url 获取单个 cookie 值，对齐 Android `CookieStore.getKey`。
  Future<String> getKey(String url, String key) async {
    final cookie = await getCookie(url);
    return cookieToMap(cookie)[key] ?? '';
  }

  /// 清空全部 cookie，对齐 Android `CookieStore.clear()`。
  Future<void> clear() async {
    await _dao.clearAll();
    _persistentCache.clear();
    _sessionCookies.clear();
  }

  /// cookie 字符串转 map，对齐 Android `CookieStore.cookieToMap`。
  static Map<String, String> cookieToMap(String cookie) {
    final map = <String, String>{};
    if (cookie.trim().isEmpty) return map;
    for (final pair in cookie.split(';')) {
      final eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final key = pair.substring(0, eq).trim();
      final value = pair.substring(eq + 1).trim();
      if (value.isNotEmpty || value == 'null') {
        map[key] = value;
      }
    }
    return map;
  }

  /// map 转 cookie 字符串，对齐 Android `CookieStore.mapToCookie`。
  static String? mapToCookie(Map<String, String>? cookieMap) {
    if (cookieMap == null || cookieMap.isEmpty) return null;
    final buf = StringBuffer();
    var i = 0;
    for (final key in cookieMap.keys) {
      if (i > 0) buf.write('; ');
      buf.write(key);
      buf.write('=');
      buf.write(cookieMap[key]);
      i++;
    }
    return buf.toString();
  }

  /// 合并两段 cookie 字符串，对齐 Android `CookieManager.mergeCookies`。
  static String mergeCookies(String? a, String? b) {
    final map = cookieToMap(a ?? '')..addAll(cookieToMap(b ?? ''));
    return mapToCookie(map) ?? '';
  }
}
