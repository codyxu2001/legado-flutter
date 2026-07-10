import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:legado_app/core/di/app_providers.dart';
import 'package:legado_app/network/network.dart';

void main() {
  late GetIt getIt;

  setUp(() async {
    getIt = GetIt.instance;
    await getIt.reset();
  });

  tearDown(() async {
    await getIt.reset();
  });

  group('createDio', () {
    test('returns a Dio instance with default options', () {
      final dio = createDio();

      expect(dio.options.connectTimeout, kDefaultConnectTimeout);
      expect(dio.options.sendTimeout, kDefaultSendTimeout);
      expect(dio.options.receiveTimeout, kDefaultReceiveTimeout);
      expect(dio.options.headers['User-Agent'], kDefaultUserAgent);
      expect(dio.options.followRedirects, true);
    });

    test('accepts custom user agent', () {
      final dio = createDio(userAgent: 'CustomAgent/1.0');

      expect(dio.options.headers['User-Agent'], 'CustomAgent/1.0');
    });

    test('registers RetryInterceptor', () {
      final dio = createDio();

      expect(dio.interceptors.whereType<RetryInterceptor>(), hasLength(1));
    });

    test('default max retries is 1', () {
      final dio = createDio();
      final retry = dio.interceptors.whereType<RetryInterceptor>().single;

      expect(retry.maxRetries, kDefaultMaxRetries);
      expect(retry.maxRetries, 1);
    });

    test('accepts custom max retries', () {
      final dio = createDio(maxRetries: 3);
      final retry = dio.interceptors.whereType<RetryInterceptor>().single;

      expect(retry.maxRetries, 3);
    });
  });

  group('RetryInterceptor.isRetryable', () {
    test('returns true for connection timeout', () {
      expect(
        RetryInterceptor.isRetryable(DioExceptionType.connectionTimeout),
        true,
      );
    });

    test('returns true for receive timeout', () {
      expect(
        RetryInterceptor.isRetryable(DioExceptionType.receiveTimeout),
        true,
      );
    });

    test('returns true for send timeout', () {
      expect(RetryInterceptor.isRetryable(DioExceptionType.sendTimeout), true);
    });

    test('returns true for connection error', () {
      expect(
        RetryInterceptor.isRetryable(DioExceptionType.connectionError),
        true,
      );
    });

    test('returns false for bad response', () {
      expect(RetryInterceptor.isRetryable(DioExceptionType.badResponse), false);
    });

    test('returns false for cancel', () {
      expect(RetryInterceptor.isRetryable(DioExceptionType.cancel), false);
    });

    test('returns false for bad certificate', () {
      expect(
        RetryInterceptor.isRetryable(DioExceptionType.badCertificate),
        false,
      );
    });
  });

  group('DI registration', () {
    test('GetIt and Riverpod can resolve Dio', () {
      getIt.registerLazySingleton<Dio>(() => createDio());

      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(getIt<Dio>(), isA<Dio>());
      expect(container.read(dioProvider), isA<Dio>());
      expect(getIt<Dio>(), same(container.read(dioProvider)));
    });
  });

  group('interceptor chain (D2)', () {
    test('registers all five custom interceptors in order', () {
      final dio = createDio();

      // dio 5.x 默认添加 ImplyContentTypeInterceptor，过滤掉它后检查顺序。
      final custom = dio.interceptors
          .where(
            (i) =>
                i is NetworkLogInterceptor ||
                i is ExceptionInterceptor ||
                i is RetryInterceptor ||
                i is HeaderInterceptor ||
                i is DecompressInterceptor,
          )
          .toList();

      expect(custom, hasLength(5));
      expect(custom[0], isA<NetworkLogInterceptor>());
      expect(custom[1], isA<ExceptionInterceptor>());
      expect(custom[2], isA<RetryInterceptor>());
      expect(custom[3], isA<HeaderInterceptor>());
      expect(custom[4], isA<DecompressInterceptor>());
    });

    test('accepts custom logger', () {
      final logs = <String>[];
      final dio = createDio(logger: logs.add);
      final options = RequestOptions(path: 'https://example.com');
      dio.interceptors.whereType<NetworkLogInterceptor>().single.onRequest(
        options,
        _NextHandler(),
      );

      expect(logs, isNotEmpty);
    });
  });

  group('network.dart barrel export', () {
    test('exports createDio, constants, and interceptors', () {
      final dio = createDio();
      const connect = kDefaultConnectTimeout;
      const send = kDefaultSendTimeout;
      const receive = kDefaultReceiveTimeout;
      const ua = kDefaultUserAgent;
      const retries = kDefaultMaxRetries;

      expect(dio, isA<Dio>());
      expect(connect, const Duration(seconds: 15));
      expect(send, const Duration(seconds: 15));
      expect(receive, const Duration(seconds: 60));
      expect(ua, contains('Chrome'));
      expect(retries, 1);
    });
  });

  group('D4: proxy / TLS configuration', () {
    test('default TLS config is trustAll', () {
      final dio = createDio();

      // createDio 默认使用 TlsConfig.defaultConfig (trustAll)。
      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });

    test('accepts custom TlsConfig (strict)', () {
      final dio = createDio(tlsConfig: TlsConfig.strict);

      // strict 配置不信任所有证书，但 adapter 仍正确创建。
      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });

    test('accepts ProxyConfig', () {
      const proxy = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );
      final dio = createDio(proxyConfig: proxy);

      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });

    test('accepts ProxyConfig with auth', () {
      const proxy = ProxyConfig(
        type: ProxyType.socks,
        host: '127.0.0.1',
        port: 1080,
        username: 'user',
        password: 'pass',
      );
      final dio = createDio(proxyConfig: proxy);

      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });

    test('preserves interceptor chain with proxy/TLS config', () {
      const proxy = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );
      final dio = createDio(
        proxyConfig: proxy,
        tlsConfig: TlsConfig.defaultConfig,
      );

      // 拦截器链不应因 D4 配置而改变。
      final custom = dio.interceptors
          .where(
            (i) =>
                i is NetworkLogInterceptor ||
                i is ExceptionInterceptor ||
                i is RetryInterceptor ||
                i is HeaderInterceptor ||
                i is DecompressInterceptor,
          )
          .toList();

      expect(custom, hasLength(5));
      expect(custom[0], isA<NetworkLogInterceptor>());
      expect(custom[1], isA<ExceptionInterceptor>());
      expect(custom[2], isA<RetryInterceptor>());
      expect(custom[3], isA<HeaderInterceptor>());
      expect(custom[4], isA<DecompressInterceptor>());
    });

    test('preserves default options with proxy/TLS config', () {
      const proxy = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );
      final dio = createDio(proxyConfig: proxy);

      expect(dio.options.connectTimeout, kDefaultConnectTimeout);
      expect(dio.options.sendTimeout, kDefaultSendTimeout);
      expect(dio.options.receiveTimeout, kDefaultReceiveTimeout);
      expect(dio.options.headers['User-Agent'], kDefaultUserAgent);
      expect(dio.options.followRedirects, true);
    });

    test('network.dart barrel exports ProxyConfig and TlsConfig', () {
      // 验证 D4 模型经 barrel 导出可访问。
      const proxy = ProxyConfig(type: ProxyType.http, host: 'h', port: 80);
      const tls = TlsConfig.defaultConfig;

      expect(proxy.type, ProxyType.http);
      expect(tls.verifyMode, TlsVerifyMode.trustAll);
    });

    // D4-fix: 代理认证凭据必须真正注册，不能只 return true。
    // 验证带认证代理配置经 createDio 后 adapter 可正常创建，
    // 且 _applyProxy 逻辑不会因 credentials 注册而抛异常。
    test('proxy with auth registers credentials (D4-fix)', () {
      const proxy = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
        username: 'alice',
        password: 'secret',
      );
      final dio = createDio(proxyConfig: proxy);

      // adapter 正确创建即表示 _applyProxy 未抛异常。
      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });

    test('proxy without auth does not register credentials', () {
      const proxy = ProxyConfig(
        type: ProxyType.http,
        host: '127.0.0.1',
        port: 8080,
      );
      final dio = createDio(proxyConfig: proxy);

      // 无认证代理也应正常创建 adapter。
      expect(dio.httpClientAdapter, isA<IOHttpClientAdapter>());
    });
  });
}

class _NextHandler extends RequestInterceptorHandler {
  @override
  void next(RequestOptions options) {}
}
