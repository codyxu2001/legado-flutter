import 'dart:typed_data';

/// 文件服务抽象。
///
/// 基于 path 的文件读写/选择/导入导出能力。实现位于 impl/（dart:io + file_picker）。
/// 业务层只依赖本抽象，不直接 import impl。
abstract class FileService {
  // ---- 读写 ----
  Future<String> readText(String path);
  Future<void> writeText(String path, String content);
  Future<Uint8List> readBytes(String path);
  Future<void> writeBytes(String path, Uint8List bytes);

  // ---- 文件/目录操作 ----
  Future<bool> exists(String path);
  Future<void> delete(String path);
  Future<void> copy(String from, String to);
  Future<void> move(String from, String to);
  Future<List<String>> listDir(String path);
  Future<void> createDir(String path);

  // ---- 文件选择/保存 ----
  Future<String?> pickFile({List<String>? extensions});
  Future<List<String>> pickFiles({List<String>? extensions});
  Future<String?> pickDirectory();
  Future<String?> saveFile({String? suggestedName, Uint8List? bytes});

  // ---- 主链路导入导出 ----
  /// 导入本地文本书到 booksDir；仅接受文本阅读链路扩展名。返回新路径。
  Future<String?> importBookFile(String sourcePath);
  Future<List<String>> importBookFiles(List<String> sourcePaths);

  /// 导入备份文件到 backupsDir（仅文件层，不含备份业务逻辑）。
  Future<String?> importBackupFile(String sourcePath);

  /// 导出备份文件到目标目录（仅文件层）。
  Future<String?> exportBackupFile(String backupPath, {String? toDir});

  /// 旧 Android 数据库路径候选（仅 Android 预留；不执行导入）。
  Future<String?> getLegacyDbCandidatePath();
}

/// 文本阅读链路允许的本地书扩展名。
const Set<String> kBookFileExtensions = {
  'txt',
  'epub',
  'pdf',
  'mobi',
  'azw3',
  'azw',
  'umd',
  'zip',
};
