import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/core/platform/services/path_service.dart';

void main() {
  late Directory root;
  late PathService service;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('path_service_test_');
    service = FakePathService(root);
  });

  tearDown(() async {
    if (root.existsSync()) {
      await root.delete(recursive: true);
    }
  });

  group('FakePathService', () {
    test('实现 PathService 抽象', () {
      expect(service, isA<PathService>());
    });

    test('各目录路径语义', () async {
      final books = await service.booksDir();
      expect(books.path, contains('books'));

      final db = await service.databaseDir();
      expect(db.path, contains('databases'));

      final backups = await service.backupsDir();
      expect(backups.path, contains('backups'));
    });

    test('legacyDbPath 默认 null', () async {
      expect(await service.legacyDbPath(), isNull);
    });

    test('ensureCoreDirectories 创建核心目录', () async {
      await service.ensureCoreDirectories();
      expect((await service.booksDir()).existsSync(), isTrue);
      expect((await service.databaseDir()).existsSync(), isTrue);
      expect((await service.backupsDir()).existsSync(), isTrue);
      expect((await service.legacyDbImportDir()).existsSync(), isTrue);
    });
  });
}
