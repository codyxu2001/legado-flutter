import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../../services/file_service.dart';
import '../../services/path_service.dart';

/// 测试用 fake FileService（基于临时目录 + PathService fake）。
class FakeFileService implements FileService {
  FakeFileService(this._pathService);

  final PathService _pathService;

  String? _pickResult;
  List<String> _pickResults = <String>[];

  void setPickResult(String? path) => _pickResult = path;
  void setPickResults(List<String> paths) => _pickResults = paths;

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
  Future<void> move(String from, String to) => File(from).rename(to);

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
  Future<String?> pickFile({List<String>? extensions}) async => _pickResult;

  @override
  Future<List<String>> pickFiles({List<String>? extensions}) async =>
      _pickResults;

  @override
  Future<String?> pickDirectory() async => _pickResult;

  @override
  Future<String?> saveFile({String? suggestedName, Uint8List? bytes}) async =>
      _pickResult;

  @override
  Future<String?> importBookFile(String sourcePath) async {
    final ext = p.extension(sourcePath).toLowerCase().replaceAll('.', '');
    if (!kBookFileExtensions.contains(ext)) {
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
  Future<String?> getLegacyDbCandidatePath() async => null;
}
