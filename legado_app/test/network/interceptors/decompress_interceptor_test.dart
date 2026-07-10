import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/network.dart';

void main() {
  group('DecompressInterceptor onRequest', () {
    test('adds Accept-Encoding when missing and no Range', () {
      final interceptor = DecompressInterceptor();
      final options = RequestOptions(path: 'https://example.com');
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Accept-Encoding'], 'gzip, deflate');
      expect(options.extra['_decompressTransparent'], true);
      expect(handler.nextCalled, isTrue);
    });

    test('does not add Accept-Encoding when Range present', () {
      final interceptor = DecompressInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        headers: {'Range': 'bytes=0-100'},
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers.containsKey('Accept-Encoding'), isFalse);
      expect(options.extra['_decompressTransparent'], false);
    });

    test('does not add Accept-Encoding when already set', () {
      final interceptor = DecompressInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        headers: {'Accept-Encoding': 'identity'},
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Accept-Encoding'], 'identity');
      expect(options.extra['_decompressTransparent'], false);
    });
  });

  group('DecompressInterceptor onResponse', () {
    test('removes Content-Encoding and Content-Length when transparent', () {
      final interceptor = DecompressInterceptor();
      final options = RequestOptions(path: 'https://example.com');
      options.extra['_decompressTransparent'] = true;
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        headers: Headers.fromMap({
          'Content-Encoding': ['gzip'],
          'Content-Length': ['123'],
        }),
      );
      final handler = _ResponseHandler();

      interceptor.onResponse(response, handler);

      expect(response.headers.value('Content-Encoding'), isNull);
      expect(response.headers.value('Content-Length'), isNull);
      expect(handler.nextCalled, isTrue);
    });

    test('keeps headers when not transparent', () {
      final interceptor = DecompressInterceptor();
      final options = RequestOptions(path: 'https://example.com');
      options.extra['_decompressTransparent'] = false;
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
        headers: Headers.fromMap({
          'Content-Encoding': ['gzip'],
        }),
      );
      final handler = _ResponseHandler();

      interceptor.onResponse(response, handler);

      expect(response.headers.value('Content-Encoding'), 'gzip');
    });
  });
}

class _RequestHandler extends RequestInterceptorHandler {
  bool nextCalled = false;
  RequestOptions? captured;

  @override
  void next(RequestOptions options) {
    nextCalled = true;
    captured = options;
  }
}

class _ResponseHandler extends ResponseInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(Response<dynamic> response) {
    nextCalled = true;
  }
}
