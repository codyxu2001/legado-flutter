import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legado_app/core/platform/impl/path/fake_path_service.dart';
import 'package:legado_app/data/database/database_connection.dart';
import 'package:legado_app/data/database/database_constants.dart';

void main() {
  late Directory tempRoot;

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('legado_db_test_');
  });

  tearDown(() async {
    if (tempRoot.existsSync()) {
      await tempRoot.delete(recursive: true);
    }
  });

  test(
    'DatabaseConnectionFactory resolves database path via PathService',
    () async {
      final factory = DatabaseConnectionFactory(
        pathService: FakePathService(tempRoot),
      );

      final file = await factory.databaseFile();

      expect(file.path, contains('databases'));
      expect(file.path, endsWith(DatabaseConstants.databaseFileName));
      expect(file.parent.existsSync(), isTrue);
    },
  );

  test('DatabaseConnectionFactory can create app and in-memory executors', () {
    final factory = DatabaseConnectionFactory(
      pathService: FakePathService(tempRoot),
    );

    final appConnection = factory.openAppDatabaseConnection();
    final memoryConnection = factory.openInMemoryDatabaseConnection();

    expect(appConnection, isNotNull);
    expect(memoryConnection, isNotNull);
  });
}
