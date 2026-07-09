import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/file_association/fake_file_association_service.dart';
import 'package:legado_app/core/platform/impl/file_association/noop_file_association_service.dart';
import 'package:legado_app/core/platform/services/file_association_service.dart';

void main() {
  group('FileOpenRequest parse', () {
    final service = FakeFileAssociationService();

    test('解析路径基础字段', () {
      final request = service.parseUriOrPath('/books/a.txt');

      expect(request.rawValue, '/books/a.txt');
      expect(request.path, '/books/a.txt');
      expect(request.uri, isNull);
      expect(request.extension, 'txt');
      expect(request.type, FileOpenRequestType.bookText);
    });

    test('解析 file uri', () {
      final request = service.parseUriOrPath('file:///books/a.epub');

      expect(request.uri?.scheme, 'file');
      expect(request.extension, 'epub');
      expect(request.type, FileOpenRequestType.bookEpub);
    });

    test('解析 Windows 盘符路径', () {
      final request = service.parseUriOrPath(r'D:\books\a.pdf');

      expect(request.path, r'D:\books\a.pdf');
      expect(request.extension, 'pdf');
      expect(request.type, FileOpenRequestType.bookPdf);
    });

    test('分类 zip 为 bookArchive', () {
      final request = service.parseUriOrPath('/books/a.zip');
      expect(request.type, FileOpenRequestType.bookArchive);
    });

    test('分类 json 为 bookSourceJson', () {
      final request = service.parseUriOrPath('/sources/bookSources.json');
      expect(request.type, FileOpenRequestType.bookSourceJson);
    });

    test('分类 backup 文件', () {
      final request = service.parseUriOrPath('/backups/a.backup');
      expect(request.type, FileOpenRequestType.backup);
    });

    test('分类 legacy database 候选', () {
      final request = service.parseUriOrPath('/db/legado.db');
      expect(request.type, FileOpenRequestType.legacyDatabase);
    });

    test('out-of-scope 音视频/漫画/歌词类型分类 unknown', () {
      final values = <String>[
        '/media/a.mp3',
        '/media/a.mp4',
        '/comic/a.jpg',
        '/lyric/a.lrc',
        '/danmaku/a.ass',
      ];

      for (final value in values) {
        expect(
          service.parseUriOrPath(value).type,
          FileOpenRequestType.unknown,
          reason: value,
        );
      }
    });
  });

  group('FakeFileAssociationService', () {
    test('getInitialFileOpenRequest 返回预设值', () async {
      final request = parseFileOpenRequest('/books/a.txt');
      final service = FakeFileAssociationService(initialRequest: request);

      expect(await service.getInitialFileOpenRequest(), request);
      expect(service.isSupported, isTrue);
    });

    test('fileOpenRequests 可接收事件', () async {
      final request = parseFileOpenRequest('/books/a.epub');
      final service = FakeFileAssociationService();
      final expected = expectLater(service.fileOpenRequests, emits(request));

      service.emit(request);

      await expected;
    });

    test('实现 FileAssociationService 抽象', () {
      expect(FakeFileAssociationService(), isA<FileAssociationService>());
    });
  });

  group('NoopFileAssociationService', () {
    test('isSupported false 且方法可调用', () async {
      final service = NoopFileAssociationService();

      expect(service.isSupported, isFalse);
      expect(await service.getInitialFileOpenRequest(), isNull);
      expect(
        service.parseUriOrPath('/books/a.txt').type,
        FileOpenRequestType.bookText,
      );
    });
  });
}
