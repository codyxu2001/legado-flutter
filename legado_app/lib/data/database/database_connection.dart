import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;

import '../../core/platform/services/path_service.dart';
import 'database_constants.dart';

typedef AppDatabaseConnectionOpener = QueryExecutor Function();

class DatabaseConnectionFactory {
  const DatabaseConnectionFactory({
    required PathService pathService,
    String databaseFileName = DatabaseConstants.databaseFileName,
  }) : this._(pathService, databaseFileName);

  const DatabaseConnectionFactory._(this._pathService, this._databaseFileName);

  final PathService _pathService;
  final String _databaseFileName;

  Future<File> databaseFile() async {
    final Directory databaseDir = await _pathService.databaseDir();
    if (!databaseDir.existsSync()) {
      await databaseDir.create(recursive: true);
    }
    return File(p.join(databaseDir.path, _databaseFileName));
  }

  QueryExecutor openAppDatabaseConnection() {
    return LazyDatabase(() async => NativeDatabase(await databaseFile()));
  }

  QueryExecutor openInMemoryDatabaseConnection() {
    return NativeDatabase.memory();
  }
}

QueryExecutor openAppDatabaseConnection(PathService pathService) {
  return DatabaseConnectionFactory(
    pathService: pathService,
  ).openAppDatabaseConnection();
}

QueryExecutor openInMemoryDatabaseConnection() {
  return NativeDatabase.memory();
}
