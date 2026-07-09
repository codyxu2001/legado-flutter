import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/clipboard/fake_clipboard_service.dart';
import 'package:legado_app/core/platform/services/clipboard_service.dart';

void main() {
  late ClipboardService service;

  setUp(() => service = FakeClipboardService());

  group('FakeClipboardService', () {
    test('copy/paste 往返', () async {
      await service.copyText('hello');
      expect(await service.pasteText(), 'hello');
    });

    test('hasText', () async {
      expect(await service.hasText(), isFalse);
      await service.copyText('x');
      expect(await service.hasText(), isTrue);
    });

    test('clear 后 hasText=false', () async {
      await service.copyText('x');
      await service.clear();
      expect(await service.hasText(), isFalse);
    });

    test('实现 ClipboardService 抽象', () {
      expect(service, isA<ClipboardService>());
    });
  });
}
