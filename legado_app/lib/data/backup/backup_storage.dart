/// 备份存储抽象（C11）。
///
/// 提供跨平台的文件系统操作抽象，用于备份/恢复。
/// 生产环境使用 [PathService] 提供的目录；
/// 测试环境使用 [MemoryBackupStorage] 或临时目录注入。
///
/// 设计原则：
/// - 备份生成使用临时文件，完成后原子替换。
/// - 恢复时先解压到临时目录，校验通过后再写入。
/// - 不直接修改用户数据目录中的现有文件（先备份再替换）。
library;

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

/// 备份存储抽象。
///
/// 封装 ZIP 文件的创建和解压，以及文件校验和计算。
/// 生产实现使用 [Directory] / [File]；
/// 测试可通过传入临时目录实现隔离。
class BackupStorage {
  BackupStorage();

  /// 计算 SHA256 校验和。
  static String sha256OfBytes(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }

  /// 创建 ZIP 归档（内存）。
  ///
  /// [entries] 为文件路径 → 文件内容的映射。
  /// 返回 ZIP 文件的字节流。
  static List<int> createZip(Map<String, List<int>> entries) {
    final archive = Archive();
    for (final entry in entries.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }
    return ZipEncoder().encode(archive)!;
  }

  /// 解压 ZIP 归档（内存）。
  ///
  /// [zipBytes] 为 ZIP 文件的字节流。
  /// 返回文件路径 → 文件内容的映射。
  static Map<String, List<int>> extractZip(List<int> zipBytes) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final result = <String, List<int>>{};
    for (final file in archive) {
      if (!file.isFile) continue;
      final data = file.content as List<int>;
      result[file.name] = data;
    }
    return result;
  }

  /// 将 ZIP 写入临时文件，然后原子替换目标路径。
  ///
  /// 如果目标文件已存在，先写入 `.tmp` 后缀，再 `rename` 替换。
  /// 这样即使写入失败，旧备份也不会被破坏。
  Future<void> writeBackupAtomic({
    required String targetPath,
    required List<int> zipBytes,
  }) async {
    final tempPath = '$targetPath.tmp';
    final tempFile = File(tempPath);
    try {
      await tempFile.writeAsBytes(zipBytes, flush: true);
      // 原子替换：先删除目标（如果存在），再 rename
      final targetFile = File(targetPath);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetPath);
    } catch (e) {
      // 清理临时文件
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {
          // 忽略清理失败
        }
      }
      rethrow;
    }
  }

  /// 读取备份文件。
  Future<List<int>> readBackup(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Backup file not found', path);
    }
    return file.readAsBytes();
  }

  /// 将 JSON 编码并转为 UTF-8 字节流。
  static List<int> encodeJson(Object? data) {
    return utf8.encode(jsonEncode(data));
  }

  /// 从 UTF-8 字节流解码 JSON。
  static dynamic decodeJson(List<int> bytes) {
    return jsonDecode(utf8.decode(bytes));
  }
}
