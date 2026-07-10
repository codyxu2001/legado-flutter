import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/data/database/app_database.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/network/network.dart';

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

  group('CookieInterceptor.onRequest', () {
    test('injects Cookie header from store', () async {
      await store.setCookie('https://www.example.com/x', 'token=abc');
      RequestOptions? captured;

      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter((options) {
        captured = options;
        return ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
        );
      });
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://example.com/path');

      expect(captured!.headers['Cookie'], 'token=abc');
    });

    test('merges existing request Cookie with stored', () async {
      await store.setCookie('https://www.example.com/x', 'a=1');
      RequestOptions? captured;

      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter((options) {
        captured = options;
        return ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
        );
      });
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>(
        'https://example.com/path',
        options: Options(headers: {'Cookie': 'b=2'}),
      );

      final cookie = captured!.headers['Cookie'] as String;
      expect(CookieStore.cookieToMap(cookie), {'a': '1', 'b': '2'});
    });

    test('no cookie header when store empty', () async {
      RequestOptions? captured;
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter((options) {
        captured = options;
        return ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
        );
      });
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://example.com/path');

      expect(captured!.headers['Cookie'], isNull);
    });
  });

  group('CookieInterceptor.onResponse', () {
    test('saves persistent cookie from Set-Cookie (with Expires)', () async {
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter(
        (options) => ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
          headers: <String, List<String>>{
            'set-cookie': <String>[
              'token=abc; Path=/; Expires=Wed, 09 Jun 2027 10:18:14 GMT',
            ],
          },
        ),
      );
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://www.example.com/login');

      final cookie = await store.getCookie('https://example.com/anything');
      expect(cookie, 'token=abc');
    });

    test('saves session cookie from Set-Cookie (no Expires)', () async {
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter(
        (options) => ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
          headers: <String, List<String>>{
            'set-cookie': <String>['sid=xyz; Path=/'],
          },
        ),
      );
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://www.example.com/login');

      // session cookie 在内存
      expect(store.getSessionCookie('https://example.com/x'), 'sid=xyz');
      // 不在持久存储
      expect(await store.getCookieNoSession('https://example.com/x'), '');
    });

    test('handles Max-Age as persistent', () async {
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter(
        (options) => ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
          headers: <String, List<String>>{
            'set-cookie': <String>['perm=1; Max-Age=3600'],
          },
        ),
      );
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://www.example.com/a');

      expect(await store.getCookieNoSession('https://example.com/b'), 'perm=1');
    });

    test('multiple Set-Cookie headers split persistent/session', () async {
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter(
        (options) => ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
          headers: <String, List<String>>{
            'set-cookie': <String>[
              'a=1; Expires=Wed, 09 Jun 2027 10:18:14 GMT',
              'b=2; Path=/',
              'c=3; Max-Age=60',
            ],
          },
        ),
      );
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://www.example.com/a');

      final persistent = await store.getCookieNoSession(
        'https://example.com/b',
      );
      final session = store.getSessionCookie('https://example.com/b') ?? '';
      expect(CookieStore.cookieToMap(persistent), {'a': '1', 'c': '3'});
      expect(CookieStore.cookieToMap(session), {'b': '2'});
    });

    test('no Set-Cookie header does nothing', () async {
      final dio = Dio();
      dio.httpClientAdapter = _HandlerAdapter(
        (options) => ResponseAdapterData(
          requestOptions: options,
          statusCode: 200,
          data: 'ok',
        ),
      );
      dio.interceptors.add(CookieInterceptor(store));

      await dio.get<dynamic>('https://www.example.com/a');

      expect(await database.cookieDao.all(), isEmpty);
      expect(store.getSessionCookie('https://example.com/b'), isNull);
    });
  });

  group('createDio integration', () {
    test('createDio adds CookieInterceptor when cookieStore provided', () {
      final dio = createDio(cookieStore: store);
      expect(dio.interceptors.whereType<CookieInterceptor>(), hasLength(1));
    });

    test('createDio omits CookieInterceptor when cookieStore null', () {
      final dio = createDio();
      expect(dio.interceptors.whereType<CookieInterceptor>(), isEmpty);
    });

    test('createDio preserves 5 base interceptors with cookieStore', () {
      final dio = createDio(cookieStore: store);
      final base = dio.interceptors
          .where(
            (i) =>
                i is NetworkLogInterceptor ||
                i is ExceptionInterceptor ||
                i is RetryInterceptor ||
                i is HeaderInterceptor ||
                i is DecompressInterceptor,
          )
          .toList();
      expect(base, hasLength(5));
    });
  });
}

typedef HandlerAdapter = ResponseAdapterData Function(RequestOptions options);

class _HandlerAdapter implements HttpClientAdapter {
  _HandlerAdapter(this.handler);

  final HandlerAdapter handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = handler(options);
    final bytes = (data.data?.toString() ?? '').codeUnits;
    return ResponseBody.fromBytes(
      bytes,
      data.statusCode,
      headers: <String, List<String>>{
        'content-type': <String>['text/plain'],
        ...data.headers,
      },
    );
  }
}

class ResponseAdapterData {
  ResponseAdapterData({
    required this.requestOptions,
    required this.statusCode,
    this.data,
    this.headers = const <String, List<String>>{},
  });

  final RequestOptions requestOptions;
  final int statusCode;
  final Object? data;
  final Map<String, List<String>> headers;
}
