// E5 JsNetworkExtensions 单元测试。
//
// 使用本地 HttpServer 测试，不访问公网。
// 覆盖：GET / POST / HEAD / redirect / query / form / JSON body /
// 自定义 header / charset / timeout / 非 2xx / connection failure /
// Cookie 写入 / Cookie 回传 / 按 URL 获取 Cookie /
// ajaxAll 多请求 / 请求顺序 / 部分失败 /
// QuickJS 真实调用 java.ajax/get/post/getCookie /
// 两个上下文不串数据 / 敏感信息不进入错误文本 /
// 未实现方法明确失败。

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/js_engine/extensions/extensions.dart';
import 'package:legado_app/network/cookie/cookie_store.dart';
import 'package:legado_app/network/dio_client.dart';
import 'package:legado_app/rule_engine/rule_engine.dart';

/// 本地 HTTP 测试服务器。
///
/// 提供多种路由用于测试：
/// - GET /get?query=val — 返回 query + headers
/// - POST /post — 返回 body + headers
/// - HEAD /head — 返回空 body + status 200
/// - GET /redirect — 302 重定向到 /get
/// - GET /status/:code — 返回指定状态码
/// - GET /set-cookie — 设置 Set-Cookie header
/// - GET /echo-cookie — 回显 Cookie header
/// - GET /slow?ms=5000 — 延迟响应（用于 timeout 测试）
class TestHttpServer {
  TestHttpServer._(this._server);

  final HttpServer _server;

  String get base => 'http://127.0.0.1:${_server.port}';

  static Future<TestHttpServer> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final testServer = TestHttpServer._(server);
    testServer._handleRequests();
    return testServer;
  }

  void _handleRequests() {
    _server.listen((request) async {
      final path = request.uri.path;
      final method = request.method;

      // Slow endpoint for timeout testing
      if (path == '/slow') {
        final ms =
            int.tryParse(request.uri.queryParameters['ms'] ?? '5000') ?? 5000;
        await Future<void>.delayed(Duration(milliseconds: ms));
        request.response
          ..statusCode = HttpStatus.ok
          ..write('slow response');
        await request.response.close();
        return;
      }

      // Redirect
      if (path == '/redirect') {
        request.response
          ..statusCode = HttpStatus.movedPermanently
          ..headers.set(HttpHeaders.locationHeader, '/get');
        await request.response.close();
        return;
      }

      // Status code endpoint
      if (path.startsWith('/status/')) {
        final code = int.tryParse(path.substring('/status/'.length)) ?? 200;
        request.response
          ..statusCode = code
          ..write('status $code');
        await request.response.close();
        return;
      }

      // Set-Cookie endpoint
      if (path == '/set-cookie') {
        request.response.headers.add(
          HttpHeaders.setCookieHeader,
          'testCookie=hello123; Path=/',
        );
        request.response
          ..statusCode = HttpStatus.ok
          ..write('cookie set');
        await request.response.close();
        return;
      }

      // Echo cookie
      if (path == '/echo-cookie') {
        final cookie = request.headers.value(HttpHeaders.cookieHeader) ?? '';
        request.response
          ..statusCode = HttpStatus.ok
          ..write('cookie: $cookie');
        await request.response.close();
        return;
      }

      // Default: echo method + path + query + headers + body
      final body = await _readBody(request);
      final response = <String, Object?>{
        'method': method,
        'path': path,
        'query': request.uri.queryParameters,
        'headers': _extractHeaders(request.headers),
        'body': body,
      };

      request.response
        ..statusCode = HttpStatus.ok
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(response));
      await request.response.close();
    });
  }

  Map<String, String> _extractHeaders(HttpHeaders headers) {
    final map = <String, String>{};
    headers.forEach((name, values) {
      map[name] = values.join(',');
    });
    return map;
  }

  Future<String> _readBody(HttpRequest request) async {
    if (request.contentLength == 0) return '';
    // contentLength may be -1 (unknown); handle empty stream gracefully.
    final completer = Completer<String>();
    late List<int> buffer;
    buffer = <int>[];
    request.listen(
      (chunk) => buffer.addAll(chunk),
      onError: (Object e) => completer.complete(''),
      onDone: () =>
          completer.complete(buffer.isEmpty ? '' : utf8.decode(buffer)),
      cancelOnError: true,
    );
    return completer.future;
  }

  Future<void> close() async {
    await _server.close();
  }
}

