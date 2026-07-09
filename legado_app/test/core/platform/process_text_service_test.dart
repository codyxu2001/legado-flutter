import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/process_text/fake_process_text_service.dart';
import 'package:legado_app/core/platform/impl/process_text/noop_process_text_service.dart';
import 'package:legado_app/core/platform/services/process_text_service.dart';

void main() {
  group('ProcessTextRequest', () {
    test('模型字段可读', () {
      final timestamp = DateTime.fromMillisecondsSinceEpoch(42);
      final request = ProcessTextRequest(
        text: 'keyword',
        readOnly: true,
        sourcePackage: 'com.example',
        timestamp: timestamp,
      );

      expect(request.text, 'keyword');
      expect(request.readOnly, isTrue);
      expect(request.sourcePackage, 'com.example');
      expect(request.timestamp, timestamp);
    });

    test('可从平台 map 构造', () {
      final request = processTextRequestFromMap(<String, Object?>{
        'text': 'hello',
        'readOnly': false,
        'sourcePackage': 'pkg',
        'timestamp': 42,
      });

      expect(request.text, 'hello');
      expect(request.readOnly, isFalse);
      expect(request.sourcePackage, 'pkg');
      expect(request.timestamp.millisecondsSinceEpoch, 42);
    });
  });

  group('FakeProcessTextService', () {
    test('getInitialProcessTextRequest 返回预设值', () async {
      final request = ProcessTextRequest(
        text: 'keyword',
        readOnly: true,
        sourcePackage: null,
        timestamp: DateTime.fromMillisecondsSinceEpoch(1),
      );
      final service = FakeProcessTextService(initialRequest: request);

      expect(await service.getInitialProcessTextRequest(), request);
      expect(service.isSupported, isTrue);
    });

    test('processTextRequests 可接收事件', () async {
      final request = ProcessTextRequest(
        text: 'keyword',
        readOnly: true,
        sourcePackage: null,
        timestamp: DateTime.fromMillisecondsSinceEpoch(1),
      );
      final service = FakeProcessTextService();
      final expected = expectLater(service.processTextRequests, emits(request));

      service.emit(request);

      await expected;
    });

    test('实现 ProcessTextService 抽象', () {
      expect(FakeProcessTextService(), isA<ProcessTextService>());
    });
  });

  group('NoopProcessTextService', () {
    test('isSupported false 且方法可调用', () async {
      final service = NoopProcessTextService();

      expect(service.isSupported, isFalse);
      expect(await service.getInitialProcessTextRequest(), isNull);
    });
  });
}
