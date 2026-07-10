import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/network/network.dart';

void main() {
  group('RetryInterceptor with mock adapter', () {
    test('retries on connectionError then succeeds', () async {
      final adapter = _MockAdapter(failCount: 1, statusCode: 200, body: 'ok');
      final dio = Dio(BaseOptions());
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio: dio, maxRetries: 1));

      final response = await dio.get<String>('https://example.com');

      expect(response.statusCode, 200);
      expect(response.data, 'ok');
      expect(adapter.callCount, 2);
    });

    test('does not retry when maxRetries is 0', () async {
      final adapter = _MockAdapter(failCount: 5, statusCode: 200, body: 'ok');
      final dio = Dio(BaseOptions());
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio: dio, maxRetries: 0));

      await expectLater(
        dio.get<String>('https://example.com'),
        throwsA(isA<DioException>()),
      );
      expect(adapter.callCount, 1);
    });

    test('does not retry on bad response', () async {
      final adapter = _MockAdapter(failCount: 0, statusCode: 500, body: 'err');
      final dio = Dio(BaseOptions(validateStatus: (_) => true));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio: dio, maxRetries: 3));

      final response = await dio.get<String>('https://example.com');

      expect(response.statusCode, 500);
      expect(adapter.callCount, 1);
    });

    test('exhausts retries then returns error', () async {
      final adapter = _MockAdapter(failCount: 5, statusCode: 200, body: 'ok');
      final dio = Dio(BaseOptions());
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(RetryInterceptor(dio: dio, maxRetries: 2));

      await expectLater(
        dio.get<String>('https://example.com'),
        throwsA(isA<DioException>()),
      );
      // 1 initial + 2 retries = 3 calls.
      expect(adapter.callCount, 3);
    });
  });
}

/// Simple mock [HttpClientAdapter] that fails [failCount] times with a
/// connection error, then returns a success response.
class _MockAdapter implements HttpClientAdapter {
  _MockAdapter({
    required this.failCount,
    required this.statusCode,
    required this.body,
  });

  final int failCount;
  final int statusCode;
  final String body;
  int callCount = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    callCount++;
    if (callCount <= failCount) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        error: Exception('mock connection error'),
      );
    }
    final bytes = Uint8List.fromList(utf8.encode(body));
    final stream = Stream<Uint8List>.fromIterable(<Uint8List>[bytes]);
    return ResponseBody(
      stream,
      statusCode,
      headers: {
        Headers.contentTypeHeader: ['text/plain'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
