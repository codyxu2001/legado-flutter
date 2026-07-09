import 'dart:io';

import 'package:path/path.dart' as p;

import '../../services/path_service.dart';

/// 测试用 fake PathService（基于系统临时目录）。
class FakePathService implements PathService {
  FakePathService(this._root);

  final Directory _root;

  Future<Directory> _sub(String name) async {
    final dir = Directory(p.join(_root.path, name));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<Directory> appSupportDir() => _sub('support');

  @override
  Future<Directory> appDocumentsDir() => _sub('documents');

  @override
  Future<Directory> cacheDir() => _sub('cache');

  @override
  Future<Directory> tempDir() => _sub('tmp');

  @override
  Future<Directory> configDir() => _sub('config');

  @override
  Future<Directory> booksDir() => _sub('books');

  @override
  Future<Directory> downloadsDir() => _sub('downloads');

  @override
  Future<Directory> exportsDir() => _sub('exports');

  @override
  Future<Directory> backupsDir() => _sub('backups');

  @override
  Future<Directory> webServiceDir() => _sub('web');

  @override
  Future<Directory> databaseDir() => _sub('databases');

  @override
  Future<Directory> legacyDbImportDir() => _sub('legacy_import');

  @override
  Future<String?> legacyDbPath() async => null;

  @override
  Future<void> ensureCoreDirectories() async {
    await booksDir();
    await downloadsDir();
    await exportsDir();
    await backupsDir();
    await webServiceDir();
    await databaseDir();
    await legacyDbImportDir();
  }
}
