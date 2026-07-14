/// Secure ZIP and atomic file storage for C11 backups.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';

import 'backup_exception.dart';

typedef BackupRename = Future<File> Function(File source, String destination);

class BackupStorage {
  BackupStorage({bool? isWindows, BackupRename? rename})
    : _isWindows = isWindows ?? Platform.isWindows,
      _rename = rename ?? _defaultRename;

  static const int maxArchiveBytes = 256 * 1024 * 1024;
  static const int maxEntryBytes = 128 * 1024 * 1024;
  static const int maxTotalExtractedBytes = 512 * 1024 * 1024;
  static const int maxEntries = 32;

  final bool _isWindows;
  final BackupRename _rename;

  static Future<File> _defaultRename(File source, String destination) =>
      source.rename(destination);

  static String sha256OfBytes(List<int> bytes) =>
      sha256.convert(bytes).toString();

  static List<int> createZip(Map<String, List<int>> entries) {
    final archive = Archive();
    for (final entry in entries.entries) {
      archive.addFile(ArchiveFile(entry.key, entry.value.length, entry.value));
    }
    return ZipEncoder().encode(archive)!;
  }

  /// Decodes an untrusted archive without writing entry names to disk.
  static Map<String, List<int>> extractZip(List<int> zipBytes) {
    if (zipBytes.length > maxArchiveBytes) {
      throw const BackupArchiveException(
        'Archive exceeds compressed size limit',
      );
    }
    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes);
    } catch (error) {
      throw BackupArchiveException('Invalid ZIP archive', cause: error);
    }
    if (archive.length > maxEntries) {
      throw const BackupArchiveException('Archive contains too many entries');
    }

    final result = <String, List<int>>{};
    final caseFoldedNames = <String>{};
    var totalSize = 0;
    for (final file in archive) {
      final name = file.name;
      _validateEntryPath(name);
      if (!file.isFile || file.isSymbolicLink) {
        throw BackupArchiveException('Special ZIP entry is not allowed: $name');
      }
      if (!caseFoldedNames.add(name.toLowerCase())) {
        throw BackupArchiveException('Duplicate ZIP entry: $name');
      }
      if (file.size < 0 || file.size > maxEntryBytes) {
        throw BackupArchiveException('ZIP entry exceeds size limit: $name');
      }
      totalSize += file.size;
      if (totalSize > maxTotalExtractedBytes) {
        throw const BackupArchiveException(
          'Archive exceeds extracted size limit',
        );
      }
      final content = file.content;
      if (content is! List<int> ||
          content.length != file.size ||
          content.length > maxEntryBytes) {
        throw BackupArchiveException('ZIP entry size is invalid: $name');
      }
      result[name] = List<int>.unmodifiable(content);
    }
    return Map<String, List<int>>.unmodifiable(result);
  }

  static void _validateEntryPath(String path) {
    if (path.isEmpty ||
        path.contains('\u0000') ||
        path.startsWith('/') ||
        path.startsWith('\\') ||
        RegExp(r'^[A-Za-z]:').hasMatch(path) ||
        path.contains('\\')) {
      throw BackupArchiveException('Invalid ZIP entry path: $path');
    }
    final parts = path.split('/');
    if (parts.any((part) => part.isEmpty || part == '.' || part == '..')) {
      throw BackupArchiveException('Invalid ZIP entry path: $path');
    }
  }

  /// Writes in the target directory and safely preserves an existing backup.
  Future<void> writeBackupAtomic({
    required String targetPath,
    required List<int> zipBytes,
  }) async {
    final target = File(targetPath);
    final suffix =
        '${pid}_${DateTime.now().microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 32)}';
    final temporary = File('$targetPath.tmp.$suffix');
    final rollback = File('$targetPath.rollback.$suffix');
    var oldMoved = false;
    try {
      await temporary.writeAsBytes(zipBytes, flush: true);
      if (!await target.exists()) {
        await _rename(temporary, targetPath);
        return;
      }
      if (!_isWindows) {
        await _rename(temporary, targetPath);
        return;
      }

      await _rename(target, rollback.path);
      oldMoved = true;
      try {
        await _rename(temporary, targetPath);
      } catch (error) {
        try {
          await _rename(rollback, targetPath);
          oldMoved = false;
        } catch (rollbackError) {
          throw BackupAtomicReplaceException(
            'Replacement failed and old backup rollback failed',
            cause: error,
            rollbackCause: rollbackError,
          );
        }
        rethrow;
      }
      await rollback.delete();
      oldMoved = false;
    } finally {
      for (final file in <File>[temporary, if (!oldMoved) rollback]) {
        try {
          if (await file.exists()) await file.delete();
        } catch (_) {
          // Preserve the primary error. A rollback file is retained if needed.
        }
      }
    }
  }

  Future<List<int>> readBackup(String path) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Backup file not found', path);
    }
    if (await file.length() > maxArchiveBytes) {
      throw const BackupArchiveException(
        'Archive exceeds compressed size limit',
      );
    }
    return file.readAsBytes();
  }

  static List<int> encodeJson(Object? data) => utf8.encode(jsonEncode(data));

  static dynamic decodeJson(List<int> bytes) => jsonDecode(utf8.decode(bytes));
}
