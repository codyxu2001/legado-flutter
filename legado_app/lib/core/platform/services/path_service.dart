import 'dart:io';

/// 路径服务抽象。
///
/// 提供五平台统一语义目录（缓存/临时/配置/书/下载/导出/备份/Web服务/数据库/旧库导入）。
/// 实现位于 impl/（path_provider + dart:io）。
/// 业务层只依赖本抽象，不直接 import impl。
abstract class PathService {
  Future<Directory> appSupportDir();
  Future<Directory> appDocumentsDir();
  Future<Directory> cacheDir();
  Future<Directory> tempDir();
  Future<Directory> configDir();

  /// 本地文本书（txt/epub/pdf/mobi/azw3/umd）导入后存放目录。
  Future<Directory> booksDir();

  /// 文本书缓存/下载目录（不含音视频/漫画）。
  Future<Directory> downloadsDir();

  /// 导出文件目录。
  Future<Directory> exportsDir();

  /// 备份恢复目录。
  Future<Directory> backupsDir();

  /// Web 服务控制台/导入导出辅助资源运行时目录。
  Future<Directory> webServiceDir();

  /// drift 数据库目录。
  Future<Directory> databaseDir();

  /// 旧 Android 数据库导入暂存目录。
  Future<Directory> legacyDbImportDir();

  /// 旧 Android 数据库路径（仅 Android/LegacyDbImporter；其他平台返回 null）。
  /// 本 batch 仅预留，实际由 FileService/权限/导入器（B2/C9）处理。
  Future<String?> legacyDbPath();

  /// 确保核心目录存在（创建 books/downloads/exports/backups/webService/database/legacyDbImport）。
  Future<void> ensureCoreDirectories();
}
