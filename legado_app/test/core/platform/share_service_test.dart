import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/share/fake_share_service.dart';
import 'package:legado_app/core/platform/services/share_service.dart';

void main() {
  late FakeShareService service;

  setUp(() => service = FakeShareService('/tmp/saved.txt'));

  group('FakeShareService', () {
    test('shareText 记录', () async {
      await service.shareText('hello');
      expect(service.lastSharedText, 'hello');
    });

    test('shareFile 记录', () async {
      await service.shareFile('/tmp/a.txt');
      expect(service.lastSharedFiles, ['/tmp/a.txt']);
    });

    test('shareFiles 记录', () async {
      await service.shareFiles(['/tmp/a.txt', '/tmp/b.txt']);
      expect(service.lastSharedFiles.length, 2);
    });

    test('shareUri 记录', () async {
      final uri = Uri.parse('legado://import?url=x');
      await service.shareUri(uri);
      expect(service.lastSharedUri, uri);
    });

    test('saveFileToUserSelectedLocation 返回预设结果', () async {
      final path = await service.saveFileToUserSelectedLocation(
        suggestedName: 'a.txt',
      );
      expect(path, '/tmp/saved.txt');
    });

    test('实现 ShareService 抽象', () {
      expect(service, isA<ShareService>());
    });
  });
}
