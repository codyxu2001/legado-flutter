import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

import '../../services/file_service.dart';
import '../../services/path_service.dart';

/// FileService 默认实现（dart:io + file_picker + PathService）。
///
/// Android SAF 特有能力（持久化 URI、外部存储遍历）预留 MethodChannel
/// `legado/file_service`，本 batch 暂不接原生，标记后续补齐。
class FileServiceImpl implements FileService {
  FileServiceImpl(this._pathService);

  final PathService _pathService;

  @override
  Future<String> readText(String path) => File(path).readAsString();

  @override
  Future<void> writeText(String path, String content) =>
      File(path).writeAsString(content);

  @override
  Future<Uint8List> readBytes(String path) => File(path).readAsBytes();

  @override
  Future<void> writeBytes(String path, Uint8List bytes) =>
      File(path).writeAsBytes(bytes);

  @override
  Future<bool> exists(String path) => File(path).exists();

  @override
  Future<void> delete(String path) async {
    final f = File(path);
    if (await f.exists()) {
      await f.delete();
    }
  }

  @override
  Future<void> copy(String from, String to) => File(from).copy(to);

  @override
  Future<void> move(String from, String to) async {
    await File(from).rename(to);
  }

  @override
  Future<List<String>> listDir(String path) async {
    final dir = Directory(path);
    if (!dir.existsSync()) return <String>[];
    return dir.listSync().map((e) => e.path).toList();
  }

  @override
  Future<void> createDir(String path) async {
    final dir = Directory(path);
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
  }

  @override
  Future<String?> pickFile({List<String>? extensions}) async {
    final result = await FilePicker.pickFiles(
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    return result?.files.single.path;
  }

  @override
  Future<List<String>> pickFiles({List<String>? extensions}) async {
    final result = await FilePicker.pickFiles(
      allowMultiple: true,
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    if (result == null) return <String>[];
    return result.files
        .where((f) => f.path != null)
        .map((f) => f.path!)
        .toList();
  }

  @override
  Future<String?> pickDirectory() => FilePicker.getDirectoryPath();

  @override
  Future<String?> saveFile({String? suggestedName, Uint8List? bytes}) async {
    final path = await FilePicker.saveFile(
      fileName: suggestedName,
      bytes: bytes,
    );
    return path;
  }

  @override
  Future<String?> importBookFile(String sourcePath) async {
    final ext = p.extension(sourcePath).toLowerCase().replaceAll('.', '');
    if (!kBookFileExtensions.contains(ext)) {
      // 仅接受文本阅读链路文件类型；out-of-scope 类型拒绝。
      return null;
    }
    final booksDir = await _pathService.booksDir();
    final dest = p.join(booksDir.path, p.basename(sourcePath));
    await File(sourcePath).copy(dest);
    return dest;
  }

  @override
  Future<List<String>> importBookFiles(List<String> sourcePaths) async {
    final results = <String>[];
    for (final src in sourcePaths) {
      final dest = await importBookFile(src);
      if (dest != null) results.add(dest);
    }
    return results;
  }

  @override
  Future<String?> importBackupFile(String sourcePath) async {
    final backupsDir = await _pathService.backupsDir();
    final dest = p.join(backupsDir.path, p.basename(sourcePath));
    await File(sourcePath).copy(dest);
    return dest;
  }

  @override
  Future<String?> exportBackupFile(String backupPath, {String? toDir}) async {
    if (toDir == null) return null;
    final dest = p.join(toDir, p.basename(backupPath));
    await File(backupPath).copy(dest);
    return dest;
  }

  @override
  Future<String?> getLegacyDbCandidatePath() async {
    // 仅 Android 预留候选；实际读取需权限/导入器（C9）。其他平台 null。
    if (Platform.isAndroid) {
      return '/data/data/io.legado.app/databases/legado.db';
    }
    return null;
  }
}
