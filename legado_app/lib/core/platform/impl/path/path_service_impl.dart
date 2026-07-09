import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../services/path_service.dart';

/// PathService 默认实现（path_provider + dart:io）。
///
/// 五平台路径策略（见 docs/platform_services.md）：
/// - Android/iOS：applicationDocuments/support/cache（沙盒）。
/// - Windows：getApplicationSupportDirectory（%APPDATA%）；downloads 经 getDownloadsDirectory。
/// - macOS：getApplicationSupportDirectory（~/Library/Application Support）。
/// - Linux：getApplicationSupportDirectory（XDG_DATA_HOME）；config 用 support（path_provider 无独立 config，注释标记）。
class PathServiceImpl implements PathService {
  PathServiceImpl();

  @override
  Future<Directory> appSupportDir() => getApplicationSupportDirectory();

  @override
  Future<Directory> appDocumentsDir() => getApplicationDocumentsDirectory();

  @override
  Future<Directory> cacheDir() => getApplicationCacheDirectory();

  @override
  Future<Directory> tempDir() => getTemporaryDirectory();

  @override
  Future<Directory> configDir() => appSupportDir();

  @override
  Future<Directory> booksDir() async =>
      _subDir(await appDocumentsDir(), 'books');

  @override
  Future<Directory> downloadsDir() async {
    // 桌面优先系统下载目录；移动用 documents/downloads。
    final sys = await getDownloadsDirectory();
    if (sys != null) return sys;
    return _subDir(await appDocumentsDir(), 'downloads');
  }

  @override
  Future<Directory> exportsDir() async =>
      _subDir(await appDocumentsDir(), 'exports');

  @override
  Future<Directory> backupsDir() async =>
      _subDir(await appSupportDir(), 'backups');

  @override
  Future<Directory> webServiceDir() async =>
      _subDir(await appSupportDir(), 'web');

  @override
  Future<Directory> databaseDir() async =>
      _subDir(await appSupportDir(), 'databases');

  @override
  Future<Directory> legacyDbImportDir() async =>
      _subDir(await cacheDir(), 'legacy_import');

  @override
  Future<String?> legacyDbPath() async {
    // 仅 Android 预留；实际路径与读取权限由 FileService/权限/导入器（B2/C9）处理。
    return null;
  }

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

  Future<Directory> _subDir(Directory parent, String name) async {
    final dir = Directory(p.join(parent.path, name));
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
