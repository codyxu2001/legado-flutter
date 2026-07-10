import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/network.dart';

void main() {
  group('HeaderInterceptor onRequest', () {
    test('sets default User-Agent when missing', () {
      final interceptor = HeaderInterceptor(userAgent: 'TestAgent/1.0');
      final options = RequestOptions(path: 'https://example.com');
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['User-Agent'], 'TestAgent/1.0');
      expect(handler.nextCalled, isTrue);
    });

    test('removes User-Agent when value is "null"', () {
      final interceptor = HeaderInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        headers: {'User-Agent': 'null'},
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers.containsKey('User-Agent'), isFalse);
    });

    test('keeps custom User-Agent', () {
      final interceptor = HeaderInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        headers: {'User-Agent': 'Custom/2.0'},
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['User-Agent'], 'Custom/2.0');
    });

    test('fills Keep-Alive, Connection, Cache-Control when missing', () {
      final interceptor = HeaderInterceptor();
      final options = RequestOptions(path: 'https://example.com');
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Keep-Alive'], '300');
      expect(options.headers['Connection'], 'Keep-Alive');
      expect(options.headers['Cache-Control'], 'no-cache');
    });

    test('does not override existing headers', () {
      final interceptor = HeaderInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        headers: {
          'Keep-Alive': '600',
          'Connection': 'close',
          'Cache-Control': 'max-age=0',
        },
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Keep-Alive'], '600');
      expect(options.headers['Connection'], 'close');
      expect(options.headers['Cache-Control'], 'max-age=0');
    });
  });
}

class _RequestHandler extends RequestInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(RequestOptions options) {
    nextCalled = true;
  }
}