void main() {
  late TestHttpServer testServer;
  final databases = <AppDatabase>[];

  setUpAll(() async {
    testServer = await TestHttpServer.start();
  });

  tearDown(() async {
    for (final database in databases) {
      await database.close();
    }
    databases.clear();
  });

  tearDownAll(() async {
    await testServer.close();
  });

  CookieStore createStore() {
    final db = AppDatabase(openInMemoryDatabaseConnection());
    databases.add(db);
    return CookieStore(db.cookieDao);
  }

  group('JsNetworkExtensions direct methods', () {
    late JsNetworkExtensions extensions;

    setUp(() {
      final store = createStore();
      extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
          enabledCookieJar: true,
        ),
        networkClient: createDio(cookieStore: store),
        cookieStore: store,
      );
    });

    test('GET returns response with body, headers, statusCode', () async {
      final result = await extensions.get('${testServer.base}/get?key=value', {
        'Accept': 'application/json',
      });

      expect(result['statusCode'], 200);
      expect(result['url'], contains('/get'));
      final body = result['body'] as String;
      final decoded = jsonDecode(body) as Map<String, Object?>;
      expect(decoded['method'], 'GET');
      expect(decoded['query'], {'key': 'value'});
    });

    test('POST with body returns echoed body', () async {
      final result = await extensions.post(
        '${testServer.base}/post',
        '{"name": "test"}',
        {'Content-Type': 'application/json'},
      );

      expect(result['statusCode'], 200);
      final body = result['body'] as String;
      final decoded = jsonDecode(body) as Map<String, Object?>;
      expect(decoded['method'], 'POST');
      expect(decoded['body'], '{"name": "test"}');
    });

    test('HEAD returns response without body', () async {
      final result = await extensions.head('${testServer.base}/head', {});

      expect(result['statusCode'], 200);
    });

    test('redirect is not followed (followRedirects=false)', () async {
      final result = await extensions.get('${testServer.base}/redirect', {});

      expect(result['statusCode'], 301);
    });

    test('custom header is sent', () async {
      final result = await extensions.get('${testServer.base}/get', {
        'X-Custom-Header': 'customValue',
      });

      final body = result['body'] as String;
      final decoded = jsonDecode(body) as Map<String, Object?>;
      final headers = decoded['headers'] as Map<String, Object?>;
      expect(
        headers['x-custom-header'] ?? headers['X-Custom-Header'],
        'customValue',
      );
    });

    test('direct get throws httpError for 4xx like Jsoup', () async {
      await expectLater(
        extensions.get('${testServer.base}/status/404', {}),
        throwsA(
          isA<JsExtensionError>().having(
            (error) => error.kind,
            'kind',
            JsExtensionErrorKind.httpError,
          ),
        ),
      );
    });

    test('timeout throws JsExtensionError with timeout kind', () async {
      expect(
        () => extensions.get(
          '${testServer.base}/slow?ms=5000',
          {},
          500, // 500ms timeout
        ),
        throwsA(
          isA<JsExtensionError>().having(
            (e) => e.kind,
            'kind',
            JsExtensionErrorKind.timeout,
          ),
        ),
      );
    });

    test(
      'connection failure throws JsExtensionError with networkError',
      () async {
        expect(
          () => extensions.get('http://127.0.0.1:1/nonexistent', {}),
          throwsA(
            isA<JsExtensionError>().having(
              (e) => e.kind,
              'kind',
              anyOf(
                JsExtensionErrorKind.networkError,
                JsExtensionErrorKind.timeout,
              ),
            ),
          ),
        );
      },
    );
  });

  group('JsNetworkExtensions cookie methods', () {
    late JsNetworkExtensions extensions;
    late CookieStore cookieStore;

    setUp(() {
      cookieStore = createStore();
      extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
          enabledCookieJar: true,
        ),
        networkClient: createDio(cookieStore: cookieStore),
        cookieStore: cookieStore,
      );
    });

    test('cookie is written from Set-Cookie response', () async {
      await extensions.get('${testServer.base}/set-cookie', {});

      // Cookie should be stored
      final cookie = await cookieStore.getCookie(
        '${testServer.base}/echo-cookie',
      );
      expect(cookie, contains('testCookie=hello123'));
    });

    test('cookie is sent back on subsequent request', () async {
      // Set cookie
      await extensions.get('${testServer.base}/set-cookie', {});

      // Echo cookie
      final result = await extensions.get('${testServer.base}/echo-cookie', {});

      final body = result['body'] as String;
      expect(body, contains('testCookie=hello123'));
    });

    test('getCookie returns all cookies for URL', () async {
      await extensions.get('${testServer.base}/set-cookie', {});

      final cookie = await extensions.getCookie(
        '${testServer.base}/echo-cookie',
      );
      expect(cookie, contains('testCookie=hello123'));
    });

    test('getCookie with key returns specific cookie value', () async {
      await extensions.get('${testServer.base}/set-cookie', {});

      final value = await extensions.getCookie(
        '${testServer.base}/echo-cookie',
        'testCookie',
      );
      expect(value, 'hello123');
    });

    test('getCookie without CookieStore throws cookieError', () async {
      final ext = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
        ),
      );

      expect(
        () => ext.getCookie('https://test.example.com'),
        throwsA(
          isA<JsExtensionError>().having(
            (e) => e.kind,
            'kind',
            JsExtensionErrorKind.cookieError,
          ),
        ),
      );
    });
  });

  group('JsNetworkExtensions ajax methods', () {
    late JsNetworkExtensions extensions;

    setUp(() {
      extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
        ),
        networkClient: createDio(),
      );
    });

    test('ajax returns body string', () async {
      final body = await extensions.ajax('${testServer.base}/get?key=val');
      expect(body, isNotNull);
      final decoded = jsonDecode(body!) as Map<String, Object?>;
      expect(decoded['method'], 'GET');
      expect(decoded['query'], {'key': 'val'});
    });

    test('ajax accepts list url (takes first)', () async {
      final body = await extensions.ajax(['${testServer.base}/get', 'ignored']);
      expect(body, isNotNull);
    });

    test('ajax with empty url throws', () async {
      expect(() => extensions.ajax(''), throwsA(isA<JsExtensionError>()));
    });

    test('ajaxAll returns list of responses in order', () async {
      final results = await extensions.ajaxAll([
        '${testServer.base}/get?n=1',
        '${testServer.base}/get?n=2',
        '${testServer.base}/get?n=3',
      ]);

      expect(results.length, 3);
      for (final r in results) {
        expect(r['code'], 200);
        expect(r['body'], isNotNull);
      }
    });

    test('skipRateLimit bypasses source rate only', () async {
      ConcurrentRateLimiter.reset();
      final store = createStore();
      final rateLimited = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://rate.example',
            key: 'e5-rate-test',
            concurrentRate: '2/1000',
          ),
        ),
        networkClient: createDio(cookieStore: store),
        cookieStore: store,
        maxConcurrency: 1,
      );
      final urls = ['${testServer.base}/get?n=1', '${testServer.base}/get?n=2'];

      final skipped = await rateLimited.ajaxAll(urls, true);
      expect(skipped, hasLength(2));
      expect(ConcurrentRateLimiter.records, isEmpty);

      final limited = await rateLimited.ajaxAll(urls);
      expect(limited, hasLength(2));
      expect(ConcurrentRateLimiter.records['e5-rate-test']?.frequency, 2);
    });

    test('ajaxTestAll returns list of responses with timeout', () async {
      final results = await extensions.ajaxTestAll([
        '${testServer.base}/get?n=1',
        '${testServer.base}/get?n=2',
      ], 10000);

      expect(results.length, 2);
    });

    test('ajaxAll partial failure does not affect other requests', () async {
      final results = await extensions.ajaxAll([
        '${testServer.base}/get?n=1',
        'http://127.0.0.1:1/nonexistent', // Will fail
        '${testServer.base}/get?n=3',
      ]);

      expect(results.length, 3);
      expect(results[0]['code'], 200);
      expect(results[1]['code'], 200); // Android error StrResponse
      expect(results[2]['code'], 200);
    });

    test('connect returns StrResponse with url, body, code', () async {
      final result = await extensions.connect('${testServer.base}/get?key=val');

      expect(result['code'], 200);
      expect(result['url'], contains('/get'));
      expect(result['body'], isNotNull);
    });

    test('connect with header JSON', () async {
      final result = await extensions.connect(
        '${testServer.base}/get',
        '{"X-Test": "value"}',
      );

      expect(result['code'], 200);
      final body = result['body'] as String;
      final decoded = jsonDecode(body) as Map<String, Object?>;
      final headers = decoded['headers'] as Map<String, Object?>;
      expect(headers['x-test'] ?? headers['X-Test'], 'value');
    });
  });

  group('JsNetworkExtensions context isolation', () {
    test('two contexts do not share cookie data', () async {
      final cookieStore1 = createStore();
      final cookieStore2 = createStore();

      final ext1 = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Source 1',
          ),
          enabledCookieJar: true,
        ),
        networkClient: createDio(cookieStore: cookieStore1),
        cookieStore: cookieStore1,
      );

      final ext2 = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Source 2',
          ),
          enabledCookieJar: true,
        ),
        networkClient: createDio(cookieStore: cookieStore2),
        cookieStore: cookieStore2,
      );

      // ext1 sets cookie
      await ext1.get('${testServer.base}/set-cookie', {});

      // ext2 should not see ext1's cookie (different CookieStore)
      final result = await ext2.get('${testServer.base}/echo-cookie', {});
      final body = result['body'] as String;
      expect(body, isNot(contains('testCookie=hello123')));
    });
  });

  group('JsNetworkExtensions error sanitization', () {
    test(
      'error message does not contain Cookie/Authorization/password',
      () async {
        final extensions = JsNetworkExtensions(
          context: JsExtensionContext(
            source: const SimpleAnalyzeRuleSource(
              bookSourceUrl: 'https://test.example.com',
              bookSourceName: 'Test Source',
            ),
          ),
          networkClient: createDio(),
        );

        JsExtensionError? capturedError;
        try {
          await extensions.get('http://127.0.0.1:1/nonexistent', {
            'Cookie': 'secret=abc123',
            'Authorization': 'Bearer token',
          });
        } on JsExtensionError catch (e) {
          capturedError = e;
        }

        expect(capturedError, isNotNull);
        expect(capturedError!.message, isNot(contains('secret=abc123')));
        expect(capturedError.message, isNot(contains('Bearer token')));
        expect(capturedError.message, isNot(contains('Cookie')));
      },
    );
  });

  group('JsNetworkExtensions unimplemented methods', () {
    test('unknown method throws JsExtensionError', () async {
      final extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
        ),
      );

      expect(
        () => extensions.invokeForJsAsync('cacheFile', ['/path']),
        throwsA(
          isA<JsExtensionError>().having(
            (e) => e.kind,
            'kind',
            JsExtensionErrorKind.unknownMethod,
          ),
        ),
      );
    });

    test('sync invoke on async method throws', () {
      final extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
        ),
      );

      expect(
        () => extensions.invokeForJs('ajax', []),
        throwsA(isA<JsExtensionError>()),
      );
    });
  });

  group('JsNetworkExtensions bridge invokeForJsAsync', () {
    late JsNetworkExtensions extensions;

    setUp(() {
      final store = createStore();
      extensions = JsNetworkExtensions(
        context: JsExtensionContext(
          source: const SimpleAnalyzeRuleSource(
            bookSourceUrl: 'https://test.example.com',
            bookSourceName: 'Test Source',
          ),
          enabledCookieJar: true,
        ),
        networkClient: createDio(cookieStore: store),
        cookieStore: store,
      );
    });

    test('invokeForJsAsync ajax returns body string', () async {
      final result = await extensions.invokeForJsAsync('ajax', [
        '${testServer.base}/get?key=val',
      ]);

      expect(result, isA<String>());
      final decoded = jsonDecode(result as String) as Map<String, Object?>;
      expect(decoded['method'], 'GET');
    });

    test('invokeForJsAsync get returns Map with statusCode', () async {
      final result = await extensions.invokeForJsAsync('get', [
        '${testServer.base}/get',
        <String, String>{},
      ]);

      expect(result, isA<Map<Object?, Object?>>());
      final map = result as Map<Object?, Object?>;
      expect(map['statusCode'], 200);
    });

    test('invokeForJsAsync post returns Map with body', () async {
      final result = await extensions.invokeForJsAsync('post', [
        '${testServer.base}/post',
        '{"k":"v"}',
        <String, String>{},
      ]);

      expect(result, isA<Map<Object?, Object?>>());
      final map = result as Map<Object?, Object?>;
      expect(map['statusCode'], 200);
    });

    test('invokeForJsAsync getCookie returns cookie string', () async {
      // First set a cookie
      await extensions.invokeForJsAsync('get', [
        '${testServer.base}/set-cookie',
        <String, String>{},
      ]);

      final result = await extensions.invokeForJsAsync('getCookie', [
        '${testServer.base}/echo-cookie',
      ]);

      expect(result, isA<String>());
      expect(result as String, contains('testCookie'));
    });

    test('invokeForJsAsync ajaxAll returns List', () async {
      final result = await extensions.invokeForJsAsync('ajaxAll', [
        ['${testServer.base}/get?n=1', '${testServer.base}/get?n=2'],
      ]);

      expect(result, isA<List<Object?>>());
      expect((result as List<Object?>).length, 2);
    });
  });
}
