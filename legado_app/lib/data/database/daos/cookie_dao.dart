part of '../app_database.dart';

/// Cookie DAO（对应 Android `CookieDao`）。
///
/// Flutter schema 差异：
/// - 表名 `cookies`，主键 `url`。
/// - drift 生成数据类为 `Cooky`（基于表类名 `Cookies` 的复数转单数规则）。
@DriftAccessor(tables: <Type>[Cookies])
class CookieDao extends DatabaseAccessor<AppDatabase> with _$CookieDaoMixin {
  CookieDao(super.db);

  /// 按 URL 取 cookie（对应 Android `get(url)`）。
  Future<Cooky?> get(String url) {
    return (select(cookies)..where((t) => t.url.equals(url))).getSingleOrNull();
  }

  /// 全部 cookie（Flutter 扩展，便于调试与同步）。
  Future<List<Cooky>> all() {
    return select(cookies).get();
  }

  /// 插入或替换（对应 Android `insert` REPLACE）。
  Future<void> upsert(CookiesCompanion cookie) {
    return into(cookies).insertOnConflictUpdate(cookie);
  }

  /// 更新（对应 Android `update`）。
  Future<bool> updateCookie(Cooky cookie) {
    return (update(cookies)..where((t) => t.url.equals(cookie.url)))
        .write(cookie)
        .then((rows) => rows > 0);
  }

  /// 按 URL 删除（对应 Android `delete(url)`）。
  ///
  /// 方法名避开 `DatabaseAccessor.delete`。
  Future<int> deleteByUrl(String url) {
    return (delete(cookies)..where((t) => t.url.equals(url))).go();
  }

  /// 清空全部 cookie（Flutter 扩展）。
  Future<int> clearAll() {
    return delete(cookies).go();
  }

  // ---- C5 高级查询 ----

  /// 获取 OkHttp 格式 cookie（URL 含 `|`，对应 Android `getOkHttpCookies`）。
  Future<List<Cooky>> getOkHttpCookies() {
    return (select(cookies)..where((t) => t.url.like('%|%'))).get();
  }

  /// 删除 OkHttp 格式 cookie（对应 Android `deleteOkHttp`）。
  Future<int> deleteOkHttp() {
    return (delete(cookies)..where((t) => t.url.like('%|%'))).go();
  }
}
