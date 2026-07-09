import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/deep_link/fake_deep_link_service.dart';
import 'package:legado_app/core/platform/services/deep_link_service.dart';

void main() {
  group('AppDeepLink parse', () {
    final service = FakeDeepLinkService();

    test('解析基础字段', () {
      final uri = Uri.parse('legado://bookSource/import?url=https%3A%2F%2Fa');
      final link = service.parse(uri);

      expect(link.rawUri, uri);
      expect(link.scheme, 'legado');
      expect(link.host, 'booksource');
      expect(link.path, '/import');
      expect(link.queryParameters['url'], 'https://a');
    });

    test('分类 bookSource', () {
      final link = service.parse(Uri.parse('yuedu://bookSource/import'));
      expect(link.type, AppDeepLinkType.bookSource);
    });

    test('分类 book', () {
      final link = service.parse(Uri.parse('legado://book/detail?id=1'));
      expect(link.type, AppDeepLinkType.book);
    });

    test('分类 search', () {
      final link = service.parse(Uri.parse('legado://search?keyword=abc'));
      expect(link.type, AppDeepLinkType.search);
    });

    test('分类 backup', () {
      final link = service.parse(Uri.parse('legado://backup/restore'));
      expect(link.type, AppDeepLinkType.backup);
    });

    test('分类 webService', () {
      final link = service.parse(Uri.parse('legado://webService/open'));
      expect(link.type, AppDeepLinkType.webService);
    });

    test('未知 link 分类 unknown', () {
      final link = service.parse(Uri.parse('legado://unknown/path'));
      expect(link.type, AppDeepLinkType.unknown);
    });
  });

  group('FakeDeepLinkService', () {
    test('getInitialUri 返回预设值', () async {
      final uri = Uri.parse('legado://search?keyword=abc');
      final service = FakeDeepLinkService(initialUri: uri);

      expect(await service.getInitialUri(), uri);
      expect(service.isSupported, isTrue);
    });

    test('uriStream 可接收事件', () async {
      final service = FakeDeepLinkService();
      final uri = Uri.parse('legado://bookSource/import');
      final expected = expectLater(service.uriStream, emits(uri));

      service.emit(uri);

      await expected;
    });

    test('实现 DeepLinkService 抽象', () {
      expect(FakeDeepLinkService(), isA<DeepLinkService>());
    });
  });
}
