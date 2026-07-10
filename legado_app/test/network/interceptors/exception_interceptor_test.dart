import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/network.dart';

void main() {
  group('ExceptionInterceptor onError', () {
    test('wraps unknown errors with context', () {
      final interceptor = ExceptionInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'GET',
      );
      final original = DioException(
        requestOptions: options,
        type: DioExceptionType.unknown,
        error: StateError('boom'),
        stackTrace: StackTrace.current,
      );
      final handler = _ErrorHandler();

      interceptor.onError(original, handler);

      expect(handler.nextCalled, isTrue);
      final wrapped = handler.captured!;
      expect(wrapped.type, DioExceptionType.unknown);
      expect(wrapped.error, isA<StateError>());
      expect(wrapped.stackTrace, original.stackTrace);
    });

    test('adds request context to non-unknown errors', () {
      final interceptor = ExceptionInterceptor();
      final options = RequestOptions(
        path: 'https://example.com',
        method: 'POST',
      );
      final original = DioException(
        requestOptions: options,
        type: DioExceptionType.connectionTimeout,
        message: 'timed out',
      );
      final handler = _ErrorHandler();

      interceptor.onError(original, handler);

      final wrapped = handler.captured!;
      expect(wrapped.type, DioExceptionType.connectionTimeout);
      expect(wrapped.message, contains('POST'));
      expect(wrapped.message, contains('example.com'));
      expect(wrapped.message, contains('timed out'));
    });

    test('preserves response on bad response errors', () {
      final interceptor = ExceptionInterceptor();
      final options = RequestOptions(path: 'https://example.com');
      final response = Response<dynamic>(
        requestOptions: options,
        statusCode: 500,
      );
      final original = DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: response,
      );
      final handler = _ErrorHandler();

      interceptor.onError(original, handler);

      expect(handler.captured!.response, isNotNull);
      expect(handler.captured!.response!.statusCode, 500);
    });
  });
}

class _ErrorHandler extends ErrorInterceptorHandler {
  bool nextCalled = false;
  DioException? captured;

  @override
  void next(DioException err) {
    nextCalled = true;
    captured = err;
  }
}
