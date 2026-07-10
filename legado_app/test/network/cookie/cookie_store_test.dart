import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/network/cookie/cookie_store.dart';

void main() {
  late AppDatabase database;
  late CookieStore store;

  setUp(() {
    database = AppDatabase(openInMemoryDatabaseConnection());
    store = CookieStore(database.cookieDao);
  });

  tearDown(() async {
    await database.close();
  });

  group('cookieToMap / mapToCookie', () {
    test('parses name=value pairs', () {
      final map = CookieStore.cookieToMap('a=1; b=2; c=3');
      expect(map, {'a': '1', 'b': '2', 'c': '3'});
    });

    test('handles value containing equals', () {
      final map = CookieStore.cookieToMap('token=ab=cdef');
      expect(map, {'token': 'ab=cdef'});
    });

    test('skips blank values', () {
      final map = CookieStore.cookieToMap('a=; b=2');
      expect(map, {'b': '2'});
    });

    test('mapToCookie joins with semicolon', () {
      final s = CookieStore.mapToCookie({'a': '1', 'b': '2'});
      expect(s, 'a=1; b=2');
    });

    test('mapToCookie null on empty', () {
      expect(CookieStore.mapToCookie({}), isNull);
      expect(CookieStore.mapToCookie(null), isNull);
    });
  });

  group('mergeCookies', () {
    test('later overrides earlier', () {
      expect(CookieStore.mergeCookies('a=1; b=2', 'b=3; c=4'), 'a=1; b=3; c=4');
    });

    test('handles nulls', () {
      expect(CookieStore.mergeCookies(null, 'a=1'), 'a=1');
      expect(CookieStore.mergeCookies('a=1', null), 'a=1');
    });
  });

  group('persistent cookie persistence', () {
    test('setCookie then getCookie returns value', () async {
      await store.setCookie('https://www.example.com/path', 'a=1; b=2');
      final cookie = await store.getCookie('https://example.com/other');
      expect(cookie, 'a=1; b=2');
    });

    test('persisted across new store instance (db row)', () async {
      await store.setCookie('https://www.example.com/x', 'token=abc');
      // 新 store 实例，内存缓存为空，验证从 DB 读取
      final store2 = CookieStore(database.cookieDao);
      final cookie = await store2.getCookie('https://api.example.com/y');
      expect(cookie, 'token=abc');
    });

    test('replaceCookie merges with existing', () async {
      await store.setCookie('https://www.example.com/x', 'a=1; b=2');
      await store.replaceCookie('https://example.com/y', 'b=3; c=4');
      final cookie = await store.getCookie('https://example.com/z');
      expect(cookie, 'a=1; b=3; c=4');
    });

    test('replaceCookie on empty sets directly', () async {
      await store.replaceCookie('https://www.example.com/x', 'a=1');
      expect(await store.getCookie('https://example.com/y'), 'a=1');
    });
  });

  group('session cookie', () {
    test('updateSessionCookie stores in memory', () {
      store.updateSessionCookie('https://www.example.com/x', 'sid=abc');
      expect(store.getSessionCookie('https://example.com/y'), 'sid=abc');
    });

    test('getCookie merges persistent + session', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      store.updateSessionCookie('https://example.com/y', 'b=2');
      final cookie = await store.getCookie('https://example.com/z');
      expect(cookie, 'a=1; b=2');
    });

    test('session overrides persistent on conflict', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      store.updateSessionCookie('https://example.com/y', 'a=2');
      final cookie = await store.getCookie('https://example.com/z');
      expect(cookie, 'a=2');
    });
  });

  group('removeCookie', () {
    test('removeCookie deletes persistent + session by domain', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      store.updateSessionCookie('https://example.com/y', 'b=2');
      await store.removeCookie('https://example.com/z');
      expect(await store.getCookie('https://example.com/w'), '');
      expect(store.getSessionCookie('https://example.com/w'), isNull);
    });

    test('removeCookieKey removes single key from both stores', () async {
      await store.setCookie('https://www.example.com/x', 'a=1; b=2');
      store.updateSessionCookie('https://example.com/y', 'b=3; c=4');
      await store.removeCookieKey('https://example.com/z', 'b');
      final cookie = await store.getCookie('https://example.com/z');
      expect(CookieStore.cookieToMap(cookie), {'a': '1', 'c': '4'});
    });
  });

  group('getKey', () {
    test('returns value for key', () async {
      await store.setCookie('https://www.example.com/x', 'token=abc; user=me');
      expect(await store.getKey('https://example.com/y', 'token'), 'abc');
      expect(await store.getKey('https://example.com/y', 'missing'), '');
    });
  });

  group('clear', () {
    test('clears all cookies', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      store.updateSessionCookie('https://example.com/y', 'b=2');
      await store.clear();
      expect(await store.getCookie('https://example.com/z'), '');
      expect(store.getSessionCookie('https://example.com/z'), isNull);
      expect(await database.cookieDao.all(), isEmpty);
    });
  });

  group('4096 trim', () {
    test('trims cookie exceeding 4096 chars', () async {
      // 构造超长 cookie
      final big = 'v=${'x' * 5000}';
      await store.setCookie('https://www.example.com/x', big);
      final cookie = await store.getCookie('https://example.com/y');
      expect(cookie.length, lessThanOrEqualTo(4096));
    });
  });

  group('getCookieNoSession', () {
    test('returns only persistent', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      store.updateSessionCookie('https://example.com/y', 'b=2');
      final cookie = await store.getCookieNoSession('https://example.com/z');
      expect(cookie, 'a=1');
    });
  });
}
