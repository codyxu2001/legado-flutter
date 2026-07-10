import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/network.dart';

void main() {
  group('NetworkLogInterceptor', () {
    test('logs request on onRequest', () {
      final logs = <String>[];
      final interceptor = NetworkLogInterceptor(logger: logs.add);
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'GET',
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(logs, isNotEmpty);
      expect(logs.first, contains('-->'));
      expect(logs.first, contains('GET'));
      expect(logs.first, contains('example.com'));
      expect(handler.nextCalled, isTrue);
    });

    test('logs response with status and elapsed on onResponse', () {
      final logs = <String>[];
      final interceptor = NetworkLogInterceptor(logger: logs.add);
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'GET',
      );
      options.extra['_logStartMs'] = DateTime.now().millisecondsSinceEpoch - 50;
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 200,
      );
      final handler = _ResponseHandler();

      interceptor.onResponse(response, handler);

      expect(logs, isNotEmpty);
      final entry = logs.first;
      expect(entry, contains('<--'));
      expect(entry, contains('200'));
      expect(entry, contains('ms'));
    });

    test('logs error on onError', () {
      final logs = <String>[];
      final interceptor = NetworkLogInterceptor(logger: logs.add);
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'GET',
      );
      final err = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
        message: 'timed out',
      );
      final handler = _ErrorHandler();

      interceptor.onError(err, handler);

      expect(logs, isNotEmpty);
      expect(logs.first, contains('ERROR'));
      expect(logs.first, contains('example.com'));
    });

    test('does not log when disabled', () {
      final logs = <String>[];
      final interceptor = NetworkLogInterceptor(
        logger: logs.add,
        enabled: false,
      );
      final options = RequestOptions(path: 'https://example.com');
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(logs, isEmpty);
    });

    test('logs body when logBody is true', () {
      final logs = <String>[];
      final interceptor = NetworkLogInterceptor(
        logger: logs.add,
        logBody: true,
      );
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'POST',
        data: 'hello',
      );
      final handler = _RequestHandler();

      interceptor.onRequest(options, handler);

      expect(logs.any((l) => l.contains('body')), isTrue);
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

class _ResponseHandler extends ResponseInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(Response<dynamic> response) {
    nextCalled = true;
  }
}

class _ErrorHandler extends ErrorInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(DioException err) {
    nextCalled = true;
  }
}
